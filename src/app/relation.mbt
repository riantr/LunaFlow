///|
/// The RELATION between an index and the length of the array it indexes.
///
/// The abstract domain's intervals cannot say "this index is below that
/// array's length". The two intervals are independent of one another -- the
/// index's upper bound and the length's lower bound are two different
/// numbers -- so the comparison of them says the index MAY be past the end
/// even when the code says it cannot be. That is how
///
///     for i in 0..<xs.length() {
///       xs[i]
///     }
///
/// came to be reported as an out-of-bounds access, when the range's own
/// definition says the index is below the length.
///
/// The relation is kept as its OWN fact: the name of the index, and the
/// array it indexes -- written as the array's rendering, so that a chain of
/// fields (`d.params`) is matched as the same thing it is in the source. It
/// is stored in the state's environment under a key that no source name can
/// have, so it travels with the state the way a value does.
///
/// The relation is set in three places, and all three say the same thing --
/// the index is below that array's length:
///
///  - a comparison that says so: `i < xs.length()`;
///  - the FALSE side of a comparison that says the opposite: `if i >=
///    xs.length() { return }` leaves `i < xs.length()` behind;
///  - a RANGE whose end is that length: `for i in 0..<xs.length()`.
///
/// It is dropped when the index is bound again -- the index may be a
/// different number now -- or when the array it names is bound again, and
/// it survives a join only when it holds on BOTH sides.

///|
/// The prefix of the environment key that holds a length bound. A MoonBit
/// name cannot start with `@`, so no source name can collide with it.
const IDXLEN_PREFIX : String = "@idxlen:"

///|
/// The MARGIN of a length bound: how far below the array's length the value
/// is at most.
///
/// The margin is the number of BARS in front of the array's name, and the
/// array is what is left: `||xs` says "at most `len(xs) - 2`".  A bar cannot
/// start a rendered expression -- a name, a parenthesis, a quote -- so the
/// count is unambiguous, and the array's own name may hold bars of its own
/// (a bitwise or renders as `|`).
///
/// MEASURED (2026-12-09): the margin is what makes the relation carry the
/// WHOLE relation and not just its first case.  `n = xs.length()` says
/// `n` is at most `len(xs)` -- margin zero -- and `for i in 0..<n` then says
/// `i` is at most `len(xs) - 1`: the index is below the length, which is the
/// relation the intervals cannot hold.
fn bound_margin(entry : String) -> Int32 {
  let mut n = 0
  let mut rest = entry
  while rest.has_prefix("|") {
    n = n + 1
    rest = rest[1:].to_owned()
  }
  n
}

///|
/// The array a length bound speaks about.
fn bound_array(entry : String) -> String {
  entry[bound_margin(entry):].to_owned()
}

///|
/// The entry of a length bound: the margin's bars and the array's name.
fn bound_entry(margin : Int32, arr : String) -> String {
  let mut out = ""
  let mut n = 0
  while n < margin {
    out = out + "|"
    n = n + 1
  }
  out + arr
}

///|
/// Record that `index_name` is at most `margin` elements below the length of
/// the array `base`.
///
/// An index can be below SEVERAL lengths at once, and the relation keeps all
/// of them: `for i in 0..<xs.length()` says the index is below `xs`'s
/// length, and a guard `if i >= other.length() { continue }` says it is
/// below `other`'s length too. Keeping only one of them made the other
/// disappear -- and an index that is provably inside the array it indexes was
/// then reported as an offset that untrusted input chose.
///
/// A margin of ONE is the relation the interval domain cannot hold -- "this
/// index is below that array's length" -- and a larger margin is the same
/// relation, tighter.  The TIGHTEST margin is the one that is kept: a value
/// that is at most `len(xs) - 2` is also at most `len(xs) - 1`.
fn record_length_bound(
  st : AbsState,
  index_name : String,
  base : String,
  margin : Int32,
) -> Unit {
  if margin < 0 {
    return
  }
  let key = IDXLEN_PREFIX + index_name
  let xs : Array[String] = []
  // The TIGHTEST margin is the one that is kept: the margin this call
  // states, or a bigger one that the entries already recorded for this
  // array.  Starting from the margin and taking the bigger of the two is
  // the same value as starting from none and taking the bigger of the
  // three -- and it says so in one place.
  let mut tightest = margin
  match st.env.get(key) {
    Some(cell) =>
      match cell.v {
        AStr(old) =>
          for x in old {
            if bound_array(x) == base {
              let m = bound_margin(x)
              if m > tightest {
                tightest = m
              }
            } else {
              xs.push(x)
            }
          }
        _ => ()
      }
    None => ()
  }
  xs.push(bound_entry(tightest, base))
  st.env[key] = AbsCell::new(AStr(xs), [])
}

///|
/// The arrays whose length bounds this index.
///
/// It is a LIST and not a single one: the index may be below more than one
/// length, and the relation has to be able to say so.
fn length_bounds_of(st : AbsState, index_name : String) -> Array[String] {
  match st.env.get(IDXLEN_PREFIX + index_name) {
    Some(cell) =>
      match cell.v {
        AStr(xs) => xs.copy()
        _ => []
      }
    None => []
  }
}

///|
/// Drop every length bound that mentions `name`.
///
/// `name` may be the INDEX -- the index may be a different number now -- or
/// the ARRAY, when the array is a plain name: the array may be a different
/// array now, and the length that bounded the index is not its length any
/// more. A chain of fields (`d.params`) names a parameter or a field, and
/// neither can be rebound, so it needs no invalidation.
///
/// An index may be below several lengths, so dropping one of them leaves the
/// others in place: the bound is dropped only when NOTHING is left.
fn drop_length_bounds(st : AbsState, name : String) -> Unit {
  for pair in st.env.to_array() {
    let key = pair.0
    if key.has_prefix(IDXLEN_PREFIX) {
      if key == IDXLEN_PREFIX + name {
        ignore(st.env.remove(key))
      } else {
        match pair.1.v {
          AStr(xs) => {
            let kept : Array[String] = []
            let mut dropped = false
            for x in xs {
              if bound_array(x) == name {
                dropped = true
              } else {
                kept.push(x)
              }
            }
            if dropped {
              if kept.length() == 0 {
                ignore(st.env.remove(key))
              } else {
                st.env[key] = AbsCell::new(AStr(kept), [])
              }
            }
          }
          _ => ()
        }
      }
    }
  }
}

///|
/// Keep only the length bounds that hold after a join.
///
/// A relation that holds on one side of a branch and not on the other does
/// not hold after the branch: the code after it may be reached either way.
///
/// There is one case where it holds anyway, and it is the case a LOOP makes.
/// The index keeps the value it had before the loop when the loop never ran,
/// so the relation holds after the loop when that value is below the length
/// as well -- and a NEGATIVE index is below every length, because a length
/// is never negative.
///
/// MEASURED (2026-11-20): without this rule the relation was lost at the
/// loop's join, and the index it spoke about could not be shown to be inside
/// the array it indexes -- which is how a whole family of false positives
/// survived: the array the index was below was not the array it indexed, and
/// the equality between the two was not known either.
fn prune_length_bounds(out : AbsState, a : AbsState, b : AbsState) -> Unit {
  for pair in out.env.to_array() {
    let key = pair.0
    if key.has_prefix(IDXLEN_PREFIX) {
      let xs = match a.env.get(key) {
        Some(x) =>
          match x.v {
            AStr(p) => p
            _ => []
          }
        None => []
      }
      let ys = match b.env.get(key) {
        Some(x) =>
          match x.v {
            AStr(q) => q
            _ => []
          }
        None => []
      }
      let kept : Array[String] = []
      for x in xs {
        // The bound that survives a join is the TIGHTER of the two: a value
        // that is at most `len(arr) - 2` on one side and at most
        // `len(arr) - 1` on the other is at most `len(arr) - 1` after the
        // join, and not at most `len(arr) - 2` -- the join may have taken
        // the looser side.
        let arr = bound_array(x)
        let mx = bound_margin(x)
        for y in ys {
          if bound_array(y) == arr {
            let my = bound_margin(y)
            let m = if mx < my { mx } else { my }
            let entry = bound_entry(m, arr)
            if !kept.contains(entry) {
              kept.push(entry)
            }
            break
          }
        }
      }
      // The side that does not carry the relation may still carry a value
      // that is below the length. This is only worth looking for when the
      // INTERSECTION dropped something -- and looking for it costs a walk of
      // the state, so the common case must not pay for it.
      if kept.length() == 0 && (xs.length() > 0 || ys.length() > 0) {
        let index = index_name_of_key(out, key)
        if index != "" {
          for x in xs {
            let arr = bound_array(x)
            if !kept.contains(bound_entry(1, arr)) &&
              index_below_length(b, index, arr) {
              kept.push(bound_entry(1, arr))
            }
          }
          for y in ys {
            let arr = bound_array(y)
            if !kept.contains(bound_entry(1, arr)) &&
              index_below_length(a, index, arr) {
              kept.push(bound_entry(1, arr))
            }
          }
        }
      }
      if kept.length() == 0 {
        ignore(out.env.remove(key))
      } else {
        out.env[key] = AbsCell::new(AStr(kept), [])
      }
    }
  }
}

///|
/// The index a length bound speaks about.
///
/// The relation is keyed by the index's name, and every index it speaks
/// about is a NAME IN THE STATE -- the index is a variable, and a variable
/// is bound. So the name is found by looking for the one whose key is this
/// one, which needs no string surgery.
fn index_name_of_key(st : AbsState, key : String) -> String {
  for pair in st.env.to_array() {
    let name = pair.0
    if !name.has_prefix("@") && IDXLEN_PREFIX + name == key {
      return name
    }
  }
  ""
}

///|
/// Is the index named `index` PROVABLY below the length of the array
/// `array`?
///
/// The array's length is an interval, and only its lower bound is a promise:
/// the index is below the length when the index's upper bound is below that
/// lower bound. A negative index is below every length.
fn index_below_length(st : AbsState, index : String, array : String) -> Bool {
  match st.env.get(index) {
    Some(cell) =>
      match cell.v {
        AInt(_, hi) =>
          match st.env.get(array) {
            Some(acell) =>
              match acell.v {
                AArr(lo, _, _) => hi < lo
                _ => false
              }
            None => false
          }
        _ => false
      }
    None => false
  }
}

///|
/// Is this index PROVABLY inside the array it indexes?
///
/// The relation says the index is below the array's length. That is half of
/// what is needed: the index must also not be negative, because a negative
/// index is out of bounds on the other side.
///
/// The array the index is below does not have to be THE array it indexes: two
/// arrays that grow together have the same length, so a bound below one of
/// them is a bound below the other.
fn index_is_bounded_by(
  st : AbsState,
  base : Expr,
  idx : Expr,
  index_lo : Int32,
) -> Bool {
  if index_lo < 0 {
    return false
  }
  match idx.kind {
    EName(i) => index_below(st, i, base.render())
    // `i - k` is below a length when `i` is: it is SMALLER than `i`. The
    // relation names the index, and `i - k` is not a name, so the name has to
    // be found inside the expression.
    EBin(OpSub, lhs, rhs) =>
      match rhs.kind {
        EInt(k) =>
          if k >= 0 {
            match lhs.kind {
              EName(i) => index_below(st, i, base.render())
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
/// Is the index named `i` provably below the length of the array `base`?
///
/// The array the index is below does not have to be THE array it indexes: two
/// arrays that grow together have the same length, so a bound below one of
/// them is a bound below the other.
fn index_below(st : AbsState, i : String, base : String) -> Bool {
  for b in length_bounds_of(st, i) {
    // A margin of ZERO says the value is at most the length -- which is NOT
    // below it: an index AT the length is out of bounds.
    if bound_margin(b) < 1 {
      continue
    }
    let arr = bound_array(b)
    if arr == base {
      return true
    }
    // The array `b` and the array being indexed have the SAME LENGTH, so an
    // index below `b` is below the array being indexed too.
    for p in length_eq_of(st, arr) {
      if p == base {
        return true
      }
    }
  }
  false
}

///|
/// No bounds at all.
///
/// The empty array is a LITERAL in a place where the type cannot be read
/// off the context -- the arm of a match whose other arms are expressions --
/// and the toolchain reports the ambiguity at the PATTERN, which sends the
/// reader looking for a missing constructor instead of at the empty list.
/// A function that says what it returns has no such trouble.
fn no_bounds() -> Array[String] {
  []
}

///|
/// The bounds of a value that is `k` elements SMALLER than the one it came
/// from: the margin grows by `k`.
fn rel_shifted(xs : Array[String], k : Int32) -> Array[String] {
  let out : Array[String] = []
  for x in xs {
    out.push(bound_entry(bound_margin(x) + k, bound_array(x)))
  }
  out
}

///|
/// The bounds of a value that is `k` elements LARGER than the one it came
/// from: the margin shrinks by `k`, and a margin that would go below zero
/// says nothing -- the value may be past the end.
fn rel_unshifted(xs : Array[String], k : Int32) -> Array[String] {
  let out : Array[String] = []
  for x in xs {
    let m = bound_margin(x)
    if m >= k {
      out.push(bound_entry(m - k, bound_array(x)))
    }
  }
  out
}

///|
/// Relate a newly bound array to the array it grows together with.
///
/// The relation is only established when the two lengths are KNOWN and EQUAL:
/// the partner's length must be an exact value, and the same one. A partner
/// whose length the analyzer only knows as a range -- a parameter, say -- is
/// not a partner, because the two arrays need not have started the same
/// length.
///
/// MEASURED (2026-11-20): without this relation the layer filed eight false
/// positives on this repository's own `family_count_table`, and could not
/// tell that shape from the same code with one of the two pushes removed.
fn relate_lockstep(
  eva : EvaState,
  st : AbsState,
  name : String,
  v : AbsVal,
) -> Unit {
  match v {
    AArr(l, h, _) =>
      if l == h {
        match eva.lockstep.get(name) {
          Some(partner) =>
            match st.env.get(partner) {
              Some(cell) =>
                match cell.v {
                  AArr(pl, ph, _) =>
                    if pl == l && ph == h {
                      record_length_eq(st, name, partner)
                      record_length_eq(st, partner, name)
                    }
                  _ => ()
                }
              None => ()
            }
          None => ()
        }
      }
    _ => ()
  }
}

///|
/// The prefix of the environment key that holds a length EQUALITY. A MoonBit
/// name cannot start with `@`, so no source name can collide with it.
const LENEQ_PREFIX : String = "@leneq:"

///|
/// Record that two arrays have the SAME LENGTH.
///
/// It is the relation between two ARRAYS, and it is what lets a bound below
/// one array's length be used for the other: an index into `counts` that is
/// below `codes`'s length is below `counts`'s length too, when the two arrays
/// grow together.
fn record_length_eq(st : AbsState, a : String, b : String) -> Unit {
  let key = LENEQ_PREFIX + a
  let xs : Array[String] = []
  match st.env.get(key) {
    Some(cell) =>
      match cell.v {
        AStr(old) =>
          for x in old {
            if x != b {
              xs.push(x)
            }
          }
        _ => ()
      }
    None => ()
  }
  xs.push(b)
  st.env[key] = AbsCell::new(AStr(xs), [])
}

///|
/// The arrays whose length is the same as this one's.
fn length_eq_of(st : AbsState, name : String) -> Array[String] {
  match st.env.get(LENEQ_PREFIX + name) {
    Some(cell) =>
      match cell.v {
        AStr(xs) => xs.copy()
        _ => []
      }
    None => []
  }
}

///|
/// Drop every length equality that mentions `name`.
///
/// The name may be bound to a different array now, and then its length is
/// not the length it had.
fn drop_length_eq(st : AbsState, name : String) -> Unit {
  for pair in st.env.to_array() {
    let key = pair.0
    if key.has_prefix(LENEQ_PREFIX) {
      if key == LENEQ_PREFIX + name {
        ignore(st.env.remove(key))
      } else {
        match pair.1.v {
          AStr(xs) => {
            let kept : Array[String] = []
            let mut dropped = false
            for x in xs {
              if x == name {
                dropped = true
              } else {
                kept.push(x)
              }
            }
            if dropped {
              if kept.length() == 0 {
                ignore(st.env.remove(key))
              } else {
                st.env[key] = AbsCell::new(AStr(kept), [])
              }
            }
          }
          _ => ()
        }
      }
    }
  }
}

///|
/// Keep only the length equalities that hold on BOTH sides of a join.
///
/// A relation that holds on one side of a branch and not on the other does
/// not hold after the branch: the code after it may be reached either way.
fn prune_length_eq(out : AbsState, a : AbsState, b : AbsState) -> Unit {
  for pair in out.env.to_array() {
    let key = pair.0
    if key.has_prefix(LENEQ_PREFIX) {
      let xs = match a.env.get(key) {
        Some(x) =>
          match x.v {
            AStr(p) => p
            _ => []
          }
        None => []
      }
      let ys = match b.env.get(key) {
        Some(x) =>
          match x.v {
            AStr(q) => q
            _ => []
          }
        None => []
      }
      let kept : Array[String] = []
      for x in xs {
        if ys.contains(x) && !kept.contains(x) {
          kept.push(x)
        }
      }
      if kept.length() == 0 {
        ignore(out.env.remove(key))
      } else {
        out.env[key] = AbsCell::new(AStr(kept), [])
      }
    }
  }
}

///|
/// THE PRODUCT RELATION: `let n_rows = p * num_nodes` says the bound is a
/// product of plain names, and the names are what a divisor may be.
///
/// The interval domain loses the CORRELATION between a loop's bound and the
/// divisor inside its body.  Measured on `moonbit_causalnex` (2026-12-15):
///
///     let n_rows = p * num_nodes
///     for i in 0..<n_rows { let lag = i / num_nodes ... }
///     let d2 = d * d
///     for i = 0; i < d2; i = i + 1 { out.set(i / d, i % d, ...) }
///
/// In both the loop body is entered ONLY when the bound is positive -- the
/// loop starts at a non-negative value and runs while the counter is below
/// the bound -- and a positive product of integers has NO zero factor (if a
/// factor were zero the product would be exactly zero, even under wrapping).
/// The interval of `num_nodes` is still widened to contain zero, so the
/// division rule fires on a divisor that cannot be zero where it runs.
///
/// `@prod:<name>` holds the factor names.  It is stored in the state's
/// environment under a key no source name can have, and it is invalidated
/// when the name, or any factor, is bound again.
const PROD_PREFIX : String = "@prod:"

///|
/// THE NON-ZERO FACT: `@nonzero:<name>` holds the names the fact depends on.
/// It is recorded inside a loop body for the bound (and the bound's factors)
/// and dropped when any of those names is assigned.
const NONZERO_PREFIX : String = "@nonzero:"

///|
/// The plain-name factors of a product expression, or an empty list when the
/// expression is not a product of names.  `d * d` gives `["d", "d"]`.
fn prod_factors_of_expr(e : Expr) -> Array[String] {
  let out : Array[String] = []
  collect_prod_factors(e, out)
  out
}

///|
fn collect_prod_factors(e : Expr, out : Array[String]) -> Unit {
  match e.kind {
    EName(n) => out.push(n)
    EBin(OpMul, a, b) => {
      collect_prod_factors(a, out)
      collect_prod_factors(b, out)
    }
    _ => ()
  }
}

///|
/// Whether every leaf of the expression is a plain name -- a sum or a call
/// is not a product of names and must contribute no factors.
fn prod_is_pure_names(e : Expr) -> Bool {
  match e.kind {
    EName(_) => true
    EBin(OpMul, a, b) => prod_is_pure_names(a) && prod_is_pure_names(b)
    _ => false
  }
}

///|
/// Record that `name` was bound to a product of plain names.
fn record_product_fact(st : AbsState, name : String, e : Expr) -> Unit {
  match e.kind {
    EBin(OpMul, _, _) =>
      if prod_is_pure_names(e) {
        let fs = prod_factors_of_expr(e)
        if fs.length() > 0 {
          st.env[PROD_PREFIX + name] = AbsCell::new(AStr(fs), [])
        }
      }
    _ => ()
  }
}

///|
/// Drop every product and non-zero fact that mentions `name`: the name may
/// hold a different number now.
fn drop_product_facts(st : AbsState, name : String) -> Unit {
  for pair in st.env.to_array() {
    let key = pair.0
    if key.has_prefix(PROD_PREFIX) {
      if key == PROD_PREFIX + name {
        ignore(st.env.remove(key))
      } else {
        match pair.1.v {
          AStr(fs) => if fs.contains(name) { ignore(st.env.remove(key)) }
          _ => ()
        }
      }
    } else if key.has_prefix(NONZERO_PREFIX) {
      if key == NONZERO_PREFIX + name {
        ignore(st.env.remove(key))
      } else {
        match pair.1.v {
          AStr(deps) => if deps.contains(name) { ignore(st.env.remove(key)) }
          _ => ()
        }
      }
    }
  }
}

///|
/// Keep only the product and non-zero facts that hold on BOTH sides of a
/// join.  A fact recorded inside a loop body is not true after the loop,
/// which may run zero times -- the join is what takes it back out.
fn prune_product_facts(out : AbsState, a : AbsState, b : AbsState) -> Unit {
  for pair in out.env.to_array() {
    let key = pair.0
    if key.has_prefix(PROD_PREFIX) || key.has_prefix(NONZERO_PREFIX) {
      let keep = match (a.env.get(key), b.env.get(key)) {
        (Some(ca), Some(cb)) =>
          match (ca.v, cb.v) {
            (AStr(xs), AStr(ys)) => xs == ys
            _ => false
          }
        _ => false
      }
      if !keep {
        ignore(out.env.remove(key))
      }
    }
  }
}

///|
/// Record that `name` is non-zero while any of `deps` keeps the value it
/// has now.
fn record_nonzero(st : AbsState, name : String, deps : Array[String]) -> Unit {
  st.env[NONZERO_PREFIX + name] = AbsCell::new(AStr(deps), [])
}

///|
/// Is `name` known to be non-zero in this state?
fn is_known_nonzero(st : AbsState, name : String) -> Bool {
  match st.env.get(NONZERO_PREFIX + name) {
    Some(_) => true
    None => false
  }
}

///|
/// THE LOOP-BOUND NON-ZERO FACTS, for `for i in start..<bound`.
///
/// The body of a range loop runs only while `start <= i < bound`.  When the
/// start is provably non-negative, the body is therefore entered only when
/// `bound > 0`.  That makes the bound -- and every plain-name factor of a
/// product the bound was bound to -- non-zero on every iteration.
///
/// The binders are part of what the fact depends on: they are rebound each
/// iteration, so a fact recorded in the body is dropped when one is.
fn inject_range_nonzero(
  st : AbsState,
  start_cell : AbsCell,
  end_e : Expr,
  binders : Array[String],
) -> Unit {
  let start_nonneg = match start_cell.v {
    AInt(sl, _) => sl >= 0
    _ => false
  }
  if !start_nonneg {
    return
  }
  let mut bound_name = ""
  let factors : Array[String] = []
  match end_e.kind {
    EName(n) => {
      bound_name = n
      match st.env.get(PROD_PREFIX + n) {
        Some(cell) =>
          match cell.v {
            AStr(fs) =>
              for f in fs {
                factors.push(f)
              }
            _ => ()
          }
        None => ()
      }
    }
    _ =>
      if prod_is_pure_names(end_e) {
        for f in prod_factors_of_expr(end_e) {
          factors.push(f)
        }
      }
  }
  let deps : Array[String] = []
  for n in binders {
    deps.push(n)
  }
  if bound_name != "" {
    deps.push(bound_name)
    record_nonzero(st, bound_name, deps)
  }
  for f in factors {
    let df : Array[String] = []
    for d in deps {
      df.push(d)
    }
    if !df.contains(f) {
      df.push(f)
    }
    record_nonzero(st, f, df)
  }
}

///|
/// Whether a `for` loop's update step (`i = i + k` or `i += k`, k a positive
/// literal) is an INCREASE of the binder.  The parser leaves the update as
/// an unmodelled expression carrying its text, so the text is what is read.
fn for_step_increases(name : String, step : Expr) -> Bool {
  match step.kind {
    EUnknown(txt) => {
      let t = txt.trim()
      let eq = name + " = "
      let pluseq = name + " += "
      if t.has_prefix(eq) {
        step_rhs_adds_binder(name, t[eq.length():].trim().to_owned())
      } else if t.has_prefix(pluseq) {
        is_positive_int_literal(t[pluseq.length():].to_owned())
      } else {
        false
      }
    }
    _ => false
  }
}

///|
/// The right-hand side of `i = <rhs>`: `i + k` or `(i + k)` -- the parser
/// renders a binary expression inside its own parentheses.
fn step_rhs_adds_binder(name : String, rhs : String) -> Bool {
  let s = if rhs.has_prefix("(") && rhs.has_suffix(")") {
    rhs[1:rhs.length() - 1].trim().to_owned()
  } else {
    rhs
  }
  let prefix = name + " + "
  s.has_prefix(prefix) &&
  is_positive_int_literal(s[prefix.length():].to_owned())
}

///|
/// Is the text a decimal integer literal greater than zero?
fn is_positive_int_literal(t : String) -> Bool {
  let s = t.trim()
  if s.length() == 0 {
    return false
  }
  let mut i = 0
  let mut nonzero = false
  while i < s.length() {
    let c = s.get_char(i).unwrap_or(' ')
    if c < '0' || c > '9' {
      return false
    }
    if c != '0' {
      nonzero = true
    }
    i = i + 1
  }
  nonzero
}

///|
/// THE LOOP-BOUND NON-ZERO FACTS for a C-style `for i = 0; i < bound; i = i + 1`:
/// the same reasoning as `inject_range_nonzero`, with the initial value and
/// the update step as the extra premises.  The body is entered only when
/// `i < bound` and `i` starts non-negative and only increases -- so `bound`
/// is positive on every iteration.
fn inject_for_nonzero(
  st : AbsState,
  binder : String,
  init_cell : AbsCell,
  cond : Expr,
  step : Expr,
) -> Unit {
  if !for_step_increases(binder, step) {
    return
  }
  match cond.kind {
    EBin(OpLt, lhs, rhs) =>
      match lhs.kind {
        EName(n) =>
          if n == binder {
            let bs : Array[String] = [binder]
            inject_range_nonzero(st, init_cell, rhs, bs)
          }
        _ => ()
      }
    _ => ()
  }
}
