///|
test "lexer keeps strings and skips comments" {
  let src = "// c\nlet s = \"a b\" + \"c\"\n"
  let toks = lex(src)
  let texts : Array[String] = []
  for t in toks {
    if t.kind != TNewline {
      texts.push(t.text)
    }
  }
  inspect(texts.join("|"), content="let|s|=|a b|+|c|")
}

///|
test "parser extracts function shape" {
  let src =
    #|///|
    #|fn pick(xs : Array[Int], i : Int) -> Int {
    #|  let n = xs.length()
    #|  if i >= n {
    #|    return -1
    #|  }
    #|  xs[i]
    #|}
  let f = parse_file("demo.mbt", src)
  inspect(f.funcs.length(), content="1")
  let fd = f.funcs[0]
  inspect(fd.name, content="pick")
  inspect(fd.params.length(), content="2")
  inspect(fd.params[0].name, content="xs")
  inspect(fd.params[0].ty, content="Array[Int]")
  inspect(fd.ret_ty, content="Int")
  inspect(fd.body.length(), content="3")
  match fd.body[0].kind {
    SLet(name, ty, _) => {
      inspect(name, content="n")
      inspect(ty, content="")
    }
    _ => fail("expected let")
  }
  match fd.body[1].kind {
    SIf(_, then_body, else_body) => {
      inspect(then_body.length(), content="1")
      inspect(else_body.length(), content="0")
    }
    _ => fail("expected if")
  }
}

///|
test "a guard is parsed as an if whose else branch returns" {
  // MEASURED (2026-11-18): `guard total > 0 else { "0%" }` in a function
  // returning `String` returns "0%" when the condition is false -- the else
  // block's value IS the return value, and the guard's else path never falls
  // through. So the guard is modelled as `if cond { } else { return v }`, and
  // that is what the parser produces.
  let src =
    #|fn f(total : Int32) -> String {
    #|  guard total > 0 else { "0%" }
    #|  "positive"
    #|}
  let f = parse_file("demo.mbt", src)
  inspect(f.unsupported_stmts, content="0")
  inspect(f.funcs.length(), content="1")
  match f.funcs[0].body[0].kind {
    SIf(_, then_body, else_body) => {
      inspect(then_body.length(), content="0")
      inspect(else_body.length(), content="1")
      match else_body[0].kind {
        SReturn(_) => inspect("returned", content="returned")
        _ => fail("expected the guard's else block to return")
      }
    }
    _ => fail("expected a guard to parse as an if")
  }
}

///|
test "a parameterised test block is parsed as a function" {
  // MEASURED (2026-11-18): `test (b : @bench.T) { ... }` used to consume its
  // parameter list before the head was parsed, and the file was reported as
  // "function 'test (' has no body (declaration or extern)". The list is
  // parsed by the head parser, and the block is named after what it binds.
  let src =
    #|test (b : Int) {
    #|  b
    #|}
  let f = parse_file("demo.mbt", src)
  inspect(f.issues.length(), content="0")
  inspect(f.funcs.length(), content="1")
  inspect(f.funcs[0].params.length(), content="1")
  inspect(f.funcs[0].params[0].name, content="b")
  inspect(f.funcs[0].params[0].ty, content="Int")
}

///|
test "parser captures while and for forms" {
  let src =
    #|///|
    #|fn loops(n : Int) -> Int {
    #|  let mut total = 0
    #|  for i = 0; i < n; i = i + 1 {
    #|    total += i
    #|  }
    #|  while total > 100 {
    #|    total = total - 1
    #|  }
    #|  for x in [1, 2] {
    #|    total += x
    #|  }
    #|  total
    #|}
  let f = parse_file("loops.mbt", src)
  let fd = f.funcs[0]
  let mut saw_for = false
  let mut saw_while = false
  let mut saw_for_in = false
  for s in fd.body {
    match s.kind {
      SFor(_, _, _, _, _) => saw_for = true
      SWhile(_, _) => saw_while = true
      SForIn(_, _, _) => saw_for_in = true
      _ => ()
    }
  }
  assert_true(saw_for)
  assert_true(saw_while)
  assert_true(saw_for_in)
}

///|
test "parser records unsupported match as gap" {
  let src =
    #|///|
    #|fn m(x : Int) -> Int {
    #|  match x {
    #|    0 => 1
    #|    _ => 2
    #|  }
    #|}
  let f = parse_file("m.mbt", src)
  let fd = f.funcs[0]
  inspect(fd.body.length(), content="1")
  match fd.body[0].kind {
    SUnsupported(name) => inspect(name, content="match")
    _ => fail("expected unsupported")
  }
  inspect(f.unsupported_stmts, content="1")
}

///|
/// THE BREAKDOWN MUST ADD UP TO THE TOTAL IT EXPLAINS.
///
/// The shapes are published beside the count, so a reader is told two
/// stories about the same gap unless the two agree.  This is the check that
/// they do: the shapes are counted, not typed, so the sum is re-derived.
test "the unsupported shapes add up to the unsupported count" {
  let src =
    #|///|
    #|fn m(x : Int) -> Int {
    #|  match x {
    #|    0 => 1
    #|    _ => 2
    #|  }
    #|}
  let f = parse_file("m.mbt", src)
  let mut total = 0
  for k in f.unsupported_shapes.keys().to_array() {
    total = total + f.unsupported_shapes.get_or_default(k, 0)
  }
  inspect(total, content="1")
  inspect(f.unsupported_stmts, content="1")
  inspect(f.unsupported_shapes.get_or_default("match", 0), content="1")
  inspect(f.unsupported_kinds, content="1")
}

///|
/// A REFUSED STATEMENT THAT THE COUNTER DOES NOT COUNT.
///
/// Two paths in the parser produce a statement it refused without going
/// through the counter, so the count of things it could not model and the
/// count of statements it refused are different numbers.  Publishing both is
/// what makes the difference visible instead of silent.
test "the refused statements and the unsupported count are separate numbers" {
  let src =
    #|///|
    #|fn m() -> Int {
    #|  let (a, b)
    #|  0
    #|}
  let f = parse_file("m.mbt", src)
  inspect(f.unsupported_kinds, content="1")
  inspect(f.unsupported_stmts, content="0")
}

///|
/// A `match` EXPRESSION IS A REGION THE ANALYSER CANNOT SEE, AND IT IS NOT
/// A STATEMENT.
///
/// Its arms are skipped, and the statement that holds it is modelled, so the
/// statement count never sees it -- and a reader told only the statement
/// count would not know the arms were there.  The expression counter sees
/// it, and the two counters are published side by side so the difference
/// between them is readable.
test "a match expression is counted as an expression, not as a statement" {
  let src =
    #|///|
    #|fn m(x : Int) -> Int {
    #|  let y = match x {
    #|    0 => 1
    #|    _ => 2
    #|  }
    #|  y
    #|}
  let f = parse_file("m.mbt", src)
  inspect(f.unsupported_stmts, content="0")
  inspect(f.unsupported_kinds, content="0")
  inspect(f.unsupported_expressions, content="1")
  inspect(
    f.unsupported_expression_shapes.get_or_default("match-expression", 0),
    content="1",
  )
}

///|
test "parser handles methods and indexing expressions" {
  let src =
    #|///|
    #|fn g(a : Array[Int], i : Int) -> Int {
    #|  let x = a[i]
    #|  a.push(x + 1)
    #|  x
    #|}
  let f = parse_file("g.mbt", src)
  let fd = f.funcs[0]
  match fd.body[0].kind {
    SLet(_, _, e) =>
      match e.kind {
        EIndex(base, idx) => {
          inspect(base.render(), content="a")
          inspect(idx.render(), content="i")
        }
        _ => fail("expected index")
      }
    _ => fail("expected let")
  }
}

///|
test "a type annotation ends at the = and does not swallow the initializer" {
  // The type used to run on through the initializer: `let x : Int32 = 5`
  // recorded the type as "Int32 = 5", which is not a type name. It went
  // unnoticed because every use of the type was a `contains` on the PREFIX,
  // and the prefix was still right -- but a check that matches a type NAME
  // cannot use it.
  let src =
    #|fn f() -> Int {
    #|  let x : Int32 = 5
    #|  let y : Option[Int32] = None
    #|  let z : Int32? = None
    #|  x
    #|}
  let f = parse_file("t.mbt", src)
  let body = f.funcs[0].body
  match body[0].kind {
    SLet(_, ty, _) => inspect(ty, content="Int32")
    _ => fail("expected let")
  }
  match body[1].kind {
    SLet(_, ty, _) => inspect(ty, content="Option[Int32]")
    _ => fail("expected let")
  }
  // The shorthand spelling is the same type, and the formatter rewrites one
  // into the other, so both have to survive.
  match body[2].kind {
    SLet(_, ty, _) => inspect(ty.trim().has_suffix("?"), content="true")
    _ => fail("expected let")
  }
}
