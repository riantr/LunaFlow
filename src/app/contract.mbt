///|
pub struct Contract {
  requires : Array[Expr]
  ensures : Array[Expr]
  invariants : Array[Expr]
  assigns : Array[String]
  raw : Array[String]
  errors : Array[String]
}

///|
pub fn Contract::empty() -> Contract {
  {
    requires: [],
    ensures: [],
    invariants: [],
    assigns: [],
    raw: [],
    errors: [],
  }
}

///|
pub fn Contract::has_spec(self : Contract) -> Bool {
  // Annotations are cumulative: a function specified only by `//@ invariant`
  // still has a contract (the invariant is an assumption, design §4.3). Before
  // this, invariant-only functions were skipped entirely and produced no VC.
  self.requires.length() > 0 ||
  self.ensures.length() > 0 ||
  self.invariants.length() > 0
}

///|
fn clause_text(line : String) -> String {
  let t = line.trim().to_owned()
  if t.has_prefix("requires") {
    t[8:].to_owned().trim().to_owned()
  } else if t.has_prefix("ensures") {
    t[7:].to_owned().trim().to_owned()
  } else if t.has_prefix("invariant") {
    t[9:].to_owned().trim().to_owned()
  } else if t.has_prefix("assigns") {
    t[7:].to_owned().trim().to_owned()
  } else {
    t
  }
}

///|
fn normalize_spec_text(text : String) -> String {
  text
  .replace_all(old="\\result", new="__result")
  .replace_all(old="\\nothing", new="__nothing")
  .replace_all(old="\\old", new="__old")
  .to_string()
}

///|
pub fn parse_spec_expr(text : String, file : String, line : Int32) -> Expr? {
  let t = normalize_spec_text(text)
  if t.trim().length() == 0 {
    return None
  }
  // The clause is ONE line of the file, so the tokens have to carry that line.
  // Lexing the clause text on its own put every token on line 1, and the
  // expression then claimed to be on line 1 of the file.
  let toks = lex_at(t, line)
  let p = P::new(file, toks)
  let e = parse_expr(p, 0)
  match e.kind {
    EUnknown(_) => None
    _ => Some(e)
  }
}

///|
pub fn parse_contract(
  raw : Array[String],
  file : String,
  line : Int32,
) -> Contract {
  let lines : Array[Int32] = []
  let mut i = 0
  while i < raw.length() {
    lines.push(line)
    i = i + 1
  }
  parse_contract_at(raw, file, lines)
}

///|
/// Parse the contract clauses, each with the source line it was written on.
///
/// The clauses of one contract are not all on the same line: a `//@` comment
/// can carry several of them, and a contract can spread over several `//@`
/// comments. Giving every clause the line of the function that follows it put
/// the whole contract on the wrong line, so a reader who followed the pointer
/// landed on the function instead of on the clause.
fn parse_contract_at(
  raw : Array[String],
  file : String,
  lines : Array[Int32],
) -> Contract {
  let c = Contract::empty()
  let mut idx = 0
  for item in raw {
    let item_line = match lines.get(idx) {
      Some(l) => l
      None => 0
    }
    c.raw.push(item)
    for clause in item.split(";") {
      let t = clause.trim().to_owned()
      if t.length() == 0 {
        continue
      }
      let body = clause_text(t)
      if t.has_prefix("requires") {
        match parse_spec_expr(body, file, item_line) {
          Some(e) => c.requires.push(e)
          None => c.errors.push("bad requires: " + body)
        }
      } else if t.has_prefix("ensures") {
        match parse_spec_expr(body, file, item_line) {
          Some(e) => c.ensures.push(e)
          None => c.errors.push("bad ensures: " + body)
        }
      } else if t.has_prefix("invariant") {
        match parse_spec_expr(body, file, item_line) {
          Some(e) => c.invariants.push(e)
          None => c.errors.push("bad invariant: " + body)
        }
      } else if t.has_prefix("assigns") {
        for name in split_commas(body) {
          // `\nothing` is the documented spelling; the normalized form is
          // `__nothing`. Both must be accepted, or `assigns \nothing` records a
          // bogus target named "\nothing".
          if name != "__nothing" && name != "\\nothing" && name != "" {
            c.assigns.push(name)
          }
        }
      } else {
        c.errors.push("unsupported contract clause: " + t)
      }
    }
    idx = idx + 1
  }
  c
}

///|
pub fn contract_above(
  text : String,
  file : String,
  start_line : Int32,
) -> Contract {
  let lines = split_lines(text)
  let mut k = start_line - 2
  let mut earliest = start_line - 1
  // The index is bounded at BOTH ends, like the loop below it.  The lower
  // bound was there; the upper one was not, and `start_line` is a PARAMETER
  // of a PUBLISHED function, so a caller could name a line past the end of
  // the text and this loop would read past the end of `lines`.  The
  // self-scan reported it as `TAINT-INDEX` here, twice: the index is
  // determined by `start_line`, which is untrusted input.
  while k >= 0 && k < lines.length() {
    let t = lines[k].trim().to_owned()
    if t.has_prefix("//@") {
      earliest = k
      k = k - 1
    } else if t.has_prefix("///") || t.length() == 0 {
      k = k - 1
    } else {
      break
    }
  }
  let raw : Array[String] = []
  let raw_lines : Array[Int32] = []
  let mut j = earliest
  while j <= start_line - 2 && j < lines.length() {
    let t = lines[j].trim().to_owned()
    if t.has_prefix("//@") {
      raw.push(t[3:].to_owned().trim().to_owned())
      // `lines` is 0-based, so the source line of this clause is j + 1.
      raw_lines.push(j + 1)
    }
    j = j + 1
  }
  parse_contract_at(raw, file, raw_lines)
}

///|
#derive(Eq)
pub(all) enum VCStatus {
  VCProved
  VCFailed
  VCUnknown
}

///|
pub extend VCStatus with Eq::{not_equal, equal}

///|
pub fn VCStatus::code(self : VCStatus) -> String {
  match self {
    VCProved => "proved"
    VCFailed => "failed"
    VCUnknown => "unknown"
  }
}

///|
pub struct VC {
  fn_name : String
  kind : String
  file : String
  line : Int32
  goal : String
  status : VCStatus
  detail : String
}

///|
pub struct ProofResult {
  vcs : Array[VC]
  mut functions_checked : Int32
  mut functions_with_contract : Int32
  spec_gaps : Array[String]
}

///|
pub fn ProofResult::new() -> ProofResult {
  { vcs: [], functions_checked: 0, functions_with_contract: 0, spec_gaps: [], }
}

///|
fn prove_expr(
  goal : Expr,
  facts : Array[Expr],
  lo : Map[String, Double],
  hi : Map[String, Double],
) -> Tri {
  match goal.kind {
    EBin(OpAnd, a, b) => {
      let x = prove_expr(a, facts, lo, hi)
      let y = prove_expr(b, facts, lo, hi)
      match (x, y) {
        (TriFalse, _) | (_, TriFalse) => TriFalse
        (TriTrue, TriTrue) => TriTrue
        _ => TriUnknown
      }
    }
    EBin(OpOr, a, b) => {
      let x = prove_expr(a, facts, lo, hi)
      let y = prove_expr(b, facts, lo, hi)
      match (x, y) {
        (TriTrue, _) | (_, TriTrue) => TriTrue
        (TriFalse, TriFalse) => TriFalse
        _ => TriUnknown
      }
    }
    _ => {
      let goal_text = goal.render()
      for f in facts {
        if f.render() == goal_text {
          return TriTrue
        }
      }
      eval_tri(goal, lo, hi)
    }
  }
}

///|
fn prove_from_facts(goal : Expr, facts : Array[Expr]) -> (VCStatus, String) {
  let lo : Map[String, Double] = Map([])
  let hi : Map[String, Double] = Map([])
  for f in facts {
    absorb_fact(f, lo, hi)
  }
  match prove_expr(goal, facts, lo, hi) {
    TriTrue => (VCProved, "entailed by preconditions or interval arithmetic")
    TriFalse => (VCFailed, "preconditions or intervals refute the goal")
    TriUnknown => (VCUnknown, "insufficient facts for a decision")
  }
}

///|
fn lit_value(e : Expr) -> Double? {
  match e.kind {
    EInt(n) => Some(n.to_double())
    EDouble(d) => Some(d)
    _ => None
  }
}

///|
fn key_of(e : Expr) -> String? {
  match e.kind {
    EName(n) => Some(n)
    EMethod(a, "length", args) =>
      if args.length() == 0 {
        match a.kind {
          EName(n) => Some(n + ".len")
          _ => None
        }
      } else {
        None
      }
    _ => None
  }
}

///|
fn bound_lo(lo : Map[String, Double], key : String, v : Double) -> Unit {
  match lo.get(key) {
    Some(cur) => if v > cur { lo[key] = v }
    None => lo[key] = v
  }
}

///|
fn bound_hi(hi : Map[String, Double], key : String, v : Double) -> Unit {
  match hi.get(key) {
    Some(cur) => if v < cur { hi[key] = v }
    None => hi[key] = v
  }
}

///|
fn absorb_fact(
  f : Expr,
  lo : Map[String, Double],
  hi : Map[String, Double],
) -> Unit {
  match f.kind {
    EBin(OpAnd, a, b) => {
      absorb_fact(a, lo, hi)
      absorb_fact(b, lo, hi)
    }
    EBin(op, a, b) =>
      match (key_of(a), lit_value(b)) {
        (Some(k), Some(v)) =>
          match op {
            OpGe => bound_lo(lo, k, v)
            OpGt => bound_lo(lo, k, v + 1.0)
            OpLe => bound_hi(hi, k, v)
            OpLt => bound_hi(hi, k, v - 1.0)
            OpEq => {
              bound_lo(lo, k, v)
              bound_hi(hi, k, v)
            }
            _ => ()
          }
        _ =>
          match (lit_value(a), key_of(b)) {
            (Some(v), Some(k)) =>
              match op {
                OpLe => bound_lo(lo, k, v)
                OpLt => bound_lo(lo, k, v + 1.0)
                OpGe => bound_hi(hi, k, v)
                OpGt => bound_hi(hi, k, v - 1.0)
                _ => ()
              }
            _ => ()
          }
      }
    _ => ()
  }
}

///|
pub(all) enum Tri {
  TriTrue
  TriFalse
  TriUnknown
}

///|
fn interval_of(
  e : Expr,
  lo : Map[String, Double],
  hi : Map[String, Double],
) -> (Double, Double)? {
  match e.kind {
    EInt(n) => Some((n.to_double(), n.to_double()))
    EDouble(d) => Some((d, d))
    EName(n) =>
      Some(
        (lo.get(n).unwrap_or(-1000000000.0), hi.get(n).unwrap_or(1000000000.0)),
      )
    EMethod(a, "length", args) =>
      if args.length() == 0 {
        match a.kind {
          EName(n) =>
            Some(
              (
                lo.get(n + ".len").unwrap_or(-1000000000.0),
                hi.get(n + ".len").unwrap_or(1000000000.0),
              ),
            )
          _ => None
        }
      } else {
        None
      }
    EBin(op, a, b) =>
      match (interval_of(a, lo, hi), interval_of(b, lo, hi)) {
        (Some((al, ah)), Some((bl, bh))) =>
          match op {
            OpAdd => Some((al + bl, ah + bh))
            OpSub => Some((al - bh, ah - bl))
            OpMul =>
              Some(
                (
                  min4(al * bl, al * bh, ah * bl, ah * bh),
                  max4(al * bl, al * bh, ah * bl, ah * bh),
                ),
              )
            OpDiv =>
              if bl <= 0.0 && bh >= 0.0 {
                None
              } else {
                Some(
                  (
                    min4(al / bl, al / bh, ah / bl, ah / bh),
                    max4(al / bl, al / bh, ah / bl, ah / bh),
                  ),
                )
              }
            OpMod =>
              Some(
                (
                  0.0,
                  if ah.abs() > bh.abs() {
                    ah.abs() - 1.0
                  } else {
                    bh.abs() - 1.0
                  },
                ),
              )
            _ => None
          }
        _ => None
      }
    EUn(UnNeg, a) =>
      match interval_of(a, lo, hi) {
        Some((l, h)) => Some((-h, -l))
        None => None
      }
    _ => None
  }
}

///|
fn min4(a : Double, b : Double, c : Double, d : Double) -> Double {
  let m1 = if a < b { a } else { b }
  let m2 = if c < d { c } else { d }
  if m1 < m2 {
    m1
  } else {
    m2
  }
}

///|
fn max4(a : Double, b : Double, c : Double, d : Double) -> Double {
  let m1 = if a > b { a } else { b }
  let m2 = if c > d { c } else { d }
  if m1 > m2 {
    m1
  } else {
    m2
  }
}

///|
fn eval_tri(
  e : Expr,
  lo : Map[String, Double],
  hi : Map[String, Double],
) -> Tri {
  match e.kind {
    EBool(b) => if b { TriTrue } else { TriFalse }
    EBin(OpAnd, a, b) => {
      let x = eval_tri(a, lo, hi)
      let y = eval_tri(b, lo, hi)
      match (x, y) {
        (TriFalse, _) | (_, TriFalse) => TriFalse
        (TriTrue, TriTrue) => TriTrue
        _ => TriUnknown
      }
    }
    EBin(OpOr, a, b) => {
      let x = eval_tri(a, lo, hi)
      let y = eval_tri(b, lo, hi)
      match (x, y) {
        (TriTrue, _) | (_, TriTrue) => TriTrue
        (TriFalse, TriFalse) => TriFalse
        _ => TriUnknown
      }
    }
    EUn(UnNot, a) =>
      match eval_tri(a, lo, hi) {
        TriTrue => TriFalse
        TriFalse => TriTrue
        TriUnknown => TriUnknown
      }
    EBin(op, a, b) =>
      match op {
        OpLt | OpLe | OpGt | OpGe | OpEq | OpNe =>
          match (interval_of(a, lo, hi), interval_of(b, lo, hi)) {
            (Some((al, ah)), Some((bl, bh))) =>
              match op {
                OpLt =>
                  if ah < bl {
                    TriTrue
                  } else if al >= bh {
                    TriFalse
                  } else {
                    TriUnknown
                  }
                OpLe =>
                  if ah <= bl {
                    TriTrue
                  } else if al > bh {
                    TriFalse
                  } else {
                    TriUnknown
                  }
                OpGt =>
                  if al > bh {
                    TriTrue
                  } else if ah <= bl {
                    TriFalse
                  } else {
                    TriUnknown
                  }
                OpGe =>
                  if al >= bh {
                    TriTrue
                  } else if ah < bl {
                    TriFalse
                  } else {
                    TriUnknown
                  }
                OpEq =>
                  if al == ah && bl == bh && al == bl {
                    TriTrue
                  } else if ah < bl || bh < al {
                    TriFalse
                  } else {
                    TriUnknown
                  }
                OpNe =>
                  if ah < bl || bh < al {
                    TriTrue
                  } else if al == ah && bl == bh && al == bl {
                    TriFalse
                  } else {
                    TriUnknown
                  }
                _ => TriUnknown
              }
            _ => TriUnknown
          }
        _ => TriUnknown
      }
    _ => TriUnknown
  }
}

///|
fn subst(e : Expr, state : Map[String, Expr]) -> Expr {
  match e.kind {
    EName(n) =>
      match state.get(n) {
        Some(v) => v
        None => e
      }
    EBin(op, a, b) =>
      Expr::new(e.span, EBin(op, subst(a, state), subst(b, state)))
    EUn(op, a) => Expr::new(e.span, EUn(op, subst(a, state)))
    EIndex(a, b) => Expr::new(e.span, EIndex(subst(a, state), subst(b, state)))
    ESlice(a, s, en) =>
      Expr::new(
        e.span,
        ESlice(
          subst(a, state),
          match s {
            Some(x) => Some(subst(x, state))
            None => None
          },
          match en {
            Some(x) => Some(subst(x, state))
            None => None
          },
        ),
      )
    EMethod(a, m, args) => {
      let xs : Array[Expr] = []
      for x in args {
        xs.push(subst(x, state))
      }
      Expr::new(e.span, EMethod(subst(a, state), m, xs))
    }
    ECall(f, args) => {
      let xs : Array[Expr] = []
      for x in args {
        xs.push(subst(x, state))
      }
      Expr::new(e.span, ECall(f, xs))
    }
    EField(a, f) => Expr::new(e.span, EField(subst(a, state), f))
    EInterp(s, holes) => {
      let ys : Array[Expr] = []
      for h in holes {
        ys.push(subst(h, state))
      }
      Expr::new(e.span, EInterp(s, ys))
    }
    EArray(xs) => {
      let ys : Array[Expr] = []
      for x in xs {
        ys.push(subst(x, state))
      }
      Expr::new(e.span, EArray(ys))
    }
    ETuple(xs) => {
      let ys : Array[Expr] = []
      for x in xs {
        ys.push(subst(x, state))
      }
      Expr::new(e.span, ETuple(ys))
    }
    _ => e
  }
}

///|
fn assigned_names(stmts : Array[Stmt], out : Array[String]) -> Unit {
  for s in stmts {
    match s.kind {
      SLet(n, _, _) => if !out.contains(n) { out.push(n) }
      SAssign(lhs, _) =>
        match lhs.kind {
          EName(n) => if !out.contains(n) { out.push(n) }
          _ => ()
        }
      SAssignOp(_, lhs, _) =>
        match lhs.kind {
          EName(n) => if !out.contains(n) { out.push(n) }
          _ => ()
        }
      SIf(_, a, b) => {
        assigned_names(a, out)
        assigned_names(b, out)
      }
      SMatch(_, arms) =>
        // THE NAMES AN ARM'S BODY ASSIGNS are the names the match assigns:
        // the arm's own scope ends with the arm, but an assignment to a name
        // of the enclosing scope is visible after the match.
        for arm in arms {
          assigned_names(arm.body, out)
        }
      SWhile(_, body)
      | SForIn(_, _, body)
      | SFor(_, _, _, _, body)
      | SBlock(body)
      | STry(body) => assigned_names(body, out)
      _ => ()
    }
    // THE NAMES A `match` EXPRESSION'S ARM ASSIGNS are names the enclosing
    // scope sees after the expression.
    for body in contract_stmt_arm_bodies(s) {
      assigned_names(body, out)
    }
  }
}

///|
/// The arm bodies of every `match` EXPRESSION in a statement's own
/// expressions.
fn contract_stmt_arm_bodies(s : Stmt) -> Array[Array[Stmt]] {
  let out : Array[Array[Stmt]] = []
  let exprs : Array[Expr] = []
  match s.kind {
    SLet(_, _, e) | SExpr(e) => exprs.push(e)
    SAssign(a, b) | SAssignOp(_, a, b) => {
      exprs.push(a)
      exprs.push(b)
    }
    SIf(c, _, _) | SWhile(c, _) | SForIn(_, c, _) => exprs.push(c)
    SFor(_, a, b, c, _) => {
      exprs.push(a)
      exprs.push(b)
      exprs.push(c)
    }
    SReturn(Some(e)) => exprs.push(e)
    SMatch(subject, arms) => {
      exprs.push(subject)
      for arm in arms {
        match arm.guard_cond {
          Some(g) => exprs.push(g)
          None => ()
        }
      }
    }
    _ => ()
  }
  for e in exprs {
    contract_collect_arms(e, out)
  }
  out
}

///|
fn contract_collect_arms(e : Expr, out : Array[Array[Stmt]]) -> Unit {
  match e.kind {
    EMatch(subject, arms) => {
      contract_collect_arms(subject, out)
      for arm in arms {
        match arm.guard_cond {
          Some(g) => contract_collect_arms(g, out)
          None => ()
        }
        out.push(arm.body)
      }
    }
    EIf(cond, then_body, else_body) => {
      contract_collect_arms(cond, out)
      out.push(then_body)
      out.push(else_body)
    }
    ECatch(base, catch_arms, noraise_arms) => {
      contract_collect_arms(base, out)
      for arm in catch_arms {
        match arm.guard_cond {
          Some(g) => contract_collect_arms(g, out)
          None => ()
        }
        out.push(arm.body)
      }
      for arm in noraise_arms {
        match arm.guard_cond {
          Some(g) => contract_collect_arms(g, out)
          None => ()
        }
        out.push(arm.body)
      }
    }
    EInterp(_, holes) | EArray(holes) | ETuple(holes) =>
      for h in holes {
        contract_collect_arms(h, out)
      }
    EBin(_, a, b) | EIndex(a, b) | ERange(a, b, _) => {
      contract_collect_arms(a, out)
      contract_collect_arms(b, out)
    }
    EUn(_, a) | EField(a, _) => contract_collect_arms(a, out)
    ECall(_, args) =>
      for a in args {
        contract_collect_arms(a, out)
      }
    EMethod(recv, _, args) => {
      contract_collect_arms(recv, out)
      for a in args {
        contract_collect_arms(a, out)
      }
    }
    ESlice(base, s, en) => {
      contract_collect_arms(base, out)
      match s {
        Some(x) => contract_collect_arms(x, out)
        None => ()
      }
      match en {
        Some(x) => contract_collect_arms(x, out)
        None => ()
      }
    }
    _ => ()
  }
}

///|
fn havoc(state : Map[String, Expr], names : Array[String]) -> Unit {
  for n in names {
    state[n] = Expr::new(Span::empty(""), EUnknown(n))
  }
}

///|
fn add_vc(
  vcs : Array[VC],
  fn_name : String,
  kind : String,
  file : String,
  line : Int32,
  goal : Expr,
  facts : Array[Expr],
) -> Unit {
  let (status, detail) = prove_from_facts(goal, facts)
  vcs.push({ fn_name, kind, file, line, goal: goal.render(), status, detail, })
}

///|
fn collect_expr_vcs(
  e : Expr,
  state : Map[String, Expr],
  facts : Array[Expr],
  fn_name : String,
  file : String,
  line : Int32,
  vcs : Array[VC],
) -> Unit {
  match e.kind {
    EIndex(base, idx) => {
      let b = subst(base, state)
      let i = subst(idx, state)
      let goal = Expr::new(
        e.span,
        EBin(
          OpAnd,
          Expr::new(e.span, EBin(OpGe, i, Expr::new(e.span, EInt(0)))),
          Expr::new(
            e.span,
            EBin(OpLt, i, Expr::new(e.span, EMethod(b, "length", []))),
          ),
        ),
      )
      add_vc(vcs, fn_name, "index-bounds", file, line, goal, facts)
      collect_expr_vcs(base, state, facts, fn_name, file, line, vcs)
      collect_expr_vcs(idx, state, facts, fn_name, file, line, vcs)
    }
    ESlice(base, start, end) => {
      // A slice is clamped by the runtime, so it has no bounds obligation to
      // prove -- but an index inside it still does, so the parts are walked.
      collect_expr_vcs(base, state, facts, fn_name, file, line, vcs)
      match start {
        Some(x) => collect_expr_vcs(x, state, facts, fn_name, file, line, vcs)
        None => ()
      }
      match end {
        Some(x) => collect_expr_vcs(x, state, facts, fn_name, file, line, vcs)
        None => ()
      }
    }
    EBin(op, a, b) => {
      if op == OpDiv || op == OpMod {
        let d = subst(b, state)
        let goal = Expr::new(e.span, EBin(OpNe, d, Expr::new(e.span, EInt(0))))
        add_vc(vcs, fn_name, "div-nonzero", file, line, goal, facts)
      }
      collect_expr_vcs(a, state, facts, fn_name, file, line, vcs)
      collect_expr_vcs(b, state, facts, fn_name, file, line, vcs)
    }
    ECall(f, args) => {
      // The parser renders a qualified path with a DOT, so the `::` spelling
      // never arrives here. Both are accepted, because a caller may build
      // the expression itself.
      if f == "Array.make" ||
        f == "Array::make" ||
        f == "FixedArray.make" ||
        f == "FixedArray::make" {
        if args.length() > 0 {
          let n = subst(args[0], state)
          let goal = Expr::new(
            e.span,
            EBin(OpGe, n, Expr::new(e.span, EInt(0))),
          )
          add_vc(vcs, fn_name, "alloc-size", file, line, goal, facts)
        }
      }
      if f == "assert_true" || f == "require" {
        if args.length() > 0 {
          let g = subst(args[0], state)
          add_vc(vcs, fn_name, "assert", file, line, g, facts)
        }
      }
      for a in args {
        collect_expr_vcs(a, state, facts, fn_name, file, line, vcs)
      }
    }
    EMethod(a, _, args) => {
      collect_expr_vcs(a, state, facts, fn_name, file, line, vcs)
      for x in args {
        collect_expr_vcs(x, state, facts, fn_name, file, line, vcs)
      }
    }
    EUn(_, a) => collect_expr_vcs(a, state, facts, fn_name, file, line, vcs)
    EField(a, _) => collect_expr_vcs(a, state, facts, fn_name, file, line, vcs)
    EArray(xs) | ETuple(xs) =>
      for x in xs {
        collect_expr_vcs(x, state, facts, fn_name, file, line, vcs)
      }
    _ => ()
  }
}

///|
fn exec_contract_stmts(
  stmts : Array[Stmt],
  state : Map[String, Expr],
  facts : Array[Expr],
  fn_name : String,
  file : String,
  vcs : Array[VC],
  ensures : Array[Expr],
) -> Unit {
  for s in stmts {
    match s.kind {
      SLet(n, _, e) => {
        collect_expr_vcs(e, state, facts, fn_name, file, s.span.start_line, vcs)
        state[n] = subst(e, state)
      }
      SAssign(lhs, e) => {
        collect_expr_vcs(
          lhs,
          state,
          facts,
          fn_name,
          file,
          s.span.start_line,
          vcs,
        )
        collect_expr_vcs(e, state, facts, fn_name, file, s.span.start_line, vcs)
        match lhs.kind {
          EName(n) => state[n] = subst(e, state)
          _ => ()
        }
      }
      SAssignOp(op, lhs, e) => {
        collect_expr_vcs(
          lhs,
          state,
          facts,
          fn_name,
          file,
          s.span.start_line,
          vcs,
        )
        collect_expr_vcs(e, state, facts, fn_name, file, s.span.start_line, vcs)
        match lhs.kind {
          EName(n) => {
            let cur = match state.get(n) {
              Some(v) => v
              None => Expr::new(s.span, EName(n))
            }
            state[n] = Expr::new(s.span, EBin(op, cur, subst(e, state)))
          }
          _ => ()
        }
      }
      SExpr(e) =>
        collect_expr_vcs(e, state, facts, fn_name, file, s.span.start_line, vcs)
      SReturn(Some(e)) => {
        collect_expr_vcs(e, state, facts, fn_name, file, s.span.start_line, vcs)
        let ret = subst(e, state)
        let st = state.copy()
        st["__result"] = ret
        for ens in ensures {
          let goal = subst(ens, st)
          add_vc(vcs, fn_name, "ensures", file, s.span.start_line, goal, facts)
        }
      }
      SReturn(None) =>
        for ens in ensures {
          let goal = subst(ens, state)
          add_vc(vcs, fn_name, "ensures", file, s.span.start_line, goal, facts)
        }
      SIf(cond, a, b) => {
        collect_expr_vcs(
          cond,
          state,
          facts,
          fn_name,
          file,
          s.span.start_line,
          vcs,
        )
        let names : Array[String] = []
        assigned_names(a, names)
        assigned_names(b, names)
        let sa = state.copy()
        let sb = state.copy()
        exec_contract_stmts(a, sa, facts, fn_name, file, vcs, ensures)
        exec_contract_stmts(b, sb, facts, fn_name, file, vcs, ensures)
        havoc(state, names)
      }
      SMatch(subject, arms) => {
        collect_expr_vcs(
          subject,
          state,
          facts,
          fn_name,
          file,
          s.span.start_line,
          vcs,
        )
        // THE ARMS ARE ALTERNATIVES, and each one is run from a COPY of the
        // state -- the rule an `if` follows, and the reason it follows it:
        // the arm that runs is not known, so the state that comes out of the
        // match is the havoc of the names the arms assign.
        let names : Array[String] = []
        for arm in arms {
          assigned_names(arm.body, names)
        }
        for arm in arms {
          let sa = state.copy()
          exec_contract_stmts(arm.body, sa, facts, fn_name, file, vcs, ensures)
        }
        havoc(state, names)
      }
      SWhile(cond, body) => {
        collect_expr_vcs(
          cond,
          state,
          facts,
          fn_name,
          file,
          s.span.start_line,
          vcs,
        )
        let names : Array[String] = []
        assigned_names(body, names)
        let sb = state.copy()
        exec_contract_stmts(body, sb, facts, fn_name, file, vcs, ensures)
        havoc(state, names)
      }
      SFor(n, init, cond, step, body) => {
        collect_expr_vcs(
          init,
          state,
          facts,
          fn_name,
          file,
          s.span.start_line,
          vcs,
        )
        state[n] = subst(init, state)
        collect_expr_vcs(
          cond,
          state,
          facts,
          fn_name,
          file,
          s.span.start_line,
          vcs,
        )
        collect_expr_vcs(
          step,
          state,
          facts,
          fn_name,
          file,
          s.span.start_line,
          vcs,
        )
        let names : Array[String] = [n]
        assigned_names(body, names)
        let sb = state.copy()
        exec_contract_stmts(body, sb, facts, fn_name, file, vcs, ensures)
        havoc(state, names)
      }
      SForIn(names, iter, body) => {
        collect_expr_vcs(
          iter,
          state,
          facts,
          fn_name,
          file,
          s.span.start_line,
          vcs,
        )
        let names = names.copy()
        assigned_names(body, names)
        let sb = state.copy()
        exec_contract_stmts(body, sb, facts, fn_name, file, vcs, ensures)
        havoc(state, names)
      }
      SBlock(inner) | STry(inner) =>
        exec_contract_stmts(inner, state, facts, fn_name, file, vcs, ensures)
      SUnsupported(_) => havoc(state, assigned_names_of_stmt(s))
      _ => ()
    }
    // A `match` EXPRESSION's arms: each one runs from a copy of the state,
    // and the names they assign are havocked afterwards.
    for body in contract_stmt_arm_bodies(s) {
      let names : Array[String] = []
      assigned_names(body, names)
      let sa = state.copy()
      exec_contract_stmts(body, sa, facts, fn_name, file, vcs, ensures)
      havoc(state, names)
    }
  }
}

///|
fn assigned_names_of_stmt(s : Stmt) -> Array[String] {
  let out : Array[String] = []
  match s.kind {
    SLet(n, _, _) => out.push(n)
    SAssign(lhs, _) =>
      match lhs.kind {
        EName(n) => out.push(n)
        _ => ()
      }
    SMatch(_, arms) =>
      for arm in arms {
        assigned_names(arm.body, out)
      }
    _ => ()
  }
  for body in contract_stmt_arm_bodies(s) {
    assigned_names(body, out)
  }
  out
}

///|
pub fn check_contracts(ast : ModuleAst, only : Array[String]) -> ProofResult {
  let out = ProofResult::new()
  for f in ast.all_funcs() {
    if only.length() > 0 && !only.contains(f.name) {
      continue
    }
    let c = f.contract
    if c.errors.length() > 0 {
      out.vcs.push({
        fn_name: f.name,
        kind: "contract-syntax",
        file: f.file,
        line: f.start_line,
        goal: c.errors[0],
        status: VCFailed,
        detail: "malformed contract annotation",
      })
    }
    if !c.has_spec() {
      if only.contains(f.name) {
        out.spec_gaps.push(
          f.name + " (" + f.file + ":" + f.start_line.to_string() + ")",
        )
      }
      continue
    }
    out.functions_with_contract = out.functions_with_contract + 1
    out.functions_checked = out.functions_checked + 1
    let facts : Array[Expr] = []
    for r in c.requires {
      facts.push(r)
    }
    for inv in c.invariants {
      facts.push(inv)
    }
    let state : Map[String, Expr] = Map([])
    for p in f.params {
      state[p.name] = Expr::new(f.span, EName(p.name))
    }
    let vcs : Array[VC] = []
    let mut tail : Expr? = None
    let prefix : Array[Stmt] = []
    let mut idx = 0
    while idx < f.body.length() {
      if idx == f.body.length() - 1 {
        match f.body[idx].kind {
          SExpr(e) => tail = Some(e)
          _ => prefix.push(f.body[idx])
        }
      } else {
        prefix.push(f.body[idx])
      }
      idx = idx + 1
    }
    exec_contract_stmts(prefix, state, facts, f.name, f.file, vcs, c.ensures)
    match tail {
      Some(e) => {
        collect_expr_vcs(
          e,
          state,
          facts,
          f.name,
          f.file,
          f.span.start_line,
          vcs,
        )
        let ret = subst(e, state)
        let st2 = state.copy()
        st2["__result"] = ret
        for ens in c.ensures {
          let goal = subst(ens, st2)
          add_vc(vcs, f.name, "ensures", f.file, f.span.start_line, goal, facts)
        }
      }
      None => ()
    }
    for vc in vcs {
      out.vcs.push(vc)
    }
  }
  out
}
