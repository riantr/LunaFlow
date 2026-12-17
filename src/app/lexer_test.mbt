///|
/// THE LEXER READS A BYTE LITERAL, and a literal never crosses a newline.
///
/// `b'\x00'` is ONE byte in MoonBit -- the toolchain reads it as one, and
/// `moon check` accepts it -- and the old lexer read it as the identifier
/// `b`, the character `x` and the integer `00`. Three tokens, and the third
/// one ate whatever came next: the newline that ended the line, or the `)`
/// that closed the call around it.
///
/// The newline was the worse of the two, because the line numbers are what
/// a finding is filed under. A file with a byte literal at the end of a line
/// lost one line there, and one more for every further byte literal in the
/// same file: every line after it was reported one line too early, and a
/// finding could land on a blank line or on a doc comment.
///
/// MEASURED on `riantr/moonbit_openssl`: `md/digest.mbt` drifted 1 line at
/// 434, 2 at 441, 3 at 455 and 4 at 495 -- one step for each of its four
/// byte literals -- and 35 of the 613 TAINT-INDEX rows it produced pointed at
/// a line with no index in it.
///
/// THE FIXTURES BELOW CARRY A DOUBLED BACKSLASH, AND THAT IS NOT A TYPO.
/// MEASURED: a MoonBit STRING literal decodes `\x00` into a NUL byte -- the
/// toolchain calls that syntax deprecated in strings -- so a fixture written
/// `"b'\x00'"` hands the lexer a bare NUL and every pin below would measure
/// a shape the real source never has. The escape needs `"b'\\x00'"`, and the
/// pin "the byte-literal fixtures are the escape and not a NUL byte" is what
/// says so.
///
/// The tests are falsifiable: they fail on the code as it was before the
/// repair, and the line test fails on any repair that loses a line again.
/// `scripts/qa/byte_literal_falsify.mjs` is the proof: it puts the old
/// behaviour back and requires these pins to go red.

///|
/// A byte literal on a line of its own, with the escape the real source
/// uses. See the note above about the doubled backslash.
const BYTE_LINE : String = "let x = b'\\x00'\n"

///|
/// A byte literal inside a call -- the shape whose closing bracket the old
/// lexer ate.
const BYTE_CALL : String = "f(b'\\x00')\n"

///|
/// A byte literal at the end of a line, and two more lines after it: the
/// shape the drift showed up in.
const BYTE_DRIFT : String = "let a = b'\\x00'\nlet c = 1\nlet d = 2\n"

///|
/// A char literal that starts where its line ends: the quote, and then the
/// newline. The old lexer ate that newline, so every line after it was one
/// line too low.
const CHAR_AT_EOL : String = "let x = '\nlet y = 1\n"

///|
/// A char literal with content, and then the end of its line.
const CHAR_UNTERMINATED : String = "let x = 'a\nlet y = 1\n"

///|
fn byte_tokens(src : String) -> Array[String] {
  let out : Array[String] = []
  for t in @app.lex(src) {
    if t.kind == TChar {
      out.push(t.text)
    }
  }
  out
}

///|
fn byte_kinds(src : String) -> Array[String] {
  let out : Array[String] = []
  for t in @app.lex(src) {
    match t.kind {
      TIdent => out.push("ident:" + t.text)
      TChar => out.push("char")
      TInt => out.push("int:" + t.text)
      TOp => out.push("op:" + t.text)
      TNewline => out.push("nl")
      TString => out.push("string")
      TDouble => out.push("double")
      TEOF => out.push("eof")
      TOk => out.push("tok")
    }
  }
  out
}

///|
fn line_of(src : String, name : String) -> Int32 {
  let mut line = 0
  for t in @app.lex(src) {
    if t.kind == TIdent && t.text == name {
      line = t.line
    }
  }
  line
}

///|
test "the byte-literal fixtures are the escape and not a NUL byte" {
  // MEASURED, not assumed: a MoonBit string decodes `\x00` into a NUL byte,
  // so the fixtures above have to carry the doubled backslash. These three
  // lengths are what the fixtures are, and they change the moment somebody
  // "simplifies" the escape away -- at which point the pins below would
  // measure a NUL instead of an escape and stop discriminating.
  inspect(BYTE_LINE.length(), content="16")
  inspect(BYTE_CALL.length(), content="11")
  inspect(BYTE_DRIFT.length(), content="36")
}

///|
test "a byte literal is one token" {
  // The WHOLE stream of the line: the byte is ONE token, and the identifier
  // `b` is not a token of its own.
  let kinds = byte_kinds(BYTE_LINE)
  inspect(kinds.length(), content="6")
  inspect(kinds[3], content="char")
  inspect(kinds[4], content="nl")
}

///|
test "a byte literal is not an identifier, a character and an integer" {
  // The old lexer produced `ident:b`, `char:x` and `int:00`.
  let kinds = byte_kinds(BYTE_LINE)
  let mut ident_b = false
  let mut int_00 = false
  for k in kinds {
    if k == "ident:b" {
      ident_b = true
    }
    if k == "int:00" {
      int_00 = true
    }
  }
  inspect(ident_b, content="false")
  inspect(int_00, content="false")
}

///|
test "the tokens after a byte literal keep their lines" {
  // The regression: the newline that ended the byte literal's line was
  // swallowed, so every token after it was one line too early -- and one
  // line too early again for every further byte literal in the file.
  inspect(line_of(BYTE_DRIFT, "d"), content="3")
}

///|
test "a byte literal does not eat the bracket that closes the call" {
  // The old lexer read `b'\x00')` as the identifier `b`, the character `x`,
  // the integer `00` and a THIRD literal -- and that one was the `)`. The
  // call around it lost its closing bracket, and the parse of the whole
  // expression went with it.
  let kinds = byte_kinds(BYTE_CALL)
  inspect(kinds.length(), content="6")
  inspect(kinds[3], content="op:)")
}

///|
test "the name b is still a name, and b~ is still one name" {
  let kinds = byte_kinds("let b = 1\nlet w = b~\nlet v = ab\n")
  inspect(kinds[1], content="ident:b")
  inspect(kinds[8], content="ident:b~")
  inspect(kinds[13], content="ident:ab")
}

///|
test "the escapes are the ones MoonBit writes" {
  // MEASURED against the toolchain: `\n`, `\r`, `\t`, `\b`, `\f`, `\\`, `\'`,
  // `\"`, `\xHH` and `\u{HHHHHH}` are accepted in a literal, and `\0` is not
  // (`moon check` reports "unrecognized character" for it).
  inspect(byte_tokens("'\\n'")[0], content="\n")
  inspect(byte_tokens("'\\t'")[0], content="\t")
  inspect(byte_tokens("'\\r'")[0], content="\r")
  inspect(byte_tokens("'\\b'")[0], content="\b")
  inspect(byte_tokens("'\\f'")[0], content="\f")
  inspect(byte_tokens("'\\\\'")[0], content="\\")
  inspect(byte_tokens("'\\''")[0], content="'")
  inspect(byte_tokens("'\"'")[0], content="\"")
  inspect(byte_tokens("'\\x41'")[0], content="A")
  inspect(byte_tokens("'\\u{1F600}'")[0], content="\u{1F600}")
}

///|
test "a hex escape in a byte literal is the byte it names" {
  inspect(byte_tokens("b'\\x00'")[0], content="\u{0}")
  inspect(byte_tokens("b'\\xFF'")[0], content="\u{FF}")
  inspect(byte_tokens("b'A'")[0], content="A")
}

///|
test "a char literal never crosses a newline" {
  // An unterminated literal stops at the end of its line, and the newline
  // belongs to the CALLER. While the literal ate it, every line after it was
  // one too low.
  //
  // The first shape is the one the old lexer broke on: the quote is the last
  // character of its line, so the literal's content IS the newline, and the
  // old reader took it. The second shape is a literal with content, and the
  // line ends after it.
  inspect(line_of(CHAR_AT_EOL, "y"), content="2")
  inspect(line_of(CHAR_UNTERMINATED, "y"), content="2")
}

///|
/// THE FINDING IS FILED ON THE LINE THE INDEX IS ON.
///
/// This is the property the QA round measured on a real tree: the rows of
/// TAINT-INDEX that pointed at a line with no index in it. Here the index is
/// on line 3 and the byte literal is on line 2, so a lexer that lost the
/// newline of line 2 would file the finding on line 2.
///
/// The fixture is a BLOCK string, and a block string is RAW: the text the
/// lexer reads is the four characters `\`, `x`, `0`, `0` -- the same shape the
/// openssl source has. (That is also why this pin goes red when the old
/// lexer is put back: the old reader split the escape and ate the newline
/// that ended the byte literal's line.)
fn byte_ast(src : String) -> ModuleAst {
  {
    coord: "byte/local",
    version: "0.0.0",
    root: ".",
    files: [@app.parse_file("a.mbt", src)],
    manifest_deps: [],
    manifest_target: "native",
  }
}

///|
fn byte_sink_lines(src : String) -> Array[Int32] {
  let ast = byte_ast(src)
  let opts = @app.RunOptions::default()
  let run = @app.run_module(ast, opts)
  let out : Array[Int32] = []
  for f in run.findings {
    if (f.kind == @app.FTaintIndex || f.kind == @app.FTaintIndexRange) &&
      !out.contains(f.line) {
      out.push(f.line)
    }
  }
  out
}

///|
test "a tainted index after a byte literal is reported on the line the index is on" {
  let src =
    #|fn f(b : FixedArray[Byte], off : Int32) -> UInt32 {
    #|  let pad = b'\x00'
    #|  b[off].to_uint()
    #|}
  inspect(byte_sink_lines(src).length(), content="1")
  inspect(byte_sink_lines(src)[0], content="3")
}

///|
test "the evidence after a byte literal names the source's index expression and says the value is the model's" {
  // The old evidence was `b[-1] of length 0`: the MODEL's index value where
  // a reader looks for the source's, and the model's array length presented
  // as a fact about the code. The evidence now names the source's expression
  // and marks the value.
  let src =
    #|fn f(b : FixedArray[Byte], off : Int32) -> UInt32 {
    #|  let pad = b'\x00'
    #|  b[off].to_uint()
    #|}
  let ast = byte_ast(src)
  let opts = @app.RunOptions::default()
  let run = @app.run_module(ast, opts)
  let mut ev = ""
  for f in run.findings {
    if f.kind == @app.FTaintIndex || f.kind == @app.FTaintIndexRange {
      ev = f.evidence
    }
  }
  inspect(ev.contains("[off]"), content="true")
  inspect(ev.contains("synthesized input"), content="true")
}
