///|
/// THE `match` EXPRESSION: `let x = match subject { pat => value ... }`.
///
/// Before this round a match in expression position was counted and then
/// skipped whole: the tokens of its arms were jumped over, so the statements,
/// calls and claims inside them were invisible to every layer, and the
/// initialiser became `EUnknown("match-expression")`. Now the arms are read
/// as `MatchArm`s of an `ExprKind::EMatch`, the L2 joins the arms' values
/// (a returning arm contributes neither its state nor its value), and the
/// interpreter evaluates each arm and parks a `return`/`break`/`continue` for
/// the enclosing block instead of losing it or hanging.
fn matchexpr_ast(src : String) -> ModuleAst {
  {
    coord: "matchexpr/local",
    version: "0.0.0",
    root: ".",
    files: [parse_file("t.mbt", src)],
    manifest_deps: [],
    manifest_target: "",
  }
}

///|
fn matchexpr_l2(src : String) -> Array[Finding] {
  run_abstract(matchexpr_ast(src), 100, 100000).findings
}

///|
fn matchexpr_lines_of(fs : Array[Finding], kind : FindingKind) -> String {
  let parts : Array[String] = []
  for f in fs {
    if f.kind == kind {
      parts.push(f.line.to_string())
    }
  }
  parts.join(",")
}

///|
fn matchexpr_has_kind(fs : Array[Finding], kind : FindingKind) -> Bool {
  for f in fs {
    if f.kind == kind {
      return true
    }
  }
  false
}

///|
fn matchexpr_first_let(sf : SourceFile) -> Expr? {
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
fn matchexpr_ret_value(r : RunResult) -> String {
  let mut v = ""
  for e in r.events {
    if e.kind == EvDef && e.name == "<ret>" {
      v = e.value
    }
  }
  v
}

///|
test "match-expr: an expression-position match is modelled with its arms" {
  let src =
    #|pub fn f(x : Int) -> Int {
    #|  let y = match x {
    #|    0 => 1
    #|    _ => 2
    #|  }
    #|  y
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.funcs.length(), content="1")
  inspect(sf.issues.length(), content="0")
  inspect(sf.unsupported_stmts, content="0")
  inspect(sf.unsupported_expressions, content="0")
  inspect(
    sf.unsupported_expression_shapes.get_or_default("match-expression", 0),
    content="0",
  )
  inspect(sf.inventory.expressions, content="1")
  inspect(sf.inventory.statements, content="0")
  inspect(sf.inventory.arms, content="2")
  match matchexpr_first_let(sf) {
    Some(e) =>
      match e.kind {
        EMatch(subject, arms) => {
          inspect(subject.render(), content="x")
          inspect(arms.length(), content="2")
          inspect(arms[0].body.length(), content="1")
        }
        _ => fail("expected EMatch")
      }
    None => fail("expected a let")
  }
}

///|
test "match-expr: an index inside an arm expression is an L2 site" {
  let src =
    #|pub fn f(xs : Array[Int], i : Int32) -> Int {
    #|  let v = match 0 {
    #|    0 => xs[i]
    #|    _ => 0
    #|  }
    #|  v
    #|}
  let fs = matchexpr_l2(src)
  inspect(matchexpr_lines_of(fs, FIndexOob), content="3")
  inspect(matchexpr_lines_of(fs, FTaintIndex), content="3")
}

///|
test "match-expr: a claim inside an arm's block body is reported" {
  let src =
    #|pub fn f(x : Int) -> Int {
    #|  let v = match x {
    #|    0 => {
    #|      let a = [1, 2, 3]
    #|      a[5]
    #|    }
    #|    _ => 0
    #|  }
    #|  v
    #|}
  let fs = matchexpr_l2(src)
  inspect(matchexpr_lines_of(fs, FIndexOob), content="5")
}

///|
test "match-expr: an interpolation hole inside an arm is an expression site" {
  let src =
    #|pub fn f(xs : Array[Int], i : Int32) -> Int {
    #|  let s = match 0 {
    #|    0 => "\{xs[i]}"
    #|    _ => "ok"
    #|  }
    #|  s.length()
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.issues.length(), content="0")
  inspect(sf.unsupported_expressions, content="0")
  let fs = matchexpr_l2(src)
  inspect(matchexpr_lines_of(fs, FIndexOob), content="3")
}

///|
test "match-expr: equal arm values are joined, so the index is proved in range" {
  let src =
    #|pub fn f(i : Int32) -> Int {
    #|  let a = [10, 20, 30]
    #|  let v = match i {
    #|    0 => 2
    #|    _ => 2
    #|  }
    #|  a[v]
    #|}
  inspect(matchexpr_has_kind(matchexpr_l2(src), FIndexOob), content="false")
}

///|
test "match-expr: an arm that returns is not joined into the value" {
  // The non-diverging arm yields 2, which is in range for a length-3 array.
  // If the returning arm's state or value were joined in, v would be ATop and
  // `a[v]` would be reported -- the divergence arm must contribute neither.
  let src =
    #|pub fn f(i : Int32) -> Int {
    #|  let a = [10, 20, 30]
    #|  let v = match i {
    #|    0 => return 0
    #|    _ => 2
    #|  }
    #|  a[v]
    #|}
  inspect(matchexpr_has_kind(matchexpr_l2(src), FIndexOob), content="false")
}

///|
test "match-expr: arm values are joined as an interval (positive control)" {
  let src =
    #|pub fn f(i : Int32) -> Int {
    #|  let a = [10, 20, 30]
    #|  let v = match i {
    #|    0 => 5
    #|    _ => 2
    #|  }
    #|  a[v]
    #|}
  inspect(matchexpr_lines_of(matchexpr_l2(src), FIndexOob), content="7")
}

///|
test "match-expr: a catch clause in the subject is counted, the match is modelled" {
  let src =
    #|pub fn f(x : Int) -> Int {
    #|  let y = match (parse(x) catch { e => 0 }) {
    #|    0 => 1
    #|    _ => 2
    #|  }
    #|  y
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.unsupported_stmts, content="0")
  inspect(sf.funcs.length(), content="1")
  inspect(
    sf.unsupported_expression_shapes.get_or_default("catch handler", 0),
    content="1",
  )
  inspect(
    sf.unsupported_expression_shapes.get_or_default("match-expression", 0),
    content="0",
  )
  inspect(sf.inventory.arms, content="2")
  match matchexpr_first_let(sf) {
    Some(e) =>
      match e.kind {
        EMatch(_, arms) => inspect(arms.length(), content="2")
        _ => fail("expected EMatch")
      }
    None => fail("expected a let")
  }
}

///|
test "match-expr: a subject holding an if-block brace still reads the match's block" {
  let src =
    #|pub fn f(x : Int) -> Int {
    #|  let y = match pick(if x > 0 { 1 } else { 2 }) {
    #|    1 => 10
    #|    _ => 20
    #|  }
    #|  y
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.unsupported_stmts, content="0")
  inspect(sf.inventory.arms, content="2")
  inspect(
    sf.unsupported_expression_shapes.get_or_default("match-expression", 0),
    content="0",
  )
  inspect(sf.unsupported_expressions, content="0")
  inspect(
    sf.unsupported_expression_shapes.get_or_default("if-expression", 0),
    content="0",
  )
  match matchexpr_first_let(sf) {
    Some(e) =>
      match e.kind {
        EMatch(_, arms) => inspect(arms.length(), content="2")
        _ => fail("expected EMatch")
      }
    None => fail("expected a let")
  }
}

///|
test "match-expr: a block without arrows stays a declared gap and leaves the next block intact" {
  let src =
    #|pub fn f(x : Int) -> Int {
    #|  let y = match x {
    #|    1 + 2
    #|  }
    #|  if x > 0 {
    #|    return 1
    #|  }
    #|  2
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.funcs.length(), content="1")
  inspect(sf.funcs[0].body.length(), content="3")
  inspect(sf.unsupported_expressions, content="1")
  inspect(
    sf.unsupported_expression_shapes.get_or_default("match-expression", 0),
    content="1",
  )
  // The statement AFTER the fallback is parsed as its own statement, not as
  // leftover garbage from the skipped block.
  match sf.funcs[0].body[1].kind {
    SIf(_, _, _) => inspect("if", content="if")
    _ => fail("expected if")
  }
  match matchexpr_first_let(sf) {
    Some(e) =>
      match e.kind {
        EUnknown(reason) => inspect(reason, content="match-expression")
        _ => fail("expected EUnknown")
      }
    None => fail("expected a let")
  }
}

///|
test "match-expr: calls inside arm bodies are counted" {
  let src =
    #|pub fn f(x : Int) -> Int {
    #|  let y = match x {
    #|    0 => g(1)
    #|    _ => h(2, 3)
    #|  }
    #|  y
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.funcs.length(), content="1")
  inspect(count_calls(sf.funcs[0]), content="2")
}

///|
test "match-expr: a break inside an arm is seen by the loop analysis" {
  let src =
    #|pub fn f(y : Int32) -> Int {
    #|  while true {
    #|    let x = match y {
    #|      0 => break
    #|      _ => 1
    #|    }
    #|    ignore(x)
    #|  }
    #|  0
    #|}
  let fs = matchexpr_l2(src)
  inspect(matchexpr_has_kind(fs, FInfinite), content="false")
}

///|
test "match-expr (dynamic): a return in an arm ends the function without hanging" {
  let src =
    #|pub fn f(i : Int32) -> Int {
    #|  let x = match i {
    #|    0 => return 7
    #|    _ => 2
    #|  }
    #|  x + 1
    #|}
  let ast = matchexpr_ast(src)
  let r = run_function_by_name(ast, "f", RunOptions::default())
  inspect(r.trials > 0, content="true")
  inspect(r.steps > 0 && r.steps < 2000, content="true")
  inspect(r.stopped_by_budget, content="false")
  inspect(matchexpr_ret_value(r), content="7")
}

///|
test "match-expr (dynamic): agreeing arms yield a value, differing arms yield unknown" {
  let same =
    #|pub fn f(i : Int32) -> Int {
    #|  let x = match i {
    #|    0 => 2
    #|    _ => 2
    #|  }
    #|  x + 1
    #|}
  let r_same = run_function_by_name(
    matchexpr_ast(same),
    "f",
    RunOptions::default(),
  )
  inspect(matchexpr_ret_value(r_same), content="3")
  let diff =
    #|pub fn f(i : Int32) -> Int {
    #|  let x = match i {
    #|    0 => 2
    #|    _ => 5
    #|  }
    #|  x + 1
    #|}
  let r_diff = run_function_by_name(
    matchexpr_ast(diff),
    "f",
    RunOptions::default(),
  )
  inspect(matchexpr_ret_value(r_diff), content="?")
}

///|
fn matchexpr_ffi_count(src : String, kind : FindingKind) -> Int32 {
  let mut n = 0
  for f in analyze_ffi(matchexpr_ast(src)).findings {
    if f.kind == kind {
      n = n + 1
    }
  }
  n
}

///|
test "match-expr: an #owned move in one arm is not a move in its sibling arm" {
  // Only one arm executes: a move in one arm must not be read as a move
  // before its sibling arm's use.  A move still carries past the match,
  // because the statement after the match follows whichever arm ran.
  let sibling =
    #|#owned(buffer)
    #|extern "C" fn write_reg(name : Int32, buffer : Bytes) -> Unit = "write_reg"
    #|
    #|pub fn f(x : Int) -> Unit {
    #|  let buf = b"payload"
    #|  let n = match x {
    #|    0 => write_reg(1, buf)
    #|    _ => write_reg(2, buf)
    #|  }
    #|  ignore(n)
    #|}
  inspect(matchexpr_ffi_count(sibling, FFfiUseAfterMove), content="0")
  let after =
    #|#owned(buffer)
    #|extern "C" fn write_reg(name : Int32, buffer : Bytes) -> Unit = "write_reg"
    #|
    #|pub fn f(x : Int) -> Unit {
    #|  let buf = b"payload"
    #|  let other = b"other"
    #|  let n = match x {
    #|    0 => write_reg(1, buf)
    #|    _ => write_reg(2, other)
    #|  }
    #|  ignore(n)
    #|  println(buf)
    #|}
  inspect(matchexpr_ffi_count(after, FFfiUseAfterMove), content="1")
}
