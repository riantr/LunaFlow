///|
/// THE TWO MULTILINE MARKERS, PINNED BY VALUE.
///
/// MoonBit's 2024-10-21 language update gave a multiline literal per-line
/// control: `$|` ENABLES interpolation and escape sequences, `#|` marks the line
/// as RAW text, and the two may be mixed in one literal. The lexer used to
/// accept `#|` only, so a `$|` literal was read as an operator and code, and the
/// gap counter -- which joined the string tokens and split them on `\{` -- both
/// INVENTED holes inside raw text and LOST the ones inside interpolating text.
///
/// These four tests are the ones that fail on that lexer and pass on this one.
/// They are the reason the lexer counts holes instead of the parser counting
/// characters: only the lexer knows which chunk it is in.
///
/// The `#|` halves of these shapes are pinned in `block_string_test.mbt` and
/// that file is unchanged: a raw chunk is still copied as typed, a bare `#|` is
/// still an empty chunk, and a chunk is still not trimmed.
///
/// Every read of the string token below goes through a TOTAL reader rather than
/// `strings[0]`. On the old lexer a `$|` literal yields no string token at all,
/// and an index into the empty array aborts the test binary -- the falsification
/// harness reads failing test NAMES, and a crash before the first report makes
/// these four tests look like "not measured" instead of "measured red".

///|
fn only_string_text(toks : Array[Tok]) -> String {
  let strings = toks.filter(fn(t) { t.kind == TString })
  if strings.length() > 0 {
    strings[0].text
  } else {
    "<no string token>"
  }
}

///|
fn only_string_holes(toks : Array[Tok]) -> Int32 {
  let strings = toks.filter(fn(t) { t.kind == TString })
  if strings.length() > 0 {
    strings[0].holes
  } else {
    -1
  }
}

///|
test "the markers: a `$|` chunk interpolates, and its hole is declared" {
  // The same one-hole literal written with `$|`. The hole must reach the token
  // text as `\{` -- that is what the unknown-escape branch produces for a
  // QUOTED literal too -- and the token must carry the count.
  let toks = lex("$|v=\\{xs[0]}")
  let strings = toks.filter(fn(t) { t.kind == TString })
  inspect(strings.length(), content="1")
  inspect(only_string_text(toks), content="v=\\{xs[0]}")
  inspect(only_string_holes(toks), content="1")
  inspect(interp_gap_count(toks), content="1")
}

///|
test "the markers: a `#|` chunk is raw, so the same text declares nothing" {
  // Same bytes, raw marker. `\{` here is two characters the author typed, so it
  // is not an interpolation and must not be declared.
  let toks = lex("#|v=\\{xs[0]}")
  let strings = toks.filter(fn(t) { t.kind == TString })
  inspect(strings.length(), content="1")
  inspect(only_string_text(toks), content="v=\\{xs[0]}")
  inspect(only_string_holes(toks), content="0")
  inspect(interp_gap_count(toks), content="0")
}

///|
test "the markers: a literal that mixes them declares only the `$|` holes" {
  // One literal, four chunk lines, three holes -- and the two raw lines
  // contribute none of them. A counter that read the joined text would say
  // five; the one this tree ships says three.
  let src = "#|raw \\{a}\n$|live \\{b}\n#|raw \\{c}\n$|live \\{d} \\{e}\n"
  let toks = lex(src)
  let strings = toks.filter(fn(t) { t.kind == TString })
  inspect(strings.length(), content="1")
  inspect(interp_gap_count(toks), content="3")
  // The joined text keeps every hole, raw ones included: the VALUE of the
  // literal is what the author typed, and the count is a separate question.
  inspect(
    only_string_text(toks),
    content="raw \\{a}\nlive \\{b}\nraw \\{c}\nlive \\{d} \\{e}",
  )
}

///|
test "the markers: a `$|` chunk is unescaped the way a quoted literal is" {
  // The escape half of the same language rule. If a `$|` branch copied the
  // chunk verbatim this test would read the two characters `\` and `t`.
  let toks = lex("$|a\\tb")
  let strings = toks.filter(fn(t) { t.kind == TString })
  inspect(strings.length(), content="1")
  inspect(only_string_text(toks), content="a\tb")
}
