///|
/// A STRING INTERPOLATION WAS A DECLARED GAP; NOW THE HOLE IS READ.
///
/// `"v=\{xs[i]}"` reaches the parser as one string token, and the round of
/// 4.13 made the parser DECLARE every hole from the token stream without
/// reading it. The next round reads the hole's body with the same `parse_expr`
/// a statement uses, and only the holes it could not read stay declared.
///
/// The corpus writes 46 interpolations holding a paired subscript across 19
/// projects; 4.13 measured that `moonbit_KuiwanCodeSecurity` `arg_or_fail`
/// reports the subscript in a statement but was silent about the same
/// subscript inside a message. That silence is the gap these tests now pin
/// closed -- and the declaration is what remains for the holes that still
/// cannot be read.
test "a hole whose body parses is read, not declared" {
  let src =
    #|pub fn f(xs : Array[Int32]) -> Int32 {
    #|  let s = "v=\{xs[0]}"
    #|  s.length()
    #|}
  let f = @app.parse_file("i.mbt", src)
  inspect(f.unsupported_expressions, content="0")
  inspect(
    f.unsupported_expression_shapes.get_or_default("string interpolation", 0),
    content="0",
  )
  // THE STATEMENT IS STILL MODELLED: reading the hole is not a refusal.
  inspect(f.unsupported_stmts, content="0")
}

///|
test "a plain string literal declares nothing" {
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
test "two read holes in one literal declare nothing" {
  let src =
    #|pub fn h(a : Int32, b : Int32) -> Int32 {
    #|  let s = "\{a}+\{b}"
    #|  s.length()
    #|}
  let f = @app.parse_file("h.mbt", src)
  inspect(f.unsupported_expressions, content="0")
}

///|
test "a hole the parser cannot model is still declared" {
  // An `if`-expression is an expression the parser does not model. A hole
  // holding one stays a `string interpolation` gap: the declaration shrinks
  // by the holes READ, not by the holes a literal contains.
  let src =
    #|pub fn k(ok : Bool) -> Int32 {
    #|  let s = "\{if ok { 1 } else { 2 }}"
    #|  s.length()
    #|}
  let f = @app.parse_file("k.mbt", src)
  inspect(f.unsupported_expressions, content="1")
  inspect(
    f.unsupported_expression_shapes.get_or_default("string interpolation", 0),
    content="1",
  )
}
