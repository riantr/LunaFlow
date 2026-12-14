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
/// THE MATCH IS MODELLED, SO IT IS NO LONGER A GAP.
///
/// The parser used to refuse a `match` whole: one refused statement, and
/// every arm behind it invisible to every layer that follows.  The arms are
/// read now -- the names the pattern binds, the guard, and the body -- so the
/// match is a statement the analyser can walk.
test "the parser models the match statement" {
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
    SMatch(_, arms) => {
      inspect(arms.length(), content="2")
      // THE PATTERNS bind nothing here: a literal binds nothing, and the
      // wildcard binds nothing by definition.
      inspect(arms[0].bindings.length(), content="0")
      inspect(arms[1].bindings.length(), content="0")
      // THE BODIES are statements of the arm.
      inspect(arms[0].body.length(), content="1")
      inspect(arms[1].body.length(), content="1")
    }
    _ => fail("expected a match")
  }
  inspect(f.unsupported_stmts, content="0")
  inspect(f.unsupported_kinds, content="0")
}

///|
/// THE NAMES AN ARM'S PATTERN BINDS, AND THE GUARD IN FRONT OF IT.
///
/// A pattern that IS a name binds that name, and a constructor binds the
/// names inside it.  The wildcard binds nothing: it is the arm that says
/// "whatever the value is, do not name it".
test "the match arm binds the names its pattern binds" {
  let src =
    #|///|
    #|fn m(x : Option[Int]) -> Int {
    #|  match x {
    #|    Some(v) if v > 0 => v
    #|    Some(v) => 0
    #|    None => -1
    #|  }
    #|}
  let f = parse_file("m.mbt", src)
  match f.funcs[0].body[0].kind {
    SMatch(_, arms) => {
      inspect(arms.length(), content="3")
      inspect(arms[0].bindings.length(), content="1")
      inspect(arms[0].bindings[0], content="v")
      inspect(arms[1].bindings[0], content="v")
      // THE WILDCARD BINDS NOTHING.
      inspect(arms[2].bindings.length(), content="0")
      // THE GUARD is read as a condition, and only the arm that has one.
      match arms[0].guard_cond {
        Some(_) => ()
        None => fail("expected a guard")
      }
      match arms[1].guard_cond {
        Some(_) => fail("expected no guard")
        None => ()
      }
    }
    _ => fail("expected a match")
  }
  inspect(f.inventory.guards, content="1")
  inspect(f.inventory.bindings, content="2")
  inspect(f.unsupported_stmts, content="0")
}

///|
/// A `catch` CLAUSE BELONGS TO THE EXPRESSION IN FRONT OF IT.
///
/// `match (f() catch { e => Err(e) }) { ... }` is a match, and the clause in
/// front of its subject is part of the subject, not the end of the statement.
/// The parser used to STOP at the keyword, so the block that followed it was
/// not where the parser stood, and the whole match fell back -- MEASURED on
/// the corpus (2026-12-12): 22 match statements, every one of them written
/// this way, every one of them refused whole.
///
/// The handler is not read, and the test says so: the clause is COUNTED as an
/// unmodelled expression, so the gap is named rather than silently skipped,
/// and the expression it hangs from KEEPS ITS OWN VALUE -- the value of
/// `e catch {h}` is the value of `e`, because the analyser does not model
/// exceptions at all, so the path that continues is the one where nothing was
/// raised.
test "a catch clause in a match subject does not make the match unmodelled" {
  let src =
    #|///|
    #|pub fn pf(x : Int) -> Int {
    #|  x
    #|}
    #|pub fn m(x : Int) -> Unit {
    #|  match (pf(x) catch { e => -1 }) {
    #|    0 => ()
    #|    _ => ()
    #|  }
    #|}
    #|pub fn unparenthesised(x : Int) -> Unit {
    #|  match pf(x) catch { e => -1 } {
    #|    0 => ()
    #|    _ => ()
    #|  }
    #|}
  let f = parse_file("m.mbt", src)
  // THE WHOLE FILE PARSES: no statement is refused, and both matches are
  // matches.  The refusal used to be one statement per match.
  inspect(f.unsupported_stmts, content="0")
  inspect(f.inventory.statements, content="2")
  inspect(f.inventory.arms, content="4")
  // THE HANDLER IS COUNTED, BY NAME.  Two matches, two clauses, two notes.
  inspect(f.unsupported_expressions, content="2")
  inspect(
    f.unsupported_expression_shapes.get_or_default("catch handler", 0),
    content="2",
  )
  // AND EACH ONE IS STILL A MATCH: the subject keeps the value of the
  // expression the clause hangs from, and the arms around it are modelled.
  match f.funcs[1].body[0].kind {
    SMatch(_, arms) => inspect(arms.length(), content="2")
    _ => fail("expected a match")
  }
}

///|
/// THE EXPRESSION AFTER THE CLAUSE SURVIVES, AND SO DOES THE CLAUSE.
///
/// `if (f() catch {..}) > 0 { .. }` is one statement with a clause inside its
/// CONDITION, and a `let` whose value carries one is one statement too.  The
/// clause used to be left behind: the block that follows the condition was
/// not where the parser stood, and the leftover became statements no source
/// line contains.  MEASURED before the repair: `let y = f() catch {..}`
/// followed by `if y > 0 { () }` produced 6 statements where the source has
/// 4.
test "a catch clause does not shred the statement around it" {
  let src =
    #|///|
    #|pub fn pf(x : Int) -> Int {
    #|  x
    #|}
    #|pub fn ifc(x : Int) -> Unit {
    #|  if (pf(x) catch { e => 0 }) > 0 {
    #|    ()
    #|  }
    #|}
    #|pub fn letc(x : Int) -> Unit {
    #|  let y = pf(x) catch { e => 0 }
    #|  if y > 0 {
    #|    ()
    #|  }
    #|}
  let f = parse_file("m.mbt", src)
  inspect(f.unsupported_stmts, content="0")
  // ONE STATEMENT PER LINE THAT IS ONE STATEMENT: `if`, and `let` + `if`.
  inspect(f.funcs[1].body.length(), content="1")
  inspect(f.funcs[2].body.length(), content="2")
  // THE `let` IS STILL A LET WITH ITS NAME, not a value that lost the name.
  match f.funcs[2].body[0].kind {
    SLet(name, _, _) => inspect(name, content="y")
    _ => fail("expected a let")
  }
}

///|
/// THE BREAKDOWN MUST ADD UP TO THE TOTAL IT EXPLAINS.
///
/// The shapes are published beside the count, so a reader is told two
/// stories about the same gap unless the two agree.  This is the check that
/// they do: the shapes are counted, not typed, so the sum is re-derived.
///
/// The construct measured here is one the parser still refuses -- a `guard`
/// with no `else` behind it.  A `match` is not one of them any more: it is
/// modelled, and a modelled statement is not a gap.
test "the unsupported shapes add up to the unsupported count" {
  let src =
    #|///|
    #|fn m(x : Int) -> Int {
    #|  guard x > 0
    #|  x
    #|}
  let f = parse_file("m.mbt", src)
  let mut total = 0
  for k in f.unsupported_shapes.keys().to_array() {
    total = total + f.unsupported_shapes.get_or_default(k, 0)
  }
  inspect(total, content="1")
  inspect(f.unsupported_stmts, content="1")
  inspect(f.unsupported_shapes.get_or_default("guard", 0), content="1")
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
/// A `match` EXPRESSION IS MODELLED AS AN EXPRESSION, NOT A STATEMENT.
///
/// Its arms are read as arms of the expression, so the statement count never
/// sees it -- the expression counter does, and the two counters are published
/// side by side so the difference between them is readable. The match is no
/// longer an unmodelled expression: `unsupported_expressions` stays 0 and the
/// `match-expression` shape is not declared.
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
  inspect(f.unsupported_expressions, content="0")
  inspect(
    f.unsupported_expression_shapes.get_or_default("match-expression", 0),
    content="0",
  )
  inspect(f.inventory.expressions, content="1")
  inspect(f.inventory.statements, content="0")
  inspect(f.inventory.arms, content="2")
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

///|
/// THE ARMS A `match` HOLDS, COUNTED BY THE PARSER THAT READS THEM.
///
/// The inventory counts the arms without modelling them, which is what sized
/// the work; the model reads them now.  The two are ONE pass -- the arms are
/// counted as they are read -- so the count cannot drift away from the model.
test "the match inventory counts the arms the model now sees" {
  let src =
    #|///|
    #|fn m(x : Int) -> Int {
    #|  match x {
    #|    0 => 1
    #|    _ => 2
    #|  }
    #|}
  let f = parse_file("m.mbt", src)
  inspect(f.inventory.statements, content="1")
  inspect(f.inventory.expressions, content="0")
  inspect(f.inventory.arms, content="2")
  inspect(f.inventory.shapes.get_or_default("literal", 0), content="1")
  inspect(f.inventory.shapes.get_or_default("wildcard", 0), content="1")
  // THE ARMS ARE VISIBLE TO THE ANALYSIS NOW: the match is not a refused
  // statement any more, and the number the analyser publishes has moved.
  inspect(f.unsupported_stmts, content="0")
  inspect(f.unsupported_kinds, content="0")
}

///|
/// THE SHAPES AND THE BODIES ADD UP TO THE ARMS THEY EXPLAIN.
///
/// The same rule the unsupported shapes follow: a breakdown that does not add
/// up is two stories about one number, and the reader is left with neither.
test "the arm shapes and the arm bodies add up to the arms" {
  let src =
    #|///|
    #|fn m(x : Int) -> Int {
    #|  match x {
    #|    0 => 1
    #|    _ => {
    #|      2
    #|    }
    #|  }
    #|}
  let f = parse_file("m.mbt", src)
  let mut shape_total = 0
  for k in f.inventory.shapes.keys().to_array() {
    shape_total = shape_total + f.inventory.shapes.get_or_default(k, 0)
  }
  inspect(shape_total, content="2")
  let mut body_total = 0
  for k in f.inventory.bodies.keys().to_array() {
    body_total = body_total + f.inventory.bodies.get_or_default(k, 0)
  }
  inspect(body_total, content="2")
  inspect(f.inventory.bodies.get_or_default("expression", 0), content="1")
  inspect(f.inventory.bodies.get_or_default("block", 0), content="1")
}

///|
/// A GUARD, AN ALTERNATIVE AND A BINDING ARE THREE DIFFERENT THINGS.
///
/// The modelling has to know which of them it is looking at: a guard is a
/// condition the arm does not run under, an alternative is two patterns in one
/// arm, and a binding is a name the arm has to define.
test "a guard, an alternative and a binding are counted apart" {
  let src =
    #|///|
    #|fn m(x : Option[Int]) -> Int {
    #|  match x {
    #|    Some(y) if y > 0 => y
    #|    0 | 1 => 2
    #|    _ => 3
    #|  }
    #|}
  let f = parse_file("m.mbt", src)
  inspect(f.inventory.arms, content="3")
  inspect(f.inventory.guards, content="1")
  inspect(f.inventory.alternatives, content="1")
  // The wildcard binds nothing; `y` binds one name.
  inspect(f.inventory.bindings, content="1")
  inspect(f.inventory.shapes.get_or_default("constructor", 0), content="1")
  inspect(f.inventory.shapes.get_or_default("literal", 0), content="1")
  inspect(f.inventory.shapes.get_or_default("wildcard", 0), content="1")
}

///|
/// A `match` USED AS A VALUE IS COUNTED AS AN EXPRESSION, AND ITS ARMS ARE
/// READ AS ARMS OF THE EXPRESSION.
///
/// The arms are no longer skipped: they are parsed into the expression's
/// `MatchArm`s, so the inventory counts them once here and the analysis sees
/// them. Counting them as statements would be a second, wrong story about
/// the same arms.
test "a match expression's arms are counted as an expression" {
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
  inspect(f.inventory.expressions, content="1")
  inspect(f.inventory.statements, content="0")
  inspect(f.inventory.arms, content="2")
  inspect(f.unsupported_expressions, content="0")
  // The arms are modelled: the binding's initialiser is an EMatch with two
  // arms, not an EUnknown.
  match f.funcs[0].body[0].kind {
    SLet(_, _, e) =>
      match e.kind {
        EMatch(_, arms) => inspect(arms.length(), content="2")
        _ => fail("expected EMatch")
      }
    _ => fail("expected let")
  }
}

///|
/// A MATCH WHOSE SUBJECT HOLDS A BRACE.
///
/// The parser walks forward to the first `{` after the `match` keyword, and
/// that brace is not always the match's own: an `if` with blocks, or a
/// `catch`, inside the subject takes it.  MEASURED on the corpus
/// (2026-12-12): 42 matches are written that way.
///
/// The arms are counted where they are, and the match is MODELLED: the
/// subject's own block is read as part of the subject, and the match's own
/// block is read as the arms.
test "a match whose subject holds a brace still counts its arms" {
  let src =
    #|///|
    #|fn m(x : Int) -> Int {
    #|  match pick(if x > 0 { 1 } else { 2 }) {
    #|    1 => 10
    #|    _ => 20
    #|  }
    #|}
  let f = parse_file("m.mbt", src)
  inspect(f.inventory.statements, content="1")
  inspect(f.inventory.arms, content="2")
  inspect(f.inventory.shapes.get_or_default("literal", 0), content="1")
  inspect(f.inventory.shapes.get_or_default("wildcard", 0), content="1")
  // The match is MODELLED and NOTHING is left behind: the parser used to
  // stop at the `if`'s brace and leave the rest of the subject as a fragment
  // of its own, and the arms became statements.  The block is the match's own
  // now, so there is no fragment to count.
  inspect(f.unsupported_shapes.get_or_default("match", 0), content="0")
  inspect(f.unsupported_stmts, content="0")
}

///|
/// THE ARMS OF A MATCH WHOSE SUBJECT HOLDS A BRACE ARE THE MATCH'S, NOT THE
/// FUNCTION'S.
///
/// This is the defect the inventory MEASURED, fixed: the parser used to take
/// the first `{` after the `match` keyword for the match's own block, so for
/// the 42 matches that hold a brace in their subject it skipped the
/// subject's block, carried on, and the match's ARMS became statements of
/// their own.  Garbage the analyser counted, and could report findings about.
///
/// Now the block is found from the `match` keyword and the whole match is
/// read -- and the arms belong to the match, so the statements the analyser
/// counts are the match's own plus the arms' bodies.
test "a match whose subject holds a brace is modelled whole" {
  let src =
    #|///|
    #|fn m(x : Int) -> Int {
    #|  match pick(if x > 0 { 1 } else { 2 }) {
    #|    1 => 10
    #|    _ => 20
    #|  }
    #|  x
    #|}
  let f = parse_file("m.mbt", src)
  // The match, the `x` after it, and the two arm bodies.  The arms are the
  // MATCH's statements, and the fragment the parser used to leave behind is
  // gone.
  inspect(f.parsed_stmts, content="4")
  inspect(f.unsupported_stmts, content="0")
  inspect(f.unsupported_shapes.get_or_default("match", 0), content="0")
  // And the arms are still counted where they are.
  inspect(f.inventory.statements, content="1")
  inspect(f.inventory.arms, content="2")
}

///|
/// TWO FILES' INVENTORIES ADD UP.
///
/// The corpus is many modules and the inventory is published per module, so
/// the merge is where the corpus number comes from.  A merge that drops an
/// arm would publish a smaller gap than the corpus has.
test "the inventories of two files add up" {
  let a =
    #|///|
    #|fn m(x : Int) -> Int {
    #|  match x {
    #|    0 => 1
    #|    _ => 2
    #|  }
    #|}
  let b =
    #|///|
    #|fn n(x : Int) -> Int {
    #|  match x {
    #|    1 => 1
    #|  }
    #|}
  let total = MatchInventory::new()
  total.merge(parse_file("a.mbt", a).inventory)
  total.merge(parse_file("b.mbt", b).inventory)
  inspect(total.statements, content="2")
  inspect(total.arms, content="3")
  inspect(total.shapes.get_or_default("literal", 0), content="2")
  inspect(total.shapes.get_or_default("wildcard", 0), content="1")
}
