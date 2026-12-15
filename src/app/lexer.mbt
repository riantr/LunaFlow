///|
#derive(Eq)
pub(all) enum TokKind {
  TOk
  TIdent
  TInt
  TDouble
  TString
  TChar
  TOp
  TNewline
  TEOF
}

///|
pub extend TokKind with Eq::{not_equal, equal}

///|
pub struct Tok {
  kind : TokKind
  text : String
  line : Int32
  col : Int32
  ///
  /// HOW MANY INTERPOLATION HOLES THIS TOKEN'S TEXT CARRIES.
  ///
  /// Zero for every token that is not a string, and for a string it is the
  /// count of `\{` the ANALYSER MUST DECLARE -- which is not the count of `\{`
  /// in the text. A multi-line literal has two kinds of chunk line: `#|` is RAW
  /// text, so a `\{` on it is two characters the author typed, and `$|` is
  /// interpolating text, so a `\{` on it is a hole. The joined text cannot tell
  /// them apart, so the lexer counts while it still knows which chunk it is in.
  holes : Int32
  ///
  /// THE BODY OF EACH HOLE AND ITS LINE, `\{` and `}` excluded, in order.
  ///
  /// `holes` is a COUNT; this is the text the reader needs to turn a hole
  /// back into an expression site, plus the SOURCE LINE the hole sits on: a
  /// `$|` multiline literal may put its chunks on different lines, and a
  /// claim about the hole must land on the hole's line, not the literal's
  /// opening line. It is collected from the same chunks that `holes` counts
  /// -- `$|` and quoted literal chunks, never a `#|` raw chunk -- and a
  /// hole's body ends at the `}` that matches its `\{`, nested braces
  /// included (a quoted literal inside the hole is skipped as text, so a
  /// `}` inside it does not close the hole), so
  /// `\{if ok { "PASS" } else { "FAIL" }}` yields one body. A `\{` with no
  /// matching `}` yields no body and stays counted in `holes`, which is why
  /// the length of this array is NOT claimed to equal `holes` on malformed
  /// text: the parser reads what it can and declares the rest.
  hole_bodies : Array[(String, Int32)]
}

///|
pub fn Tok::is_text(self : Tok, text : String) -> Bool {
  self.text == text
}

///|
pub fn Tok::is_ident(self : Tok) -> Bool {
  self.kind == TIdent
}

///|
/// The TYPE SUFFIX of an INTEGER literal, when it has one.
///
/// MoonBit spells the type of a literal in the literal itself: `15L` is an
/// `Int64`, `15U` a `UInt`, and `0UL` a `UInt64`.  MEASURED with the
/// toolchain (moon 0.1.20261207): `15L`, `15U`, `0UL` and
/// `0xFFFF_FFFF_FFFF_FFFFUL` are accepted; lowercase `15l`, `15u` and `0ul`
/// are rejected.  The lexer used to take only ONE character of suffix, so
/// `0UL` was split into the number `0U` and the identifier `L`: the rest of
/// the expression that held the literal was left behind as statements of its
/// own, and the literal was never seen as a `UInt64`.  The suffix belongs to
/// the literal.
fn take_int_suffix(src : String, i : Int32, col : Int32) -> (Int32, Int32) {
  if i >= src.length() {
    return (i, col)
  }
  let d = src.get_char(i).unwrap_or(' ')
  if d == 'U' && i + 1 < src.length() && src.get_char(i + 1) == Some('L') {
    return (i + 2, col + 2)
  }
  if d == 'L' || d == 'l' || d == 'u' || d == 'U' {
    (i + 1, col + 1)
  } else {
    (i, col)
  }
}

///|
/// The TYPE SUFFIX of a DOUBLE literal, when it has one: `f`/`F` for a
/// `Float32`.  MEASURED with the toolchain (2026-12-12): `1.5f` is accepted.
fn take_double_suffix(src : String, i : Int32, col : Int32) -> (Int32, Int32) {
  if i >= src.length() {
    return (i, col)
  }
  let d = src.get_char(i).unwrap_or(' ')
  if d == 'f' || d == 'F' {
    (i + 1, col + 1)
  } else {
    (i, col)
  }
}

///|
pub fn lex(src : String) -> Array[Tok] {
  lex_at(src, 1)
}

///|
/// Lex `src` as if it started on source line `base_line`.
///
/// A contract clause is parsed out of ONE line of a file, so its tokens have to
/// carry the absolute line of that clause. Lexing the clause text on its own
/// gave every token line 1, and every contract expression then claimed to be
/// on line 1 of the file -- which is where a reader looked and did not find it.
pub fn lex_at(src : String, base_line : Int32) -> Array[Tok] {
  let toks : Array[Tok] = []
  let n = src.length()
  let mut i = 0
  let mut line = base_line
  let mut col = 1
  while i < n {
    let c = src.get_char(i).unwrap_or(' ')
    if c == '\n' {
      toks.push({
        kind: TNewline,
        text: "\n",
        line,
        col,
        holes: 0,
        hole_bodies: [],
      })
      i = i + 1
      line = line + 1
      col = 1
      continue
    }
    if is_space(c) {
      i = i + 1
      col = col + 1
      continue
    }
    if c == '/' && i + 1 < n && src.get_char(i + 1) == Some('/') {
      while i < n && src.get_char(i) != Some('\n') {
        i = i + 1
        col = col + 1
      }
      continue
    }
    if c == '/' && i + 1 < n && src.get_char(i + 1) == Some('*') {
      i = i + 2
      col = col + 2
      let mut depth = 1
      while i < n && depth > 0 {
        let d = src.get_char(i).unwrap_or(' ')
        if d == '/' && i + 1 < n && src.get_char(i + 1) == Some('*') {
          depth = depth + 1
          i = i + 2
          col = col + 2
        } else if d == '*' && i + 1 < n && src.get_char(i + 1) == Some('/') {
          depth = depth - 1
          i = i + 2
          col = col + 2
        } else if d == '\n' {
          line = line + 1
          col = 1
          i = i + 1
        } else {
          i = i + 1
          col = col + 1
        }
      }
      continue
    }
    if (c == '#' || c == '$') && i + 1 < n && src.get_char(i + 1) == Some('|') {
      let (ni, nline, ncol) = lex_block_string(src, i, line, col, toks)
      i = ni
      line = nline
      col = ncol
      continue
    }
    if c == '"' {
      let start_line = line
      let start_col = col
      i = i + 1
      col = col + 1
      let buf = StringBuilder()
      let mut closed = false
      while i < n && !closed {
        let d = src.get_char(i).unwrap_or(' ')
        if d == '\\' && i + 1 < n {
          let e = src.get_char(i + 1).unwrap_or(' ')
          if e == 'n' {
            buf.write_char('\n')
          } else if e == 't' {
            buf.write_char('\t')
          } else if e == 'r' {
            buf.write_char('\r')
          } else if e == '"' {
            buf.write_char('"')
          } else if e == '\\' {
            buf.write_char('\\')
          } else if e == 'u' || e == 'U' {
            buf.write_char('?')
          } else {
            buf.write_char('\\')
            buf.write_char(e)
          }
          i = i + 2
          col = col + 2
        } else if d == '"' {
          closed = true
          i = i + 1
          col = col + 1
        } else if d == '\n' {
          closed = true
        } else {
          buf.write_char(d)
          i = i + 1
          col = col + 1
        }
      }
      let text = buf.to_string()
      toks.push({
        kind: TString,
        text,
        line: start_line,
        col: start_col,
        holes: count_interp_holes(text),
        hole_bodies: hole_bodies_in(text, start_line),
      })
      continue
    }
    if c == '\'' {
      let start_line = line
      let start_col = col
      let (ni, ncol, text) = lex_quoted(src, i, col)
      toks.push({
        kind: TChar,
        text,
        line: start_line,
        col: start_col,
        holes: 0,
        hole_bodies: [],
      })
      i = ni
      col = ncol
      continue
    }
    if is_digit(c) {
      let start = i
      let start_col = col
      if c == '0' &&
        i + 1 < n &&
        (src.get_char(i + 1) == Some('x') || src.get_char(i + 1) == Some('X')) {
        // A hex literal may carry `_` separators: MEASURED with the toolchain
        // (moon 0.1.20261207), `0xFFFF_FFFF_FFFF_FFFFUL` is one accepted
        // literal.  Without `_` in this scan the literal split at the first
        // separator, and the identifier-shaped tail was never read as part
        // of it.
        i = i + 2
        col = col + 2
        while i < n {
          let d = src.get_char(i).unwrap_or(' ')
          if is_digit(d) ||
            d == '_' ||
            (d.to_int() >= 97 && d.to_int() <= 102) ||
            (d.to_int() >= 65 && d.to_int() <= 70) {
            i = i + 1
            col = col + 1
          } else {
            break
          }
        }
        let (si, scol) = take_int_suffix(src, i, col)
        i = si
        col = scol
        toks.push({
          kind: TInt,
          text: src[start:i].to_owned(),
          line,
          col: start_col,
          holes: 0,
          hole_bodies: [],
        })
      } else {
        let mut is_double = false
        while i < n {
          let d = src.get_char(i).unwrap_or(' ')
          if is_digit(d) || d == '_' {
            i = i + 1
            col = col + 1
          } else if d == '.' && i + 1 < n && src.get_char(i + 1) != Some('.') {
            is_double = true
            i = i + 1
            col = col + 1
          } else if d == 'e' || d == 'E' {
            is_double = true
            i = i + 1
            col = col + 1
            if i < n &&
              (src.get_char(i) == Some('+') || src.get_char(i) == Some('-')) {
              i = i + 1
              col = col + 1
            }
          } else {
            break
          }
        }
        let (si, scol) = if is_double {
          take_double_suffix(src, i, col)
        } else {
          take_int_suffix(src, i, col)
        }
        i = si
        col = scol
        let text = src[start:i].to_owned()
        toks.push({
          kind: if is_double {
            TDouble
          } else {
            TInt
          },
          text,
          line,
          col: start_col,
          holes: 0,
          hole_bodies: [],
        })
      }
      continue
    }
    if is_ident_start(c) {
      let start = i
      let start_col = col
      while i < n {
        let d = src.get_char(i).unwrap_or(' ')
        if is_ident_char(d) {
          i = i + 1
          col = col + 1
        } else {
          break
        }
      }
      // A BYTE literal: `b'x'`. The `b` is the TYPE MARKER, not a name: the
      // MoonBit toolchain reads `b'\x00'` as ONE byte (checked against it),
      // and the old lexer read it as the identifier `b`, the character `x` and
      // the integer `00` -- three tokens, and the third one ate whatever came
      // next: the newline that ended the line, or the `)` that closed the
      // call around it. The newline is the worse of the two: every line
      // after the first byte literal in a file was then reported one line
      // too early, and one line too early again for every further byte
      // literal in the same file.
      if i - start == 1 &&
        src.get_char(start) == Some('b') &&
        i < n &&
        src.get_char(i) == Some('\'') {
        let (ni, ncol, text) = lex_quoted(src, i, col)
        toks.push({
          kind: TChar,
          text,
          line,
          col: start_col,
          holes: 0,
          hole_bodies: [],
        })
        i = ni
        col = ncol
        continue
      }
      // The effect marker `~` belongs to the name it follows: `x~` is ONE
      // identifier, not an identifier and an operator. Left as a separate
      // token it became a statement of its own -- and a statement that
      // follows a `return` is unreachable code.
      if i < n && src.get_char(i).unwrap_or(' ') == '~' {
        i = i + 1
        col = col + 1
      }
      toks.push({
        kind: TIdent,
        text: src[start:i].to_owned(),
        line,
        col: start_col,
        holes: 0,
        hole_bodies: [],
      })
      continue
    }
    let start_col = col
    // A RANGE operator is THREE or FOUR characters: `..<` and `..<=`. It has
    // to be read before the two-character operators, or `..<` would be lexed
    // as `..` followed by `<` -- and then the range would look like a `..`
    // with a comparison after it, which is not what the source says.
    //
    // MEASURED against the toolchain: `0..<3` yields 0,1,2 and `0..<=3` yields
    // 0,1,2,3, so `..<` has an EXCLUSIVE end and `..<=` an INCLUSIVE one. A
    // bare `a..b` is a parse error in MoonBit ("Missing `=` after `..`"), so
    // there is no two-character range to read.
    let three = if i + 2 < n { src[i:i + 3].to_owned() } else { "" }
    let four = if i + 3 < n { src[i:i + 4].to_owned() } else { "" }
    if four == "..<=" {
      toks.push({
        kind: TOp,
        text: four,
        line,
        col: start_col,
        holes: 0,
        hole_bodies: [],
      })
      i = i + 4
      col = col + 4
      continue
    }
    if three == "..<" {
      toks.push({
        kind: TOp,
        text: three,
        line,
        col: start_col,
        holes: 0,
        hole_bodies: [],
      })
      i = i + 3
      col = col + 3
      continue
    }
    let two = if i + 1 < n { src[i:i + 2].to_owned() } else { "" }
    let is_two = two == "==" ||
      two == "!=" ||
      two == "<=" ||
      two == ">=" ||
      two == "&&" ||
      two == "||" ||
      two == "<<" ||
      two == ">>" ||
      two == "+=" ||
      two == "-=" ||
      two == "*=" ||
      two == "/=" ||
      two == "%=" ||
      two == "=>" ||
      two == "->" ||
      two == ".." ||
      two == "::" ||
      two == "??" ||
      two == "|>"
    if is_two {
      toks.push({
        kind: TOp,
        text: two,
        line,
        col: start_col,
        holes: 0,
        hole_bodies: [],
      })
      i = i + 2
      col = col + 2
    } else {
      toks.push({
        kind: TOp,
        text: c.to_string(),
        line,
        col: start_col,
        holes: 0,
        hole_bodies: [],
      })
      i = i + 1
      col = col + 1
    }
  }
  toks.push({ kind: TEOF, text: "", line, col, holes: 0, hole_bodies: [], })
  toks
}

///|
/// Lex a SINGLE-QUOTED literal: a CHAR (`'x'`) or a BYTE (`b'x'`).
///
/// `start` points at the OPENING QUOTE and `start_col` is its column. The
/// result is the position AFTER the literal, the column after it, and the
/// DECODED text of the literal.
///
/// TWO RULES, and both of them are there because the old lexer broke them:
///
///   * The literal NEVER crosses a newline. A literal that is not closed on
///     its own line stops at the end of that line, and the newline is left
///     to the caller. The old lexer let a char literal eat the newline, and
///     the line numbers of the whole file after it were one too low -- one
///     more too low for every further literal in the same file. A finding
///     was then reported on the line ABOVE the code it was about, and on a
///     blank line or a doc comment when the drift was big enough.
///   * The escapes are the ones MoonBit writes: `\n`, `\r`, `\t`, `\b`, `\f`,
///     `\0`, `\\`, `\'`, `\"`, `\xHH` and `\u{HHHHHH}`. The old lexer
///     resolved only `\n` and `\t`, so it read `\x00` as the character `x`
///     followed by the integer `00` -- and the closing quote of the literal
///     was never found.
///
/// The value of a literal is its character, and the tool models a character
/// as a one-character string. A byte above 127 is therefore two bytes of
/// UTF-8 where the source has one byte; the length of a byte literal is the
/// one thing this model cannot state exactly, and nothing in the analysis
/// reads it.
fn lex_quoted(
  src : String,
  start : Int32,
  start_col : Int32,
) -> (Int32, Int32, String) {
  let n = src.length()
  let mut i = start + 1
  let buf = StringBuilder()
  while i < n {
    let d = src.get_char(i).unwrap_or(' ')
    if d == '\n' {
      // An unterminated literal stops at the end of its line. The newline
      // belongs to the CALLER: consuming it here would take one line off
      // the count of every line after this one.
      break
    }
    if d == '\'' {
      i = i + 1
      break
    }
    if d == '\\' && i + 1 < n {
      let e = src.get_char(i + 1).unwrap_or(' ')
      if e == 'x' && i + 3 < n {
        let h1 = hex_value(src.get_char(i + 2).unwrap_or(' '))
        let h2 = hex_value(src.get_char(i + 3).unwrap_or(' '))
        if h1 >= 0 && h2 >= 0 {
          buf.write_char(Int32::unsafe_to_char(h1 * 16 + h2))
          i = i + 4
          continue
        }
      } else if e == 'u' && i + 2 < n && src.get_char(i + 2) == Some('{') {
        let (code, end) = read_unicode_escape(src, i + 3)
        if code >= 0 {
          buf.write_char(Int32::unsafe_to_char(code))
          i = end
          continue
        }
      }
      buf.write_char(
        match e {
          'n' => '\n'
          'r' => '\r'
          't' => '\t'
          'b' => '\b'
          'f' => '\f'
          '\\' => '\\'
          '\'' => '\''
          '"' => '"'
          _ => e
        },
      )
      i = i + 2
      continue
    }
    buf.write_char(d)
    i = i + 1
  }
  (i, start_col + (i - start), buf.to_string())
}

///|
/// Read a `\u{HHHHHH}` escape: the CODE POINT and the position AFTER the
/// closing brace. When the text is not that escape, the code point is -1 and
/// the position is the one it was given.
fn read_unicode_escape(src : String, from : Int32) -> (Int32, Int32) {
  let n = src.length()
  let mut j = from
  let mut code = 0
  let mut digits = 0
  while j < n {
    let h = src.get_char(j).unwrap_or(' ')
    if h == '}' {
      break
    }
    let v = hex_value(h)
    if v < 0 || digits >= 6 {
      return (-1, from)
    }
    code = code * 16 + v
    digits = digits + 1
    j = j + 1
  }
  if digits == 0 || j >= n || src.get_char(j) != Some('}') || code > 0x10FFFF {
    return (-1, from)
  }
  (code, j + 1)
}

///|
/// The value of a HEXADECIMAL DIGIT, or -1 when the character is not one.
fn hex_value(c : Char) -> Int32 {
  let n = c.to_int()
  if n >= 48 && n <= 57 {
    n - 48
  } else if n >= 97 && n <= 102 {
    n - 87
  } else if n >= 65 && n <= 70 {
    n - 55
  } else {
    -1
  }
}

///|
/// HOW MANY `\{` SEQUENCES A PIECE OF STRING TEXT HOLDS.
///
/// This is the count the analyser DECLARES as a gap, and it is a count of text
/// rather than of sites: `interp_gap_count` used to join every string token's
/// text and split it, which cannot tell a hole from the two characters `\` and
/// `{`. The lexer knows which chunk it is in, so it asks this question per
/// chunk -- of the INTERPOLATING ones only.
fn count_interp_holes(text : String) -> Int32 {
  if text == "" {
    0
  } else {
    text.split("\\{").to_array().length() - 1
  }
}

///|
/// THE BODY OF EVERY HOLE IN ONE INTERPOLATING CHUNK'S TEXT.
///
/// A hole opens at `\{` and ends at the `}` that MATCHES it, counting nested
/// braces: `\{if ok { "PASS" } else { "FAIL" }}` is ONE hole whose body spans
/// both braces. The body is returned as the text between the two, so the
/// parser can read it as an expression. Only the text of an INTERPOLATING
/// chunk is passed here -- a `#|` raw chunk is never unescaped and never
/// carries holes -- and a `\{` with no matching `}` returns nothing, staying
/// counted in `holes` and declared.
///
/// MEASURED on the corpus (2026-12-15, `interp_balance.mjs`): the snapshot
/// writes 5,203 `\{`, 5,201 of them close on the same line, and the 2 that do
/// not are regex text in `moonbit_Checkmarx/rules.mbt` (lines 106 and 125),
/// which the 46-site census already excludes. One of the 46 closes only if
/// braces are counted: `\{if ok { "PASS" } else { "FAIL" }}`, QiAnXin
/// `cmd/ml/main.mbt:39`.
fn hole_bodies_in(text : String, line : Int32) -> Array[(String, Int32)] {
  let out : Array[(String, Int32)] = []
  let n = text.length()
  let mut i = 0
  while i < n {
    let d = text.get_char(i).unwrap_or(' ')
    if d == '\\' && i + 1 < n && text.get_char(i + 1) == Some('{') {
      let start = i + 2
      let mut j = start
      let mut depth = 1
      let mut in_quote = false
      while j < n && depth > 0 {
        let e = text.get_char(j).unwrap_or(' ')
        if in_quote {
          // A QUOTED LITERAL INSIDE THE HOLE IS TEXT: its `}` or `{` is not
          // a brace of the expression. Without this, `\{f("}")}` ended at the
          // `}` inside the string and the hole's body was cut in two.
          if e == '"' {
            in_quote = false
          }
          j = j + 1
        } else if e == '"' {
          in_quote = true
          j = j + 1
        } else if e == '{' {
          depth = depth + 1
          j = j + 1
        } else if e == '}' {
          depth = depth - 1
          if depth > 0 {
            j = j + 1
          }
        } else {
          j = j + 1
        }
      }
      if depth == 0 {
        let buf = StringBuilder()
        let mut k = start
        while k < j {
          buf.write_char(text.get_char(k).unwrap_or(' '))
          k = k + 1
        }
        out.push((buf.to_string(), line))
        i = j + 1
      } else {
        i = n
      }
    } else {
      i = i + 1
    }
  }
  out
}

///|
/// UNESCAPE ONE `$|` CHUNK, with the same rules a quoted literal uses.
///
/// MEASURED against the 2024-10-21 language update: `$|` ENABLES interpolation
/// and escape sequences, so a `\{` on such a line is an interpolation hole and
/// must reach the token text as `\{`, which is what the unknown-escape branch
/// below produces. A `#|` line is raw and is not passed through here at all.
///
/// The rules are the ones the `"` branch of `lex` applies, kept here as a
/// separate function because a chunk is ONE LINE: the newline case does not
/// exist, and copying the whole quoted-literal loop would have to pretend it
/// did.
fn unescape_interp_chunk(s : String) -> String {
  let n = s.length()
  let buf = StringBuilder()
  let mut i = 0
  while i < n {
    let d = s.get_char(i).unwrap_or(' ')
    if d == '\\' && i + 1 < n {
      let e = s.get_char(i + 1).unwrap_or(' ')
      if e == 'n' {
        buf.write_char('\n')
      } else if e == 't' {
        buf.write_char('\t')
      } else if e == 'r' {
        buf.write_char('\r')
      } else if e == '"' {
        buf.write_char('"')
      } else if e == '\\' {
        buf.write_char('\\')
      } else if e == 'u' || e == 'U' {
        buf.write_char('?')
      } else {
        buf.write_char('\\')
        buf.write_char(e)
      }
      i = i + 2
    } else {
      buf.write_char(d)
      i = i + 1
    }
  }
  buf.to_string()
}

///|
/// Lex a MoonBit multiline string literal -- the `#|` and `$|` forms.
///
/// `#|` opens the literal and the text after the marker is the first chunk.
/// Every following line whose first non-blank characters are `#|` is one more
/// chunk, and the value is the chunks joined with "\n".
///
/// Measured against the toolchain BY VALUE. "Does `moon check` accept it"
/// settles nothing here: the toolchain accepts every shape of this construct.
///
///   #|AAA / #|BBB           -> "AAA\nBBB"    the join is a NEWLINE
///   #|AAA / #| / #|BBB      -> "AAA\n\nBBB"  a bare `#|` is an EMPTY chunk
///   #| / #|BBB              -> "\nBBB"       a bare OPENING `#|` is an empty chunk
///   #|  x                   -> "  x"         the chunk is NOT trimmed
///   #|AAA / <blank> / #|BBB -> "AAA\nBBB"   a blank line is skipped
///   #|AAA / plain           -> "AAA"         `plain` is CODE and ends the literal
///
/// There is no `|#` terminator -- a bare `#` is a lexing error in MoonBit --
/// and a bare `#|` line does NOT close the literal: it is an empty chunk, and
/// the literal carries on to the next `#|` line.
///
/// AND THE MARKER IS PER LINE: `$|` INTERPOLATES, `#|` IS RAW. Measured against
/// the 2024-10-21 MoonBit language update, which added per-line control inside
/// a multiline literal, so both markers open one literal and the two may be
/// mixed in the same literal. A `\{` on a `$|` line is an interpolation hole and
/// reaches the token text as `\{`; a `\{` on a `#|` line is two characters the
/// author typed. The token records that difference in `holes`, because the
/// joined text cannot: this lexer used to accept `#|` only, so a `$|` literal
/// was read as an operator and code, and the counter declared holes inside raw
/// text while losing them inside interpolating text.
///
/// The newline that ends the LAST chunk line is the statement separator before
/// whatever follows the literal, so it is emitted as a `TNewline` token. The
/// newlines between chunk lines are string content, and are not.
fn lex_block_string(
  src : String,
  start : Int32,
  start_line : Int32,
  start_col : Int32,
  toks : Array[Tok],
) -> (Int32, Int32, Int32) {
  let n = src.length()
  let mut pos = start + 2
  let mut line = start_line
  let mut col = start_col + 2
  let buf = StringBuilder()
  let mut holes = 0
  let bodies : Array[(String, Int32)] = []
  // THE OPENING MARKER DECIDES WHAT THE FIRST CHUNK IS: `$|` interpolates and
  // `#|` is raw. Measured against the 2024-10-21 language update, which added
  // per-line control inside a multiline literal, so BOTH markers open one and
  // they may be mixed in the same literal.
  let opening_raw = src.get_char(start).unwrap_or('#') == '#'
  // The rest of the opening line is the first chunk, even when it is empty.
  let cbuf = StringBuilder()
  while pos < n && src.get_char(pos) != Some('\n') {
    let d = src.get_char(pos).unwrap_or(' ')
    cbuf.write_char(d)
    pos = pos + 1
    col = col + 1
  }
  let first = cbuf.to_string()
  if opening_raw {
    buf.write_string(first)
  } else {
    let text = unescape_interp_chunk(first)
    holes = holes + count_interp_holes(text)
    for b in hole_bodies_in(text, start_line) {
      bodies.push(b)
    }
    buf.write_string(text)
  }
  // The newline that ended the opening line: a chunk separator while the
  // literal continues, the end of the literal when it does not. `nl_pending`
  // tracks exactly that.
  let mut nl_line = line
  let mut nl_col = col
  let mut nl_pending = false
  if pos < n {
    nl_line = line
    nl_col = col
    nl_pending = true
    pos = pos + 1
    col = 1
    line = line + 1
  }
  while pos < n {
    // At the start of a line. A blank line is skipped: it is neither a chunk
    // nor the end of the literal.
    let mut j = pos
    let mut jcol = col
    while j < n {
      let d = src.get_char(j).unwrap_or(' ')
      if d == ' ' || d == '\t' {
        j = j + 1
        jcol = jcol + 1
      } else {
        break
      }
    }
    if j >= n {
      pos = j
      col = jcol
      break
    }
    let d = src.get_char(j).unwrap_or(' ')
    if d == '\n' {
      // A blank line. The newline before it was a separator, not the end of
      // the literal; the blank line's own newline is the one in play now.
      nl_pending = false
      nl_line = line
      nl_col = jcol
      nl_pending = true
      pos = j + 1
      col = 1
      line = line + 1
      continue
    }
    if !((d == '#' || d == '$') && j + 1 < n && src.get_char(j + 1) == Some('|')) {
      // The first non-blank character is not a chunk marker: this line is CODE,
      // and the literal ends before it. `pos` still points at the start of that
      // line, so the caller lexes it normally.
      break
    }
    // A chunk line: skip the leading whitespace and the marker, and take the
    // rest of the line as the chunk text. The newline before it was a chunk
    // separator, not the end of the literal. `$|` INTERPOLATES -- its text is
    // unescaped the way a quoted literal's is, and its holes are counted -- and
    // `#|` is raw, so its text is taken as typed and holds no hole.
    nl_pending = false
    buf.write_char('\n')
    let raw = d == '#'
    let kbuf = StringBuilder()
    let mut k = j + 2
    let mut kcol = jcol + 2
    while k < n && src.get_char(k) != Some('\n') {
      let e = src.get_char(k).unwrap_or(' ')
      kbuf.write_char(e)
      k = k + 1
      kcol = kcol + 1
    }
    let chunk = kbuf.to_string()
    if raw {
      buf.write_string(chunk)
    } else {
      let text = unescape_interp_chunk(chunk)
      holes = holes + count_interp_holes(text)
      for b in hole_bodies_in(text, line) {
        bodies.push(b)
      }
      buf.write_string(text)
    }
    pos = k
    col = kcol
    if k < n {
      nl_line = line
      nl_col = kcol
      nl_pending = true
      pos = k + 1
      col = 1
      line = line + 1
    }
  }
  toks.push({
    kind: TString,
    text: buf.to_string(),
    line: start_line,
    col: start_col,
    holes,
    hole_bodies: bodies,
  })
  if nl_pending {
    // The newline that ended the literal: the separator before whatever comes
    // next. Without it the statement after the literal ran into it.
    toks.push({
      kind: TNewline,
      text: "\n",
      line: nl_line,
      col: nl_col,
      holes: 0,
      hole_bodies: [],
    })
  }
  (pos, line, col)
}
