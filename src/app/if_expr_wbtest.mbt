///|
/// THE `if` EXPRESSION: `let x = if cond { a } else { b }`.
///
/// Before this round an `if` in expression position had both branches parsed
/// and THROWN AWAY: the statements, calls and claims inside them were
/// invisible to every layer, and the initialiser became
/// `EUnknown("if-expression")`. Now the condition and both branch blocks are
/// read as an `ExprKind::EIf`, the L2 joins the branches' values (a returning
/// branch contributes neither its state nor its value), and the interpreter
/// runs the branch the condition names, or both when it is unknown, parking a
/// `return`/`break`/`continue` for the enclosing block.
fn ifexpr_ast(src : String) -> ModuleAst {
  {
    coord: "ifexpr/local",
    version: "0.0.0",
    root: ".",
    files: [parse_file("t.mbt", src)],
    manifest_deps: [],
    manifest_target: "",
  }
}

///|
fn ifexpr_l2(src : String) -> Array[Finding] {
  run_abstract(ifexpr_ast(src), 100, 100000).findings
}

///|
fn ifexpr_lines_of(fs : Array[Finding], kind : FindingKind) -> String {
  let parts : Array[String] = []
  for f in fs {
    if f.kind == kind {
      parts.push(f.line.to_string())
    }
  }
  parts.join(",")
}

///|
fn ifexpr_has_kind(fs : Array[Finding], kind : FindingKind) -> Bool {
  for f in fs {
    if f.kind == kind {
      return true
    }
  }
  false
}

///|
fn ifexpr_first_let(sf : SourceFile) -> Expr? {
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
fn ifexpr_ret_value(r : RunResult) -> String {
  let mut v = ""
  for e in r.events {
    if e.kind == EvDef && e.name == "<ret>" {
      v = e.value
    }
  }
  v
}

///|
test "if-expr: an expression-position if is modelled with both branches" {
  let src =
    #|pub fn f(x : Int) -> Int {
    #|  let y = if x > 0 { 1 } else { 2 }
    #|  y
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.funcs.length(), content="1")
  inspect(sf.issues.length(), content="0")
  inspect(sf.unsupported_stmts, content="0")
  inspect(sf.unsupported_expressions, content="0")
  inspect(
    sf.unsupported_expression_shapes.get_or_default("if-expression", 0),
    content="0",
  )
  match ifexpr_first_let(sf) {
    Some(e) =>
      match e.kind {
        EIf(cond, then_body, else_body) => {
          inspect(cond.render(), content="(x > 0)")
          inspect(then_body.length(), content="1")
          inspect(else_body.length(), content="1")
        }
        _ => fail("expected EIf")
      }
    None => fail("expected a let")
  }
}

///|
test "if-expr: a statement-position if stays an SIf" {
  let src =
    #|pub fn f(x : Int) -> Int {
    #|  if x > 0 {
    #|    1
    #|  } else {
    #|    2
    #|  }
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.funcs.length(), content="1")
  inspect(sf.unsupported_stmts, content="0")
  inspect(sf.unsupported_expressions, content="0")
  match sf.funcs[0].body[0].kind {
    SIf(_, then_body, else_body) => {
      inspect(then_body.length(), content="1")
      inspect(else_body.length(), content="1")
    }
    _ => fail("expected SIf")
  }
}

///|
test "if-expr: an else-if chain nests an if-expression in the else block" {
  let src =
    #|pub fn f(x : Int) -> Int {
    #|  let y = if x > 1 { 1 } else if x > 0 { 2 } else { 3 }
    #|  y
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.unsupported_stmts, content="0")
  inspect(sf.unsupported_expressions, content="0")
  match ifexpr_first_let(sf) {
    Some(e) =>
      match e.kind {
        EIf(_, then_body, else_body) => {
          inspect(then_body.length(), content="1")
          inspect(else_body.length(), content="1")
          match else_body[0].kind {
            SExpr(inner) =>
              match inner.kind {
                EIf(cond2, t2, e2) => {
                  inspect(cond2.render(), content="(x > 0)")
                  inspect(t2.length(), content="1")
                  inspect(e2.length(), content="1")
                }
                _ => fail("expected nested EIf")
              }
            _ => fail("expected SExpr wrapping the nested if")
          }
        }
        _ => fail("expected EIf")
      }
    None => fail("expected a let")
  }
}

///|
test "if-expr: an if with no else has an empty else block" {
  let src =
    #|pub fn f(x : Int) -> Int {
    #|  let y = if x > 0 { 1 }
    #|  0
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.unsupported_stmts, content="0")
  inspect(sf.unsupported_expressions, content="0")
  match ifexpr_first_let(sf) {
    Some(e) =>
      match e.kind {
        EIf(_, then_body, else_body) => {
          inspect(then_body.length(), content="1")
          inspect(else_body.length(), content="0")
        }
        _ => fail("expected EIf")
      }
    None => fail("expected a let")
  }
}

///|
test "if-expr: an index inside a branch is an L2 site" {
  let src =
    #|pub fn f(xs : Array[Int], i : Int32, x : Int) -> Int {
    #|  let v = if x > 0 { xs[i] } else { 0 }
    #|  v
    #|}
  let fs = ifexpr_l2(src)
  inspect(ifexpr_lines_of(fs, FIndexOob), content="2")
  inspect(ifexpr_lines_of(fs, FTaintIndex), content="2")
}

///|
test "if-expr: a claim inside a branch's block body is reported" {
  let src =
    #|pub fn f(x : Int) -> Int {
    #|  let v = if x > 0 {
    #|    let a = [1, 2, 3]
    #|    a[5]
    #|  } else {
    #|    0
    #|  }
    #|  v
    #|}
  let fs = ifexpr_l2(src)
  inspect(ifexpr_lines_of(fs, FIndexOob), content="4")
}

///|
test "if-expr: equal branch values are joined, so the index is proved in range" {
  let src =
    #|pub fn f(i : Int32) -> Int {
    #|  let a = [10, 20, 30]
    #|  let v = if i > 0 { 2 } else { 2 }
    #|  a[v]
    #|}
  inspect(ifexpr_has_kind(ifexpr_l2(src), FIndexOob), content="false")
}

///|
test "if-expr: a branch that returns is not joined into the value" {
  // The else branch yields 2, in range for a length-3 array. If the returning
  // branch's state or value were joined in, v would be ATop and `a[v]` would
  // be reported -- the diverging branch must contribute neither.
  let src =
    #|pub fn f(i : Int32) -> Int {
    #|  let a = [10, 20, 30]
    #|  let v = if i == 0 { return 0 } else { 2 }
    #|  a[v]
    #|}
  inspect(ifexpr_has_kind(ifexpr_l2(src), FIndexOob), content="false")
}

///|
test "if-expr: branch values are joined as an interval (positive control)" {
  let src =
    #|pub fn f(i : Int32) -> Int {
    #|  let a = [10, 20, 30]
    #|  let v = if i > 0 { 5 } else { 2 }
    #|  a[v]
    #|}
  inspect(ifexpr_lines_of(ifexpr_l2(src), FIndexOob), content="4")
}

///|
test "if-expr: a catch clause in the condition is counted, the if is modelled" {
  let src =
    #|pub fn f(x : Int) -> Int {
    #|  let y = if (parse(x) catch { e => false }) { 1 } else { 2 }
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
    sf.unsupported_expression_shapes.get_or_default("if-expression", 0),
    content="0",
  )
}

///|
test "if-expr: a missing block stays a declared gap and leaves the next block intact" {
  let src =
    #|pub fn f(x : Int) -> Int {
    #|  let y = if x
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
    sf.unsupported_expression_shapes.get_or_default("if-expression", 0),
    content="1",
  )
  match sf.funcs[0].body[1].kind {
    SIf(_, _, _) => inspect("if", content="if")
    _ => fail("expected if")
  }
  match ifexpr_first_let(sf) {
    Some(e) =>
      match e.kind {
        EUnknown(reason) => inspect(reason, content="if-expression")
        _ => fail("expected EUnknown")
      }
    None => fail("expected a let")
  }
}

///|
test "if-expr: calls inside branch bodies are counted" {
  let src =
    #|pub fn f(x : Int) -> Int {
    #|  let y = if x > 0 {
    #|    g(1)
    #|  } else {
    #|    h(2, 3)
    #|  }
    #|  y
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.funcs.length(), content="1")
  inspect(count_calls(sf.funcs[0]), content="2")
}

///|
test "if-expr: a break inside a branch is seen by the loop analysis" {
  let src =
    #|pub fn f(y : Int32) -> Int {
    #|  while true {
    #|    let x = if y > 0 { break } else { 1 }
    #|    ignore(x)
    #|  }
    #|  0
    #|}
  let fs = ifexpr_l2(src)
  inspect(ifexpr_has_kind(fs, FInfinite), content="false")
}

///|
test "if-expr (dynamic): a return in a branch ends the function without hanging" {
  let src =
    #|pub fn f(i : Int32) -> Int {
    #|  let x = if i >= 0 { return 7 } else { return 7 }
    #|  x + 1
    #|}
  let ast = ifexpr_ast(src)
  let r = run_function_by_name(ast, "f", RunOptions::default())
  inspect(r.trials > 0, content="true")
  inspect(r.steps > 0 && r.steps < 2000, content="true")
  inspect(r.stopped_by_budget, content="false")
  inspect(ifexpr_ret_value(r), content="7")
}

///|
test "if-expr (dynamic): agreeing branches yield a value, differing branches yield unknown" {
  // The condition calls a function the interpreter does not know, so its
  // value is unknown and BOTH branches are evaluated: equal values yield a
  // value, different ones yield unknown.
  let same =
    #|pub fn f(i : Int32) -> Int {
    #|  let x = if unknown_cond() { 2 } else { 2 }
    #|  x + 1
    #|}
  let r_same = run_function_by_name(
    ifexpr_ast(same),
    "f",
    RunOptions::default(),
  )
  inspect(ifexpr_ret_value(r_same), content="3")
  let diff =
    #|pub fn f(i : Int32) -> Int {
    #|  let x = if unknown_cond() { 2 } else { 5 }
    #|  x + 1
    #|}
  let r_diff = run_function_by_name(
    ifexpr_ast(diff),
    "f",
    RunOptions::default(),
  )
  inspect(ifexpr_ret_value(r_diff), content="?")
}

///|
fn ifexpr_ffi_count(src : String, kind : FindingKind) -> Int32 {
  let mut n = 0
  for f in analyze_ffi(ifexpr_ast(src)).findings {
    if f.kind == kind {
      n = n + 1
    }
  }
  n
}

///|
test "if-expr: an #owned move in one branch is not a move in its sibling branch" {
  // Only one branch executes: a move in one branch must not be read as a move
  // before its sibling branch's use. A move still carries past the if, because
  // the statement after the if follows whichever branch ran.
  let sibling =
    #|#owned(buffer)
    #|extern "C" fn write_reg(name : Int32, buffer : Bytes) -> Unit = "write_reg"
    #|
    #|pub fn f(x : Int) -> Unit {
    #|  let buf = b"payload"
    #|  let n = if x > 0 { write_reg(1, buf) } else { write_reg(2, buf) }
    #|  ignore(n)
    #|}
  inspect(ifexpr_ffi_count(sibling, FFfiUseAfterMove), content="0")
  let after =
    #|#owned(buffer)
    #|extern "C" fn write_reg(name : Int32, buffer : Bytes) -> Unit = "write_reg"
    #|
    #|pub fn f(x : Int) -> Unit {
    #|  let buf = b"payload"
    #|  let other = b"other"
    #|  let n = if x > 0 { write_reg(1, buf) } else { write_reg(2, other) }
    #|  ignore(n)
    #|  println(buf)
    #|}
  inspect(ifexpr_ffi_count(after, FFfiUseAfterMove), content="1")
}
