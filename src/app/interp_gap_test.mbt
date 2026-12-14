///|
/// A STRING INTERPOLATION IS A GAP, AND THE RECORD CAN NOW SEE IT.
///
/// `"v=\{xs[i]}"` reaches the parser as one string token. Nothing downstream
/// parses the interpolation, so the subscript inside it is never an index site,
/// no rule can report it, and before this counter no report mentioned it either.
/// The corpus writes 46 such subscripts across 19 projects; one of them
/// (`moonbit_KuiwanCodeSecurity` `arg_or_fail`) turns into an `INDEX-OOB` the
/// moment it is hoisted into a statement.
///
/// Counting them does not model them. It stops the gap from being unmentioned.
test "an interpolation in a string literal is counted" {
  let src =
    #|pub fn f(xs : Array[Int32]) -> Int32 {
    #|  let s = "v=\{xs[0]}"
    #|  s.length()
    #|}
  let f = @app.parse_file("i.mbt", src)
  inspect(f.unsupported_expressions, content="1")
  inspect(
    f.unsupported_expression_shapes.get_or_default("string interpolation", 0),
    content="1",
  )
  // THE STATEMENT IS STILL MODELLED: the count is a note, not a refusal.
  inspect(f.unsupported_stmts, content="0")
}

///|
test "a plain string literal is not counted" {
  let src =
    #|pub fn g() -> Int32 {
    #|  let s = "no holes here"
    #|  s.length()
    #|}
  let f = @app.parse_file("p.mbt", src)
  inspect(f.unsupported_expressions, content="0")
  inspect(
    f.unsupported_expression_shapes.get_or_default("string interpolation", 0),
    content="0",
  )
}

///|
test "two interpolations in one literal count twice" {
  let src =
    #|pub fn h(a : Int32, b : Int32) -> Int32 {
    #|  let s = "\{a}+\{b}"
    #|  s.length()
    #|}
  let f = @app.parse_file("h.mbt", src)
  inspect(f.unsupported_expressions, content="2")
}
