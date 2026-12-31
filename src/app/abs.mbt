///|
pub(all) enum AbsVal {
  ABottom
  AInt(Int32, Int32)
  ADouble(Double, Double)
  ABool(Bool, Bool)
  AStr(Array[String])
  /// The LENGTH INTERVAL of an array, and the taint of what determines the
  /// COUNT.
  ///
  /// The third component is the SIZE's taint: the sources whose values decide
  /// how many elements the array has. It is NOT the contents' taint -- that is
  /// the CELL's source set, and the count of the elements says nothing about
  /// the taint of the values in them. See `docs/qa/IFDS_PHASE2.md`.
  AArr(Int32, Int32, Array[String])
  ATuple(Array[AbsVal])
  ATop
}

///|
pub fn AbsVal::code(self : AbsVal) -> String {
  match self {
    ABottom => "bottom"
    AInt(l, h) => "[" + l.to_string() + "," + h.to_string() + "]"
    ADouble(l, h) => "[" + format_double(l) + "," + format_double(h) + "]"
    ABool(t, f) =>
      if t && f {
        "{false,true}"
      } else if t {
        "{true}"
      } else if f {
        "{false}"
      } else {
        "{}"
      }
    AStr(xs) => "{" + truncate(xs.join(", "), 30) + "}"
    AArr(l, h, _) => "len[" + l.to_string() + "," + h.to_string() + "]"
    ATuple(xs) => "(" + xs.length().to_string() + " tuple)"
    ATop => "top"
  }
}

///|
/// The SOURCES of a taint: the labels of where the taint came from.
///
/// A source is `param:<name>` -- the parameter whose value may have reached
/// the tainted value. The set is FINITE: it is a subset of the function's
/// parameters, so the join grows to at most one entry per parameter and the
/// widening can never run away. That is the difference between this domain
/// and the interval domain beside it, whose bound goes to a million in either
/// direction.
///
/// The set is EMPTY for a clean value. A value with a non-empty set carries
/// every source in it, and the label says WHICH ones -- so a reader of a
/// taint finding does not have to guess which value was untrusted.
fn srcs_union(a : Array[String], b : Array[String]) -> Array[String] {
  let out = a.copy()
  for s in b {
    if !out.contains(s) {
      out.push(s)
    }
  }
  out
}

///|
/// Whether two source sets hold the same sources.
fn srcs_same(a : Array[String], b : Array[String]) -> Bool {
  if a.length() != b.length() {
    return false
  }
  for s in a {
    if !b.contains(s) {
      return false
    }
  }
  true
}

///|
/// Whether a value carries any taint at all.
fn srcs_tainted(srcs : Array[String]) -> Bool {
  srcs.length() > 0
}

///|
/// The source set as the reader sees it.
///
/// `["param:len"]` reads as "parameter `len`"; two sources read as
/// "parameters `a` and `b`".
fn srcs_label(srcs : Array[String]) -> String {
  let names : Array[String] = []
  for s in srcs {
    let parts = s.split(":").to_array()
    names.push(parts[parts.length() - 1].to_owned())
  }
  let sorted = sort_strings(names)
  if sorted.length() == 0 {
    return "an unlabelled source"
  }
  if sorted.length() == 1 {
    return "parameter `" + sorted[0] + "`"
  }
  let mut out = "parameters "
  for i in 0..<sorted.length() {
    if i > 0 {
      out = out + (if i == sorted.length() - 1 { " and " } else { ", " })
    }
    out = out + "`" + sorted[i] + "`"
  }
  out
}

///|
/// The source label of a parameter: the taint a parameter's value carries.
fn param_source(name : String) -> String {
  "param:" + name
}

///|
pub struct AbsCell {
  v : AbsVal
  /// The SOURCES of the taint this value carries. Empty means clean.
  srcs : Array[String]
}

///|
pub fn AbsCell::new(v : AbsVal, srcs : Array[String]) -> AbsCell {
  { v, srcs, }
}

///|
pub struct AbsState {
  env : Map[String, AbsCell]
}

///|
pub fn AbsState::new() -> AbsState {
  { env: Map([]), }
}

///|
fn abs_join_val(a : AbsVal, b : AbsVal) -> AbsVal {
  match (a, b) {
    (ABottom, x) | (x, ABottom) => x
    (AInt(al, ah), AInt(bl, bh)) =>
      AInt(if al < bl { al } else { bl }, if ah > bh { ah } else { bh })
    (ADouble(al, ah), ADouble(bl, bh)) =>
      ADouble(if al < bl { al } else { bl }, if ah > bh { ah } else { bh })
    (ABool(at, af), ABool(bt, bf)) => ABool(at || bt, af || bf)
    (AStr(xs), AStr(ys)) => {
      let out : Array[String] = []
      for x in xs {
        if !out.contains(x) && out.length() < 12 {
          out.push(x)
        }
      }
      for y in ys {
        if !out.contains(y) && out.length() < 12 {
          out.push(y)
        }
      }
      AStr(out)
    }
    (AArr(al, ah, asz), AArr(bl, bh, bsz)) =>
      // The count of a join is the two counts TOGETHER, so the size's taint is
      // the union of the two sizes' taints.
      AArr(
        if al < bl {
          al
        } else {
          bl
        },
        if ah > bh {
          ah
        } else {
          bh
        },
        srcs_union(asz, bsz),
      )
    _ => ATop
  }
}

///|
fn abs_join_state(a : AbsState, b : AbsState) -> AbsState {
  let out = AbsState::new()
  for pair in a.env.to_array() {
    let name = pair.0
    let ca = pair.1
    match b.env.get(name) {
      Some(cb) =>
        out.env[name] = AbsCell::new(
          abs_join_val(ca.v, cb.v),
          srcs_union(ca.srcs, cb.srcs),
        )
      None => out.env[name] = ca
    }
  }
  for pair in b.env.to_array() {
    if !out.env.contains(pair.0) {
      out.env[pair.0] = pair.1
    }
  }
  // A length bound is a RELATION between two names, and a relation survives
  // a join only when it holds on both sides.
  prune_length_bounds(out, a, b)
  // The same is true of a length EQUALITY: two arrays that grew together on
  // one side may not have on the other.
  prune_length_eq(out, a, b)
  // The same is true of the product and non-zero relations: one side of a
  // branch (or the zero-iteration entry of a loop) may not carry them.
  prune_product_facts(out, a, b)
  out
}

///|
fn abs_val_equal(a : AbsVal, b : AbsVal) -> Bool {
  match (a, b) {
    (ABottom, ABottom) | (ATop, ATop) => true
    (AInt(al, ah), AInt(bl, bh)) => al == bl && ah == bh
    (ADouble(al, ah), ADouble(bl, bh)) => al == bl && ah == bh
    (ABool(at, af), ABool(bt, bf)) => at == bt && af == bf
    (AArr(al, ah, _), AArr(bl, bh, _)) => al == bl && ah == bh
    (AStr(xs), AStr(ys)) => xs.length() == ys.length() && xs == ys
    _ => false
  }
}

///|
fn abs_state_equal(a : AbsState, b : AbsState) -> Bool {
  if a.env.length() != b.env.length() {
    return false
  }
  for pair in a.env.to_array() {
    match b.env.get(pair.0) {
      Some(cb) =>
        if !abs_val_equal(pair.1.v, cb.v) || !srcs_same(pair.1.srcs, cb.srcs) {
          return false
        }
      None => return false
    }
  }
  true
}

///|
fn abs_widen(old : AbsState, next : AbsState) -> AbsState {
  let out = AbsState::new()
  for pair in next.env.to_array() {
    let name = pair.0
    let cn = pair.1
    // A relation is not an interval and cannot be widened: a product or
    // non-zero fact survives only when the two sides state it identically.
    if name.has_prefix(PROD_PREFIX) || name.has_prefix(NONZERO_PREFIX) {
      match old.env.get(name) {
        Some(co) => if abs_val_equal(co.v, cn.v) { out.env[name] = cn }
        None => ()
      }
      continue
    }
    match old.env.get(name) {
      Some(co) =>
        match (co.v, cn.v) {
          (AInt(ol, oh), AInt(nl, nh)) =>
            if nl < ol || nh > oh {
              // The WIDENING: the bound that moved goes to the top, and the
              // bound that did not stays where it was.
              //
              // Widening BOTH ends threw away what the loop had already
              // proved: a counter that starts at zero and only goes up lost
              // its lower bound, so an index that cannot be negative became
              // one that might be -- and the relation that says the index is
              // below the array's length could not be used.
              let lo = if nl < ol { -1000000 } else { ol }
              let hi = if nh > oh { 1000000 } else { oh }
              out.env[name] = AbsCell::new(
                AInt(lo, hi),
                srcs_union(cn.srcs, co.srcs),
              )
            } else {
              out.env[name] = cn
            }
          (ADouble(ol, oh), ADouble(nl, nh)) =>
            if nl < ol || nh > oh {
              out.env[name] = AbsCell::new(
                ADouble(-1000000.0, 1000000.0),
                srcs_union(cn.srcs, co.srcs),
              )
            } else {
              out.env[name] = cn
            }
          _ =>
            out.env[name] = AbsCell::new(
              abs_join_val(co.v, cn.v),
              srcs_union(cn.srcs, co.srcs),
            )
        }
      None => out.env[name] = cn
    }
  }
  out
}

///|
pub struct AbsRange {
  mut lo : Double
  mut hi : Double
  mut seen : Int32
}

///|
pub struct AbsContext {
  fn_name : String
  file : String
  findings : Array[Finding]
  ranges : Map[String, AbsRange]
  /// The module's GLOBAL REGION: the abstract value of each top-level
  /// binding. A name that is not local may still be a global.
  globals : Map[String, AbsCell]
  /// THE CALL-SITE PREMISES: for every call `f(a0, a1, ...)` the analysis
  /// saw, the abstract value of argument `i` under the key `f#i`. A function
  /// that is not exported is re-analysed on the meet of its call sites
  /// (`premise_seed`), so a precondition the callers always satisfy is not
  /// lost the way a standalone-entry analysis loses it. MEASURED on
  /// `moonbit_causalnex`: `array_split` is only called from `gp_index`
  /// with `n_splits = n / max_chunk_size + 1 >= 2`, after the early return
  /// that requires `max_chunk_size > 0` and `n > max_chunk_size`.
  premises : Map[String, AbsCell]
  mut steps : Int32
  max_steps : Int32
}

///|
fn add_finding(
  ctx : AbsContext,
  kind : FindingKind,
  line : Int32,
  message : String,
  confidence : Double,
  evidence : String,
) -> Unit {
  // The FILE is part of the key. The findings array is the MODULE's -- one
  // array, shared by every function -- so a key without the file let two
  // functions in two different files collide: the same family, the same
  // line number and the same message, and the second finding was dropped
  // as a duplicate of the first. MEASURED on `riantr/moonbit_doubleML`:
  // 23 taint sites were lost that way. Within one file the key is still
  // exact, because a file has one statement per line.
  for f in ctx.findings {
    if f.kind == kind &&
      f.file == ctx.file &&
      f.line == line &&
      f.message == message {
      return
    }
  }
  ctx.findings.push(
    Finding::new(
      kind,
      ctx.file,
      line,
      ctx.fn_name,
      message,
      "L2-abstract",
      confidence,
      evidence,
    ),
  )
}

///|
/// A finding that records a claim the analyser COULD NOT DECIDE.
///
/// The de-duplication key carries the VERDICT as well: a decided finding and
/// an undecided one are different claims about the same site, and the second
/// must not be dropped as a duplicate of the first.
fn add_undecided_finding(
  ctx : AbsContext,
  kind : FindingKind,
  line : Int32,
  message : String,
  confidence : Double,
  evidence : String,
) -> Unit {
  for f in ctx.findings {
    if f.kind == kind &&
      f.file == ctx.file &&
      f.line == line &&
      f.message == message &&
      f.verdict == VerdictUnknown {
      return
    }
  }
  ctx.findings.push(
    Finding::undecided(
      kind,
      ctx.file,
      line,
      ctx.fn_name,
      message,
      "L2-abstract",
      confidence,
      evidence,
    ),
  )
}

///|
fn record_range(
  ctx : AbsContext,
  name : String,
  lo : Double,
  hi : Double,
) -> Unit {
  let key = ctx.fn_name + "::" + name
  match ctx.ranges.get(key) {
    Some(r) => {
      if lo < r.lo {
        r.lo = lo
      }
      if hi > r.hi {
        r.hi = hi
      }
      r.seen = r.seen + 1
    }
    None => ctx.ranges[key] = { lo, hi, seen: 1, }
  }
}

///|
fn bool_of_abs(v : AbsVal) -> (Bool, Bool) {
  match v {
    ABool(t, f) => (t, f)
    AInt(l, h) => (h != 0, l <= 0)
    ABottom => (false, false)
    _ => (true, true)
  }
}

///|
fn abs_cmp(
  op : BinOp,
  al : Double,
  ah : Double,
  bl : Double,
  bh : Double,
) -> (Bool, Bool) {
  match op {
    // A comparison of two intervals: it may hold, and it may not, and the
    // question is whether there is a VALUE of each interval for which it
    // does.
    //
    // `a < b` can hold when the smallest `a` is below the largest `b`, and
    // it can fail when the largest `a` reaches the smallest `b`. This used
    // to ask for the intervals to be SEPARATED -- all of `a` below all of
    // `b` for the comparison to hold, and all of `a` above all of `b` for
    // it to fail -- and two intervals that OVERLAP were then neither: the
    // comparison was impossible, both branches were reported as
    // unreachable, and the code after them was analysed as dead.
    //
    // `x < 0` with `x` in `[-1000000, 1000000]` is the shape that paid for
    // it: the intervals overlap, so the comparison can hold and can fail,
    // and the analyzer has to say so.
    OpLt => (al < bh, ah >= bl)
    OpLe => (al <= bh, ah > bl)
    OpGt => (ah > bl, al <= bh)
    OpGe => (ah >= bl, al < bh)
    // The two intervals OVERLAP when there is a value in both, and they can
    // DIFFER unless they are the same single point.
    //
    // This used to read "equal" as "both are the same single point" and
    // "different" as "the intervals do not overlap at all". Two intervals
    // that overlap but are not single points -- `x == 0` with `x` in
    // `[0, 64]` -- were then neither equal nor different, so the condition
    // was ABOTTOM: BOTH branches were reported as unreachable, and the code
    // after them was analysed as dead. `x.length() == 0` is that shape, and
    // it is how an empty array is tested.
    OpEq => (al <= bh && bl <= ah, al != ah || bl != bh || al != bl)
    OpNe => (al != ah || bl != bh || al != bl, al <= bh && bl <= ah)
    _ => (true, true)
  }
}

///|
/// Is this expression an UNSIGNED integer expression?
///
/// The abstract domain's interval is signed 32-bit, so a `UInt` parameter is
/// TOP.  The OPERATOR's own type still says the value cannot be negative:
/// `x % 256U`, `x & 0xffU` and `x << 8U` are unsigned because the literal
/// operand says so, and their result has a lower bound of zero.
fn expr_is_unsigned_int(e : Expr) -> Bool {
  match e.kind {
    ETypedInt(_, ty) => ty == "UInt" || ty == "UInt64"
    EMethod(_, m, _) =>
      m == "to_uint" || m == "reinterpret_as_uint" || m == "to_uint64"
    _ => false
  }
}

///|
/// The smallest `2^k - 1` that is at least `n` (0 for a non-positive n).
/// It is the upper bound of `a | b` and `a ^ b` over non-negative operands
/// whose high bounds are `n`.
fn abs_bitmask_hi(n : Int32) -> Int32 {
  if n <= 0 {
    return 0
  }
  let mut m : Int64 = 1L
  let target = n.to_int64()
  while m <= target && m < 2147483648L {
    m = m * 2L
  }
  if m > 2147483648L {
    2147483647
  } else {
    (m - 1L).to_int()
  }
}

///|
/// Is the index's interval PROVABLY inside the array's known length?
///
/// The length is a single unknown number in `[lo_len, hi_len]`; the index is
/// inside it only when `0 <= il <= ih < lo_len`.  This is the case a
/// constant table gives: `aes_sbox[x & 0xff]` has `x & 0xff` in `[0,255]`
/// and the table's length is exactly 256.
fn abs_index_inside_interval(base : AbsVal, idx : AbsVal) -> Bool {
  match (base, idx) {
    (AArr(lo_len, _, _), AInt(il, ih)) => il >= 0 && ih < lo_len
    _ => false
  }
}

///|
fn abs_binop(
  ctx : AbsContext,
  st : AbsState,
  eva : EvaState,
  op : BinOp,
  a_expr : Expr,
  b_expr : Expr,
  a : AbsCell,
  b : AbsCell,
) -> AbsCell {
  let t = srcs_union(a.srcs, b.srcs)
  let unsigned_op = expr_is_unsigned_int(a_expr) || expr_is_unsigned_int(b_expr)
  // A divisor the state knows to be NON-ZERO cannot divide by zero.  The
  // loop-bound facts (`relation.mbt`) record that a divisor is a factor of a
  // bound the loop body only runs under while the bound is positive; the
  // interval still contains zero, because the interval cannot carry that
  // correlation, and this is the relation that can.
  let divisor_safe = match b_expr.kind {
    EName(n) => is_known_nonzero(st, n)
    _ => false
  }
  match (a.v, b.v) {
    (AInt(al, ah), AInt(bl, bh)) =>
      match op {
        OpAdd => {
          eva_check_overflow(ctx, eva, op, a_expr, b_expr, al, ah, bl, bh)
          let (lo, hi) = eva_clamp32(
            al.to_int64() + bl.to_int64(),
            ah.to_int64() + bh.to_int64(),
          )
          AbsCell::new(AInt(lo, hi), t)
        }
        OpSub => {
          eva_check_overflow(ctx, eva, op, a_expr, b_expr, al, ah, bl, bh)
          let (lo, hi) = eva_clamp32(
            al.to_int64() - bh.to_int64(),
            ah.to_int64() - bl.to_int64(),
          )
          AbsCell::new(AInt(lo, hi), t)
        }
        OpMul => {
          eva_check_overflow(ctx, eva, op, a_expr, b_expr, al, ah, bl, bh)
          let p1 = al.to_int64() * bl.to_int64()
          let p2 = al.to_int64() * bh.to_int64()
          let p3 = ah.to_int64() * bl.to_int64()
          let p4 = ah.to_int64() * bh.to_int64()
          let (lo, hi) = eva_clamp32(
            min4i(p1, p2, p3, p4),
            max4i(p1, p2, p3, p4),
          )
          AbsCell::new(AInt(lo, hi), t)
        }
        OpDiv => {
          if !divisor_safe {
            eva_check_divzero(ctx, al, ah, bl, bh, a_expr.span.start_line)
          }
          if bl <= 0 && bh >= 0 {
            AbsCell::new(ATop, t)
          } else {
            // The division is done in 64 bits: -2147483648 / -1 overflows in
            // 32 bits, and the parameter SEEDING puts the lower bound
            // exactly there.
            //
            // For a NON-NEGATIVE dividend and a POSITIVE divisor the
            // quotient's bounds are al / bh (smallest dividend over largest
            // divisor) and ah / bl (largest over smallest). Dividing like by
            // like instead gave [2/1, max/max] = [2, 1] for `n [2,max] /
            // d [1,max]` -- an INVERTED interval, which then turned
            // `n_splits = n / max_chunk_size + 1` into an empty premise and
            // lost the caller precondition `n_splits >= 1` that keeps
            // `array_split`'s `/` and `%` safe.
            let q_lo = if al >= 0 && bl > 0 {
              al.to_int64() / bh.to_int64()
            } else {
              al.to_int64() / bl.to_int64()
            }
            let q_hi = if al >= 0 && bl > 0 {
              ah.to_int64() / bl.to_int64()
            } else {
              ah.to_int64() / bh.to_int64()
            }
            let (lo, hi) = eva_clamp32(q_lo, q_hi)
            AbsCell::new(AInt(lo, hi), t)
          }
        }
        OpMod => {
          if !divisor_safe {
            eva_check_divzero(ctx, al, ah, bl, bh, a_expr.span.start_line)
          }
          // THE REMAINDER IS BOUNDED BY THE DIVISOR, not by the dividend.
          //
          // MEASURED on the toolchain (2026-12-06): `-7 % 3 = -1`,
          // `7 % -3 = 1`, `-7 % -3 = -1` -- the remainder keeps the sign of
          // the DIVIDEND, and its magnitude is below the divisor's. So
          // `v % 16` lies in [0, 15] when `v` is not negative, and
          // `digits[v % 16]` is in bounds for a 16-element array.
          //
          // The bound used to come from the LARGER of the two magnitudes, so
          // the remainder of a 16-element lookup was given the range of the
          // whole Int32 -- and the lookup was reported as an index that may
          // be out of bounds on code that cannot be.
          let mag_a = abs_magnitude(al, ah)
          let mag_b = abs_magnitude(bl, bh)
          if mag_b == 0L {
            // The divisor is zero: the modulo traps, and there is no value.
            AbsCell::new(ATop, t)
          } else {
            let mut m = mag_b - 1L
            if mag_a < m {
              m = mag_a
            }
            if m < 0L {
              m = 0L
            }
            // The sign of the remainder is the sign of the dividend.  For
            // an UNSIGNED operation the dividend cannot be negative, so the
            // remainder is in [0, m]: `x % 256U` is in [0, 255].
            let (lo, hi) = if unsigned_op {
              (0L, m)
            } else if al >= 0 && ah <= 0 {
              (0L, 0L)
            } else if al >= 0 {
              (0L, m)
            } else if ah <= 0 {
              (-m, 0L)
            } else {
              (-m, m)
            }
            let (clo, chi) = eva_clamp32(lo, hi)
            AbsCell::new(AInt(clo, chi), t)
          }
        }
        OpBitAnd =>
          // A mask with a non-negative constant (or any non-negative
          // operand) cannot set a bit above the mask, so the result is in
          // [0, mask] -- for a SIGNED dividend too: `x & 0xff` is in
          // [0, 255] whatever the sign of `x`.
          if bl == bh && bl >= 0 {
            AbsCell::new(AInt(0, bl), t)
          } else if al == ah && al >= 0 {
            AbsCell::new(AInt(0, al), t)
          } else if al >= 0 && bl >= 0 {
            let hi = if ah < bh { ah } else { bh }
            AbsCell::new(AInt(0, hi), t)
          } else {
            AbsCell::new(ATop, t)
          }
        OpBitOr =>
          if al >= 0 && bl >= 0 {
            if al == ah && bl == bh {
              AbsCell::new(AInt(al | bl, al | bl), t)
            } else {
              let hi = abs_bitmask_hi(if ah > bh { ah } else { bh })
              let lo = if al > bl { al } else { bl }
              AbsCell::new(AInt(lo, hi), t)
            }
          } else {
            AbsCell::new(ATop, t)
          }
        OpBitXor =>
          if al >= 0 && bl >= 0 {
            if al == ah && bl == bh {
              AbsCell::new(AInt(al ^ bl, al ^ bl), t)
            } else {
              let hi = abs_bitmask_hi(if ah > bh { ah } else { bh })
              AbsCell::new(AInt(0, hi), t)
            }
          } else {
            AbsCell::new(ATop, t)
          }
        OpShl =>
          if al >= 0 && bl >= 0 && bh <= 30 {
            let lo = al.to_int64() << bl
            let hi = ah.to_int64() << bh
            if lo >= 0L && hi <= 2147483647L {
              AbsCell::new(AInt(lo.to_int(), hi.to_int()), t)
            } else {
              AbsCell::new(ATop, t)
            }
          } else {
            AbsCell::new(ATop, t)
          }
        OpShr =>
          if al >= 0 && bl >= 0 && bh <= 30 {
            // For a non-negative value an arithmetic shift is a logical
            // one, and it is monotone in both operands.
            AbsCell::new(AInt(al >> bh, ah >> bl), t)
          } else {
            AbsCell::new(ATop, t)
          }
        OpEq => {
          let (ct, cf) = abs_cmp(
            OpEq,
            al.to_double(),
            ah.to_double(),
            bl.to_double(),
            bh.to_double(),
          )
          AbsCell::new(ABool(ct, cf), t)
        }
        OpNe => {
          let (ct, cf) = abs_cmp(
            OpNe,
            al.to_double(),
            ah.to_double(),
            bl.to_double(),
            bh.to_double(),
          )
          AbsCell::new(ABool(ct, cf), t)
        }
        OpLt | OpLe | OpGt | OpGe => {
          let (ct, cf) = abs_cmp(
            op,
            al.to_double(),
            ah.to_double(),
            bl.to_double(),
            bh.to_double(),
          )
          AbsCell::new(ABool(ct, cf), t)
        }
        OpAnd | OpOr => AbsCell::new(ABool(true, true), t)
        _ => AbsCell::new(ATop, t)
      }
    (ADouble(al, ah), ADouble(bl, bh)) =>
      match op {
        OpAdd => AbsCell::new(ADouble(al + bl, ah + bh), t)
        OpSub => AbsCell::new(ADouble(al - bh, ah - bl), t)
        OpMul =>
          AbsCell::new(
            ADouble(
              min4(al * bl, al * bh, ah * bl, ah * bh),
              max4(al * bl, al * bh, ah * bl, ah * bh),
            ),
            t,
          )
        OpDiv =>
          if bl <= 0.0 && bh >= 0.0 {
            AbsCell::new(ATop, t)
          } else {
            AbsCell::new(
              ADouble(
                min4(al / bl, al / bh, ah / bl, ah / bh),
                max4(al / bl, al / bh, ah / bl, ah / bh),
              ),
              t,
            )
          }
        OpLt | OpLe | OpGt | OpGe | OpEq | OpNe => {
          let (ct, cf) = abs_cmp(op, al, ah, bl, bh)
          AbsCell::new(ABool(ct, cf), t)
        }
        _ => AbsCell::new(ATop, t)
      }
    (AStr(xs), AStr(ys)) =>
      if op == OpAdd {
        let out : Array[String] = []
        for x in xs {
          for y in ys {
            if out.length() < 12 {
              out.push(x + y)
            }
          }
        }
        AbsCell::new(AStr(out), t)
      } else {
        AbsCell::new(ATop, t)
      }
    (AArr(al, ah, asz), AArr(bl, bh, bsz)) =>
      if op == OpAdd {
        // The COUNT of a concatenation is the SUM of the two counts: `a + b`
        // holds `a`'s elements and then `b`'s, so it holds `a.len + b.len` of
        // them.
        //
        // And what decides the count is what decides the two counts -- so the
        // size's taint is the union of the two SIZE taints, and NEVER the
        // elements' taint. `xs + [user]` has a count that `xs` decides and a
        // content that `user` decides; a claim about the SIZE must name the
        // first and not the second.
        //
        // The CONTENTS' taint is the union of the two operands' contents'
        // taints: what the elements are says nothing about how many there
        // are. That separation is what Phase 2 put in the value, and this is
        // where a CONCATENATION has to keep it.
        let (lo, hi) = eva_clamp32(
          al.to_int64() + bl.to_int64(),
          ah.to_int64() + bh.to_int64(),
        )
        AbsCell::new(AArr(lo, hi, srcs_union(asz, bsz)), t)
      } else {
        // MoonBit has no `Sub` for arrays, so `OpAdd` is the only operation
        // that can reach this arm with two arrays; the rest is TOP.
        AbsCell::new(ATop, t)
      }
    (ATop, AInt(bl, bh)) =>
      // A TOP dividend is the normal shape of an unsigned parameter (the
      // signed interval domain cannot hold [0, 2^32-1]) or of a byte that
      // came out of a table.  The mask/modulus STILL bounds the result.
      match op {
        OpMod =>
          if bh > 0 {
            let mag_b = abs_magnitude(bl, bh)
            let mut m = mag_b - 1L
            if m < 0L {
              m = 0L
            }
            let (lo, hi) = if unsigned_op { (0L, m) } else { (-m, m) }
            let (clo, chi) = eva_clamp32(lo, hi)
            AbsCell::new(AInt(clo, chi), t)
          } else {
            AbsCell::new(ATop, t)
          }
        OpBitAnd =>
          if bl >= 0 {
            AbsCell::new(AInt(0, bh), t)
          } else {
            AbsCell::new(ATop, t)
          }
        OpBitOr | OpBitXor =>
          if unsigned_op && bl >= 0 {
            AbsCell::new(AInt(0, abs_bitmask_hi(bh)), t)
          } else {
            AbsCell::new(ATop, t)
          }
        _ => AbsCell::new(ATop, t)
      }
    (AInt(al, ah), ATop) =>
      match op {
        OpBitAnd =>
          if al == ah && al >= 0 {
            AbsCell::new(AInt(0, al), t)
          } else if al >= 0 {
            AbsCell::new(AInt(0, ah), t)
          } else {
            AbsCell::new(ATop, t)
          }
        _ => AbsCell::new(ATop, t)
      }
    _ => AbsCell::new(ATop, t)
  }
}

///|
fn refine_cond(st : AbsState, cond : Expr, truth : Bool) -> AbsState {
  let out = AbsState::new()
  for pair in st.env.to_array() {
    out.env[pair.0] = pair.1
  }
  refine_into(out, cond, truth)
  out
}

///|
/// Saturating +1 / -1 for the Int32 bounds of the value domain.
///
/// The refinements below move an interval bound by one (`x > c` narrows the
/// lower bound to `c + 1`), and the parameter SEEDING puts bounds at the
/// type's whole range -- `c` can be 2147483647 and an array's lower bound can
/// be -2147483648. A plain `+ 1` there OVERFLOWS Int32, and the debug build
/// traps on it with STATUS_INTEGER_OVERFLOW -- MEASURED: `moon test src/app`
/// died at exactly this refinement while analysing `if v > 0x7FFFFFFFUL`.
/// Saturating keeps the refinement honest: a bound that cannot move further
/// stays where it is.
fn sat_inc(v : Int32) -> Int32 {
  if v == 2147483647 {
    v
  } else {
    v + 1
  }
}

///|
fn sat_dec(v : Int32) -> Int32 {
  if v == -2147483647 - 1 {
    v
  } else {
    v - 1
  }
}

///|
/// The count of an array after ONE element has been taken out of it.
///
/// The count cannot go below ZERO -- an empty array stays empty -- and the
/// bound may be the type's lowest value, so the step down SATURATES before it
/// is clamped: see `sat_dec`.
fn count_after_one(v : Int32) -> Int32 {
  let d = sat_dec(v)
  if d < 0 {
    0
  } else {
    d
  }
}

///|
/// True when the method TAKES AN ELEMENT OUT of the collection it is called
/// on.
///
/// `filter`, `take` and `drop` are not in it: they RETURN a new collection and
/// leave the receiver alone, and a method that returns a new collection must
/// not shrink the receiver's count.
fn removal_takes_element(name : String) -> Bool {
  name == "pop" ||
  name.has_prefix("pop_") ||
  name == "remove" ||
  name == "remove_at" ||
  name == "remove_if" ||
  name == "clear" ||
  name == "truncate"
}

///|
/// The count of an array after a method that TAKES AN ELEMENT OUT of it.
///
/// The three shapes are three different AMOUNTS, and the difference is the
/// difference between a count the model can state and one it cannot:
///
///   * `pop` takes EXACTLY ONE element out -- the last one -- unless the
///     array is empty, and then it changes nothing;
///   * `remove` and `remove_at` take AT MOST ONE element out, because the
///     element may not be there: `remove` looks for a VALUE and `remove_at`
///     for a position;
///   * `remove_if` takes every element that matches the predicate out, so ANY
///     number of them may go.
///
/// `None` means the model does not know how many elements the method takes,
/// and the count is left alone.  A method this function does not know is one
/// of those: the list of the methods is `removal_takes_element`, and the two
/// are read together -- a method the list names and this function does not
/// leaves the count alone, which is the SAFE direction.
fn count_after_removal(
  name : String,
  args : Array[Expr],
  l : Int32,
  h : Int32,
) -> (Int32, Int32)? {
  if name == "pop" || name.has_prefix("pop_") {
    Some((count_after_one(l), count_after_one(h)))
  } else if name == "remove" || name == "remove_at" {
    Some((count_after_one(l), h))
  } else if name == "remove_if" {
    Some((0, h))
  } else if name == "clear" {
    Some((0, 0))
  } else if name == "truncate" {
    // `truncate(n)` sets the count to `min(old, n)`, so it needs the value of
    // `n`.
    //
    // A CONSTANT is read off the call, and the count is then exact.  A count
    // the model cannot read is a count it cannot state -- and the array may
    // be EMPTIED by it, because `truncate(0)` empties it -- so the count's
    // lower bound goes to ZERO.  That is the reachable set: a narrower one
    // would not hold the counts the program can reach, and a bound that does
    // not hold them is a wrong bound.
    //
    // A negative `n` changes nothing: the toolchain's `truncate` keeps the
    // array as it is.
    if args.length() == 1 {
      match args[0].kind {
        EInt(k) =>
          if k >= 0 {
            Some((if k < l { k } else { l }, if k < h { k } else { h }))
          } else {
            None
          }
        _ => Some((0, h))
      }
    } else {
      Some((0, h))
    }
  } else {
    None
  }
}

///|
/// The largest magnitude an interval can hold.
///
/// `Int32::abs` OVERFLOWS on -2147483648 -- and the parameter SEEDING puts
/// the lower bound exactly there -- so the magnitude is taken in 64 bits.
fn abs_magnitude(lo : Int32, hi : Int32) -> Int64 {
  let a = if lo < 0 { -lo.to_int64() } else { lo.to_int64() }
  let b = if hi < 0 { -hi.to_int64() } else { hi.to_int64() }
  if a > b {
    a
  } else {
    b
  }
}

///|
/// Propagate a LOWER BOUND on a name to the arrays whose length is known to
/// be at least that name plus a margin.
///
/// `record_length_bound(st, n, arr, m)` records `n <= len(arr) - m`, so a
/// refinement that proves `n >= lb` also proves `len(arr) >= lb + m`.  This
/// is what makes an early return on a length ALIAS narrow the array:
///
///     let n = x.length()
///     if n == 0 { return [] }
///     x[0]          // n >= 1, so len(x) >= 1
///
/// MEASURED on `moonbit_causalnex` (2026-12-15): `gp_index` reads
/// `let n = x.length(); if n == 0 { return [] }; if x[0].is_empty() ...`
/// and the second `if` reported `x[0]` out of bounds because the length
/// alias was not propagated to `x`'s length.
fn refine_length_aliases(st : AbsState, name : String, lb : Int32) -> Unit {
  for b in length_bounds_of(st, name) {
    let m = bound_margin(b)
    let arr = bound_array(b)
    let need = lb.to_int64() + m.to_int64()
    if need > 2147483647L {
      continue
    }
    let nl = need.to_int()
    match st.env.get(arr) {
      Some(cell) =>
        match cell.v {
          AArr(l, h, sz) =>
            if nl > l && nl <= h {
              st.env[arr] = AbsCell::new(AArr(nl, h, sz), cell.srcs)
            }
          _ => ()
        }
      None => ()
    }
  }
}

///|
fn refine_into(st : AbsState, cond : Expr, truth : Bool) -> Unit {
  match cond.kind {
    EBin(OpAnd, a, b) =>
      if truth {
        refine_into(st, a, true)
        refine_into(st, b, true)
      }
    EBin(OpOr, a, b) =>
      if !truth {
        refine_into(st, a, false)
        refine_into(st, b, false)
      }
    EUn(UnNot, a) => refine_into(st, a, !truth)
    EBin(op, a, b) => {
      // THE PATTERN TEST narrows the None-ness FACT, not an interval: an
      // Option has no interval, so there is nothing to narrow here. The
      // narrowing is done by `eva_refine_cond`, on the branch.
      if op == OpIs {
        return
      }
      let eff = if truth { op } else { negate_op(op) }
      match (a.kind, b.kind) {
        (EName(n), EInt(c)) =>
          match st.env.get(n) {
            Some(cell) =>
              match cell.v {
                AInt(l, h) => {
                  let mut nl = l
                  let mut nh = h
                  match eff {
                    OpGe => if c > nl { nl = c }
                    OpGt => {
                      let cc = sat_inc(c)
                      if cc > nl {
                        nl = cc
                      }
                    }
                    OpLe => if c < nh { nh = c }
                    OpLt => {
                      let cc = sat_dec(c)
                      if cc < nh {
                        nh = cc
                      }
                    }
                    OpEq => {
                      if c > nl {
                        nl = c
                      }
                      if c < nh {
                        nh = c
                      }
                    }
                    // `n != 0` — the false side of `if n == 0 { return }` —
                    // excludes the one value at an interval END.  A hole in
                    // the middle cannot be represented by an interval, and is
                    // left as it was.
                    OpNe => {
                      if c == l {
                        nl = sat_inc(l)
                      }
                      if c == h {
                        nh = sat_dec(h)
                      }
                    }
                    _ => ()
                  }
                  if nl <= nh {
                    st.env[n] = AbsCell::new(AInt(nl, nh), cell.srcs)
                    // ONLY a lower bound that the comparison actually
                    // RAISED may narrow an array. `refine_cond` is called on
                    // arbitrary binary operands too (e.g. `i + 1` before
                    // evaluating the other operand of `%`), and propagating
                    // an unchanged lower bound there invented `len(cyc) >= 1`
                    // from `i >= 0` alone.
                    if nl > l {
                      refine_length_aliases(st, n, nl)
                    }
                  } else {
                    st.env[n] = AbsCell::new(ABottom, cell.srcs)
                  }
                }
                _ => ()
              }
            None => ()
          }
        (EName(n), EName(m)) =>
          // A COMPARISON AGAINST ANOTHER VARIABLE: `i < len`.
          //
          // This is the relation the blanket loop rule approximated -- the
          // counter and the bound it is compared against -- stated where a
          // relation between two numbers can be held: the VALUE domain. The
          // rule said "the counter is tainted because the bound is"; the
          // truth is "the counter's VALUE is bounded by the bound", and the
          // bound's taint says the bound is untrusted, not that the counter
          // carries the taint.
          //
          // The narrowing is SOUND. `n < m` with `m <= m.hi` gives
          // `n <= m.hi - 1`, and `n >= m` with `m >= m.lo` gives
          // `n >= m.lo`; the right-hand side's interval is a may interval, so
          // every value it holds is inside it.
          //
          // The arithmetic is done in 64 bits and clamped back, because
          // MoonBit's own arithmetic WRAPS: a bound that wrapped would be a
          // wrong bound, and a wrong bound downstream is a false finding
          // somewhere else.
          if n == m {
            ()
          } else {
            // A COMPARISON WITH A BOUND THAT CAME FROM A LENGTH:
            // `i < count`, where `count` holds `xs.length() - 1`.  The index
            // is below that bound and the bound is below the length, so the
            // index is below the length -- and the margin says how far.
            //
            // MEASURED (2026-12-09): the corpus's own shape -- a counter
            // compared with a local that holds the length -- lost the
            // relation here, and the claim fired on an index the comparison
            // had already excluded.
            if eff == OpLt {
              for x in length_bounds_of(st, m) {
                record_length_bound(st, n, bound_array(x), bound_margin(x) + 1)
              }
            }
            match (st.env.get(n), st.env.get(m)) {
              (Some(cn), Some(cm)) =>
                match (cn.v, cm.v) {
                  (AInt(nl, nh), AInt(ml, mh)) => {
                    let mut nlo = nl.to_int64()
                    let mut nhi = nh.to_int64()
                    let ml64 = ml.to_int64()
                    let mh64 = mh.to_int64()
                    match eff {
                      OpGe => if ml64 > nlo { nlo = ml64 }
                      OpGt => if ml64 + 1 > nlo { nlo = ml64 + 1 }
                      OpLe => if mh64 < nhi { nhi = mh64 }
                      OpLt => if mh64 - 1 < nhi { nhi = mh64 - 1 }
                      OpEq => {
                        if ml64 > nlo {
                          nlo = ml64
                        }
                        if mh64 < nhi {
                          nhi = mh64
                        }
                      }
                      _ => ()
                    }
                    if nlo <= nhi && nlo >= -2147483648L && nhi <= 2147483647L {
                      st.env[n] = AbsCell::new(
                        AInt(nlo.to_int(), nhi.to_int()),
                        cn.srcs,
                      )
                      if nlo > nl.to_int64() {
                        refine_length_aliases(st, n, nlo.to_int())
                      }
                    } else {
                      st.env[n] = AbsCell::new(ABottom, cn.srcs)
                    }
                  }
                  _ => ()
                }
              _ => ()
            }
          }
        (EInt(_), EName(_)) =>
          refine_into(st, Expr::new(cond.span, EBin(flip_op(op), b, a)), truth)
        (EMethod(recv, m, _), EInt(c)) =>
          // A COMPARISON WITH A LENGTH: `x.length() == 1`. The number is a
          // bound on the array's length, so the array's length is narrowed.
          if m == "length" {
            match recv.kind {
              EName(arr) => refine_array_length(st, arr, eff, c)
              _ => ()
            }
          }
        (EInt(c), EMethod(recv, m, _)) =>
          if m == "length" {
            match recv.kind {
              EName(arr) => refine_array_length(st, arr, flip_op(eff), c)
              _ => ()
            }
          }
        (EName(n), EMethod(recv, m, _)) =>
          // A COMPARISON WITH A LENGTH, the other way round: `i < xs.length()`.
          // The index is below that array's length, and that is a relation
          // the intervals cannot hold -- so it is kept as its own fact.
          //
          // `eff` is `OpLt` for the comparison itself and for the FALSE side
          // of its opposite: `if i >= xs.length() { return }` leaves
          // `i < xs.length()` behind. `OpLe` is not enough -- an index AT
          // the length is out of bounds -- so the relation says AT the
          // length, which is margin ZERO: not below it, but what a range
          // over that index needs to say the range is inside the array.
          if m == "length" {
            if eff == OpLt {
              record_length_bound(st, n, recv.render(), 1)
            } else if eff == OpLe {
              record_length_bound(st, n, recv.render(), 0)
            }
          }
        (EBin(OpAdd, l, r), EMethod(recv, m, _)) =>
          // A COMPARISON WITH A LENGTH, of an index that is SHIFTED:
          // `i + 1 < xs.length()`.  The index `i` is one below the bound,
          // and the bound is below the length -- so the index is two below
          // it, and the margin says so.
          //
          // MEASURED (2026-12-09): without the shift the relation was lost
          // and the claim fired on an access the guard had already excluded.
          match (l.kind, r.kind) {
            (EName(n), EInt(k)) =>
              if m == "length" && eff == OpLt {
                record_length_bound(st, n, recv.render(), k + 1)
              }
            _ => ()
          }
        _ => ()
      }
    }
    EMethod(recv, m, args) =>
      // AN EMPTINESS TEST IS A LENGTH COMPARISON: `items.is_empty()` is
      // `items.length() == 0`, and its negation is `items.length() != 0`, so
      // the array's length is narrowed the same way `length() == 0` narrows
      // it.  The negation needs no arm of its own: `EUn(UnNot, ...)` above
      // already flips `truth` and comes back through here.
      //
      // MEASURED (2026-12-16) on the WorkBuddy corpus:
      // `moonbit_Semgrep/moonbit-semgrep/taint.mbt` reads
      //
      //     if nodes.is_empty() { return [] }
      //     let root = nodes[0]
      //
      // and `moonbit_Checkmarx/cli.mbt` reads
      //
      //     if args.is_empty() { return Help }
      //     match args[0] { ... }
      //
      // Both reported `nodes[0]` / `args[0]` as INDEX-OOB: the fall-through
      // path still held length `[0, 2147483647]`, because the guard was
      // never read as a length fact.  The true branch becomes length `0`,
      // and the false branch length at least `1`.
      if m == "is_empty" && args.is_empty() {
        match recv.kind {
          EName(arr) =>
            refine_array_length(st, arr, if truth { OpEq } else { OpNe }, 0)
          _ => ()
        }
      }
    _ => ()
  }
}

///|
/// The array whose length this expression is BELOW, and by how much.
///
/// `xs.length() - 1` is one below the length of `xs`, so a value that holds
/// it is inside the array -- as long as the array is not empty and the
/// constant is at least one. A constant below one would put the value AT
/// the length, which is out of bounds.
fn length_bound_source(e : Expr) -> (String, Int32)? {
  match e.kind {
    EBin(OpSub, lhs, rhs) =>
      match rhs.kind {
        EInt(c) =>
          if c >= 1 {
            match lhs.kind {
              EMethod(recv, m, _) =>
                if m == "length" {
                  Some((recv.render(), c))
                } else {
                  None
                }
              _ => None
            }
          } else {
            None
          }
        _ => None
      }
    _ => None
  }
}

///|
/// Does this assignment keep the length bound of the name it assigns?
///
/// `i = i - 1` cannot push the index past the end of the array it is below,
/// so the relation that says the index is below that length still holds.
/// Any other assignment may give the index a new value, and the relation
/// is dropped.
fn assignment_keeps_bound(e : Expr, name : String) -> Bool {
  match e.kind {
    EBin(OpSub, lhs, rhs) =>
      match rhs.kind {
        EInt(k) =>
          if k >= 0 {
            match lhs.kind {
              EName(n) => n == name
              _ => false
            }
          } else {
            false
          }
        _ => false
      }
    _ => false
  }
}

///|
/// Is this index DERIVED FROM the length of the array it indexes?
///
/// `xs[xs.length() - 1]` is the last element, and it is in bounds whenever
/// the array is not empty. The two intervals -- the index's and the array's
/// length's -- are independent of one another, so the comparison of them
/// cannot see that: the index's upper bound is the length's upper bound
/// less one, and the length's lower bound may be zero, so the two look like
/// they may not match.
///
/// The relation is the reason, so it is read from the EXPRESSION: the index
/// is the array's own length less a constant. The constant must be at least
/// one -- less than one would put the index AT the length, which is out of
/// bounds -- and the array must be known to hold at least that many
/// elements, so the index is at least zero.
fn index_is_length_relative(base : Expr, idx : Expr, lo_len : Int32) -> Bool {
  match length_bound_source(idx) {
    Some((src, c)) => src == base.render() && lo_len >= c
    None => false
  }
}

///|
/// Is this index PROVABLY below the length of the array it indexes, because
/// its value was DERIVED from that length?
///
/// The comparison the layer makes is between two INDEPENDENT numbers -- the
/// index's upper bound and the length's lower bound -- and it says the index
/// may be past the end.  When the index's value came FROM that length, the
/// two are not independent: the index is at most `len(array) - margin`, and a
/// margin of ONE already puts it below the length.
///
/// The index must also not be negative: an index below zero is out of bounds
/// on the other side, and a length of zero makes `len(array) - 1` negative.
///
/// MEASURED (2026-12-09): this is the shape the corpus carries, and the
/// claim it removes is FALSE in every case -- `count = args.length() - 1` and
/// `for i in 0..<count` say `args[i]` is inside the array, and the two
/// intervals, compared on their own, say it may not be.
fn index_is_below_length(
  st : AbsState,
  base : Expr,
  idx : Expr,
  index_lo : Int32,
) -> Bool {
  if index_lo < 0 {
    return false
  }
  for x in rel_upper(st, idx) {
    if bound_margin(x) >= 1 && bound_array(x) == base.render() {
      return true
    }
  }
  false
}

///|
/// The lower bound of a name, and MINUS ONE when it is not known.
///
/// The difference matters: a name that is not in the state at all may be
/// negative, and subtracting it may make the value BIGGER -- so the bound
/// says nothing, and the relation has to stop there.
fn lower_bound_of(st : AbsState, n : String) -> Int32 {
  match st.env.get(n) {
    Some(cell) =>
      match cell.v {
        AInt(lo, _) => lo
        _ => -1
      }
    None => -1
  }
}

///|
/// The RELATIVE upper bounds of an expression.
///
/// The intervals cannot say "this index is below that array's length": the
/// index's upper bound and the length's lower bound are two independent
/// numbers.  The relation can, because it carries the MARGIN -- how far
/// below the length the value is at most -- and the margin is carried along
/// the chain that produces the value:
///
///  - `n = xs.length()`          -- `n` is at most `len(xs)`, margin 0;
///  - `for i in 0..<n`           -- `i` is at most `len(xs) - 1`, margin 1;
///  - `j = i - 1`                -- `j` is at most `len(xs) - 2`, margin 2.
///
/// MEASURED (2026-12-09): without the margin the relation was a yes or a no
/// -- "below the length" -- and the chain above stopped at the first step:
/// `n = xs.length()` said nothing, because `n` is not BELOW the length, it IS
/// the length.  The claim the intervals then made was the one the code had
/// already disproved.
fn rel_upper(st : AbsState, e : Expr) -> Array[String] {
  match e.kind {
    EName(n) => length_bounds_of(st, n)
    EMethod(recv, m, _) =>
      if m == "length" {
        [bound_entry(0, recv.render())]
      } else {
        no_bounds()
      }
    EBin(OpSub, lhs, rhs) =>
      match rhs.kind {
        // The value is SMALLER, so the margin GROWS.
        EInt(k) => rel_shifted(rel_upper(st, lhs), k)
        // A NAME that is not negative: the value is at most the left side's,
        // because what is subtracted is not below zero.
        //
        // MEASURED (2026-12-09): the corpus's bubble sort reads its bound as
        // `out.length() - 1 - i`, and the index `i` is a counter -- not
        // negative.  Without this case the relation stopped at the first
        // subtraction and the claim stayed.
        EName(n) =>
          if lower_bound_of(st, n) >= 0 {
            rel_upper(st, lhs)
          } else {
            no_bounds()
          }
        _ => no_bounds()
      }
    EBin(OpAdd, lhs, rhs) =>
      match rhs.kind {
        // The value is LARGER, so the margin SHRINKS -- and a margin that
        // would go below zero says nothing.
        EInt(k) => rel_unshifted(rel_upper(st, lhs), k)
        _ => no_bounds()
      }
    _ => no_bounds()
  }
}

///|
/// Narrow an ARRAY's LENGTH from a comparison of its length with a number.
///
/// `x.length() == 1` says the array has exactly one element, and
/// `x.length() != 1` says it has any number but one. The interval domain
/// cannot hold a hole, so the second one only narrows the interval at its
/// ends -- and it is the `==` that carries the weight: `if x.length() != 1
/// { return }` leaves the code after it with an array of exactly one
/// element, and an index into that array is in bounds.
fn refine_array_length(
  st : AbsState,
  arr : String,
  op : BinOp,
  c : Int32,
) -> Unit {
  match st.env.get(arr) {
    Some(cell) =>
      match cell.v {
        AArr(l, h, sz) => {
          let mut nl = l
          let mut nh = h
          match op {
            // INTERSECT, never overwrite: a length interval known to be
            // [2, 2] under a contradictory `is_empty()` guard ([] has no
            // such length) must narrow to BOTTOM, not widen to [0, 0] --
            // widening invented a definite INDEX-OOB inside an unreachable
            // branch.  This is the same intersection the numeric path in
            // `refine_into` computes for `x == c`.
            OpEq => {
              if c > nl {
                nl = c
              }
              if c < nh {
                nh = c
              }
            }
            OpNe => {
              if c == l {
                nl = sat_inc(l)
              }
              if c == h {
                nh = sat_dec(h)
              }
            }
            OpLt => {
              let cc = sat_dec(c)
              if cc < nh {
                nh = cc
              }
            }
            OpLe => if c < nh { nh = c }
            OpGt => {
              let cc = sat_inc(c)
              if cc > nl {
                nl = cc
              }
            }
            OpGe => if c > nl { nl = c }
            _ => ()
          }
          if nl <= nh {
            // The refinement narrows the COUNT's interval; it does not change
            // what determines the count, so the size's taint is carried over
            // unchanged. (A count narrowed to a single point is a constant,
            // and the allocation rule's `constant_size` guard suppresses the
            // claim for it -- that guard is where the "provably constant"
            // reasoning lives.)
            st.env[arr] = AbsCell::new(AArr(nl, nh, sz), cell.srcs)
          } else {
            st.env[arr] = AbsCell::new(ABottom, cell.srcs)
          }
        }
        _ => ()
      }
    None => ()
  }
}

///|
/// Does this branch END by leaving the function?
///
/// The shape that matters is `if cond { return }`: the code after the `if`
/// is reached only when the condition is false, so the state there is the
/// FALSE branch's state -- refined by the condition -- and not a join with a
/// branch that left the function.
///
/// A branch that returns in the MIDDLE is not enough: the code after that
/// return is unreachable, but the code after the `if` is still reached from
/// the other branch, and the join is the right answer there.
///
/// A branch that RAISES leaves the function too, and it used to be read as a
/// branch that FALLS THROUGH. `raise Failure::Failure("...")` has type `!`:
/// it never returns a value and the code after it never runs. Treating it as
/// a fall-through put the RAISING branch's facts into the facts that reach
/// the code after the `if` -- and with them the very facts the branch was
/// written to exclude.
///
/// MEASURED (2026-12-12) on `riantr/moonbit_image@0.3.15`: the guard
///
///     if i == 0 { raise Failure::Failure("DEFLATE: rep with no prev") }
///     let pv = cls[i - 1]
///
/// was read as `i` possibly 0 at the `cls[i - 1]`, and the abstract
/// interval PROVED the index -1 out of bounds -- the ONE finding in that
/// whole run whose wording said "proves". The guard says `i` is not 0
/// there, and the index is 0.
fn branch_diverges(stmts : Array[Stmt]) -> Bool {
  if stmts.length() == 0 {
    return false
  }
  let last = stmts[stmts.length() - 1]
  match last.kind {
    SReturn(_) => true
    SBlock(inner) => branch_diverges(inner)
    SIf(_, a, b) => branch_diverges(a) && branch_diverges(b)
    SMatch(_, arms) => {
      // EVERY ARM must leave: one arm that falls through is a path the code
      // after the match can take.
      for arm in arms {
        if !branch_diverges(arm.body) {
          return false
        }
      }
      arms.length() > 0
    }
    SExpr(e) => expr_diverges(e)
    _ => false
  }
}

///|
/// Does this expression leave the function?
///
/// `raise` never returns a value: it has type `!`, the code after it does
/// not run, and the facts the raising branch EXCLUDED must not reach the
/// code after the `if`.
///
/// The parser renders a qualified path with a DOT -- `Failure::Failure`
/// arrives as `Failure.Failure` -- but the call that leaves the function is
/// the OUTER one, and its name is the plain `raise`.
///
/// `abort`, `panic` and `fail` are NOT in it. The interpreter records them
/// as a sink and CONTINUES past it -- a place where the program stops, not a
/// path that leaves the function -- so a branch that aborts still reaches
/// the code after the `if` as far as this model is concerned.
///
/// MEASURED (2026-12-12): `bool_literal_wbtest.mbt` -- "the bindings before
/// a guard are still known after it" -- reads a guard whose body is an
/// `abort` and expects the index finding AFTER that guard to survive.
/// Treating the `abort` as a divergence emptied the state that reaches the
/// code after it, and the finding was lost with the binding.
///
/// The asymmetry is the point: `raise` propagates to the CALLER and the
/// function does not continue, and `abort` ends the program. The model
/// follows the `raise`.
fn expr_diverges(e : Expr) -> Bool {
  match e.kind {
    ECall(f, _) => f == "raise"
    EMatch(subject, arms) => {
      if expr_diverges(subject) {
        return true
      }
      // EVERY ARM must leave for the expression to leave: one arm that falls
      // through is a path on which the expression has a value.
      if arms.length() == 0 {
        return false
      }
      for arm in arms {
        if !branch_diverges(arm.body) {
          return false
        }
      }
      true
    }
    EIf(cond, a, b) => {
      if expr_diverges(cond) {
        return true
      }
      // EVERY branch must leave for the expression to leave: one branch that
      // falls through is a path on which the expression has a value. An `if`
      // with no `else` has an empty else block, and an empty block does not
      // leave -- the same rule an `if` statement follows.
      branch_diverges(a) && branch_diverges(b)
    }
    ECatch(base, catch_arms, _) => {
      // The normal path yields a value unless the base itself leaves.
      if !expr_diverges(base) {
        return false
      }
      // If the base always raises, the expression leaves only when EVERY
      // catch arm leaves too (a `noraise` arm never runs when the base raised).
      if catch_arms.length() == 0 {
        return true
      }
      for arm in catch_arms {
        if !branch_diverges(arm.body) {
          return false
        }
      }
      true
    }
    _ => false
  }
}

///|
/// Does this expression END THE PROGRAM?
///
/// `abort`, `panic` and `fail` end the program: the code after them does not
/// run, and the branch that holds one does not reach the code after the `if`.
/// They are not in `expr_diverges` because the model follows a different rule
/// for them -- see `branch_aborts`.
///
/// The three names are the ones the interpreter records as a sink
/// (`interp.mbt`), and the sink check in `abs_eval` knows the same three.
fn expr_ends_the_program(e : Expr) -> Bool {
  match e.kind {
    ECall(f, _) => f == "abort" || f == "panic" || f == "fail"
    EMatch(subject, arms) => {
      if expr_ends_the_program(subject) {
        return true
      }
      if arms.length() == 0 {
        return false
      }
      for arm in arms {
        if !branch_aborts(arm.body) {
          return false
        }
      }
      true
    }
    EIf(cond, a, b) => {
      if expr_ends_the_program(cond) {
        return true
      }
      // EVERY branch must abort for the expression to end the program: one
      // branch that continues is a path on which the expression has a value.
      branch_aborts(a) && branch_aborts(b)
    }
    ECatch(base, catch_arms, _) => {
      if !expr_ends_the_program(base) {
        return false
      }
      if catch_arms.length() == 0 {
        return true
      }
      for arm in catch_arms {
        if !branch_aborts(arm.body) {
          return false
        }
      }
      true
    }
    _ => false
  }
}

///|
/// Does this branch END THE PROGRAM?
///
/// The shape that matters is `if d <= 0 { abort("...") }`: the program stops
/// there when the divisor is not positive, so the division that follows the
/// guard cannot divide by zero.  The guard's narrowing survives only when the
/// analyser knows that the branch which ends the program does not reach the
/// code after the `if`.
///
/// MEASURED (2026-12-12) on `riantr/moonbit_dowhy@0.0.118`: the division and
/// the modulo after that guard were reported as DIVISION-BY-ZERO --
/// `src/gcm/divergence.mbt:574` and `:575` -- and both of them were false.
/// The divisor's interval was the whole range of an Int32, because the join
/// of the aborting branch and the branch that continues threw the
/// narrowing of the guard away.
///
/// The rule is NOT the one of `branch_diverges`, and the difference is the
/// point:
///
///  * a branch that RETURNS leaves the function, so the code after the `if`
///    is unreachable, and the state there is the ELSE branch's state -- an
///    empty one when the else branch is unreachable too;
///  * a branch that ABORTS ends the PROGRAM, and the code after the `if` is
///    reached only from the branch that continues -- so the state there is
///    the else branch's state, refined by the condition, and the bindings
///    that were made before the guard are still known.
///
/// The bindings matter: `bool_literal_wbtest.mbt` -- "the bindings before a
/// guard are still known after it" -- reads a guard whose body is an `abort`
/// and expects the index finding AFTER that guard to survive.  An empty state
/// there would lose the finding with the binding, so the state before the
/// guard is the one that is kept when the guard is always taken.
fn branch_aborts(stmts : Array[Stmt]) -> Bool {
  if stmts.length() == 0 {
    return false
  }
  let last = stmts[stmts.length() - 1]
  match last.kind {
    SExpr(e) => expr_ends_the_program(e)
    SBlock(inner) => branch_aborts(inner)
    SIf(_, a, b) => branch_aborts(a) && branch_aborts(b)
    SMatch(_, arms) => {
      for arm in arms {
        if !branch_aborts(arm.body) {
          return false
        }
      }
      arms.length() > 0
    }
    _ => false
  }
}

///|
fn negate_op(op : BinOp) -> BinOp {
  match op {
    OpLt => OpGe
    OpLe => OpGt
    OpGt => OpLe
    OpGe => OpLt
    OpEq => OpNe
    OpNe => OpEq
    x => x
  }
}

///|
fn flip_op(op : BinOp) -> BinOp {
  match op {
    OpLt => OpGt
    OpLe => OpGe
    OpGt => OpLt
    OpGe => OpLe
    OpEq => OpEq
    OpNe => OpNe
    x => x
  }
}

///|
fn abs_eval(
  ctx : AbsContext,
  st : AbsState,
  eva : EvaState,
  e : Expr,
) -> AbsCell {
  ctx.steps = ctx.steps + 1
  match e.kind {
    EInt(n) => AbsCell::new(AInt(n, n), [])
    ETypedInt(n, _) =>
      // A suffixed literal has an EXACT value when it fits the 32-bit
      // interval domain; a larger one stays TOP, because a range claimed
      // for it would be a range of the wrong type.
      if n >= 0L && n <= 2147483647L {
        AbsCell::new(AInt(n.to_int(), n.to_int()), [])
      } else {
        AbsCell::new(ATop, [])
      }
    EDouble(d) => AbsCell::new(ADouble(d, d), [])
    EBool(b) =>
      // A boolean LITERAL is known EXACTLY: `true` can be true and cannot be
      // false, `false` can be false and cannot be true.
      //
      // `AbsVal`'s `ABool(t, f)` means "CAN be true" and "CAN be false", and
      // every other construction here follows that reading -- the comparison
      // results, the conjunction, the disjunction and the negation all swap
      // or combine the two flags correctly. The literal was the one place
      // that did not: it built `ABool(b, b)`, so `false` became a value that
      // can be NEITHER true nor false.
      //
      // MEASURED (2026-11-20): the negation swaps the two flags, so `!flag`
      // on that value could not be true either -- and `if !flag { ... }` with
      // `flag` false was PRUNED. The branch was never analysed, everything it
      // assigned was lost, and a loop whose bound came from that assignment
      // was pruned with it. In `riantr/moonbit_doubleML@0.164.64`'s
      // `did_aggregation.mbt` this cost two real sinks
      // (`did_aggregation.mbt:229` and `:231`), because the array the branch
      // grew stayed empty and the loop that read its length was decided
      // impossible.
      AbsCell::new(ABool(b, !b), [])
    EString(s) => AbsCell::new(AStr([s]), [])
    // A LITERAL WITH HOLES: each hole is an expression evaluated HERE, in
    // the same state, so its subscripts are index sites with the claims a
    // hoisted statement would make. The literal's value is still its text,
    // and the holes' taint is not folded into it -- a hole is not hoisted
    // into the value, only the expression site is read.
    EInterp(s, holes) => {
      for h in holes {
        ignore(abs_eval(ctx, st, eva, h))
      }
      AbsCell::new(AStr([s]), [])
    }
    EBytes(s) => AbsCell::new(AStr([s]), [])
    EName(n) =>
      match st.env.get(n) {
        Some(c) => c
        None =>
          // Not a local: it may be a GLOBAL, whose abstract value was
          // computed once for the whole module.
          match ctx.globals.get(n) {
            Some(c) => c
            None => AbsCell::new(ATop, [])
          }
      }
    EBin(OpAnd, a, b) => {
      let ca = abs_eval(ctx, st, eva, a)
      // The conjunction SHORT-CIRCUITS: the right side runs only when the
      // left side is true, and then the left side's refinement holds.
      //
      // MEASURED (2026-11-20): without it the right side was read in a state
      // the left side had already ruled out -- `j > 0 && xs[j - 1]` read the
      // index at `j - 1` with `j` possibly zero, and reported an access
      // below zero that the guard had excluded.
      let cb = abs_eval(ctx, refine_cond(st, a, true), eva, b)
      let (at, af) = bool_of_abs(ca.v)
      let (bt, bf) = bool_of_abs(cb.v)
      AbsCell::new(ABool(at && bt, af || bf), srcs_union(ca.srcs, cb.srcs))
    }
    EBin(OpOr, a, b) => {
      let ca = abs_eval(ctx, st, eva, a)
      // The disjunction short-circuits the other way round: the right side
      // runs only when the left side is false.
      let cb = abs_eval(ctx, refine_cond(st, a, false), eva, b)
      let (at, af) = bool_of_abs(ca.v)
      let (bt, bf) = bool_of_abs(cb.v)
      AbsCell::new(ABool(at || bt, af && bf), srcs_union(ca.srcs, cb.srcs))
    }
    EBin(op, a, b) => {
      let ca = abs_eval(ctx, st, eva, a)
      let cb = abs_eval(ctx, refine_cond(st, a, true), eva, b)
      abs_binop(ctx, st, eva, op, a, b, ca, cb)
    }
    EUn(UnNeg, a) => {
      let ca = abs_eval(ctx, st, eva, a)
      match ca.v {
        AInt(l, h) => {
          // In 64 bits: negating -2147483648 overflows in 32 bits, and the
          // parameter SEEDING puts the lower bound exactly there.
          let (lo, hi) = eva_clamp32(-h.to_int64(), -l.to_int64())
          AbsCell::new(AInt(lo, hi), ca.srcs)
        }
        ADouble(l, h) => AbsCell::new(ADouble(-h, -l), ca.srcs)
        _ => AbsCell::new(ATop, ca.srcs)
      }
    }
    EUn(UnNot, a) => {
      let ca = abs_eval(ctx, st, eva, a)
      let (t, f) = bool_of_abs(ca.v)
      AbsCell::new(ABool(f, t), ca.srcs)
    }
    EIndex(base, idx) => {
      let cb = abs_eval(ctx, st, eva, base)
      let ci = abs_eval(ctx, st, eva, idx)
      // The container must be KNOWN to be an array. The finding claims an
      // ARRAY index or a BUFFER offset, and a container whose type the
      // analyzer cannot see may well be a MAP -- where the index is a KEY:
      // a key cannot be out of bounds, and it is not an offset that
      // untrusted input chose.
      //
      // The analyzer reads a container's type from its DECLARED type (a
      // parameter or a local) or from the literal it was built from. A FIELD
      // of a struct is opaque to it -- the frontend does not carry a struct's
      // field types -- so a claim about a field's container would be a claim
      // about something the analyzer cannot see. The dynamic layer sees the
      // container's RUNTIME type, and it is the layer that files the
      // witnessed claim.
      let is_array = match cb.v {
        AArr(_, _, _) => true
        _ => false
      }
      // An index that is PROVABLY inside the array it indexes is not a
      // risk: not an out-of-bounds access, and not an offset that untrusted
      // input chose.
      let arr_lo = match cb.v {
        AArr(l, _, _) => l
        _ => 0
      }
      let bounded = match ci.v {
        AInt(il, _) =>
          index_is_bounded_by(st, base, idx, il) ||
          index_is_length_relative(base, idx, arr_lo) ||
          abs_index_inside_interval(cb.v, ci.v)
        _ => false
      }
      if srcs_tainted(ci.srcs) && is_array && !bounded {
        // A MAY-CLAIM, not a witnessed defect: the abstract layer says the
        // index MAY be tainted somewhere in the input set, and it never saw
        // an execution reach the site.  The verdict is the policy's word for
        // that distinction -- `VerdictUnknown` -- not "certain".
        add_undecided_finding(
          ctx,
          FTaintIndex,
          e.span.start_line,
          "tainted value from " +
          srcs_label(ci.srcs) +
          " may reach an array index / buffer offset",
          0.6,
          base.render() + "[" + ci.v.code() + "]",
        )
      }
      match (cb.v, ci.v) {
        (AArr(lo_len, hi_len, _), AInt(il, ih)) =>
          if !bounded && !index_is_below_length(st, base, idx, il) {
            eva_check_index_oob(ctx, il, ih, lo_len, hi_len, e.span.start_line)
          }
        _ => ()
      }
      // An element of an UNINITIALIZED array is a different defect from an
      // out-of-bounds one: the index is in range and the value is still
      // indeterminate. MoonBit does not panic on it.
      match (cb.v, ci.v) {
        (_, AInt(il, ih)) =>
          eva_check_uninit_read(ctx, eva, base, idx, il, ih, e.span.start_line)
        _ => ()
      }
      AbsCell::new(ATop, srcs_union(cb.srcs, ci.srcs))
    }
    ESlice(base, start, end) => {
      let cb = abs_eval(ctx, st, eva, base)
      let cs = match start {
        Some(x) => abs_eval(ctx, st, eva, x)
        None => AbsCell::new(AInt(0, 0), [])
      }
      let ce = match end {
        Some(x) => abs_eval(ctx, st, eva, x)
        None => AbsCell::new(AInt(0, 0), [])
      }
      // A slice is clamped by the runtime, so there is no out-of-bounds claim
      // here the way there is for an index. The slice carries the taint of
      // its parts, and that is all that is claimed.
      AbsCell::new(ATop, srcs_union(srcs_union(cb.srcs, cs.srcs), ce.srcs))
    }
    ECall(f, args) => {
      let cells : Array[AbsCell] = []
      let mut t : Array[String] = []
      for a in args {
        let c = abs_eval(ctx, st, eva, a)
        cells.push(c)
        t = srcs_union(t, c.srcs)
      }
      // Record what the caller passed. The second pass (`run_abstract`)
      // joins these over every call site and re-analyses a private callee
      // with the hull as its parameter seed.
      record_call_premise(ctx, f, cells)
      // The PARSER renders a qualified path with a DOT -- `Array::make(n)`
      // becomes the call name `Array.make` -- so the `::` spelling never
      // arrives here, and a rule that matches only that spelling is DEAD.
      // Both are accepted, because a caller may build the expression itself.
      if f == "Array.make" ||
        f == "Array::make" ||
        f == "FixedArray.make" ||
        f == "FixedArray::make" {
        if cells.length() > 0 {
          let size = cells[0]
          // A size that is PROVABLY CONSTANT is not an allocation size that
          // untrusted input chose. This is the same reasoning the TAINT-INDEX
          // rule uses above: an index that is provably inside the array it
          // indexes is not an offset that untrusted input chose, so it is not
          // reported.
          //
          // MEASURED (2026-11-20): `let a = [user]; Array::make(a.length(), 0)`
          // -- the array holds ONE element, so its length is 1 whatever the
          // element is, and the layer's own value domain says so: the finding
          // it made carried the evidence `Array.make([1,1])` and the claim
          // "tainted value from parameter `user` may control an allocation
          // size". The finding REFUTED ITSELF: no tainted value can control a
          // size that is provably 1.
          //
          // The cause is that the length of a container inherits the
          // container's CONTENT taint -- the element was tainted, so the
          // length was too -- and the content's taint says nothing about the
          // count. The guard below removes the cases the layer's own value
          // domain refutes; the propagation itself is recorded as open in
          // docs/qa/IFDS_PHASE1.md, and FIXED in docs/qa/IFDS_PHASE2.md: the
          // size's taint now lives in the array VALUE, apart from the
          // contents' taint.
          //
          // The CONTENTS of the new array are the ELEMENT's values, so the
          // contents' taint is the ELEMENT's sources -- what the elements are
          // says nothing about how many of them there are. The size says how
          // many, and the size's taint is the size's own.
          let contents_taint = if cells.length() > 1 {
            cells[1].srcs
          } else {
            []
          }
          let constant_size = match size.v {
            AInt(l, h) => l == h
            _ => false
          }
          if srcs_tainted(size.srcs) && !constant_size {
            // The size is the LAYER'S OWN value, and it says so. A size that
            // untrusted input controls is never a literal the source states
            // -- a literal is not tainted, and a provably constant size is
            // guarded out above -- so the interval printed here is what the
            // layer computed on its synthesized inputs.
            //
            // The interpreter layer says the same thing in its own evidence
            // ("synthesized input"), and the two layers' findings are read
            // side by side, so the marker has to be in both. Without it,
            // "Array.make([0,64])" reads as a number the program wrote.
            add_undecided_finding(
              ctx,
              FTaintAlloc,
              e.span.start_line,
              "tainted value from " +
              srcs_label(size.srcs) +
              " may control an allocation size",
              0.6,
              f + "(" + size.v.code() + ") (synthesized input)",
            )
          }
          match size.v {
            AInt(l, h) => {
              if l < 0 {
                // The interval is over the abstract input set: "may be
                // negative" is what the layer says, not a witnessed call.
                add_undecided_finding(
                  ctx,
                  FRangeViolation,
                  e.span.start_line,
                  "allocation size may be negative",
                  0.9,
                  "size [" + l.to_string() + "," + h.to_string() + "]",
                )
              }
              // The COUNT of the new array is `size`, so the size's taint is
              // the SIZE's sources. The CONTENTS are the ELEMENT's values, so
              // the contents' taint is the element's -- what the elements are
              // says nothing about how many of them there are.
              AbsCell::new(
                AArr(
                  if l < 0 {
                    0
                  } else {
                    l
                  },
                  if h < 0 {
                    0
                  } else {
                    h
                  },
                  size.srcs,
                ),
                contents_taint,
              )
            }
            _ => AbsCell::new(AArr(0, 64, size.srcs), contents_taint)
          }
        } else {
          AbsCell::new(AArr(0, 0, []), [])
        }
      } else if f == "abort" || f == "panic" || f == "fail" {
        // In a TEST file these are the test's own assertions: an abort that
        // MAY fire is the test speaking, not a defect in the module.
        if srcs_tainted(t) && !is_test_helper_file(ctx.file) {
          add_undecided_finding(
            ctx,
            FTaintAbort,
            e.span.start_line,
            "tainted value from " + srcs_label(t) + " may reach abort/panic",
            0.5,
            f,
          )
        }
        AbsCell::new(ATop, t)
      } else if f == "require" || f == "assert_true" {
        if cells.length() > 0 {
          let (ct, cf) = bool_of_abs(cells[0].v)
          if cf && !is_test_helper_file(ctx.file) {
            add_undecided_finding(
              ctx,
              FRangeViolation,
              e.span.start_line,
              "assertion may fail on some inputs",
              0.6,
              "assert may be false",
            )
          }
          ignore(ct)
        }
        AbsCell::new(ATop, t)
      } else {
        AbsCell::new(ATop, t)
      }
    }
    EMethod(recv, m, args) => {
      // A MODULE's function written as a method call: `Array.make(n, 0)`.
      // The parser reads a qualified path `Array::make` as a field access
      // and then a call, so the two spellings of the SAME call reach the
      // analyzer by different routes -- and a rule that answers to one and
      // not the other analyses one call two ways. This is the other half
      // of the dead-rule repair: the qualified path is re-written as the
      // call it is, and the allocation rule answers to it.
      let owner = match recv.kind {
        EName(n) => n
        _ => ""
      }
      if (m == "make" || m == "new") &&
        (owner == "Array" || owner == "FixedArray") {
        abs_eval(ctx, st, eva, Expr::new(e.span, ECall(owner + "." + m, args)))
      } else {
        let cr = abs_eval(ctx, st, eva, recv)
        let mut t = cr.srcs
        let arg_cells : Array[AbsCell] = []
        for a in args {
          let c = abs_eval(ctx, st, eva, a)
          arg_cells.push(c)
          t = srcs_union(t, c.srcs)
        }
        // The EVOLVED VALUE ANALYSIS checks: what the RECEIVER IS USED FOR.
        // Each one is a question about the use of a value, not about its range.
        if m == "unwrap" {
          // `None.unwrap()` is MoonBit's null dereference: it panics.
          eva_check_none_deref(ctx, eva, recv, e.span.start_line)
        } else if m == "to_int" || m == "to_int64" {
          // `Double::to_int` SATURATES: a value outside the target's range
          // silently becomes the bound, and a NaN becomes 0.
          match cr.v {
            ADouble(lo, hi) =>
              eva_check_invalid_cast(ctx, m, lo, hi, e.span.start_line)
            _ => ()
          }
        } else if m == "set" && arg_cells.length() > 0 {
          // A write into an uninitialized array.
          match arg_cells[0].v {
            AInt(k, k2) => if k == k2 { eva_note_uninit_set(eva, recv, k) }
            _ => ()
          }
        }
        // INTEGER CONVERSIONS KEEP THE RANGE THEY CAN REPRESENT.
        //
        // `(x & 0xffU).to_byte()`, `b.to_uint().reinterpret_as_int()` and
        // the signed/unsigned casts are everywhere in crypto code, and each
        // one used to collapse the interval to TOP -- which then made every
        // table lookup through the converted value a tainted index.
        if m == "to_byte" {
          match cr.v {
            AInt(l, h) =>
              if l >= 0 {
                AbsCell::new(AInt(0, if h < 255 { h } else { 255 }), t)
              } else {
                AbsCell::new(ATop, t)
              }
            _ => AbsCell::new(ATop, t)
          }
        } else if m == "to_int" || m == "reinterpret_as_int" {
          match cr.v {
            AInt(l, h) => AbsCell::new(AInt(l, h), t)
            _ => AbsCell::new(ATop, t)
          }
        } else if m == "to_uint" || m == "reinterpret_as_uint" {
          match cr.v {
            AInt(l, h) =>
              if l >= 0 {
                AbsCell::new(AInt(l, h), t)
              } else {
                AbsCell::new(ATop, t)
              }
            _ => AbsCell::new(ATop, t)
          }
        } else if m == "length" {
          match cr.v {
            // The LENGTH is the array's SIZE, so the length's taint is the
            // size's taint -- the sources that decide HOW MANY elements there
            // are. It is NOT the contents' taint: the count of the elements
            // says nothing about the taint of the values in them.
            AArr(l, h, sz) => AbsCell::new(AInt(l, h), sz)
            AStr(xs) => {
              let mut lo = 999
              let mut hi = 0
              for x in xs {
                if x.length() < lo {
                  lo = x.length()
                }
                if x.length() > hi {
                  hi = x.length()
                }
              }
              AbsCell::new(AInt(lo, hi), t)
            }
            _ => AbsCell::new(ATop, t)
          }
        } else if m == "push" {
          match recv.kind {
            EName(n) =>
              match st.env.get(n) {
                Some(cell) =>
                  match cell.v {
                    // The count grows by ONE, and what decides the count does
                    // not change -- so the size's taint is carried over. The
                    // count saturates at Int32's top: a caller-supplied array
                    // cannot grow past 2147483647 elements.
                    AArr(l, h, sz) =>
                      st.env[n] = AbsCell::new(
                        AArr(sat_inc(l), sat_inc(h), sz),
                        cell.srcs,
                      )
                    _ => ()
                  }
                None => ()
              }
            _ => ()
          }
          AbsCell::new(ATop, t)
        } else if removal_takes_element(m) {
          // A REMOVAL: the count goes DOWN, and what decides the count does
          // not change -- so the size's taint is carried over, the way `push`
          // carries it.
          //
          // MEASURED (2026-12-12) on `riantr/moonbit_dowhy@0.0.118`: the
          // shape `while stack.length() > 0 { ... let _ = stack.pop() ... }`
          // was reported INFINITE-LOOP -- the count never went down, so the
          // condition was true for the whole abstract input set -- and the
          // loop ALWAYS ends.  Five of the six findings of that family on
          // that corpus were this one shape, and every one of them was
          // false.
          match recv.kind {
            EName(n) =>
              match st.env.get(n) {
                Some(cell) =>
                  match cell.v {
                    AArr(l, h, sz) =>
                      match count_after_removal(m, args, l, h) {
                        Some((nl, nh)) =>
                          st.env[n] = AbsCell::new(AArr(nl, nh, sz), cell.srcs)
                        None => ()
                      }
                    _ => ()
                  }
                None => ()
              }
            _ => ()
          }
          AbsCell::new(ATop, t)
        } else if m == "to_string" {
          // A `to_string` RESULT'S CONTENT IS NOT KNOWN, AND ITS LENGTH IS NOT
          // A NUMBER THE ANALYSER MAY USE.  This used to return the literal
          // `<string>`, so `.length()` on it read **8** -- a concrete length
          // for every `to_string` in the corpus, invented by the placeholder
          // that was meant to say "a string, contents unknown".  MEASURED on
          // the corpus (2026-12-12): `(t[i:] catch {..}).trim().to_string()`
          // then `if rest.length() == 0` was reported UNREACHABLE, because 8
          // can never be 0 -- and the branch it named is reachable (a source
          // of `"name:"` leaves `rest` empty).  The taint is still carried.
          AbsCell::new(ATop, t)
        } else {
          AbsCell::new(ATop, t)
        }
      }
    }
    EField(base, _) => {
      let cb = abs_eval(ctx, st, eva, base)
      AbsCell::new(ATop, cb.srcs)
    }
    EArray(xs) => {
      let mut t : Array[String] = []
      for x in xs {
        t = srcs_union(t, abs_eval(ctx, st, eva, x).srcs)
      }
      // The count of a LITERAL is fixed by the code -- it is one element per
      // expression -- so the size's taint is EMPTY, whatever the elements are.
      // The contents' taint is the elements' sources.
      AbsCell::new(AArr(xs.length(), xs.length(), []), t)
    }
    ETuple(xs) => {
      let vals : Array[AbsVal] = []
      let mut t : Array[String] = []
      for x in xs {
        let c = abs_eval(ctx, st, eva, x)
        vals.push(c.v)
        t = srcs_union(t, c.srcs)
      }
      AbsCell::new(ATuple(vals), t)
    }
    EFn(_, _) => AbsCell::new(ATop, [])
    EMatch(subject, arms) => {
      // THE SUBJECT is evaluated first: it may call, and the call is what the
      // trace is about.
      ignore(abs_eval(ctx, st, eva, subject))
      // THE ARMS ARE ALTERNATIVES, the same rule an `SMatch` statement and an
      // `if` follow: each arm starts from the state before the match, with
      // its pattern's bindings shadowed, its guard refined to hold, and its
      // body read for what it contains. The states and the values that come
      // out are JOINED -- an arm that RETURNS or ABORTS does not reach the
      // value, so neither its state nor its value is joined in.
      let snap = eva_copy(eva)
      let mut joined = AbsState::new()
      let mut joined_eva = eva_copy(eva)
      let mut joined_cell : AbsCell? = None
      let mut first = true
      for arm in arms {
        eva_assign(eva, snap)
        let arm_state = copy_state(st)
        for name in arm.bindings {
          arm_state.env[name] = AbsCell::new(ATop, [])
          eva.none.remove(name)
        }
        match arm.guard_cond {
          Some(g) => {
            eva_refine_cond(eva, g, true)
            ignore(abs_eval(ctx, arm_state, eva, g))
          }
          None => ()
        }
        let (out, cell) = abs_block_value(ctx, arm_state, eva, arm.body)
        if branch_diverges(arm.body) || branch_aborts(arm.body) {
          // The arm leaves before the expression yields. Its findings stand,
          // but its state and its value do not reach the code after the match.
          continue
        }
        if first {
          joined = out
          joined_eva = eva_copy(eva)
          joined_cell = Some(cell)
          first = false
        } else {
          joined = abs_join_state(joined, out)
          joined_eva = eva_join(joined_eva, eva_copy(eva))
          match joined_cell {
            Some(prev) =>
              joined_cell = Some(
                AbsCell::new(
                  abs_join_val(prev.v, cell.v),
                  srcs_union(prev.srcs, cell.srcs),
                ),
              )
            None => joined_cell = Some(cell)
          }
        }
      }
      if first {
        // NO ARM REACHES THE VALUE: every arm left (return/raise/abort), or
        // there were no arms. Nothing changed for the caller.
        eva_assign(eva, snap)
        AbsCell::new(ATop, [])
      } else {
        eva_assign(eva, joined_eva)
        match joined_cell {
          Some(c) => c
          None => AbsCell::new(ATop, [])
        }
      }
    }
    EIf(cond, then_body, else_body) => {
      // THE CONDITION is evaluated first: it may call, and the call is what
      // the trace is about. Its abstract value says which branches can run,
      // and each branch is refined by the condition the way an `if`
      // statement's branches are: the then branch knows the condition holds
      // and the else branch knows it does not.
      let cc = abs_eval(ctx, st, eva, cond)
      let (may_true, may_false) = bool_of_abs(cc.v)
      let sa = refine_cond(st, cond, true)
      let sb = refine_cond(st, cond, false)
      let snap = eva_copy(eva)
      let mut ca = AbsCell::new(ATop, [])
      let mut a_taken = false
      if may_true {
        eva_refine_cond(eva, cond, true)
        let (out, cell) = abs_block_value(ctx, sa, eva, then_body)
        ignore(out)
        ca = cell
        a_taken = true
      }
      let after_a = eva_copy(eva)
      eva_assign(eva, snap)
      let mut cb = AbsCell::new(ATop, [])
      let mut b_taken = false
      if may_false {
        eva_refine_cond(eva, cond, false)
        let (out, cell) = abs_block_value(ctx, sb, eva, else_body)
        ignore(out)
        cb = cell
        b_taken = true
      }
      let after_b = eva_copy(eva)
      // THE FACTS after the `if` follow the rule an `if` statement follows:
      // a branch that leaves the function -- returns, raises or aborts --
      // does not reach the code after the expression, so its facts are not
      // joined in. With no branch that leaves, the facts are joined.
      if !b_taken || branch_diverges(then_body) || branch_aborts(then_body) {
        eva_assign(eva, after_b)
      } else if !a_taken ||
        branch_diverges(else_body) ||
        branch_aborts(else_body) {
        eva_assign(eva, after_a)
      } else {
        eva_assign(eva, eva_join(after_a, after_b))
      }
      // THE VALUE is the join of the branches' values: a branch that leaves
      // the function has no value and is not joined in. An `if` with no
      // `else` joins the then branch's value with the empty else block's
      // value, which is `ATop`.
      let a_reaches = a_taken &&
        !branch_diverges(then_body) &&
        !branch_aborts(then_body)
      let b_reaches = b_taken &&
        !branch_diverges(else_body) &&
        !branch_aborts(else_body)
      if a_reaches && b_reaches {
        AbsCell::new(abs_join_val(ca.v, cb.v), srcs_union(ca.srcs, cb.srcs))
      } else if a_reaches {
        ca
      } else if b_reaches {
        cb
      } else {
        AbsCell::new(ATop, [])
      }
    }
    ECatch(base, catch_arms, noraise_arms) => {
      // THE BASE is evaluated first: on the path where nothing was raised
      // its value is the value of the whole expression. The handler arms
      // are ALTERNATIVE paths, the rule an `if` expression and a `match`
      // arm follow: each arm starts from the state before the base, with
      // its pattern's bindings shadowed, its guard refined to hold, and its
      // body read for what it contains. The states and the values that come
      // out are JOINED -- an arm that RETURNS or ABORTS does not reach the
      // value, so neither its state nor its value is joined in.
      let st_before = copy_state(st)
      let eva_before = eva_copy(eva)
      let base_cell = abs_eval(ctx, st, eva, base)
      let base_state = copy_state(st)
      let base_eva = eva_copy(eva)
      let mut joined_state = base_state
      let mut joined_eva = base_eva
      let mut joined_cell = base_cell
      let mut first = expr_diverges(base) || expr_ends_the_program(base)
      // THE `catch` ARMS: each one is a path taken when the base raised.
      for arm in catch_arms {
        eva_assign(eva, eva_before)
        let arm_state = copy_state(st_before)
        for name in arm.bindings {
          arm_state.env[name] = AbsCell::new(ATop, [])
          eva.none.remove(name)
        }
        match arm.guard_cond {
          Some(g) => {
            eva_refine_cond(eva, g, true)
            ignore(abs_eval(ctx, arm_state, eva, g))
          }
          None => ()
        }
        let (out, cell) = abs_block_value(ctx, arm_state, eva, arm.body)
        if branch_diverges(arm.body) || branch_aborts(arm.body) {
          continue
        }
        if first {
          joined_state = out
          joined_eva = eva_copy(eva)
          joined_cell = cell
          first = false
        } else {
          joined_state = abs_join_state(joined_state, out)
          joined_eva = eva_join(joined_eva, eva_copy(eva))
          joined_cell = AbsCell::new(
            abs_join_val(joined_cell.v, cell.v),
            srcs_union(joined_cell.srcs, cell.srcs),
          )
        }
      }
      // THE `noraise` ARMS run on the normal path: a single-binding pattern
      // (`v => v`) stands for the base's value itself; any other pattern
      // gets unknown bindings.
      for arm in noraise_arms {
        eva_assign(eva, base_eva)
        let arm_state = copy_state(base_state)
        if arm.bindings.length() == 1 {
          arm_state.env[arm.bindings[0]] = base_cell
        } else {
          for name in arm.bindings {
            arm_state.env[name] = AbsCell::new(ATop, [])
            eva.none.remove(name)
          }
        }
        match arm.guard_cond {
          Some(g) => {
            eva_refine_cond(eva, g, true)
            ignore(abs_eval(ctx, arm_state, eva, g))
          }
          None => ()
        }
        let (out, cell) = abs_block_value(ctx, arm_state, eva, arm.body)
        if branch_diverges(arm.body) || branch_aborts(arm.body) {
          continue
        }
        if first {
          joined_state = out
          joined_eva = eva_copy(eva)
          joined_cell = cell
          first = false
        } else {
          joined_state = abs_join_state(joined_state, out)
          joined_eva = eva_join(joined_eva, eva_copy(eva))
          joined_cell = AbsCell::new(
            abs_join_val(joined_cell.v, cell.v),
            srcs_union(joined_cell.srcs, cell.srcs),
          )
        }
      }
      if first {
        // NOTHING REACHES THE VALUE: the base leaves (raise/return/abort)
        // and every handler arm leaves too.
        eva_assign(eva, eva_before)
        AbsCell::new(ATop, [])
      } else {
        eva_assign(eva, joined_eva)
        joined_cell
      }
    }
    ERange(_, _, _) =>
      // A RANGE is not a value: the toolchain says "Range operators are
      // currently only supported in `for .. in` loops". The `for` loop reads
      // its own range, so a range that reaches here was used somewhere it
      // cannot be used.
      AbsCell::new(ATop, [])
    EUnknown(_) => AbsCell::new(ATop, [])
  }
}

///|
fn abs_block(
  ctx : AbsContext,
  st : AbsState,
  eva : EvaState,
  stmts : Array[Stmt],
) -> AbsState {
  let mut cur = st
  for s in stmts {
    if ctx.steps > ctx.max_steps {
      // The budget ran out, so the rest of this function was NOT analysed.
      // That is a claim the analyser could NOT DECIDE -- not a defect in the
      // module -- and it is reported as such: before the verdict existed, a
      // truncated analysis and a clean one looked the same from here.
      add_undecided_finding(
        ctx,
        FBudget,
        s.span.start_line,
        "the abstract interpretation budget was exhausted: the rest of this function was not analysed, so no claim about it was decided",
        0.5,
        "L2 budget",
      )
      return cur
    }
    cur = abs_stmt(ctx, cur, eva, s)
  }
  cur
}

///|
/// Evaluate a block for its VALUE.
///
/// An arm body is statements whose last one is usually an expression
/// (`pat => expr`); `abs_block` evaluates that expression and throws its cell
/// away. This helper runs the prefix through `abs_block` and keeps the cell of
/// a last `SExpr` -- without evaluating it twice -- so a match expression can
/// return the join of its arms' values. Anything else ends the block without
/// a value: the cell is `ATop` and the state is what the block produced.
fn abs_block_value(
  ctx : AbsContext,
  st : AbsState,
  eva : EvaState,
  stmts : Array[Stmt],
) -> (AbsState, AbsCell) {
  if stmts.length() == 0 {
    return (st, AbsCell::new(ATop, []))
  }
  let last_i = stmts.length() - 1
  let prefix : Array[Stmt] = []
  for i in 0..<last_i {
    prefix.push(stmts[i])
  }
  let cur = abs_block(ctx, st, eva, prefix)
  let last = stmts[last_i]
  if ctx.steps > ctx.max_steps {
    add_undecided_finding(
      ctx,
      FBudget,
      last.span.start_line,
      "the abstract interpretation budget was exhausted: the rest of this function was not analysed, so no claim about it was decided",
      0.5,
      "L2 budget",
    )
    return (cur, AbsCell::new(ATop, []))
  }
  match last.kind {
    SExpr(e) => {
      ctx.steps = ctx.steps + 1
      let c = abs_eval(ctx, cur, eva, e)
      (cur, c)
    }
    SBlock(inner) => {
      ctx.steps = ctx.steps + 1
      abs_block_value(ctx, cur, eva, inner)
    }
    _ => (abs_stmt(ctx, cur, eva, last), AbsCell::new(ATop, []))
  }
}

///|
fn abs_stmt(
  ctx : AbsContext,
  st : AbsState,
  eva : EvaState,
  s : Stmt,
) -> AbsState {
  ctx.steps = ctx.steps + 1
  match s.kind {
    SLet(n, ty, e) => {
      let c = abs_eval(ctx, st, eva, e)
      let out = copy_state(st)
      out.env[n] = c
      drop_length_bounds(out, n)
      // The name may hold a different array now, and then its length is not
      // the length the relation said it was.
      drop_length_eq(out, n)
      // The value the name takes may be BELOW a length -- and how far below
      // it is, is what the relation carries.  `n = xs.length()` puts `n` AT
      // the length (margin zero), `n = xs.length() - 1` one below it, and
      // `n = m` takes `m`'s own bound with it.
      for x in rel_upper(st, e) {
        record_length_bound(out, n, bound_array(x), bound_margin(x))
      }
      // The array may grow together with another one, and then the two have
      // the same length.
      relate_lockstep(eva, out, n, c.v)
      // A product of plain names is kept as its own relation: the loop-bound
      // facts derived from it (`@nonzero`) need the factors, not the value.
      drop_product_facts(out, n)
      record_product_fact(out, n, e)
      record_abs_range(ctx, n, c)
      // The EVA facts for a binding. The declared type wins over the
      // expression's own type, because the annotation is what the author
      // wrote and the inference is the analyzer's guess.
      eva_bind(eva, n, ty, e)
      out
    }
    SAssign(lhs, e) => {
      let c = abs_eval(ctx, st, eva, e)
      match lhs.kind {
        EName(n) => {
          let out = copy_state(st)
          out.env[n] = c
          // An index that only goes DOWN keeps the relation that says it is
          // below the array's length; any other assignment drops it.
          if !assignment_keeps_bound(e, n) {
            drop_length_bounds(out, n)
          }
          // The name may hold a different array now, and then its length is
          // not the length the relation said it was.
          drop_length_eq(out, n)
          // The value the name takes may be BELOW a length -- and how far
          // below it is, is what the relation carries.
          for x in rel_upper(st, e) {
            record_length_bound(out, n, bound_array(x), bound_margin(x))
          }
          // The array may grow together with another one, and then the two
          // have the same length.
          relate_lockstep(eva, out, n, c.v)
          drop_product_facts(out, n)
          record_product_fact(out, n, e)
          record_abs_range(ctx, n, c)
          eva_bind(eva, n, "", e)
          out
        }
        _ => st
      }
    }
    SAssignOp(op, lhs, e) =>
      match lhs.kind {
        EName(n) => {
          let cur = match st.env.get(n) {
            Some(c) => c
            None => AbsCell::new(ATop, [])
          }
          let c = abs_binop(
            ctx,
            st,
            eva,
            op,
            lhs,
            e,
            cur,
            abs_eval(ctx, st, eva, e),
          )
          let out = copy_state(st)
          out.env[n] = c
          drop_product_facts(out, n)
          record_abs_range(ctx, n, c)
          out
        }
        _ => st
      }
    SIf(cond, a, b) => {
      let cc = abs_eval(ctx, st, eva, cond)
      let (may_true, may_false) = bool_of_abs(cc.v)
      let sa = refine_cond(st, cond, true)
      let sb = refine_cond(st, cond, false)
      // The EVA facts are FLOW-SENSITIVE, so the two branches are analysed
      // from the same starting facts and the facts that come out of them are
      // JOINED. Without the join a name that is None on one branch would
      // stay None after the `if`, and the idiomatic
      //
      //     let mut x = None
      //     if c { x = Some(v) } else { x = Some(w) }
      //     x.unwrap()
      //
      // would be reported as a None dereference when it is not one.
      let snap = eva_copy(eva)
      // The UNREACHABLE finding says that a branch is not taken for the
      // abstract input set. Inside a LOOP that is a claim about one
      // iteration: the loop's state changes between iterations, so a branch
      // that is unreachable in the first one may be reached in the second.
      //
      //   let mut i = 0
      //   while i < xs.length() {
      //     if i > 0 { ... }   // unreachable in the first iteration only
      //     i = i + 1
      //   }
      //
      // So the finding is filed outside a loop body, and inside one the
      // CFG's own unreachable-statement finding is what the reader gets.
      let in_loop = eva.loop_depth > 0
      let ra = if may_true {
        // The condition HOLDS on this branch, so the facts are narrowed by
        // it: `if x is None { return }` says the code after the `if` has a
        // `Some`.
        eva_refine_cond(eva, cond, true)
        abs_block(ctx, sa, eva, a)
      } else {
        if !in_loop {
          add_finding(
            ctx,
            FUnreachable,
            s.span.start_line,
            "then-branch is unreachable for the abstract input set",
            0.8,
            cond.render(),
          )
        }
        AbsState::new()
      }
      let after_a = eva_copy(eva)
      eva_assign(eva, snap)
      let rb = if may_false {
        // The condition does NOT hold on this branch: the other side of the
        // test.
        eva_refine_cond(eva, cond, false)
        abs_block(ctx, sb, eva, b)
      } else {
        if !in_loop {
          add_finding(
            ctx,
            FUnreachable,
            s.span.start_line,
            "else-branch is unreachable for the abstract input set",
            0.8,
            cond.render(),
          )
        }
        AbsState::new()
      }
      let after_b = eva_copy(eva)
      // The facts after the `if` follow the SAME rule as the abstract state
      // below: a branch that LEAVES the function -- returns or RAISES -- does
      // not reach the code after the `if`, so it must not be joined into the
      // state that reaches it. Joining it threw the narrowing away -- the
      // `if whole is None { return None }` guard was then reported as a None
      // dereference on the `unwrap` after it, because the branch that held the
      // None-ness was joined into the state that cannot reach it.
      //
      // The SAME rule applies to a branch that RAISES, and it used not to:
      // `raise Failure::Failure("...")` was read as a branch that falls
      // through, so the facts the raising branch excluded were joined back
      // into the state that reaches the code after the `if`. The guard
      //
      //     if len < 0 { raise Failure::Failure("negative length") }
      //
      // said `len` is not negative, and the join threw that away.
      //
      // A branch that ABORTS ends the program, so its facts do not reach the
      // code after the `if` either -- the facts the aborting branch excluded
      // must not be joined back into the state that reaches it.
      if branch_diverges(a) || branch_aborts(a) {
        eva_assign(eva, after_b)
      } else if branch_diverges(b) || branch_aborts(b) {
        eva_assign(eva, after_a)
      } else {
        eva_assign(eva, eva_join(after_a, after_b))
      }
      if branch_diverges(a) {
        // The then-branch LEAVES the function: the code after the `if` is
        // reached only from the else branch.
        //
        // `if cond { return }` is the shape that matters: the code after it
        // is reached only when the condition is false, so the state there
        // is the FALSE branch's state -- refined by the condition -- and
        // not a join with a branch that left the function. Joining them
        // lost the refinement, and with it the narrowing the guard was
        // written to give: `if len_idx < 0 { return }` says the index is
        // not negative, and the join threw that away.
        //
        // When the else branch is unreachable too -- the condition always
        // holds -- the code after the `if` is unreachable as well, and the
        // state there is empty. The CFG reports that code as unreachable;
        // the abstract layer does not report defects inside it.
        rb
      } else if branch_diverges(b) {
        // The else-branch LEAVES the function: the code after the `if` is
        // reached only from the then branch, so the state there is the TRUE
        // branch's state -- refined by the condition -- and not a join with a
        // branch that left the function.
        //
        // This is the mirror of the rule above, and it is what makes a
        // `guard` usable. MEASURED (2026-11-18): MoonBit's
        //
        //     guard total > 0 else { "0%" }
        //
        // never falls through when the condition is false -- the else
        // block's value is the function's RETURN value (measured on the
        // toolchain: `f(0)` returned "0%"), so the guard's else path leaves
        // the function. The parser desugars the guard into exactly this
        // shape, and without this rule the join threw the refinement away:
        // the analyzer reported a division by zero on a divisor that
        // `guard total > 0` had already excluded.
        ra
      } else if branch_aborts(a) {
        // The then-branch ABORTS: the program stops there, so the code after
        // the `if` is reached only from the branch that continues, and the
        // state there is the FALSE branch's state -- refined by the
        // condition.  The refinement is what the guard was written to give:
        // `if d <= 0 { abort("...") }` says the divisor is positive, and the
        // join threw that away.
        //
        // When the else branch is unreachable too -- the guard is always
        // taken -- the code after the `if` is unreachable as well, and the
        // state before the guard is kept: the bindings that were made before
        // it are still known, and a finding that depends on one of them is
        // still a finding.
        if may_false {
          rb
        } else {
          st
        }
      } else if branch_aborts(b) {
        // The mirror of the rule above.
        if may_true {
          ra
        } else {
          st
        }
      } else if may_true && may_false {
        abs_join_state(ra, rb)
      } else if may_true {
        ra
      } else {
        rb
      }
    }
    SMatch(subject, arms) => {
      // THE SUBJECT is evaluated: it may call, and the call is what the
      // trace is about.
      ignore(abs_eval(ctx, st, eva, subject))
      // THE ARMS are alternatives, and this layer does not know which one
      // runs -- the pattern is not interpreted.  Each arm is analysed from
      // the SAME state, with the arm's own bindings defined, and the states
      // that come out are JOINED: the rule an `if` follows, and the reason
      // it follows it -- a name that is None on one arm would stay None
      // after the match if the join were not there, and the idiomatic
      //
      //     match maybe {
      //       Some(v) => use(v)
      //       None => ()
      //     }
      //
      // would be reported as a None dereference when it is not one.
      let snap = eva_copy(eva)
      let mut joined = AbsState::new()
      let mut joined_eva = eva_copy(eva)
      let mut first = true
      for arm in arms {
        // THE ARM'S BINDINGS are defined in the arm's scope, and they SHADOW
        // an outer name of the same one: the binding is a new name, and the
        // outer value does not reach into the arm.
        eva_assign(eva, snap)
        let arm_state = copy_state(st)
        for name in arm.bindings {
          arm_state.env[name] = AbsCell::new(ATop, [])
          eva.none.remove(name)
        }
        // THE GUARD holds on this arm.
        match arm.guard_cond {
          Some(g) => {
            eva_refine_cond(eva, g, true)
            ignore(abs_eval(ctx, arm_state, eva, g))
          }
          None => ()
        }
        let out = abs_block(ctx, arm_state, eva, arm.body)
        if first {
          joined = out
          joined_eva = eva_copy(eva)
          first = false
        } else {
          joined = abs_join_state(joined, out)
          joined_eva = eva_join(joined_eva, eva_copy(eva))
        }
      }
      if first {
        // NO ARMS: nothing ran, and nothing changed.
        st
      } else {
        eva_assign(eva, joined_eva)
        joined
      }
    }
    SWhile(cond, body) => {
      let mut cur = st
      let mut iter = 0
      let mut last_cond = AbsCell::new(ABool(true, true), [])
      // A write inside a loop makes an uninitialized array's written set
      // unbounded, so the loop depth is tracked while the body is analysed.
      let outer_depth = eva.loop_depth
      eva.loop_depth = outer_depth + 1
      let snap = eva_copy(eva)
      while iter < 6 {
        last_cond = abs_eval(ctx, cur, eva, cond)
        let (may_true, _) = bool_of_abs(last_cond.v)
        if !may_true {
          break
        }
        let body_in = refine_cond(cur, cond, true)
        let after = abs_block(ctx, body_in, eva, body)
        let next = abs_join_state(cur, after)
        let widened = if iter >= 3 { abs_widen(cur, next) } else { next }
        if abs_state_equal(widened, cur) {
          cur = widened
          break
        }
        cur = widened
        iter = iter + 1
      }
      eva.loop_depth = outer_depth
      // The loop may run zero times, so the facts that come out of it are
      // JOINED with the facts that went in.
      let after_loop = eva_copy(eva)
      eva_assign(eva, eva_join(snap, after_loop))
      let (may_true, may_false) = bool_of_abs(last_cond.v)
      // THE GAP GUARD, AND WHY THIS LAYER NEEDS IT AS MUCH AS THE CFG DOES.
      //
      // The CFG side of this rule already refuses to call a loop infinite when
      // its body holds a construct the parser did not model (`cfg.mbt`: a
      // `break` inside a `match` arm is invisible there, so the loop may
      // end), and the interpreter's side refuses it for the same reason. This
      // layer is the THIRD producer of the same rule, and it was the only one
      // that did not apply the guard -- so a `while true { ... match { ...
      // break ... } }` was called infinite here while the CFG called the same
      // loop not proven infinite. MEASURED on `riantr/moonbit_markdown@0.1.5`
      // (2026-11-28): two such claims, and both were false -- `md/html.mbt`
      // breaks out of the loop from a `match` arm and `md/refs.mbt` sets the
      // loop's own flag to false from one.
      //
      // A body the model does not fully understand is not evidence of an
      // infinite loop. It is evidence of a loop the tool cannot decide, and
      // the tool says what it can support instead of guessing.
      if may_true && !may_false && !has_break_or_return(body) && !has_gap(body) {
        add_finding(
          ctx,
          FInfinite,
          s.span.start_line,
          "loop condition is true for the whole abstract input set and has no break",
          0.7,
          cond.render(),
        )
      }
      refine_cond(cur, cond, false)
    }
    SFor(n, init, cond, step, body) => {
      let c = abs_eval(ctx, st, eva, init)
      let mut cur = copy_state(st)
      cur.env[n] = c
      drop_product_facts(cur, n)
      let mut iter = 0
      let outer_depth = eva.loop_depth
      eva.loop_depth = outer_depth + 1
      let snap = eva_copy(eva)
      while iter < 6 {
        let cc = abs_eval(ctx, cur, eva, cond)
        let (may_true, _) = bool_of_abs(cc.v)
        if !may_true {
          break
        }
        let body_in = refine_cond(cur, cond, true)
        // `for i = 0; i < bound; i = i + 1`: the body runs only while
        // `i < bound` and the counter starts non-negative and only increases,
        // so the bound (and its factors) are non-zero inside the body.
        inject_for_nonzero(body_in, n, c, cond, step)
        let after = abs_block(ctx, body_in, eva, body)
        let stepped = copy_state(after)
        ignore(abs_eval(ctx, stepped, eva, step))
        let next = abs_join_state(cur, stepped)
        let widened = if iter >= 3 { abs_widen(cur, next) } else { next }
        if abs_state_equal(widened, cur) {
          break
        }
        cur = widened
        iter = iter + 1
      }
      eva.loop_depth = outer_depth
      let after_loop = eva_copy(eva)
      eva_assign(eva, eva_join(snap, after_loop))
      refine_cond(cur, cond, false)
    }
    SForIn(names, iter, body) => {
      // The body of a loop is analysed with the loop depth raised: the
      // unreachable-branch finding is not filed inside a loop, because a
      // claim about one iteration is not a claim about the loop.
      let outer_depth = eva.loop_depth
      eva.loop_depth = outer_depth + 1
      let result = match iter.kind {
        ERange(start_e, end_e, inclusive) => {
          // A RANGE loop: `for i in a..<b`.
          //
          // The binder's value is the range's start, up to its end -- one
          // less when the end is EXCLUSIVE. That is only known when the end
          // is a number the analysis could compute; when it is not, the
          // binder's value is unknown, the same way the binder of an ARRAY
          // loop is unknown: the loop's trip count is not known, so the
          // value the binder holds is not known either.
          let cs = abs_eval(ctx, st, eva, start_e)
          let ce = abs_eval(ctx, st, eva, end_e)
          let t = srcs_union(cs.srcs, ce.srcs)
          // The binder's value is the range's start, up to its end -- one
          // less when the end is EXCLUSIVE.
          //
          // When the END is not a number the analysis could compute, the
          // trip count is not known -- but the START still is, and the
          // binder is never below it. So the binder keeps the start and
          // loses only the end.
          let binder = match (cs.v, ce.v) {
            (AInt(sl, _), AInt(_, eh)) =>
              AbsCell::new(
                AInt(sl, if inclusive { eh } else { sat_dec(eh) }),
                t,
              )
            (AInt(sl, _), _) => AbsCell::new(AInt(sl, 1000000), t)
            _ => AbsCell::new(ATop, t)
          }
          // The body is analysed on a COPY of the loop's entry state, and the
          // state after the loop is the JOIN of the entry state with the
          // body's. The loop may run ZERO times, and a body that changes the
          // state must not be allowed to erase that: the body's own
          // statements write into the state they are given -- `arr.push(x)`
          // grows the array -- so the entry state has to be a copy of its
          // own, or the join would be with the body's own state and the
          // zero-iteration case would be lost.
          let entry = copy_state(st)
          let mut cur = copy_state(st)
          for n in names {
            entry.env[n] = binder
            cur.env[n] = binder
            drop_length_bounds(entry, n)
            drop_length_bounds(cur, n)
          }
          // The range's END bounds the binder from above, and the bound may
          // itself have come from a length: `for i in 0..<xs.length()` says
          // the binder is below that length, and `for i in 0..<n` says it is
          // below `n` -- which holds `xs.length() - 1` -- so the binder is
          // two below the length, and the relation carries the margin.
          //
          // An INCLUSIVE range is not: its last value IS the end, and an
          // index AT the length is out of bounds.
          if !inclusive {
            for x in rel_upper(st, end_e) {
              for n in names {
                record_length_bound(
                  entry,
                  n,
                  bound_array(x),
                  bound_margin(x) + 1,
                )
                record_length_bound(cur, n, bound_array(x), bound_margin(x) + 1)
              }
            }
          }
          // The loop may run MANY times, so the body is analysed once per
          // iteration, with the state joined and widened between them -- the
          // way the WHILE loop is analysed.
          //
          // One analysis is not enough: a body that pushes to an array grows
          // it once per iteration, and a single analysis would leave the
          // array's length at ONE element. Every refinement of that length
          // would then be wrong -- "the array is not empty" would leave it
          // with exactly one element, and a test for "exactly one" would
          // look unreachable.
          let mut round = 0
          while round < 6 {
            let body_in = copy_state(cur)
            // The binder is bound again in every iteration: what the body
            // did to it does not carry over.
            for n in names {
              body_in.env[n] = binder
            }
            // `for i in start..<bound` with a non-negative start: the body
            // runs only while the counter is below the bound, so the bound
            // -- and every factor of a product it was bound to -- is
            // non-zero inside the body.
            if !inclusive {
              inject_range_nonzero(body_in, cs, end_e, names)
            }
            let after = abs_block(ctx, body_in, eva, body)
            let next = abs_join_state(cur, after)
            let widened = if round >= 3 { abs_widen(cur, next) } else { next }
            if abs_state_equal(widened, cur) {
              cur = widened
              break
            }
            cur = widened
            round = round + 1
          }
          abs_join_state(entry, cur)
        }
        _ => {
          let ci = abs_eval(ctx, st, eva, iter)
          // The same copy the range branch makes: the body may change the
          // state, and the loop may run zero times.
          let entry = copy_state(st)
          let mut cur = copy_state(st)
          let binder = AbsCell::new(ATop, ci.srcs)
          for n in names {
            entry.env[n] = binder
            cur.env[n] = binder
          }
          let mut round = 0
          while round < 6 {
            let body_in = copy_state(cur)
            for n in names {
              body_in.env[n] = binder
            }
            let after = abs_block(ctx, body_in, eva, body)
            let next = abs_join_state(cur, after)
            let widened = if round >= 3 { abs_widen(cur, next) } else { next }
            if abs_state_equal(widened, cur) {
              cur = widened
              break
            }
            cur = widened
            round = round + 1
          }
          abs_join_state(entry, cur)
        }
      }
      eva.loop_depth = outer_depth
      result
    }
    SReturn(e) => {
      match e {
        Some(x) => ignore(abs_eval(ctx, st, eva, x))
        None => ()
      }
      st
    }
    SExpr(e) => {
      ignore(abs_eval(ctx, st, eva, e))
      st
    }
    SBlock(inner) | STry(inner) => abs_block(ctx, st, eva, inner)
    SUnsupported(_) => st
    _ => st
  }
}

///|
fn record_abs_range(ctx : AbsContext, n : String, c : AbsCell) -> Unit {
  match c.v {
    AInt(l, h) => record_range(ctx, n, l.to_double(), h.to_double())
    ADouble(l, h) => record_range(ctx, n, l, h)
    _ => ()
  }
}

///|
fn copy_state(st : AbsState) -> AbsState {
  let out = AbsState::new()
  for pair in st.env.to_array() {
    out.env[pair.0] = pair.1
  }
  out
}

///|
/// The BLANKET LOOP RULE USED TO LIVE HERE.
///
/// It tainted every number a loop condition read, when the condition itself
/// was tainted. It was a COARSE encoding of one true fact -- "this loop's
/// bound is untrusted" -- and it produced a false claim at every site it
/// touched: the number it tainted was the loop's COUNTER, and the counter
/// does not carry the bound's taint. The counter's VALUE is bounded by the
/// bound, and that is a relation in the VALUE domain, not a taint.
///
/// MEASURED on `riantr/moonbit_doubleML@0.164.64` (the Phase-0 IFDS
/// spike, re-measured after the D1/D2 repair): the rule was the ONLY reason
/// 13 of the layer's 236 tainted-index sites existed, and at every one of
/// those 13 lines the layer ALREADY reported the honest claim -- an index
/// out of bounds -- beside the rule's tainted-index claim. So the rule put a
/// false claim on top of a true one and was deleted.
///
/// The counter/bound relation it approximated is now stated where it
/// belongs: `refine_into` narrows a number by the number it is compared
/// against, so the counter's interval says what the bound allows and the
/// index check is made against THAT.
///
/// The rule's own function and the name-collector it used are gone.

///|
pub struct AbsResult {
  findings : Array[Finding]
  ranges : Map[String, AbsRange]
  functions : Int32
  steps : Int32
  iterations : Int32
}

///|
/// The abstract value a PARAMETER starts with, and the source it carries.
///
/// A parameter is a taint SOURCE: its value is the untrusted input, so the
/// cell carries that parameter's own label. The label is what lets a finding
/// say WHICH value was untrusted instead of leaving the reader to guess.
///
/// THE SEED IS THE TYPE'S WHOLE RANGE, NOT A SAMPLE. It used to be a sample
/// -- an array of length 0..64, one of three literal strings, an int in
/// [-10^6, 10^6] -- and the samples leaked into the REPORT as if they were
/// facts about the program: MEASURED on `riantr/moonbit_openssh@0.2.4`,
/// `if key.length() > block_size` in the HMAC key preparation, `if v > 0x7FFFFFFF`
/// in the SFTP u64 conversion and `if text.length() == 1` in the octal parser
/// were each reported "the then-branch is unreachable for the abstract input
/// set" -- and every one of them IS reachable, because a real caller can pass
/// a long key, a u64 past 2^31, or a one-character string. A guard must be
/// refuted by the TYPE, not by the sample.
///
/// WHERE THE DOMAIN CANNOT HOLD THE RANGE, THE CELL IS TOP AND SAYS SO.
/// `AInt` bounds are `Int32`, so an `Int` (32-bit signed) parameter can be
/// exact -- [-2147483648, 2147483647] -- and so can a `Byte` -- [0, 255].
/// `Int64`, `UInt` and `UInt64` cannot: their values above 2^31-1 do not fit
/// the domain, and the only honest seed for those is TOP. `String` and
/// `Char` are TOP for the same reason: a caller-supplied string has no
/// literal representation, and seeding it with three literals made
/// `text.length() == 1` "unreachable".
fn initial_cell(ty : String, name : String) -> AbsCell {
  let srcs = [param_source(name)]
  if ty.contains("Array") || ty.contains("FixedArray") {
    // The count of a CALLER-SUPPLIED array is the caller's choice, so the
    // size's taint is the parameter's own source -- the same source as the
    // contents', because the whole value is untrusted. The COUNT itself is
    // the type's whole range: any Int32 length is possible.
    AbsCell::new(AArr(0, 2147483647, srcs), srcs)
  } else if ty.contains("Bool") {
    AbsCell::new(ABool(true, true), srcs)
  } else if ty.contains("Double") {
    AbsCell::new(ADouble(-1.7976931348623157e308, 1.7976931348623157e308), srcs)
  } else if ty == "Int" || ty == "Int32" {
    AbsCell::new(AInt(-2147483647 - 1, 2147483647), srcs)
  } else if ty == "Byte" {
    AbsCell::new(AInt(0, 255), srcs)
  } else if ty.contains("Int") || ty.contains("UInt") || ty.contains("Byte") {
    // Int64 / UInt / UInt64: the full range does not fit the Int32 domain,
    // and a narrower seed would claim values above it unreachable.
    AbsCell::new(ATop, srcs)
  } else if ty.contains("String") || ty.contains("Char") {
    AbsCell::new(ATop, srcs)
  } else {
    AbsCell::new(ATop, srcs)
  }
}

///|
/// The abstract values of the module's GLOBAL REGION.
///
/// The globals are evaluated in DEPENDENCY order with the same abstract
/// domain the functions are analysed in, so a global that holds a constant
/// integer contributes that constant everywhere it is read -- and an integer
/// operation that leaves the type's range in a global's INITIALIZER is
/// reported where the initializer is, not where it is used.
fn eval_globals_abs(
  findings : Array[Finding],
  ranges : Map[String, AbsRange],
  rets : Map[String, String],
  premises : Map[String, AbsCell],
  ast : ModuleAst,
  max_steps : Int32,
) -> Map[String, AbsCell] {
  let table = globals_of(ast)
  let (order, _unresolved) = global_order(table)
  let mutated = globals_mutated(ast)
  let out : Map[String, AbsCell] = Map([])
  for name in order {
    match table.get(name) {
      Some(g) =>
        if mutated.contains(name) {
          // A mutated global's value at the point of use is not its
          // initializer's value.
          out[name] = AbsCell::new(ATop, [])
        } else {
          let ctx : AbsContext = {
            fn_name: "<global>",
            file: g.file,
            findings,
            ranges,
            globals: out,
            premises,
            steps: 0,
            max_steps,
          }
          let st = AbsState::new()
          let eva = EvaState::new(rets)
          out[name] = abs_eval(ctx, st, eva, g.init)
        }
      None => ()
    }
  }
  out
}

///|
/// Combine two argument values observed at call sites of the same callee.
///
/// The join is computed ONLY when both sides are integer intervals; any
/// other combination is TOP, which says "the call sites do not agree on an
/// interval" and leaves the callee at its standalone parameter seed. A
/// premise may narrow the seed, never widen it.
fn join_premise(a : AbsVal, b : AbsVal) -> AbsVal {
  // The JOIN (hull), not the intersection: the callee may be entered with
  // any argument that ANY call site passes. An intersection can be empty
  // when callers pass disjoint ranges, and seeding ABottom from that would
  // make real branches look unreachable.
  match (a, b) {
    (AInt(al, ah), AInt(bl, bh)) => {
      let lo = if al < bl { al } else { bl }
      let hi = if ah > bh { ah } else { bh }
      AInt(lo, hi)
    }
    (ABottom, x) => x
    (x, ABottom) => x
    _ => ATop
  }
}

///|
/// Record one call site's arguments in the shared premise table.
fn record_call_premise(
  ctx : AbsContext,
  f : String,
  cells : Array[AbsCell],
) -> Unit {
  if f.length() == 0 {
    return
  }
  for i = 0; i < cells.length(); i = i + 1 {
    let key = f + "#" + i.to_string()
    let v = match ctx.premises.get(key) {
      None => cells[i].v
      Some(prev) => join_premise(prev.v, cells[i].v)
    }
    ctx.premises[key] = AbsCell::new(v, [])
  }
}

///|
/// The narrowed seed for a parameter whose call sites agree on an interval.
///
/// `None` means the premise does not narrow the standalone seed (or there is
/// no premise); the caller then keeps `initial_cell`. An empty intersection
/// (every call site would have to pass a value no call site can) also keeps
/// the seed: the interval abstraction loses correlations, so disjoint call
/// sites are not evidence that the function is unreachable.
fn premise_seed(init : AbsCell, premise : AbsCell) -> AbsCell? {
  match (init.v, premise.v) {
    (AInt(il, ih), AInt(pl, ph)) => {
      let lo = if pl > il { pl } else { il }
      let hi = if ph < ih { ph } else { ih }
      if lo <= hi && (lo > il || hi < ih) {
        Some(AbsCell::new(AInt(lo, hi), init.srcs))
      } else {
        // Either the premise does not narrow the standalone seed, or the
        // call sites carry an interval disjoint from the type's range --
        // the latter is not evidence that the function is unreachable (the
        // interval abstraction loses correlations), so keep the seed.
        None
      }
    }
    _ => None
  }
}

///|
/// Drop the findings an earlier analysis of one function filed, so the
/// narrowed second pass replaces them instead of adding to them.
fn drop_function_findings(
  findings : Array[Finding],
  file : String,
  fn_name : String,
) -> Unit {
  let kept : Array[Finding] = []
  for fd in findings {
    if !(fd.file == file && fd.fn_name == fn_name) {
      kept.push(fd)
    }
  }
  findings.clear()
  for fd in kept {
    findings.push(fd)
  }
}

///|
pub fn run_abstract(
  ast : ModuleAst,
  max_functions : Int32,
  max_steps : Int32,
) -> AbsResult {
  let findings : Array[Finding] = []
  let ranges : Map[String, AbsRange] = Map([])
  let premises : Map[String, AbsCell] = Map([])
  let mut steps = 0
  let mut count = 0
  // The function table, so the EVOLVED VALUE ANALYSIS knows the width and
  // the Option-ness of what a call returns.
  let rets : Map[String, String] = Map([])
  // The premise table is keyed by the bare callee name: a call site does
  // not say which package its callee lives in. Two functions of one module
  // can share a name across packages, and narrowing one of them on the
  // other's call sites would be unsound, so a shared name is never narrowed.
  let name_counts : Map[String, Int32] = Map([])
  for f in ast.all_funcs() {
    rets[f.name] = f.ret_ty
    match name_counts.get(f.name) {
      None => name_counts[f.name] = 1
      Some(n) => name_counts[f.name] = n + 1
    }
  }
  // The GLOBAL REGION is computed once, before the functions are analysed:
  // the top-level bindings are constants of the module, and their abstract
  // values are what a function that reads a global sees.
  let global_cells = eval_globals_abs(
    findings, ranges, rets, premises, ast, max_steps,
  )
  // The TOTAL step budget. `max_steps` bounds ONE function's analysis, and
  // the caller hands this layer the WHOLE module rather than the
  // interpreter's entry-point cap: without a total bound, a module with a
  // hundred thousand functions would cost a hundred thousand times one
  // function. The budget is twenty times the per-function one -- a module far
  // larger than the one this tool is meant to analyse -- and the function
  // count in the result says how far it got, so a truncated analysis is
  // visible in the report rather than silent.
  let total_budget = max_steps * 20
  let analysed : Array[Func] = []
  for f in ast.all_funcs() {
    if count >= max_functions {
      break
    }
    if steps >= total_budget {
      break
    }
    if f.body.length() == 0 {
      continue
    }
    let ctx : AbsContext = {
      fn_name: f.name,
      file: f.file,
      findings,
      ranges,
      globals: global_cells,
      premises,
      steps: 0,
      max_steps,
    }
    let st = AbsState::new()
    // The EVA facts are per FUNCTION: a name that is None in one function
    // says nothing about the same name in another.
    let eva = EvaState::new(rets)
    // The arrays that grow together are a property of the FUNCTION too: the
    // scan that finds them reads the function's statements, not a path
    // through it.
    eva.lockstep = lockstep_pairs(f.body)
    for p in f.params {
      st.env[p.name] = initial_cell(p.ty, p.name)
      record_abs_range(ctx, p.name, st.env[p.name])
      // A parameter of an Option type may be None: that is the null
      // dereference class, and it starts at the parameter.
      let w = eva_width_of_type(p.ty)
      if w != 0 {
        eva.width[p.name] = w
      }
      if eva_type_is_option(p.ty) {
        eva.none[p.name] = true
      }
    }
    ignore(abs_block(ctx, st, eva, f.body))
    steps = steps + ctx.steps
    count = count + 1
    analysed.push(f)
  }
  // THE CALL-SITE PREMISE PASS. The first pass analysed every function on
  // the standalone-entry seed, and recorded what each call site passed. A
  // PRIVATE function whose call sites all agree on a narrower interval is
  // re-analysed on that intersection: the premise its callers enforce is
  // part of the function's reachable inputs, and a claim that only exists
  // for values no caller passes is not a claim about this program.
  //
  // Exported functions are excluded: an outside caller may pass anything.
  // Functions with no call site in this module keep the standalone seed.
  for f in analysed {
    if func_is_exported(ast, f) {
      continue
    }
    // A name shared by two functions of the module (across packages) is
    // never narrowed: the premise table cannot tell the two apart.
    match name_counts.get(f.name) {
      Some(n) => if n > 1 { continue }
      None => continue
    }
    let seeds : Map[String, AbsCell] = Map([])
    let mut has_seed = false
    for i = 0; i < f.params.length(); i = i + 1 {
      let p = f.params[i]
      let key = f.name + "#" + i.to_string()
      match premises.get(key) {
        Some(pc) =>
          match premise_seed(initial_cell(p.ty, p.name), pc) {
            Some(sc) => {
              seeds[key] = sc
              has_seed = true
            }
            None => ()
          }
        None => ()
      }
    }
    if !has_seed {
      continue
    }
    drop_function_findings(findings, f.file, f.name)
    let ctx : AbsContext = {
      fn_name: f.name,
      file: f.file,
      findings,
      ranges,
      globals: global_cells,
      premises,
      steps: 0,
      max_steps,
    }
    let st = AbsState::new()
    let eva = EvaState::new(rets)
    eva.lockstep = lockstep_pairs(f.body)
    for i = 0; i < f.params.length(); i = i + 1 {
      let p = f.params[i]
      let key = f.name + "#" + i.to_string()
      match seeds.get(key) {
        Some(sc) => st.env[p.name] = sc
        None => st.env[p.name] = initial_cell(p.ty, p.name)
      }
      record_abs_range(ctx, p.name, st.env[p.name])
      let w = eva_width_of_type(p.ty)
      if w != 0 {
        eva.width[p.name] = w
      }
      if eva_type_is_option(p.ty) {
        eva.none[p.name] = true
      }
    }
    ignore(abs_block(ctx, st, eva, f.body))
    steps = steps + ctx.steps
  }
  { findings, ranges, functions: count, steps, iterations: 6, }
}
