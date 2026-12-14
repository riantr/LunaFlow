///|
/// THE `raise` CLAUSE IN A FUNCTION HEADER.
///
/// `fn f() -> T raise Err { ... }`, `fn f() -> T raise @pkg.Err { ... }` and
/// bare `fn main raise { ... }` put a clause between the return type and the
/// body. `parse_fn_head` did not consume it, so `parse_fn_body` saw `raise`
/// where `{` was expected, recorded "function has no body", and the top-level
/// loop skipped the whole brace block. The pins below fix the three shapes,
/// keep a function-typed parameter's `raise` where it belongs, and keep a
/// declaration with no body a declaration.
fn fnraise_ast(src : String) -> ModuleAst {
  {
    coord: "raisehdr/local",
    version: "0.0.0",
    root: ".",
    files: [parse_file("a.mbt", src)],
    manifest_deps: [],
    manifest_target: "",
  }
}

///|
fn fnraise_l2(src : String) -> Array[Finding] {
  run_abstract(fnraise_ast(src), 100, 100000).findings
}

///|
fn fnraise_oob_lines(fs : Array[Finding]) -> String {
  let parts : Array[String] = []
  for f in fs {
    if f.kind == FIndexOob {
      parts.push(f.line.to_string())
    }
  }
  parts.join(",")
}

///|
test "a typed raise clause still reads the function body" {
  let src =
    #|pub fn f(xs : Array[Int], i : Int32) -> Int raise Error {
    #|  let v = xs[i]
    #|  v
    #|}
  let sf = parse_file("a.mbt", src)
  inspect(sf.funcs.length(), content="1")
  inspect(sf.funcs[0].ret_ty, content="Int")
  inspect(sf.issues.length(), content="0")
  inspect(sf.unsupported_expressions, content="0")
  inspect(fnraise_oob_lines(fnraise_l2(src)), content="2")
}

///|
test "a bare raise clause still reads the function body" {
  let src =
    #|pub fn main raise {
    #|  let xs : Array[Int] = []
    #|  let i = 0
    #|  ignore(xs[i])
    #|}
  let sf = parse_file("a.mbt", src)
  inspect(sf.funcs.length(), content="1")
  inspect(sf.funcs[0].ret_ty, content="Unit")
  inspect(sf.issues.length(), content="0")
  inspect(fnraise_oob_lines(fnraise_l2(src)), content="4")
}

///|
test "a qualified raise type is consumed whole" {
  let src =
    #|pub fn parse(xs : Array[Int], i : Int32) -> Int raise @base.ScanError {
    #|  let v = xs[i]
    #|  v
    #|}
  let sf = parse_file("a.mbt", src)
  inspect(sf.funcs.length(), content="1")
  inspect(sf.funcs[0].ret_ty, content="Int")
  inspect(sf.issues.length(), content="0")
  inspect(fnraise_oob_lines(fnraise_l2(src)), content="2")
}

///|
test "a raise clause with a generic return type leaves the body intact" {
  let src =
    #|async fn load(xs : Array[Int], i : Int32) -> Result[Int, String] raise @core.MipError {
    #|  let v = xs[i]
    #|  Ok(v)
    #|}
  let sf = parse_file("a.mbt", src)
  inspect(sf.funcs.length(), content="1")
  inspect(sf.funcs[0].is_async, content="true")
  inspect(sf.funcs[0].ret_ty, content="Result[Int, String]")
  inspect(sf.issues.length(), content="0")
  inspect(fnraise_oob_lines(fnraise_l2(src)), content="2")
}

///|
test "a raise inside a function-typed parameter is not the header clause" {
  let src =
    #|pub fn capture(f : () -> Unit raise) -> Error? {
    #|  f()
    #|  None
    #|}
    #|pub fn capture_typed(f : () -> Unit raise CfgViolation) -> Int {
    #|  0
    #|}
  let sf = parse_file("a.mbt", src)
  inspect(sf.funcs.length(), content="2")
  inspect(sf.issues.length(), content="0")
  inspect(sf.funcs[1].params[0].ty.contains("raise"), content="true")
}

///|
test "a noraise clause in a function header leaves the return type and body intact" {
  let src =
    #|pub fn f(xs : Array[Int], i : Int32) -> Bool noraise {
    #|  let v = xs[i]
    #|  v > 0
    #|}
  let sf = parse_file("a.mbt", src)
  inspect(sf.funcs.length(), content="1")
  inspect(sf.funcs[0].ret_ty, content="Bool")
  inspect(sf.issues.length(), content="0")
  inspect(sf.unsupported_expressions, content="0")
  inspect(fnraise_oob_lines(fnraise_l2(src)), content="2")
}

///|
test "a declaration with a raise clause and no body still reports the missing body" {
  let src = "pub fn only_decl(x : Int) -> Int raise Error\n"
  let sf = parse_file("a.mbt", src)
  inspect(sf.funcs.length(), content="0")
  inspect(sf.issues.length(), content="1")
  inspect(sf.issues[0].message.contains("has no body"), content="true")
}
