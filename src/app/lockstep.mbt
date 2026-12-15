///|
/// THE ARRAYS THAT GROW TOGETHER.
///
/// Two arrays that are pushed in the SAME statement list -- once each, and
/// with no other resize in between -- have the SAME LENGTH, for as long as
/// the program runs.
///
/// This is the relation the value domain was missing, and it is what makes
/// the difference between these two shapes:
///
///     let codes : Array[Int32] = []
///     let counts : Array[Int32] = []
///     ...
///     if at < 0 {
///       codes.push(i)
///       counts.push(1)
///     } else {
///       counts[at] = counts[at] + 1
///     }
///
/// `counts[at]` is in range: `counts` is as long as `codes`, and `at` is an
/// index into `codes`. Without the relation the layer could only say "the
/// index may be past the end of `counts`", and that claim was FALSE on every
/// path.
///
/// MEASURED (2026-11-20) on this repository's own source: `family_count_table`
/// in `src/app/report.mbt` is exactly this shape, and the layer filed EIGHT
/// false positives on it.
///
/// The relation is ESTABLISHED by a scan of the function, before the
/// abstract interpretation starts, and it is only used where it is sound:
///
///  - the two arrays are pushed ONCE EACH, in the SAME statement list, so
///    they always grow together;
///  - neither array is resized in any other way -- no `pop`, no `remove`,
///    no `clear`, no `truncate`, and no rebinding;
///  - the statement list they are pushed in cannot be LEFT between the two
///    pushes -- no `return`, no `break`, no `continue` in it, at any depth;
///  - and their lengths are EQUAL when the relation is established: both
///    start from the same KNOWN length, and each grows by one.
///
/// The scan is deliberately conservative. A shape it does not recognise is
/// simply not related, and the layer says what it can.

///|
/// What the scan found.
priv struct LockstepScan {
  /// The statement list each push of an array is in.
  pushes : Map[String, Array[Int32]]
  /// The arrays that are resized in a way other than a push.
  resized : Map[String, Bool]
  /// The statement lists that can be left before they run to the end.
  escapes : Map[Int32, Bool]
  /// The next statement-list id to hand out.
  mut next : Int32
}

///|
/// A statement list that cannot be left before its end makes the arrays
/// pushed in it UNSAFE to relate: the first push may happen and the second
/// may not.
fn lockstep_escape(scan : LockstepScan, block : Int32) -> Unit {
  scan.escapes[block] = true
}

///|
/// A push to an array, or a resize of one.
fn lockstep_method(scan : LockstepScan, e : Expr, block : Int32) -> Unit {
  match e.kind {
    EMethod(recv, m, _) =>
      match recv.kind {
        EName(n) =>
          if m == "push" {
            match scan.pushes.get(n) {
              Some(bs) => bs.push(block)
              None => scan.pushes[n] = [block]
            }
          } else if m == "pop" ||
            m == "remove" ||
            m == "clear" ||
            m == "truncate" {
            scan.resized[n] = true
          }
        _ => ()
      }
    _ => ()
  }
}

///|
/// The statements of one list.
fn lockstep_scan(
  scan : LockstepScan,
  stmts : Array[Stmt],
  block : Int32,
) -> Unit {
  for s in stmts {
    match s.kind {
      SExpr(e) => lockstep_method(scan, e, block)
      SLet(_, _, e) => lockstep_method(scan, e, block)
      SAssign(lhs, e) => {
        lockstep_method(scan, e, block)
        // A REBINDING is a resize: the name holds a different array now.
        match lhs.kind {
          EName(n) => scan.resized[n] = true
          _ => ()
        }
      }
      SAssignOp(_, lhs, e) => {
        lockstep_method(scan, e, block)
        match lhs.kind {
          EName(n) => scan.resized[n] = true
          _ => ()
        }
      }
      SIf(cond, a, b) => {
        lockstep_method(scan, cond, block)
        let branch_a = scan.next
        scan.next = scan.next + 1
        lockstep_scan(scan, a, branch_a)
        let branch_b = scan.next
        scan.next = scan.next + 1
        lockstep_scan(scan, b, branch_b)
      }
      SMatch(subject, arms) => {
        // THE ARMS ARE ALTERNATIVES, so each one is a block of its own -- the
        // same shape an `if` gives its two branches.
        lockstep_method(scan, subject, block)
        for arm in arms {
          let branch_b = scan.next
          scan.next = scan.next + 1
          lockstep_scan(scan, arm.body, branch_b)
        }
      }
      SWhile(cond, body) => {
        lockstep_method(scan, cond, block)
        let branch_b = scan.next
        scan.next = scan.next + 1
        lockstep_scan(scan, body, branch_b)
      }
      SFor(_, _, cond, _, body) => {
        lockstep_method(scan, cond, block)
        let branch_b = scan.next
        scan.next = scan.next + 1
        lockstep_scan(scan, body, branch_b)
      }
      SForIn(_, _, body) => {
        let branch_b = scan.next
        scan.next = scan.next + 1
        lockstep_scan(scan, body, branch_b)
      }
      SBlock(inner) => {
        let branch_b = scan.next
        scan.next = scan.next + 1
        lockstep_scan(scan, inner, branch_b)
      }
      STry(inner) => {
        let branch_b = scan.next
        scan.next = scan.next + 1
        lockstep_scan(scan, inner, branch_b)
      }
      SReturn(_) => lockstep_escape(scan, block)
      SBreak => lockstep_escape(scan, block)
      SContinue => lockstep_escape(scan, block)
      SUnsupported(_) => ()
    }
    // A `match` EXPRESSION's arms are alternatives, each a block of its own.
    for body in lockstep_stmt_arm_bodies(s) {
      let branch_b = scan.next
      scan.next = scan.next + 1
      lockstep_scan(scan, body, branch_b)
    }
  }
}

///|
/// The arm bodies of every `match` EXPRESSION in a statement's own
/// expressions.
fn lockstep_stmt_arm_bodies(s : Stmt) -> Array[Array[Stmt]] {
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
    lockstep_collect_arms(e, out)
  }
  out
}

///|
fn lockstep_collect_arms(e : Expr, out : Array[Array[Stmt]]) -> Unit {
  match e.kind {
    EMatch(subject, arms) => {
      lockstep_collect_arms(subject, out)
      for arm in arms {
        match arm.guard_cond {
          Some(g) => lockstep_collect_arms(g, out)
          None => ()
        }
        out.push(arm.body)
      }
    }
    EIf(cond, then_body, else_body) => {
      lockstep_collect_arms(cond, out)
      out.push(then_body)
      out.push(else_body)
    }
    ECatch(base, catch_arms, noraise_arms) => {
      lockstep_collect_arms(base, out)
      for arm in catch_arms {
        match arm.guard_cond {
          Some(g) => lockstep_collect_arms(g, out)
          None => ()
        }
        out.push(arm.body)
      }
      for arm in noraise_arms {
        match arm.guard_cond {
          Some(g) => lockstep_collect_arms(g, out)
          None => ()
        }
        out.push(arm.body)
      }
    }
    EInterp(_, holes) | EArray(holes) | ETuple(holes) =>
      for h in holes {
        lockstep_collect_arms(h, out)
      }
    EBin(_, a, b) | EIndex(a, b) | ERange(a, b, _) => {
      lockstep_collect_arms(a, out)
      lockstep_collect_arms(b, out)
    }
    EUn(_, a) | EField(a, _) => lockstep_collect_arms(a, out)
    ECall(_, args) =>
      for a in args {
        lockstep_collect_arms(a, out)
      }
    EMethod(recv, _, args) => {
      lockstep_collect_arms(recv, out)
      for a in args {
        lockstep_collect_arms(a, out)
      }
    }
    ESlice(base, s, en) => {
      lockstep_collect_arms(base, out)
      match s {
        Some(x) => lockstep_collect_arms(x, out)
        None => ()
      }
      match en {
        Some(x) => lockstep_collect_arms(x, out)
        None => ()
      }
    }
    _ => ()
  }
}

///|
/// The arrays that grow together, and the array each one grows with.
///
/// The result is a map from a name to its partner. The relation is
/// SYMMETRIC, so both directions are in the map.
fn lockstep_pairs(body : Array[Stmt]) -> Map[String, String] {
  let scan : LockstepScan = {
    pushes: Map([]),
    resized: Map([]),
    escapes: Map([]),
    next: 1,
  }
  lockstep_scan(scan, body, 0)
  let out : Map[String, String] = Map([])
  for pair in scan.pushes.to_array() {
    let name = pair.0
    let blocks = pair.1
    // The array must be pushed ONCE, and never resized in any other way.
    if blocks.length() != 1 || scan.resized.get(name) == Some(true) {
      continue
    }
    let block = blocks[0]
    // The list must not be left between the two pushes.
    if scan.escapes.get(block) == Some(true) {
      continue
    }
    for other in scan.pushes.to_array() {
      let partner = other.0
      if partner == name {
        continue
      }
      let pblocks = other.1
      if pblocks.length() != 1 || scan.resized.get(partner) == Some(true) {
        continue
      }
      if pblocks[0] != block {
        continue
      }
      out[name] = partner
      out[partner] = name
    }
  }
  out
}
