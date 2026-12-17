///|
/// THE INTERPOLATION HOLE, READ AS AN EXPRESSION SITE.
///
/// 4.13 counted the holes (`Tok.holes`) and declared them as a gap; the round
/// after it gives the lexer each hole's body (`Tok.hole_bodies`) and the
/// parser reads the body with the same `parse_expr` a statement uses. The pin
/// is the EQUIVALENCE: the same subscript written in a statement and written
/// inside `\{...}` must produce the same claims, on the same line.
///
/// WHAT IS NOT CLAIMED: the string's VALUE is still the literal text, and the
/// holes' taint is not folded into it. The hole is read as an expression
/// site, not hoisted into a binding.
fn hole_ast(src : String) -> ModuleAst {
  {
    coord: "hole/local",
    version: "0.0.0",
    root: ".",
    files: [parse_file("a.mbt", src)],
    manifest_deps: [],
    manifest_target: "",
  }
}

///|
fn hole_l2_findings(src : String) -> Array[Finding] {
  run_abstract(hole_ast(src), 100, 100000).findings
}

///|
fn hole_l1_findings(src : String) -> Array[Finding] {
  let opts : RunOptions = {
    trials: 6,
    max_steps: 500,
    max_depth: 4,
    max_functions: 10,
    entry_filter: "",
  }
  run_module(hole_ast(src), opts).findings
}

///|
/// The claims as a sorted list of `kind|function|evidence|line` -- every
/// finding field that says WHAT is claimed, WHERE in the function, and on
/// which LINE.
fn hole_claim_keys(fs : Array[Finding]) -> String {
  let parts : Array[String] = []
  for f in fs {
    parts.push(
      f.kind.code() +
      "|" +
      f.fn_name +
      "|" +
      f.evidence +
      "|" +
      f.line.to_string(),
    )
  }
  parts.sort()
  parts.join("\n")
}

///|
/// The same keys WITHOUT the line: two versions of a function whose lines are
/// shifted by an inserted statement still have to make the SAME claims.
fn hole_claim_shapes(fs : Array[Finding]) -> String {
  let parts : Array[String] = []
  for f in fs {
    parts.push(f.kind.code() + "|" + f.fn_name + "|" + f.evidence)
  }
  parts.sort()
  parts.join("\n")
}

///|
/// The lines of the INDEX-OOB claims, in order.
fn hole_oob_lines(fs : Array[Finding]) -> String {
  let parts : Array[String] = []
  for f in fs {
    if f.kind == FIndexOob {
      parts.push(f.line.to_string())
    }
  }
  parts.join(",")
}

///|
/// The first `TString` token, total: `None` when there is none.
fn hole_only_string(toks : Array[Tok]) -> Tok? {
  for t in toks {
    if t.kind == TString {
      return Some(t)
    }
  }
  None
}

///|
/// The first `let` initializer of the first function, total.
fn hole_first_let(sf : SourceFile) -> Expr? {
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
test "a hole is an expression site: the claims equal the hoisted statement's" {
  // One subscript, two spellings. The hole version puts the subscript in a
  // message on line 2; the hoisted version binds it on line 2. Every L2 and
  // L1 claim must match field for field -- kind, function, evidence, line.
  let hole_src =
    #|pub fn f(xs : Array[Int], i : Int32) -> Int {
    #|  let s = "\{xs[i]}"
    #|  s.length()
    #|}
  let hoist_src =
    #|pub fn f(xs : Array[Int], i : Int32) -> Int {
    #|  let t = xs[i]
    #|  t
    #|}
  let hl2 = hole_claim_keys(hole_l2_findings(hole_src))
  let jl2 = hole_claim_keys(hole_l2_findings(hoist_src))
  assert_eq(hl2, jl2)
  let hl1 = hole_claim_keys(hole_l1_findings(hole_src))
  let jl1 = hole_claim_keys(hole_l1_findings(hoist_src))
  assert_eq(hl1, jl1)
  // The claim is a real one, not two empty lists agreeing.
  assert_true(hl2.contains("INDEX-OOB|f|"))
  // `xs` is a caller-supplied parameter array; the synthesized negative index
  // is out-of-range evidence, so the dynamic claim is TAINT-INDEX (round 12
  // S3, superseding the parameter-assumption family).
  assert_true(hl1.contains("TAINT-INDEX|f|"))
  // And it lands on the message's line, not on line 1 or the function's line.
  assert_eq(hole_oob_lines(hole_l2_findings(hole_src)), "2")
  // The hole was READ, so it is no longer declared as a gap.
  let sf = parse_file("h.mbt", hole_src)
  assert_eq(sf.unsupported_expressions, 0)
}

///|
test "the corpus shape: a subscript in a failure message is reported on the message's line" {
  // The `moonbit_KuiwanCodeSecurity` `arg_or_fail` shape (`STATUS` 9.3): one
  // guard, two subscripts, and before this round the message's one was
  // invisible. It is now reported on line 3 -- the message's line.
  let hole_src =
    #|pub fn arg_or_fail(args : Array[String], i : Int32) -> String {
    #|  if i + 1 >= args.length() {
    #|    fail("option \{args[i]} needs a value")
    #|  }
    #|  args[i + 1]
    #|}
  let hoist_src =
    #|pub fn arg_or_fail(args : Array[String], i : Int32) -> String {
    #|  if i + 1 >= args.length() {
    #|    let bad = args[i]
    #|    fail("option \{bad} needs a value")
    #|  }
    #|  args[i + 1]
    #|}
  let hf = hole_l2_findings(hole_src)
  let jf = hole_l2_findings(hoist_src)
  assert_eq(hole_oob_lines(hf), "3,5")
  // The hoisted copy adds one line, so its claims shift by one -- and are
  // otherwise the SAME claims, field for field.
  assert_eq(hole_claim_shapes(hf), hole_claim_shapes(jf))
}

///|
test "a hole the parser cannot model stays a declared gap" {
  // Two holes in one literal: the first is a name and is READ; the second is
  // an arrow lambda, which the parser does not model, so it stays a gap.
  // The declaration falls by ONE, not by two.
  let src =
    #|pub fn g(a : Int32, ok : Bool) -> String {
    #|  let s = "\{a} \{ok => 1}"
    #|  s
    #|}
  let f = parse_file("g.mbt", src)
  assert_eq(f.unsupported_expressions, 1)
  assert_eq(
    f.unsupported_expression_shapes.get_or_default("string interpolation", 0),
    1,
  )
}

///|
test "a hole inside a string the parser never reads stays declared" {
  // A `test` NAME is consumed by `parse_file` itself and never reaches
  // `parse_primary`, so the hole in it is never read: the pre-loop
  // declaration stays whole.
  let src =
    #|test "\{name}" {
    #|  ()
    #|}
  let f = parse_file("t.mbt", src)
  assert_eq(f.unsupported_expressions, 1)
  assert_eq(
    f.unsupported_expression_shapes.get_or_default("string interpolation", 0),
    1,
  )
}

///|
test "the holes a quoted literal declares are the bodies it hands over" {
  // `"\{xs[i]}"` -- the source text is the four characters `"`, `\`, `{`,
  // `xs[i]}`, `"` around the hole.
  let toks = lex("\"\\{xs[i]}\"")
  match hole_only_string(toks) {
    Some(t) => {
      assert_eq(t.holes, 1)
      assert_eq(t.hole_bodies.length(), 1)
      if t.hole_bodies.length() > 0 {
        assert_eq(t.hole_bodies[0].0, "xs[i]")
        assert_eq(t.hole_bodies[0].1, 1)
      }
    }
    None => inspect(false, content="true")
  }
}

///|
test "a raw `#|` chunk has no hole bodies, and a `$|` hole carries its chunk's line" {
  let raw = lex("#|v=\\{xs[0]}")
  match hole_only_string(raw) {
    Some(t) => {
      assert_eq(t.holes, 0)
      assert_eq(t.hole_bodies.length(), 0)
    }
    None => inspect(false, content="true")
  }
  let mixed = lex("#|raw \\{a}\n$|live \\{b}")
  match hole_only_string(mixed) {
    Some(t) => {
      assert_eq(t.holes, 1)
      assert_eq(t.hole_bodies.length(), 1)
      if t.hole_bodies.length() > 0 {
        assert_eq(t.hole_bodies[0].0, "b")
        // The opening `#|` is line 1; the `$|` chunk is line 2.
        assert_eq(t.hole_bodies[0].1, 2)
      }
    }
    None => inspect(false, content="true")
  }
}

///|
test "a hole body counts nested braces, and a quoted brace inside it does not close it" {
  // Reached through `lex`, the public face the parser reads too: a test may
  // not call the chunk reader by name, because the historical-lexer falsifier
  // swaps `lexer.mbt` wholesale and that file predates the reader.
  let nested = lex("\"x \\{if ok { \\\"PASS\\\" } else { \\\"FAIL\\\" }} y\"")
  match hole_only_string(nested) {
    Some(t) => {
      assert_eq(t.holes, 1)
      assert_eq(t.hole_bodies.length(), 1)
      if t.hole_bodies.length() > 0 {
        assert_eq(t.hole_bodies[0].0, "if ok { \"PASS\" } else { \"FAIL\" }")
        assert_eq(t.hole_bodies[0].1, 1)
      }
    }
    None => inspect(false, content="true")
  }
  let quoted = lex("\"a \\{f(\\\"}\\\")} b\"")
  match hole_only_string(quoted) {
    Some(t) => {
      assert_eq(t.holes, 1)
      assert_eq(t.hole_bodies.length(), 1)
      if t.hole_bodies.length() > 0 {
        assert_eq(t.hole_bodies[0].0, "f(\"}\")")
      }
    }
    None => inspect(false, content="true")
  }
  // An unclosed hole yields no body and stays counted in `holes`.
  let unclosed = lex("\"a \\{b\"")
  match hole_only_string(unclosed) {
    Some(t) => {
      assert_eq(t.holes, 1)
      assert_eq(t.hole_bodies.length(), 0)
    }
    None => inspect(false, content="true")
  }
}

///|
test "a `$|` hole on a later chunk line claims the chunk's line" {
  let src =
    #|pub fn line_of(z : Int32) -> String {
    #|  let s = $|head
    #|  $|tail \{z}
    #|  s
    #|}
  let sf = parse_file("line.mbt", src)
  match hole_first_let(sf) {
    Some(e) =>
      match e.kind {
        EInterp(_, holes) => {
          assert_eq(holes.length(), 1)
          if holes.length() > 0 {
            // The literal opens on line 2; the hole is on the `$|` chunk line 3.
            assert_eq(e.span.start_line, 2)
            assert_eq(holes[0].span.start_line, 3)
          }
        }
        _ => inspect(false, content="true")
      }
    None => inspect(false, content="true")
  }
  assert_eq(sf.unsupported_expressions, 0)
}

///|
test "a match guard that re-reads its arm body takes the holes back once" {
  // MEASURED on moonbit_WireShark src/decode/application.mbt:235: the guard
  // is parsed from the `if`, the `=>` reads as an arrow lambda whose body
  // swallows the arm's multi-line call, and the call is parsed again from
  // the `=>`. Each hole was taken back TWICE, so `unsupported_expressions`
  // fell below the shape sum (the project's summary showed 137 against a
  // shape sum of 139).
  let src =
    #|pub fn f(start : Array[String]) -> Unit {
    #|  match g(start[0]) {
    #|    Some(code) if code >= 400 => issue(
    #|      ctx,
    #|      Warning,
    #|      "HTTP error \{code} \{start[0]}",
    #|    )
    #|    _ => ()
    #|  }
    #|}
  let f = parse_file("g.mbt", src)
  // Both declared holes were read; they are taken back ONCE, not twice.
  assert_eq(
    f.unsupported_expression_shapes.get_or_default("string interpolation", 0),
    0,
  )
  // And the total still equals the sum of its shapes.
  let mut shape_total = 0
  for k in f.unsupported_expression_shapes.keys().to_array() {
    shape_total = shape_total +
      f.unsupported_expression_shapes.get_or_default(k, 0)
  }
  assert_eq(f.unsupported_expressions, shape_total)
}
