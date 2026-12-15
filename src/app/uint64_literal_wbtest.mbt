///|
/// THE `UL` SUFFIX OF A `UInt64` LITERAL BELONGS TO THE LITERAL.
///
/// MoonBit writes the type of an integer literal in the literal itself:
/// `0UL` is a `UInt64`, `15L` an `Int64`, `15U` a `UInt`.  MEASURED with the
/// toolchain (moon 0.1.20261207): `0UL`, `15L`, `15U` and
/// `0xFFFF_FFFF_FFFF_FFFFUL` are accepted, while `0ul`, `15l` and `15u` are
/// rejected.  The lexer used to take ONE character of suffix, so `0UL` was
/// split into the number `0U` and the identifier `L`: the rest of the
/// expression was left behind as statements of its own and the literal was
/// read as a `UInt`, never as a `UInt64`.
///
/// The pins below fail on the code before the repair and on any repair that
/// drops the two-character suffix or reads it as a single `L`.

///|
fn ul_tokens(src : String) -> String {
  let out : Array[String] = []
  for t in lex(src) {
    match t.kind {
      TIdent => out.push("ident:" + t.text)
      TInt => out.push("int:" + t.text)
      TOp => out.push("op:" + t.text)
      TNewline => ()
      TEOF => ()
      _ => out.push("other")
    }
  }
  out.join("|")
}

///|
fn ul_first_let(sf : SourceFile) -> Expr? {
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
fn ul_unknown_text(sf : SourceFile) -> String {
  match ul_first_let(sf) {
    Some(e) =>
      match e.kind {
        EUnknown(t) => t
        _ => "not-unknown"
      }
    None => "no-let"
  }
}

///|
test "the UInt64 suffix is part of one token" {
  inspect(ul_tokens("0UL"), content="int:0UL")
  inspect(ul_tokens("1_000UL"), content="int:1_000UL")
  inspect(
    ul_tokens("0xFFFF_FFFF_FFFF_FFFFUL"),
    content="int:0xFFFF_FFFF_FFFF_FFFFUL",
  )
  inspect(ul_tokens("0UL..5UL"), content="int:0UL|op:..|int:5UL")
  inspect(ul_tokens("let x = 0UL"), content="ident:let|ident:x|op:=|int:0UL")
  // Negative controls: the one-character suffixes still take one token.
  inspect(ul_tokens("15L"), content="int:15L")
  inspect(ul_tokens("15U"), content="int:15U")
}

///|
test "a UInt64 literal seeds an unknown UInt64 value" {
  let src =
    #|pub fn f() -> Unit {
    #|  let x = 0UL
    #|}
  inspect(ul_unknown_text(parse_file("t.mbt", src)), content="UInt64 literal")
  let src_hex =
    #|pub fn f() -> Unit {
    #|  let x = 0xFFFF_FFFF_FFFF_FFFFUL
    #|}
  inspect(
    ul_unknown_text(parse_file("t.mbt", src_hex)),
    content="UInt64 literal",
  )
  let src_sep =
    #|pub fn f() -> Unit {
    #|  let x = 1_000UL
    #|}
  inspect(
    ul_unknown_text(parse_file("t.mbt", src_sep)),
    content="UInt64 literal",
  )
  // Negative controls: the one-character suffix keeps its own type, and an
  // unsuffixed literal is still an interval value.
  let src_l =
    #|pub fn f() -> Unit {
    #|  let x = 15L
    #|}
  inspect(ul_unknown_text(parse_file("t.mbt", src_l)), content="Int64 literal")
  let src_u =
    #|pub fn f() -> Unit {
    #|  let x = 15U
    #|}
  inspect(ul_unknown_text(parse_file("t.mbt", src_u)), content="UInt literal")
}

///|
test "a UInt64 literal in a condition leaves no statement behind" {
  let src =
    #|pub fn f(n : UInt64) -> Bool {
    #|  if n == 0xFFFF_FFFF_FFFF_FFFFUL {
    #|    return true
    #|  }
    #|  false
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.issues.length(), content="0")
  inspect(sf.unsupported_stmts, content="0")
  inspect(sf.unsupported_expressions, content="0")
  inspect(
    sf.unsupported_expression_shapes.get_or_default("unmodelled expression", 0),
    content="0",
  )
  inspect(sf.funcs.length(), content="1")
  inspect(sf.funcs[0].body.length(), content="2")
}

///|
test "a UInt64 literal in a match pattern is a literal and binds nothing" {
  let src =
    #|pub fn f(n : UInt64) -> Int {
    #|  match n {
    #|    0UL => 0
    #|    1UL => 1
    #|    _ => 2
    #|  }
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.issues.length(), content="0")
  inspect(sf.unsupported_stmts, content="0")
  inspect(sf.unsupported_expressions, content="0")
  inspect(sf.inventory.arms, content="3")
  inspect(sf.inventory.shapes.get_or_default("literal", 0), content="2")
  inspect(sf.inventory.shapes.get_or_default("wildcard", 0), content="1")
  inspect(sf.inventory.bindings, content="0")
}

///|
test "a UInt64 literal range is one ERange with both ends read" {
  let src =
    #|pub fn f() -> Int {
    #|  let mut n = 0
    #|  for i in 0UL..<10UL {
    #|    n = n + 1
    #|  }
    #|  n
    #|}
  let sf = parse_file("t.mbt", src)
  inspect(sf.issues.length(), content="0")
  inspect(sf.unsupported_stmts, content="0")
  inspect(sf.unsupported_expressions, content="0")
  match sf.funcs[0].body[1].kind {
    SForIn(_, iter, _) =>
      match iter.kind {
        ERange(a, b, inclusive) => {
          inspect(a.render(), content="UInt64 literal")
          inspect(b.render(), content="UInt64 literal")
          inspect(inclusive, content="false")
        }
        _ => fail("expected ERange")
      }
    _ => fail("expected SForIn")
  }
}
