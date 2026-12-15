///|
/// THE `catch` HANDLER BLOCK AND THE `noraise` TAIL, READ AS ARMS.
///
/// `e catch { pat => body }` is one expression: the base `e` is the path
/// where nothing was raised, and the handler arms are the alternative
/// paths -- a pattern, an optional guard and a body, written the way a
/// `match` arm is written. Before this round the handler blocks were
/// skipped whole and counted as `catch handler` / `noraise handler`:
/// the largest counted shape on the corpus (615 catch + 85 noraise after
/// round 6), and nothing inside a handler was visible to any layer.
fn catchh_ast(src : String) -> ModuleAst {
  {
    coord: "catchh/local",
    version: "0.0.0",
    root: ".",
    files: [parse_file("t.mbt", src)],
    manifest_deps: [],
    manifest_target: "",
  }
}

///|
fn catchh_l2(src : String) -> Array[Finding] {
  run_abstract(catchh_ast(src), 100, 100000).findings
}

///|
fn catchh_lines_of(fs : Array[Finding], kind : FindingKind) -> String {
  let parts : Array[String] = []
  for f in fs {
    if f.kind == kind {
      parts.push(f.line.to_string())
    }
  }
  parts.join(",")
}

///|
fn catchh_first_let(sf : SourceFile) -> Expr? {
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
fn catchh_ret_value(r : RunResult) -> String {
  let mut v = ""
  for e in r.events {
    if e.kind == EvDef && e.name == "<ret>" {
      v = e.value
    }
  }
  v
}

///|
test "catch-expr: a postfix catch handler is read as ECatch arms" {
  let src =
    #|pub fn f(s : String) -> Int {
    #|  let v = parse_int(s) catch {
    #|    e => 0
    #|  }
    #|  v
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.funcs.length(), content="1")
  inspect(sf.issues.length(), content="0")
  inspect(sf.unsupported_stmts, content="0")
  inspect(sf.unsupported_expressions, content="0")
  inspect(
    sf.unsupported_expression_shapes.get_or_default("catch handler", 0),
    content="0",
  )
  // Handler arms are NOT match arms: the match inventory stays zero.
  inspect(sf.inventory.arms, content="0")
  match catchh_first_let(sf) {
    Some(e) =>
      match e.kind {
        ECatch(base, catch_arms, noraise_arms) => {
          inspect(base.render(), content="parse_int(s)")
          inspect(catch_arms.length(), content="1")
          inspect(noraise_arms.length(), content="0")
          inspect(catch_arms[0].bindings.length(), content="1")
          inspect(catch_arms[0].bindings[0], content="e")
          inspect(catch_arms[0].body.length(), content="1")
          inspect(e.render(), content="parse_int(s) catch { ... }")
        }
        _ => fail("expected ECatch")
      }
    None => fail("expected a let")
  }
}

///|
test "catch-expr: multi-arm handler reads wildcard, guard and block body" {
  let src =
    #|pub fn f(x : Int) -> Int {
    #|  let v = work(x) catch {
    #|    e if e > 0 => 100
    #|    _ => {
    #|      let t = 1
    #|      t
    #|    }
    #|  }
    #|  v
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.funcs.length(), content="1")
  inspect(sf.unsupported_stmts, content="0")
  inspect(sf.unsupported_expressions, content="0")
  inspect(
    sf.unsupported_expression_shapes.get_or_default("arrow lambda", 0),
    content="0",
  )
  inspect(sf.inventory.arms, content="0")
  inspect(sf.inventory.guards, content="0")
  match catchh_first_let(sf) {
    Some(e) =>
      match e.kind {
        ECatch(_, catch_arms, _) => {
          inspect(catch_arms.length(), content="2")
          inspect(catch_arms[0].bindings[0], content="e")
          inspect(catch_arms[0].guard_cond is Some(_), content="true")
          inspect(catch_arms[0].body.length(), content="1")
          inspect(catch_arms[1].bindings.length(), content="0")
          inspect(catch_arms[1].guard_cond is None, content="true")
          inspect(catch_arms[1].body.length(), content="2")
        }
        _ => fail("expected ECatch")
      }
    None => fail("expected a let")
  }
}

///|
test "catch-expr: a catch written on the next line attaches to the expression" {
  let src =
    #|pub fn f(args : Array[Int], i : Int32) -> Int {
    #|  let v = try parse_int(args[i])
    #|  catch {
    #|    e => 0
    #|  }
    #|  v
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.funcs.length(), content="1")
  inspect(sf.unsupported_stmts, content="0")
  inspect(sf.unsupported_expressions, content="0")
  inspect(
    sf.unsupported_expression_shapes.get_or_default("catch handler", 0),
    content="0",
  )
  match catchh_first_let(sf) {
    Some(e) =>
      match e.kind {
        ECatch(base, catch_arms, noraise_arms) => {
          inspect(base.render(), content="parse_int(args[i])")
          inspect(catch_arms.length(), content="1")
          inspect(noraise_arms.length(), content="0")
        }
        _ => fail("expected ECatch")
      }
    None => fail("expected a let")
  }
  inspect(catchh_lines_of(catchh_l2(src), FIndexOob), content="2")
}

///|
test "catch-expr: an empty handler block is an ECatch with no arms and no gap" {
  let src =
    #|pub fn f() -> Int {
    #|  let v = work() catch { }
    #|  v
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.funcs.length(), content="1")
  inspect(sf.unsupported_expressions, content="0")
  match catchh_first_let(sf) {
    Some(e) =>
      match e.kind {
        ECatch(_, catch_arms, noraise_arms) => {
          inspect(catch_arms.length(), content="0")
          inspect(noraise_arms.length(), content="0")
        }
        _ => fail("expected ECatch")
      }
    None => fail("expected a let")
  }
}

///|
test "catch-expr: a noraise tail is read as arms with the base value's binding" {
  let src =
    #|pub fn f() -> Int {
    #|  let v = try work() catch {
    #|    e => 0
    #|  } noraise {
    #|    v => v
    #|  }
    #|  v
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.funcs.length(), content="1")
  inspect(sf.unsupported_expressions, content="0")
  inspect(
    sf.unsupported_expression_shapes.get_or_default("noraise handler", 0),
    content="0",
  )
  match catchh_first_let(sf) {
    Some(e) =>
      match e.kind {
        ECatch(_, catch_arms, noraise_arms) => {
          inspect(catch_arms.length(), content="1")
          inspect(noraise_arms.length(), content="1")
          inspect(noraise_arms[0].bindings[0], content="v")
          inspect(noraise_arms[0].body.length(), content="1")
          inspect(e.render(), content="work() catch { ... } noraise { ... }")
        }
        _ => fail("expected ECatch")
      }
    None => fail("expected a let")
  }
}

///|
test "catch-expr: claims inside a handler arm are visible to the L2" {
  let src =
    #|pub fn f(args : Array[Int], i : Int32) -> Int {
    #|  let v = parse_int(args[i]) catch {
    #|    _ => args[7]
    #|  }
    #|  v
    #|}
  inspect(catchh_lines_of(catchh_l2(src), FIndexOob), content="2,3")
}

///|
test "catch-expr: an arm that returns contributes neither state nor value" {
  let src =
    #|pub fn f() -> Int {
    #|  let a = [10, 20, 30]
    #|  let v = 1 catch {
    #|    _ => return 0
    #|  }
    #|  a[v]
    #|}
  inspect(catchh_lines_of(catchh_l2(src), FIndexOob), content="")
}

///|
test "catch-expr: a handler value is joined with the base value (positive control)" {
  let src =
    #|pub fn f() -> Int {
    #|  let a = [10, 20, 30]
    #|  let v = 1 catch {
    #|    _ => 100
    #|  }
    #|  a[v]
    #|}
  inspect(catchh_lines_of(catchh_l2(src), FIndexOob), content="6")
}

///|
test "catch-expr: a noraise single binding takes the base value (identity)" {
  let src =
    #|pub fn f() -> Int {
    #|  let a = [10, 20, 30]
    #|  let v = 1 catch {
    #|    _ => return 0
    #|  } noraise {
    #|    v => v
    #|  }
    #|  a[v]
    #|}
  inspect(catchh_lines_of(catchh_l2(src), FIndexOob), content="")
}

///|
test "catch-expr: a noraise arm that ignores its binding still joins its value" {
  let src =
    #|pub fn f() -> Int {
    #|  let a = [10, 20, 30]
    #|  let v = 1 catch {
    #|    _ => return 0
    #|  } noraise {
    #|    v => 100
    #|  }
    #|  a[v]
    #|}
  inspect(catchh_lines_of(catchh_l2(src), FIndexOob), content="8")
}

///|
test "catch-expr (dynamic): agreeing handler yields a value" {
  let src =
    #|pub fn f() -> Int {
    #|  let x = 5 catch { e => 5 }
    #|  x + 1
    #|}
  let r = run_function_by_name(catchh_ast(src), "f", RunOptions::default())
  inspect(r.trials > 0, content="true")
  inspect(r.stopped_by_budget, content="false")
  inspect(catchh_ret_value(r), content="6")
}

///|
test "catch-expr (dynamic): a differing handler yields unknown" {
  let src =
    #|pub fn f() -> Int {
    #|  let x = 5 catch { e => 9 }
    #|  x + 1
    #|}
  let r = run_function_by_name(catchh_ast(src), "f", RunOptions::default())
  inspect(catchh_ret_value(r), content="?")
}

///|
test "catch-expr (dynamic): a return in a handler arm ends the function" {
  let src =
    #|pub fn f() -> Int {
    #|  let x = 5 catch { e => return 7 }
    #|  x + 1
    #|}
  let r = run_function_by_name(catchh_ast(src), "f", RunOptions::default())
  inspect(r.trials > 0, content="true")
  inspect(r.steps > 0 && r.steps < 2000, content="true")
  inspect(r.stopped_by_budget, content="false")
  inspect(catchh_ret_value(r), content="7")
}

///|
test "catch-expr (dynamic): a noraise identity binding yields the base value" {
  let src =
    #|pub fn f() -> Int {
    #|  let x = 4 catch { e => 4 } noraise { v => v }
    #|  x + 1
    #|}
  let r = run_function_by_name(catchh_ast(src), "f", RunOptions::default())
  inspect(catchh_ret_value(r), content="5")
}
