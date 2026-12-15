///|
/// THE `try ... catch` EXPRESSION PREFIX.
///
/// `try e catch { ... }` is one expression whose value is the value of `e`
/// (exceptions are not modelled; same rule as postfix `e catch { ... }`).
/// Before this round `try` was a NAME: in `let x = try f(args[i]) catch {..}`
/// the `f(args[i])` was swallowed as an unmodelled tail, the initializer
/// became unknown, and every claim inside the argument was invisible.
/// A `try` whose target is a bare expression is read as an `ECatch` over the
/// target with its catch/noraise arms; only the block form `try { ... }`
/// keeps a declared `unmodelled expression` gap.
fn trycatch_ast(src : String) -> ModuleAst {
  {
    coord: "trycatch/local",
    version: "0.0.0",
    root: ".",
    files: [parse_file("t.mbt", src)],
    manifest_deps: [],
    manifest_target: "",
  }
}

///|
fn trycatch_l2(src : String) -> Array[Finding] {
  run_abstract(trycatch_ast(src), 100, 100000).findings
}

///|
fn trycatch_oob_lines(fs : Array[Finding]) -> String {
  let parts : Array[String] = []
  for f in fs {
    if f.kind == FIndexOob {
      parts.push(f.line.to_string())
    }
  }
  parts.join(",")
}

///|
fn trycatch_first_let(sf : SourceFile) -> Expr? {
  if sf.funcs.length() == 0 {
    return None
  }
  for s in sf.funcs[0].body {
    match s.kind {
      SLet(_, _, init) => return Some(init)
      _ => ()
    }
  }
  None
}

///|
fn trycatch_expr_code(e : Expr) -> String {
  match e.kind {
    ECall(name, _) => "call:" + name
    EMethod(_, name, _) => "method:" + name
    EName(n) => "name:" + n
    EIndex(_, _) => "index"
    EUnknown(reason) => "unknown:" + reason
    ECatch(base, catch_arms, noraise_arms) =>
      "catch[" +
      trycatch_expr_code(base) +
      "](" +
      catch_arms.length().to_string() +
      "," +
      noraise_arms.length().to_string() +
      ")"
    _ => "other"
  }
}

///|
test "a try expression keeps its inner call and reads the catch arm" {
  let src =
    #|pub fn f(args : Array[Int], i : Int32) -> Int {
    #|  let v = try parse_int(args[i]) catch {
    #|    e => 0
    #|  }
    #|  v
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.funcs.length(), content="1")
  inspect(sf.issues.length(), content="0")
  inspect(sf.unsupported_expressions, content="0")
  inspect(
    sf.unsupported_expression_shapes.get_or_default("catch handler", 0),
    content="0",
  )
  inspect(
    sf.unsupported_expression_shapes.get_or_default("unmodelled expression", 0),
    content="0",
  )
  match trycatch_first_let(sf) {
    Some(e) =>
      inspect(trycatch_expr_code(e), content="catch[call:parse_int](1,0)")
    None => inspect("none", content="some")
  }
  inspect(trycatch_oob_lines(trycatch_l2(src)), content="2")
}

///|
test "a try expression inside a call argument is parsed, not swallowed as a tail" {
  let src =
    #|pub fn f(args : Array[Int], i : Int32) -> Result[Int, String] {
    #|  Ok(try parse_int(args[i]) catch { e => -1 })
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.funcs.length(), content="1")
  inspect(sf.issues.length(), content="0")
  inspect(sf.unsupported_expressions, content="0")
  inspect(
    sf.unsupported_expression_shapes.get_or_default("unmodelled expression", 0),
    content="0",
  )
  inspect(trycatch_oob_lines(trycatch_l2(src)), content="2")
}

///|
test "a statement-level try expression is one statement, not an empty try plus a second" {
  let src =
    #|pub fn f(args : Array[Int], i : Int32) -> Unit {
    #|  try save(args[i]) catch {
    #|    e => raise E
    #|  }
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.funcs.length(), content="1")
  inspect(sf.issues.length(), content="0")
  inspect(sf.funcs[0].body.length(), content="1")
  inspect(sf.unsupported_expressions, content="0")
  inspect(
    sf.unsupported_expression_shapes.get_or_default("catch handler", 0),
    content="0",
  )
  inspect(
    sf.unsupported_expression_shapes.get_or_default("unmodelled expression", 0),
    content="0",
  )
  inspect(trycatch_oob_lines(trycatch_l2(src)), content="2")
}

///|
test "a return try expression keeps its inner call" {
  let src =
    #|pub fn f(args : Array[Int], i : Int32) -> Int {
    #|  return try get(args[i]) catch { e => 0 }
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.funcs.length(), content="1")
  inspect(sf.issues.length(), content="0")
  inspect(sf.unsupported_expressions, content="0")
  inspect(
    sf.unsupported_expression_shapes.get_or_default("unmodelled expression", 0),
    content="0",
  )
  match sf.funcs[0].body[0].kind {
    SReturn(Some(e)) =>
      inspect(trycatch_expr_code(e), content="catch[call:get](1,0)")
    _ => inspect("not-return", content="SReturn")
  }
  inspect(trycatch_oob_lines(trycatch_l2(src)), content="2")
}

///|
test "a plain multiline try expression keeps its inner expression" {
  let src =
    #|pub fn f(args : Array[Int], i : Int32) -> Int {
    #|  let v = try Ok(
    #|    args[i],
    #|  ) catch {
    #|    e => 0
    #|  }
    #|  v
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.funcs.length(), content="1")
  inspect(sf.issues.length(), content="0")
  inspect(sf.unsupported_expressions, content="0")
  inspect(
    sf.unsupported_expression_shapes.get_or_default("catch handler", 0),
    content="0",
  )
  match trycatch_first_let(sf) {
    Some(e) => inspect(trycatch_expr_code(e), content="catch[call:Ok](1,0)")
    None => inspect("none", content="some")
  }
  inspect(trycatch_oob_lines(trycatch_l2(src)), content="3")
}

///|
test "a parenthesized type ascription keeps the expression value" {
  let src =
    #|pub fn f(args : Array[Int], i : Int32) -> Int {
    #|  let v = (parse_int(args[i]) : Int)
    #|  v
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.funcs.length(), content="1")
  inspect(sf.issues.length(), content="0")
  inspect(sf.unsupported_expressions, content="0")
  match trycatch_first_let(sf) {
    Some(e) => inspect(trycatch_expr_code(e), content="call:parse_int")
    None => inspect("none", content="some")
  }
  inspect(trycatch_oob_lines(trycatch_l2(src)), content="2")
}

///|
test "a try over a parenthesized type ascription keeps both the value and the catch count" {
  let src =
    #|pub fn f(args : Array[Int], i : Int32) -> Int {
    #|  let v = try (parse_int(args[i]) : Int) catch {
    #|    e => 0
    #|  }
    #|  v
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.funcs.length(), content="1")
  inspect(sf.issues.length(), content="0")
  inspect(sf.unsupported_expressions, content="0")
  inspect(
    sf.unsupported_expression_shapes.get_or_default("catch handler", 0),
    content="0",
  )
  inspect(
    sf.unsupported_expression_shapes.get_or_default("unmodelled expression", 0),
    content="0",
  )
  match trycatch_first_let(sf) {
    Some(e) =>
      inspect(trycatch_expr_code(e), content="catch[call:parse_int](1,0)")
    None => inspect("none", content="some")
  }
  inspect(trycatch_oob_lines(trycatch_l2(src)), content="2")
}

///|
test "a block-form try in expression position stays one declared gap plus the catch handler" {
  let src =
    #|pub fn f() -> Unit {
    #|  let ok = try {
    #|    work()
    #|  } catch {
    #|    e => ()
    #|  }
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.funcs.length(), content="1")
  inspect(sf.issues.length(), content="0")
  inspect(sf.unsupported_expressions, content="2")
  inspect(
    sf.unsupported_expression_shapes.get_or_default("unmodelled expression", 0),
    content="1",
  )
  inspect(
    sf.unsupported_expression_shapes.get_or_default("catch handler", 0),
    content="1",
  )
}

///|
test "a try expression with a noraise handler reads both arms and keeps the value" {
  let src =
    #|pub fn f(args : Array[Int], i : Int32) -> Int {
    #|  let v = try parse_int(args[i]) catch {
    #|    e => 0
    #|  } noraise {
    #|    v => v
    #|  }
    #|  v
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.funcs.length(), content="1")
  inspect(sf.issues.length(), content="0")
  inspect(sf.unsupported_expressions, content="0")
  inspect(
    sf.unsupported_expression_shapes.get_or_default("catch handler", 0),
    content="0",
  )
  inspect(
    sf.unsupported_expression_shapes.get_or_default("noraise handler", 0),
    content="0",
  )
  inspect(
    sf.unsupported_expression_shapes.get_or_default("unmodelled expression", 0),
    content="0",
  )
  match trycatch_first_let(sf) {
    Some(e) =>
      inspect(trycatch_expr_code(e), content="catch[call:parse_int](1,1)")
    None => inspect("none", content="some")
  }
  inspect(trycatch_oob_lines(trycatch_l2(src)), content="2")
}

///|
test "a statement-level try with a noraise tail consumes the handler and stays one STry" {
  let src =
    #|pub fn f() -> Unit {
    #|  try {
    #|    work()
    #|  } catch {
    #|    e => ()
    #|  } noraise {
    #|    v => v
    #|  }
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.funcs.length(), content="1")
  inspect(sf.issues.length(), content="0")
  inspect(sf.funcs[0].body.length(), content="1")
  inspect(sf.unsupported_expressions, content="1")
  inspect(
    sf.unsupported_expression_shapes.get_or_default("noraise handler", 0),
    content="1",
  )
  inspect(
    sf.unsupported_expression_shapes.get_or_default("unmodelled expression", 0),
    content="0",
  )
  match sf.funcs[0].body[0].kind {
    STry(b) => inspect(b.length(), content="1")
    _ => inspect("not-try", content="STry")
  }
}

///|
test "a block-form try statement is unchanged" {
  let src =
    #|pub fn f() -> Unit {
    #|  try {
    #|    work()
    #|  } catch {
    #|    e => ()
    #|  }
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.funcs.length(), content="1")
  inspect(sf.issues.length(), content="0")
  inspect(sf.funcs[0].body.length(), content="1")
  inspect(sf.unsupported_expressions, content="0")
  match sf.funcs[0].body[0].kind {
    STry(b) => inspect(b.length(), content="1")
    _ => inspect("not-try", content="STry")
  }
}
