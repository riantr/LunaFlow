///|
/// THE PIPE OPERATOR `|>` IS A CALL.
///
/// MEASURED with the toolchain (2026-12-15): `1 + 2 |> twice` is `twice(3)`;
/// `1 |> twice |> twice` is `twice(twice(1))`; `1 |> mix(5)` is `mix(1, 5)`
/// -- the piped value is the FIRST argument; `1 |> (twice)` is accepted; and
/// an operand other than a name or a call is rejected: `1 |> twice == 2` and
/// `1 |> twice + 1` are both "Unsupported expression after the pipe
/// operator.".
///
/// The operator used to have no rule in the parser, so the statement-level
/// tail swallow turned every piped expression into an `unmodelled expression`:
/// the value that crossed the pipe was never evaluated and the call after it
/// was never seen. MEASURED in the corpus: 102 pipe sites in 23 files across
/// 5 projects (`EvolvedValueAnalysis` 37, `ThreadSanitizer` 35,
/// `AddressSanitizer` 22, `Falco` 6, `ApplicationVerifier` 2); all 102 have a
/// plain function name on the right, and 13 start a line after the closing
/// `)` of a multi-line call.
///
/// The pins below fail on the code before the repair and on any repair that
/// drops the left-associative chain, the first-argument order, the next-line
/// continuation, or the gap declaration for an operand the toolchain rejects.

///|
fn po_func_body(src : String) -> Array[Stmt] {
  let sf = parse_file("t.mbt", src)
  if sf.funcs.length() == 0 {
    return []
  }
  sf.funcs[sf.funcs.length() - 1].body
}

///|
fn po_stmt_expr(s : Stmt) -> Expr? {
  match s.kind {
    SExpr(e) => Some(e)
    SLet(_, _, e) => Some(e)
    _ => None
  }
}

///|
fn po_last_func_expr(src : String) -> Expr? {
  let body = po_func_body(src)
  if body.length() == 0 {
    return None
  }
  po_stmt_expr(body[0])
}

///|
test "a pipe calls the right-hand name with the left value first" {
  let src =
    #|pub fn f(x : Int32) -> Int32 {
    #|  x |> twice
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.unsupported_stmts, content="0")
  inspect(sf.unsupported_expressions, content="0")
  let body = po_func_body(src)
  inspect(body.length(), content="1")
  match po_stmt_expr(body[0]) {
    Some(e) =>
      match e.kind {
        ECall(name, args) => {
          inspect(name, content="twice")
          inspect(args.length(), content="1")
          inspect(args[0].render(), content="x")
        }
        _ => fail("expected a call")
      }
    None => fail("expected an expression statement")
  }
  inspect(po_last_func_expr(src).unwrap().render(), content="twice(x)")
}

///|
test "a pipe into a call puts the left value first" {
  let src =
    #|pub fn f(x : Int32) -> Int32 {
    #|  x |> mix(5)
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.unsupported_expressions, content="0")
  match po_last_func_expr(src) {
    Some(e) =>
      match e.kind {
        ECall(name, args) => {
          inspect(name, content="mix")
          inspect(args.length(), content="2")
          inspect(args[0].render(), content="x")
          inspect(args[1].render(), content="5")
        }
        _ => fail("expected a call")
      }
    None => fail("expected an expression statement")
  }
  inspect(po_last_func_expr(src).unwrap().render(), content="mix(x, 5)")
}

///|
test "a pipe chain is left associative" {
  let src =
    #|pub fn f(x : Int32) -> Int32 {
    #|  x |> twice |> twice
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.unsupported_expressions, content="0")
  inspect(po_last_func_expr(src).unwrap().render(), content="twice(twice(x))")
}

///|
test "a pipe binds below the arithmetic operators" {
  let src =
    #|pub fn f(a : Int32, b : Int32) -> Int32 {
    #|  a + b |> twice
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.unsupported_expressions, content="0")
  match po_last_func_expr(src) {
    Some(e) =>
      match e.kind {
        ECall(name, args) => {
          inspect(name, content="twice")
          inspect(args.length(), content="1")
          inspect(args[0].render(), content="(a + b)")
        }
        _ => fail("expected a call")
      }
    None => fail("expected an expression statement")
  }
  inspect(po_last_func_expr(src).unwrap().render(), content="twice((a + b))")
}

///|
test "a pipe continues on the next line when that line starts with the operator" {
  let src =
    #|pub fn g(x : Int32) -> Int32 { x }
    #|pub fn f(x : Int32) -> Unit {
    #|  g(
    #|    x,
    #|  )
    #|  |> ignore
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.unsupported_stmts, content="0")
  inspect(sf.unsupported_expressions, content="0")
  let body = po_func_body(src)
  inspect(body.length(), content="1")
  inspect(po_stmt_expr(body[0]).unwrap().render(), content="ignore(g(x))")
}

///|
test "a pipe inside a string interpolation hole is modelled" {
  let src =
    #|pub fn twice(x : Int32) -> Int32 { x * 2 }
    #|pub fn f(x : Int32) -> String {
    #|  "value \{x |> twice}"
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.unsupported_stmts, content="0")
  inspect(sf.unsupported_expressions, content="0")
  let body = po_func_body(src)
  inspect(body.length(), content="1")
  match po_stmt_expr(body[0]) {
    Some(e) =>
      match e.kind {
        EInterp(_, holes) => {
          inspect(holes.length(), content="1")
          inspect(holes[0].render(), content="twice(x)")
        }
        _ => fail("expected an interpolated string")
      }
    None => fail("expected an expression statement")
  }
}

///|
test "a pipe in a match arm and in its guard leaves no gap" {
  let src =
    #|pub fn ev(r : Int32) -> Bool { r > 0 }
    #|pub fn to_json(b : Bool) -> Int32 { 1 }
    #|pub fn is_ok(x : Int32) -> Bool { x > 0 }
    #|pub fn f(o : Int32?) -> Int32 {
    #|  match o {
    #|    Some(r) => ev(r) |> to_json
    #|    Some(x) if x |> is_ok => 1
    #|    _ => 0
    #|  }
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.unsupported_stmts, content="0")
  inspect(sf.unsupported_expressions, content="0")
  inspect(
    sf.unsupported_expression_shapes.get_or_default("arrow lambda", 0),
    content="0",
  )
  let body = po_func_body(src)
  inspect(body.length(), content="1")
  match body[0].kind {
    SMatch(_, arms) => {
      inspect(arms.length(), content="3")
      inspect(arms[0].body.length(), content="1")
      match po_stmt_expr(arms[0].body[0]) {
        Some(e) => inspect(e.render(), content="to_json(ev(r))")
        None => fail("expected an expression arm body")
      }
      match arms[1].guard_cond {
        Some(g) => inspect(g.render(), content="is_ok(x)")
        None => fail("expected a guard")
      }
    }
    _ => fail("expected a match statement")
  }
}

///|
test "a pipe into a parenthesised name is the same call" {
  let src =
    #|pub fn f(x : Int32) -> Int32 {
    #|  x |> (twice)
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.unsupported_expressions, content="0")
  inspect(po_last_func_expr(src).unwrap().render(), content="twice(x)")
}

///|
test "bitwise or and logical or are not the pipe" {
  let src =
    #|pub fn f(a : Int32, b : Int32) -> Int32 {
    #|  a | b
    #|}
    #|pub fn g(a : Bool, b : Bool) -> Bool {
    #|  a || b
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.unsupported_expressions, content="0")
  match sf.funcs[0].body[0].kind {
    SExpr(e) =>
      match e.kind {
        EBin(OpBitOr, _, _) => inspect(e.render(), content="(a | b)")
        _ => fail("expected a bitwise-or expression")
      }
    _ => fail("expected an expression statement")
  }
  match sf.funcs[1].body[0].kind {
    SExpr(e) =>
      match e.kind {
        EBin(OpOr, _, _) => inspect(e.render(), content="(a || b)")
        _ => fail("expected a logical-or expression")
      }
    _ => fail("expected an expression statement")
  }
}

///|
test "an operand the toolchain rejects stays a declared gap" {
  let src =
    #|pub fn f(x : Int32) -> Unit {
    #|  x |> @builtin.ignore
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.unsupported_stmts, content="0")
  inspect(sf.unsupported_expressions, content="1")
  inspect(
    sf.unsupported_expression_shapes.get_or_default("unmodelled expression", 0),
    content="1",
  )
  let body = po_func_body(src)
  inspect(body.length(), content="1")
  match po_stmt_expr(body[0]) {
    Some(e) =>
      match e.kind {
        EUnknown(t) => inspect(t, content="pipe")
        _ => fail("expected an unknown pipe expression")
      }
    None => fail("expected an expression statement")
  }
}

///|
test "a pipe line after an unmodelled tail stays part of that tail" {
  // `as` is an operator the parser does not model, so the `let` tails falls
  // back to the tail swallow. The `|>` line that follows continues that tail
  // instead of becoming a statement of its own -- the same rule as a leading
  // dot.
  let src =
    #|pub fn f(v : Int32) -> Int32 {
    #|  let x = v as Int
    #|  |> ignore
    #|  x
    #|}
  let sf = parse_file("t.mbt", src)
  let body = po_func_body(src)
  inspect(body.length(), content="2")
  inspect(sf.unsupported_stmts, content="1")
  inspect(sf.unsupported_expressions, content="1")
}
