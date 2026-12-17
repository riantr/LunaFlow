///|
struct P {
  toks : Array[Tok]
  file : String
  mut i : Int32
  mut next_id : Int32
  mut paren : Int32
  issues : Array[ParseIssue]
  mut parsed : Int32
  mut unsupported : Int32
  /// The SHAPE of every unsupported statement, counted beside the total.
  ///
  /// The total says HOW MANY things the parser could not model.  On its own
  /// it does not say WHICH ones, and a reader who wants to know where the
  /// next improvement should go has to guess -- and a guess that gets
  /// published as a fact is how a corpus ends up described by a number no
  /// tool measured.  So every increment carries its shape, and the shapes are
  /// published beside the total they add up to.
  unsupported_shapes : Map[String, Int32]
  /// The number of STATEMENTS the parser refused to model, as opposed to the
  /// number of things it could not model.  The two are not the same count:
  /// a statement whose EXPRESSION is not understood is still a modelled
  /// statement, and it counts in `unsupported` without counting here.  The
  /// difference is the size of the two kinds of gap, and it is only visible
  /// if both numbers are published.
  mut unsupported_kinds : Int32
  /// The EXPRESSIONS the analyser replaced with "unknown", counted beside the
  /// statements.  A statement the parser refused is counted; an expression it
  /// could not model is a different event, and the largest ones -- the arms
  /// of a `match` EXPRESSION -- sit inside a statement the analyser DID
  /// model, so the statement count does not see them at all.
  mut unsupported_expressions : Int32
  /// The label the analyser gave each of those expressions, counted.  The
  /// label is the analyser's own, so a reader can find the code that
  /// produced it.
  unsupported_expression_shapes : Map[String, Int32]
  /// WHAT THE MATCHES IN THIS FILE LOOK LIKE.  The arms are still invisible
  /// to the analysis, but they are no longer invisible to the COUNT, so the
  /// next round's plan can be sized by the tool that has to carry it out.
  inventory : MatchInventory
  /// HOW MANY INTERPOLATION HOLES WERE READ AS EXPRESSIONS, not only counted.
  ///
  /// `parse_file` declares every hole `interp_gap_count` counts before the
  /// loop starts (the counter is read from the token stream, so a hole in a
  /// construct the parser refuses is still declared). A hole whose body is
  /// parsed as an expression site is no longer a gap, and this is the number
  /// subtracted from that declaration after the loop.
  ///
  /// ONE TOKEN'S HOLES ARE COUNTED ONCE, in `interp_read_at`, which holds the
  /// number of holes read for each token position (zero = not read). The
  /// first version assumed a token is parsed at most once; MEASURED it is
  /// not: a match arm's guard is parsed from the `if`, and
  /// `if code >= 400 => call(...)` reads the `=>` as an arrow lambda whose
  /// body swallows the arm body, which is then parsed a second time from the
  /// `=>` (moonbit_WireShark `src/decode/application.mbt`). The holes in that
  /// body were taken back twice and `unsupported_expressions` went BELOW the
  /// shape sum.
  mut holes_read : Int32
  interp_read_at : Array[Int32]
  mut depth : Int32
  /// The FUNCTION LITERALS seen while parsing this file. A closure is a
  /// task body when it is handed to a spawn call, so the concurrency model
  /// needs its body -- not a marker that says "there was a closure here".
  closures : Array[Func]
  /// The token index of the `=>` that ends the arm guard being parsed, or
  /// -1 when no guard is being read.
  ///
  /// An arm guard (`e if e > 0 => body`) is an expression that ends AT the
  /// arm's arrow. The postfix reader treats a `=>` after an expression as an
  /// arrow lambda, so reading the guard `e > 0` past its own arrow turned
  /// the `0` into an arrow lambda and counted a phantom `arrow lambda` gap;
  /// stopping at this exact token keeps the guard an expression and stops
  /// arrow-lambda parsing there.
  mut stop_arrow_at : Int32
}

///|
/// Maximum expression/statement nesting the structural parser will descend.
/// Untrusted modules can nest `if`/`(` far enough to exhaust the native stack
/// (measured: `if` × 5000 and `(` × 2000 abort with 0xC0000409). Beyond this
/// limit the construct degrades to a recorded parse issue, not a crash.
const MAX_PARSE_DEPTH : Int32 = 256

///|
fn P::new(file : String, toks : Array[Tok]) -> P {
  {
    toks,
    file,
    i: 0,
    next_id: 0,
    paren: 0,
    issues: [],
    parsed: 0,
    unsupported: 0,
    unsupported_shapes: Map([]),
    unsupported_kinds: 0,
    unsupported_expressions: 0,
    unsupported_expression_shapes: Map([]),
    inventory: MatchInventory::new(),
    stop_arrow_at: -1,
    holes_read: 0,
    interp_read_at: Array::make(toks.length(), 0),
    depth: 0,
    closures: [],
  }
}

///|
/// COUNT THE SHAPE, NOT ONLY THE TOTAL.
///
/// One increment, one shape: the breakdown cannot drift away from the total,
/// because the breakdown IS the total, counted by cause.  The shape names are
/// the parser's own -- the same strings the `SUnsupported` kinds carry -- so
/// a reader can find the code that produced a shape by its name.
fn P::note_unsupported(self : P, shape : String) -> Unit {
  self.unsupported = self.unsupported + 1
  let n = self.unsupported_shapes.get_or_default(shape, 0) + 1
  self.unsupported_shapes[shape] = n
}

///|
/// COUNT THE EXPRESSION, WITH THE LABEL THE ANALYSER GAVE IT.
///
/// The statement counter and the expression counter are different events, and
/// the difference matters: a `match` EXPRESSION is an expression the
/// analyser could not model, inside a statement it DID model, so the
/// statement count never sees it.  This counter sees it.
fn P::note_unsupported_expression(self : P, shape : String) -> Unit {
  self.note_unsupported_expression_n(shape, 1)
}

///|
/// THE SAME NOTE, FOR A COUNT THAT IS ALREADY KNOWN.
///
/// The caller that counts string interpolations already has the number, and it
/// cannot afford a loop to hand them over one at a time: `parse_file` is at its
/// own step budget on this repository's source, so a per-hole loop there trips
/// the budget twice and the self-scan register sees a claim the analyser did not
/// used to make.
fn P::note_unsupported_expression_n(
  self : P,
  shape : String,
  k : Int32,
) -> Unit {
  if k <= 0 {
    return
  }
  self.unsupported_expressions = self.unsupported_expressions + k
  let n = self.unsupported_expression_shapes.get_or_default(shape, 0) + k
  self.unsupported_expression_shapes[shape] = n
}

///|
fn P::note_depth_limit(self : P) -> Unit {
  let t = self.peek()
  self.issues.push({
    file: self.file,
    line: t.line,
    message: "nesting deeper than \{MAX_PARSE_DEPTH}; the rest of the construct is skipped and counted as a gap",
  })
  self.note_unsupported("depth-limit")
}

///|
/// Consume the rest of the current construct after a depth-limit trip: stop at a
/// newline or a `;` on the balanced level, or before a closer that belongs to an
/// enclosing construct. Skipping a *region* (not one token) is what keeps the
/// "statements understood" count honest on hostile input.
fn P::skip_rest_of_construct(self : P) -> Unit {
  let mut depth = 0
  while !self.eof() {
    let t = self.peek()
    if depth == 0 {
      if t.kind == TNewline ||
        is_op(t, ";") ||
        is_op(t, ")") ||
        is_op(t, "]") ||
        is_op(t, "}") {
        return
      }
    }
    if is_op(t, "(") || is_op(t, "[") || is_op(t, "{") {
      depth = depth + 1
    } else if is_op(t, ")") || is_op(t, "]") || is_op(t, "}") {
      depth = depth - 1
    }
    ignore(self.bump())
  }
}

///|
fn P::too_deep_expr(self : P) -> Expr {
  let t = self.peek()
  self.note_depth_limit()
  self.skip_rest_of_construct()
  self.note_unsupported_expression("nesting-limit")
  Expr::unknown(span_from(t, t, self.file), "nesting-limit")
}

///|
fn P::peek(self : P) -> Tok {
  // The index is bounded at BOTH ends, like `peek_at`'s.  The lower bound was
  // an invariant rather than a check -- `self.i` starts at 0 and `bump` only
  // increments it -- but `P::peek_at` states it, and the self-scan reported
  // `TAINT-INDEX` here: the analyser cannot see that `self.i` is never
  // negative, so the bound is stated rather than assumed.
  if self.i >= 0 && self.i < self.toks.length() {
    self.toks[self.i]
  } else {
    { kind: TEOF, text: "", line: 0, col: 0, holes: 0, hole_bodies: [], }
  }
}

///|
fn P::peek_at(self : P, off : Int32) -> Tok {
  let j = self.i + off
  if j >= 0 && j < self.toks.length() {
    self.toks[j]
  } else {
    { kind: TEOF, text: "", line: 0, col: 0, holes: 0, hole_bodies: [], }
  }
}

///|
fn P::bump(self : P) -> Tok {
  let t = self.peek()
  if self.i < self.toks.length() {
    self.i = self.i + 1
  }
  t
}

///|
fn P::at(self : P, text : String) -> Bool {
  self.peek().text == text
}

///|
/// True when the current token is the structural character `text`.
///
/// Only an operator token counts. A string or a character literal whose
/// content is `{` is a value, not a brace: `match rsplit_at(seg, "{") {`
/// stopped the arm scanner at the string, the braces were counted from
/// there, and the block ran on past the end of the function -- taking the
/// functions after it with it.
fn P::at_op(self : P, text : String) -> Bool {
  let t = self.peek()
  t.kind == TOp && t.text == text
}

///|
/// True when the token is the structural character `text`. Same rule as
/// `at_op`: a literal that happens to spell a bracket is not a bracket.
fn is_op(tok : Tok, text : String) -> Bool {
  tok.kind == TOp && tok.text == text
}

///|
fn P::at_off(self : P, off : Int32, text : String) -> Bool {
  self.peek_at(off).text == text
}

///|
fn P::eof(self : P) -> Bool {
  self.peek().kind == TEOF
}

///|
fn P::skip_newlines(self : P) -> Unit {
  while self.peek().kind == TNewline || self.peek().text == ";" {
    ignore(self.bump())
  }
}

///|
fn P::skip_all_newlines(self : P) -> Unit {
  while self.peek().kind == TNewline {
    ignore(self.bump())
  }
}

///|
/// Skip the rest of the current LINE. A declaration the analyzer cannot
/// read is consumed up to the end of its line, so the declarations after it
/// are still read.
fn P::skip_to_line_end(self : P) -> Unit {
  while !self.eof() {
    let t = self.peek()
    if t.kind == TNewline {
      ignore(self.bump())
      return
    }
    ignore(self.bump())
  }
}

///|
fn P::next_stmt_id(self : P) -> Int32 {
  let id = self.next_id
  self.next_id = self.next_id + 1
  id
}

///|
fn P::last_tok(self : P) -> Tok {
  let j = if self.i > 0 { self.i - 1 } else { 0 }
  if j < self.toks.length() {
    self.toks[j]
  } else {
    self.peek()
  }
}

///|
fn span_from(start : Tok, stop : Tok, file : String) -> Span {
  Span::new(
    file,
    start.line,
    start.col,
    stop.line,
    stop.col + stop.text.length(),
  )
}

///|
fn render_tokens(toks : Array[Tok], from : Int32, to : Int32) -> String {
  let out = StringBuilder()
  let mut started = false
  // The range starts at ZERO, not at `from` itself. `from` is a token index,
  // and the callers all pass one -- but the guard was only an UPPER bound, so
  // a negative `from` read before the first token, and `toks[j - 1]` read one
  // before that. MEASURED: the self-scan reported `index may be out of bounds
  // on some inputs` here, with the evidence `index [-1000000,999999]`, and
  // this is the half of the guard that was missing.
  let start = if from < 0 { 0 } else { from }
  let mut j = start
  while j < to && j < toks.length() {
    let t = toks[j]
    if t.kind != TNewline {
      let prev = if j > start { Some(toks[j - 1]) } else { None }
      let kw_before = match prev {
        Some(p) =>
          p.text == "in" ||
          p.text == "for" ||
          p.text == "if" ||
          p.text == "while" ||
          p.text == "return" ||
          p.text == "let" ||
          p.text == "match" ||
          p.text == "else"
        None => false
      }
      let no_space_before = (t.text == "[" && !kw_before) ||
        t.text == "," ||
        t.text == ")" ||
        t.text == "]" ||
        t.text == "}" ||
        t.text == "." ||
        t.text == "::" ||
        t.text == "("
      let prev_open = match prev {
        Some(p) =>
          p.text == "(" ||
          p.text == "[" ||
          p.text == "." ||
          p.text == "::" ||
          p.text == "@"
        None => true
      }
      if started && !no_space_before && !prev_open {
        out.write_char(' ')
      }
      out.write_string(t.text)
      started = true
    }
    j = j + 1
  }
  out.to_string()
}

///|
/// The type an INTEGER literal names, when it names one.
///
/// `15L` is an `Int64`, `15U` a `UInt` and `0UL` a `UInt64`.  The suffix is
/// part of the literal: MEASURED with the toolchain (moon 0.1.20261207),
/// `15L`, `15U`, `0UL` and `0xFFFF_FFFF_FFFF_FFFFUL` are accepted spellings
/// while `15l`, `15u` and `0ul` are rejected.  The two-character suffix is
/// checked first: `UL` ends in `L`, so testing only the last character would
/// misread a `UInt64` literal as an `Int64` one.
fn int_literal_type(s : String) -> String? {
  if s.length() < 2 {
    return None
  }
  let last = s.get_char(s.length() - 1).unwrap_or(' ')
  if s.length() >= 3 && s.get_char(s.length() - 2) == Some('U') && last == 'L' {
    Some("UInt64")
  } else if last == 'L' || last == 'l' {
    Some("Int64")
  } else if last == 'u' || last == 'U' {
    Some("UInt")
  } else {
    None
  }
}

///|
/// The type a DOUBLE literal names, when it names one: `1.5f` is a
/// `Float32`.  MEASURED with the toolchain (2026-12-12): `1.5f` is accepted.
fn double_literal_type(s : String) -> String? {
  if s.length() < 2 {
    return None
  }
  let last = s.get_char(s.length() - 1).unwrap_or(' ')
  if last == 'f' || last == 'F' {
    Some("Float32")
  } else {
    None
  }
}

///|

///|
/// The value of a SUFFIXED integer literal: the token text without its
/// type suffix, read in 64 bits so a documented `0xFFFF_FFFF_FFFF_FFFFUL`
/// is the value it spells rather than a wrapped 32-bit one.
fn parse_typed_int(s : String, ty : String) -> Int64 {
  let cut = if ty == "UInt64" { 2 } else { 1 }
  let body = if s.length() > cut { s[0:s.length() - cut].to_owned() } else { s }
  let text = body.replace_all(old="_", new="").to_string()
  if text.length() > 2 &&
    text.get_char(0) == Some('0') &&
    (text.get_char(1) == Some('x') || text.get_char(1) == Some('X')) {
    let mut v : Int64 = 0L
    let mut i = 2
    while i < text.length() {
      let c = text.get_char(i).unwrap_or('0')
      let d = if is_digit(c) {
        c.to_int() - 48
      } else if c.to_int() >= 97 && c.to_int() <= 102 {
        c.to_int() - 87
      } else if c.to_int() >= 65 && c.to_int() <= 70 {
        c.to_int() - 55
      } else {
        0
      }
      v = v * 16L + d.to_int64()
      i = i + 1
    }
    v
  } else {
    let mut v : Int64 = 0L
    let mut i = 0
    while i < text.length() {
      let c = text.get_char(i).unwrap_or('0')
      if is_digit(c) {
        v = v * 10L + (c.to_int() - 48).to_int64()
      }
      i = i + 1
    }
    v
  }
}

///|
fn parse_int_literal(s : String) -> Int32 {
  if s.length() > 2 &&
    s.get_char(0) == Some('0') &&
    (s.get_char(1) == Some('x') || s.get_char(1) == Some('X')) {
    let mut v = 0
    let mut i = 2
    while i < s.length() {
      let c = s.get_char(i).unwrap_or('0')
      let d = if is_digit(c) {
        c.to_int() - 48
      } else if c.to_int() >= 97 && c.to_int() <= 102 {
        c.to_int() - 87
      } else if c.to_int() >= 65 && c.to_int() <= 70 {
        c.to_int() - 55
      } else {
        0
      }
      v = v * 16 + d
      i = i + 1
    }
    v
  } else {
    parse_int(s.replace_all(old="_", new="").to_string(), 0)
  }
}

///|
fn parse_double_literal(s : String) -> Double {
  let t = s.replace_all(old="_", new="").to_string()
  let mut i = 0
  let mut sign = 1.0
  if t.get_char(0) == Some('-') {
    sign = -1.0
    i = 1
  }
  let mut int_part = 0.0
  while i < t.length() && is_digit(t.get_char(i).unwrap_or(' ')) {
    int_part = int_part * 10.0 +
      (t.get_char(i).unwrap_or('0').to_int() - 48).to_double()
    i = i + 1
  }
  let mut frac = 0.0
  let mut scale = 1.0
  if i < t.length() && t.get_char(i) == Some('.') {
    i = i + 1
    while i < t.length() && is_digit(t.get_char(i).unwrap_or(' ')) {
      frac = frac * 10.0 +
        (t.get_char(i).unwrap_or('0').to_int() - 48).to_double()
      scale = scale * 10.0
      i = i + 1
    }
  }
  let mut value = int_part + frac / scale
  if i < t.length() &&
    (t.get_char(i) == Some('e') || t.get_char(i) == Some('E')) {
    i = i + 1
    let mut esign = 1.0
    if i < t.length() && t.get_char(i) == Some('-') {
      esign = -1.0
      i = i + 1
    } else if i < t.length() && t.get_char(i) == Some('+') {
      i = i + 1
    }
    let mut e = 0.0
    while i < t.length() && is_digit(t.get_char(i).unwrap_or(' ')) {
      e = e * 10.0 + (t.get_char(i).unwrap_or('0').to_int() - 48).to_double()
      i = i + 1
    }
    let mut k = 0.0
    while k < e {
      value = value * 10.0
      k = k + 1.0
    }
    if esign < 0.0 {
      let mut k2 = 0.0
      while k2 < e {
        value = value / 10.0
        k2 = k2 + 1.0
      }
    }
  }
  sign * value
}

///|
fn binop_of(text : String) -> BinOp? {
  match text {
    "+" => Some(OpAdd)
    "-" => Some(OpSub)
    "*" => Some(OpMul)
    "/" => Some(OpDiv)
    "%" => Some(OpMod)
    "==" => Some(OpEq)
    "!=" => Some(OpNe)
    "<" => Some(OpLt)
    "<=" => Some(OpLe)
    ">" => Some(OpGt)
    ">=" => Some(OpGe)
    "&&" => Some(OpAnd)
    "||" => Some(OpOr)
    "&" => Some(OpBitAnd)
    "|" => Some(OpBitOr)
    "^" => Some(OpBitXor)
    "<<" => Some(OpShl)
    ">>" => Some(OpShr)
    _ => None
  }
}

///|
fn prec_of(op : BinOp) -> Int32 {
  match op {
    OpOr => 1
    OpAnd => 2
    OpBitOr => 3
    OpBitXor => 4
    OpBitAnd => 5
    OpEq | OpNe => 6
    OpLt | OpLe | OpGt | OpGe => 7
    OpShl | OpShr => 8
    OpAdd | OpSub => 9
    OpMul | OpDiv | OpMod => 10
    // THE PATTERN TEST sits at the COMPARISON level. MEASURED on the
    // toolchain (2026-12-06): the compiler reports `x is Some(v) == true`
    // as "Operator `is` and `==` are ambiguous, add parenthesis to
    // disambiguate" -- the two are at the same level -- and it reports no
    // such warning for `x is Some(v) && v > 0`, so `is` binds tighter than
    // `&&`.
    OpIs => 6
  }
}

///|
fn parse_expr(p : P, min_prec : Int32) -> Expr {
  if p.depth >= MAX_PARSE_DEPTH {
    return p.too_deep_expr()
  }
  p.depth = p.depth + 1
  let mut left = parse_unary(p)
  while true {
    if p.paren > 0 {
      p.skip_all_newlines()
    } else if min_prec == 0 &&
      p.peek().kind == TNewline &&
      p.next_line_starts_with_pipe() {
      // A PIPE CONTINUES ON THE NEXT LINE when that line starts with `|>`.
      // MEASURED in the corpus: 13 of its 102 pipe sites start a line after
      // the closing `)` of a multi-line call (`ThreadSanitizer/sync.mbt:106`,
      // `channel.mbt:62`, ...). Without this the continuation line was left
      // behind as a statement of its own. Only the outermost loop reads it:
      // an inner operand loop leaves the newline to it.
      p.skip_all_newlines()
    }
    let t = p.peek()
    // THE PIPE OPERATOR `|>`: below every binary operator, and its operand is
    // a name or a call.
    //
    // MEASURED with the toolchain (2026-12-15): `1 + 2 |> twice` is
    // `twice(3)`; `1 |> twice |> twice` is `twice(twice(1))`; `1 |> mix(5)` is
    // `mix(1, 5)` -- the piped value is the FIRST argument; `1 |> (twice)` is
    // accepted; `1 |> twice == 2` and `1 |> twice + 1` are both rejected as
    // "Unsupported expression after the pipe operator.".
    //
    // Before this the operator had no rule, so the statement-level tail
    // swallow turned the whole statement into an `unmodelled expression`: the
    // value that crossed the pipe was never evaluated and the call after it
    // was never seen.
    if min_prec == 0 && t.kind == TOp && t.text == "|>" {
      ignore(p.bump())
      p.skip_all_newlines()
      let right = parse_unary(p)
      let span = left.span.merge(right.span)
      left = match right.kind {
        EName(n) => Expr::new(span, ECall(n, [left]))
        ECall(n, args) => {
          let all : Array[Expr] = [left]
          for a in args {
            all.push(a)
          }
          Expr::new(span, ECall(n, all))
        }
        _ => {
          // The toolchain rejects an operand other than a name or a call, so
          // a shape that reaches this branch is not modelled and is declared
          // as a gap instead of being guessed at.
          p.note_unsupported_expression("unmodelled expression")
          Expr::new(span, EUnknown("pipe"))
        }
      }
      continue
    }
    // THE PATTERN TEST: `x is None`.
    //
    // The lexer reads `is` as an IDENTIFIER -- `is` starts with a letter,
    // and the lexer's identifier rule takes letters -- so the operator is
    // found by its TEXT here and not by the token's kind. MEASURED on the
    // toolchain (2026-12-06): `is` is an operator, it binds tighter than
    // `&&`, and it is at the same level as `==`.
    //
    // Before this, `x is None` was read as the expression `x` and the rest
    // of the test was swallowed as an unmodelled tail: the condition said
    // nothing, so the branch that the test selects was not narrowed, and
    // the Option the test guards was reported as possibly None.
    let op = if t.kind == TOp {
      binop_of(t.text)
    } else if t.kind == TIdent && t.text == "is" {
      Some(OpIs)
    } else {
      None
    }
    match op {
      Some(op) => {
        let prec = prec_of(op)
        if prec < min_prec {
          break
        }
        let op_tok = p.bump()
        // The operand of a binary operator may sit on the next line: MoonBit
        // continues the expression when the line ENDS with the operator. The
        // newline was consumed as if it were the operand, so the rest of the
        // expression was left behind and each continuation line became a
        // statement of its own.
        p.skip_all_newlines()
        let right = parse_expr(p, prec + 1)
        let span = left.span.merge(right.span)
        left = Expr::new(span, EBin(op, left, right))
        ignore(op_tok)
      }
      None => break
    }
  }
  p.depth = p.depth - 1
  left
}

///|
fn parse_unary(p : P) -> Expr {
  if p.depth >= MAX_PARSE_DEPTH {
    return p.too_deep_expr()
  }
  p.depth = p.depth + 1
  let t = p.peek()
  // The operator is matched by KIND as well as by text. The lexer keeps a
  // string literal's CONTENT as the token's text, so the literal `"!"` has
  // the text `!` -- the same text as the negation operator. Matching on the
  // text alone made the parser read the string as an operator, which shredded
  // the expression it belonged to: `return "!" + f(x)` became a return with an
  // unmodelled expression plus a leftover fragment, and the fragment that
  // followed the exit was then reported as unreachable code. MEASURED on
  // `riantr/moonbit_static_analysis@0.5.0`: `d_goal_text` in
  // `src/flow/datalog_parse.mbt:612` was reported as DEAD-CODE, and the
  // statement is reachable -- it is the `return` inside the `if`.
  let out = if is_op(t, "-") {
    let start = p.bump()
    let e = parse_unary(p)
    Expr::new(span_from(start, p.last_tok(), p.file), EUn(UnNeg, e))
  } else if is_op(t, "!") {
    let start = p.bump()
    let e = parse_unary(p)
    Expr::new(span_from(start, p.last_tok(), p.file), EUn(UnNot, e))
  } else {
    parse_postfix(p)
  }
  p.depth = p.depth - 1
  out
}

///|
fn parse_postfix(p : P) -> Expr {
  let mut e = parse_primary(p)
  while true {
    if p.paren > 0 {
      p.skip_all_newlines()
    } else if p.peek().kind == TNewline && p.next_line_starts_with_dot() {
      // A METHOD CHAIN continues on the next line when that line starts with
      // a dot.  MEASURED with the toolchain (2026-12-12): `path` on one line
      // and `.split("/")` on the next is ONE expression, and the toolchain
      // compiles it.
      //
      // Without this the chain links were left behind: each link became a
      // statement of its own, the closing `)` of the call was left behind
      // with it, and the statements that followed a `return` were reported as
      // unreachable code.
      p.skip_all_newlines()
    } else if p.peek().kind == TNewline && p.next_line_starts_with_catch() {
      // A `catch` clause on the NEXT line still belongs to the expression
      // in front of it: `try @shell.Cmd(...)\n catch { ... }`, or a call
      // whose close paren ends a line and the clause starts the next.
      p.skip_all_newlines()
    }
    let t = p.peek()
    if is_op(t, "(") {
      let args = parse_call_args(p)
      let name = match e.kind {
        EName(n) => n
        _ => e.render()
      }
      let span = span_from(
        {
          kind: TIdent,
          text: "",
          line: e.span.start_line,
          col: e.span.start_col,
          holes: 0,
          hole_bodies: [],
        },
        p.last_tok(),
        p.file,
      )
      e = Expr::new(span, ECall(name, args))
    } else if is_op(t, "[") {
      let start = p.peek()
      ignore(p.bump())
      p.paren = p.paren + 1
      // A SLICE with NO LOWER BOUND: `a[:n]`.  The `:` has to be read
      // BEFORE the index expression: the index parser reads a `:` as an
      // unknown expression and eats it, so the slice was not recognised as
      // one, the `]` was left behind, and it became a statement of its own
      // -- which a `return` before it turned into a DEAD-CODE claim.
      // MEASURED on the qoder corpus (2026-12-06): the claim was filed on
      // `moonbitlang/x@0.5.9` `fs/file_read.mbt:41`,
      // `return buffer.unsafe_reinterpret_as_bytes()[:n].to_owned()`.
      let mut idx = Expr::unknown(span_from(start, start, p.file), "")
      let mut has_lower = false
      let mut is_slice = false
      let mut slice_end : Expr? = None
      if p.at_op(":") {
        is_slice = true
        ignore(p.bump())
        p.skip_all_newlines()
        if !p.at_op("]") {
          slice_end = Some(parse_expr(p, 0))
          p.skip_all_newlines()
        }
        // A step `a[:n:k]` is accepted; the step is not modelled.
        if p.at_op(":") {
          ignore(p.bump())
          p.skip_all_newlines()
          if !p.at_op("]") {
            ignore(parse_expr(p, 0))
            p.skip_all_newlines()
          }
        }
      } else {
        idx = parse_expr(p, 0)
        has_lower = true
        p.skip_all_newlines()
        // A SLICE `a[i:j]` is not an index. Leaving the `:j]` behind shredded
        // the statement it belonged to -- `return line[i + 1:j].to_string()`
        // became a return with an unmodelled expression plus three fragments --
        // and the fragments that followed an exit were then reported as
        // unreachable code.
        if p.at_op(":") {
          is_slice = true
          ignore(p.bump())
          p.skip_all_newlines()
          if !p.at_op("]") {
            slice_end = Some(parse_expr(p, 0))
            p.skip_all_newlines()
          }
          // A step `a[i:j:k]` is accepted; the step is not modelled.
          if p.at_op(":") {
            ignore(p.bump())
            p.skip_all_newlines()
            if !p.at_op("]") {
              ignore(parse_expr(p, 0))
              p.skip_all_newlines()
            }
          }
        }
      }
      p.paren = p.paren - 1
      if p.at_op("]") {
        ignore(p.bump())
      }
      let span = Span::new(
        p.file,
        start.line,
        start.col,
        p.last_tok().line,
        p.last_tok().col,
      )
      if is_slice {
        e = Expr::new(
          span,
          ESlice(e, if has_lower { Some(idx) } else { None }, slice_end),
        )
      } else {
        e = Expr::new(span, EIndex(e, idx))
      }
    } else if is_op(t, ".") {
      ignore(p.bump())
      p.skip_all_newlines()
      let f = p.bump()
      if p.at_op("(") {
        let args = parse_call_args(p)
        let span = Span::new(
          p.file,
          e.span.start_line,
          e.span.start_col,
          p.last_tok().line,
          p.last_tok().col,
        )
        e = Expr::new(span, EMethod(e, f.text, args))
      } else {
        let span = Span::new(
          p.file,
          e.span.start_line,
          e.span.start_col,
          f.line,
          f.col + f.text.length(),
        )
        e = Expr::new(span, EField(e, f.text))
      }
    } else if is_op(t, "::") {
      // A qualified path. The `::` used to be left behind, and the fragments
      // after it became statements of their own -- so `return CART::Leaf(...)`
      // reported its own tail as unreachable code.
      //
      // `::` has three shapes, and the one after it decides which:
      //   `CART::Leaf`      a qualified name        -> a field read
      //   `Rec::{ value: 1 }` a qualified record    -> one struct literal
      //   anything else      not valid MoonBit      -> drop the operator
      //
      // Reading the `{` of a qualified record literal as if it were a field
      // name ended the enclosing block early, which lost every function after
      // it. `::` is NOT a list-cons operator: `1 :: [2]` is a parse error in
      // the real toolchain, so it is never an infix operator here.
      ignore(p.bump())
      let nxt = p.peek()
      if nxt.kind == TIdent {
        let f = p.bump()
        let span = Span::new(
          p.file,
          e.span.start_line,
          e.span.start_col,
          f.line,
          f.col + f.text.length(),
        )
        e = Expr::new(span, EField(e, f.text))
      } else if is_op(nxt, "{") {
        let start = p.peek()
        skip_balanced_braces(p)
        e = Expr::new(
          span_from(start, p.last_tok(), p.file),
          EUnknown("struct literal"),
        )
      } else {
        // An operator in a position the language does not allow. Drop it
        // instead of leaving it to become a statement of its own, and say so
        // in the unsupported count rather than pretending it was understood.
        p.note_unsupported("stray operator")
      }
    } else if is_op(t, "=>") {
      // THE GUARD'S OWN ARROW IS NOT A LAMBDA: the guard expression of an
      // arm ends at this token, so stop reading the guard here.
      if p.i == p.stop_arrow_at {
        break
      }
      // An ARROW LAMBDA: `x => body`.  The body is an expression, and the
      // lambda as a whole is one value.
      //
      // MEASURED on the qoder corpus (2026-12-12): in `.any(c => f(c))` the
      // body was left behind, so the closing `)` of the call was left behind
      // with it, and a `)` that followed a `return` was reported as
      // unreachable code.
      ignore(p.bump())
      p.skip_all_newlines()
      let body = parse_expr(p, 0)
      ignore(body)
      p.note_unsupported_expression("arrow lambda")
      e = Expr::unknown(span_from(t, p.last_tok(), p.file), "arrow lambda")
    } else if t.text == "catch" {
      // A `catch` HANDLER BLOCK, READ AS ARMS.
      //
      // `e catch { pat => body }` is ONE expression: the base `e` and the
      // handler's arms. Before this the clause was consumed at the statement
      // level and its block skipped whole -- `catch handler` was the largest
      // counted shape. Reading it HERE, where the suffix binds to the
      // expression in front of it, attaches the arms to the expression they
      // belong to; a `noraise` clause that follows is read the same way. A
      // handler block that cannot be delimited stays a declared gap.
      ignore(p.bump())
      p.skip_all_newlines()
      let mut catch_arms : Array[MatchArm] = []
      if p.at_op("{") {
        let open = p.i
        let end = p.match_block_end(open)
        if end >= 0 {
          catch_arms = p.parse_handler_arms(open, end)
        } else {
          skip_balanced_braces(p)
          p.note_unsupported_expression("catch handler")
        }
      } else {
        p.note_unsupported_expression("catch handler")
        ignore(parse_expr(p, 0))
      }
      let mut noraise_arms : Array[MatchArm] = []
      let save_nr = p.i
      p.skip_all_newlines()
      if p.at("noraise") {
        ignore(p.bump())
        p.skip_all_newlines()
        if p.at_op("{") {
          let open = p.i
          let end = p.match_block_end(open)
          if end >= 0 {
            noraise_arms = p.parse_handler_arms(open, end)
          } else {
            skip_balanced_braces(p)
            p.note_unsupported_expression("noraise handler")
          }
        } else {
          p.note_unsupported_expression("noraise handler")
          ignore(parse_expr(p, 0))
        }
      } else {
        p.i = save_nr
      }
      let span = Span::new(
        p.file,
        e.span.start_line,
        e.span.start_col,
        p.last_tok().line,
        p.last_tok().col,
      )
      e = Expr::new(span, ECatch(e, catch_arms, noraise_arms))
    } else if t.text == "?" {
      ignore(p.bump())
    } else {
      break
    }
  }
  e
}

///|
/// Skip to the `)` that closes a call whose arguments were not fully
/// modelled.
///
/// A cast (`x as Int64`) is an expression the parser does not model, so the
/// argument list of `f(a as Int64)` was not closed by the parser: the `)` was
/// left behind, it became a statement of its own, and a `)` that followed a
/// `return` was reported as unreachable code.  MEASURED on the qoder corpus
/// (2026-12-12): five of the 863 files the analyser reads have a cast inside
/// a call's arguments.
fn skip_to_call_close(p : P) -> Unit {
  let mut depth = 0
  while !p.eof() {
    let t = p.peek()
    if is_op(t, "(") || is_op(t, "[") || is_op(t, "{") {
      depth = depth + 1
      ignore(p.bump())
      continue
    }
    if is_op(t, ")") {
      if depth == 0 {
        ignore(p.bump())
        return
      }
      depth = depth - 1
      ignore(p.bump())
      continue
    }
    if is_op(t, "]") || is_op(t, "}") {
      if depth == 0 {
        // The call was never closed: stop rather than eat the end of the
        // block around it.
        return
      }
      depth = depth - 1
      ignore(p.bump())
      continue
    }
    ignore(p.bump())
  }
}

///|
fn parse_call_args(p : P) -> Array[Expr] {
  let args : Array[Expr] = []
  if !p.at_op("(") {
    return args
  }
  ignore(p.bump())
  p.paren = p.paren + 1
  p.skip_all_newlines()
  while !p.at_op(")") && !p.eof() {
    let e = parse_expr(p, 0)
    p.skip_all_newlines()
    if p.at_op("=") {
      // A named argument: `f(name = value)`. Without this the `=` and the
      // value were left behind, the value became a statement of its own, and
      // the closing `)` of the call was never consumed.
      ignore(p.bump())
      p.skip_all_newlines()
      let v = parse_expr(p, 0)
      args.push(
        Expr::unknown(e.span.merge(v.span), e.render() + " = " + v.render()),
      )
      p.skip_all_newlines()
    } else {
      args.push(e)
    }
    if p.at_op(",") {
      ignore(p.bump())
      p.skip_all_newlines()
    } else {
      break
    }
  }
  p.skip_all_newlines()
  if p.at_op(")") {
    ignore(p.bump())
  } else {
    // The arguments were not fully modelled, so the call was not closed.
    // The closing `)` belongs to the call, and the call belongs to the
    // statement: leaving it behind made it a statement of its own.
    skip_to_call_close(p)
  }
  p.paren = p.paren - 1
  args
}

///|
fn parse_primary(p : P) -> Expr {
  let t = p.peek()
  match t.kind {
    TInt => {
      ignore(p.bump())
      // A literal with a TYPE SUFFIX names a type the abstract domain does
      // not have: `15L` is an Int64, `15U` a UInt and `0UL` a UInt64, and
      // the domain's integer interval is 32 bits wide.  The honest seed for
      // such a value is the one an Int64 PARAMETER already gets -- TOP --
      // because a range claimed for it would be a range of the wrong type,
      // and the check on it would be a check the contract says is not made.
      match int_literal_type(t.text) {
        Some(ty) =>
          Expr::new(
            span_from(t, t, p.file),
            ETypedInt(parse_typed_int(t.text, ty), ty),
          )
        None =>
          Expr::new(span_from(t, t, p.file), EInt(parse_int_literal(t.text)))
      }
    }
    TDouble => {
      ignore(p.bump())
      match double_literal_type(t.text) {
        Some(ty) => Expr::unknown(span_from(t, t, p.file), ty + " literal")
        None =>
          Expr::new(
            span_from(t, t, p.file),
            EDouble(parse_double_literal(t.text)),
          )
      }
    }
    TString => {
      // THE TOKEN POSITION BEFORE THE BUMP: a match arm's guard can make the
      // parser read this same string token twice (see `interp_read_at`), and
      // the holes are taken back once.
      let at = p.i
      ignore(p.bump())
      let holes = read_hole_exprs(p.file, t)
      if holes.length() > 0 {
        if at >= 0 &&
          at < p.interp_read_at.length() &&
          p.interp_read_at[at] == 0 {
          p.interp_read_at[at] = holes.length()
          p.holes_read = p.holes_read + holes.length()
        }
        Expr::new(span_from(t, t, p.file), EInterp(t.text, holes))
      } else {
        Expr::new(span_from(t, t, p.file), EString(t.text))
      }
    }
    TChar => {
      ignore(p.bump())
      Expr::new(span_from(t, t, p.file), EString(t.text))
    }
    TIdent =>
      if t.text == "true" || t.text == "false" {
        ignore(p.bump())
        Expr::new(span_from(t, t, p.file), EBool(t.text == "true"))
      } else if t.text == "b" && p.peek_at(1).kind == TString {
        // A BYTE LITERAL: `b"abc"`. It is how MoonBit writes a `Bytes`, and
        // the lexer splits it into an identifier and a string, so the two are
        // joined here. Left alone, the identifier was read as a name and the
        // string as a second expression, and the call it belongs to lost an
        // argument -- which is exactly where a byte buffer crosses the C
        // boundary and its length has to be checked.
        ignore(p.bump())
        let s = p.bump()
        Expr::new(span_from(t, s, p.file), EBytes(s.text))
      } else if t.text == "if" {
        // An `if` EXPRESSION is one expression: the condition, both branches
        // and the `else` belong to it. The branches used to be discarded;
        // they are read as an `EIf` now -- see `parse_if_expr`.
        parse_if_expr(p)
      } else if t.text == "fn" ||
        (t.text == "async" && p.peek_at(1).text == "fn") {
        // A FUNCTION LITERAL. Its body is the whole point: a closure handed
        // to a spawn call is a TASK BODY, and the concurrency model needs the
        // statements inside it -- not a marker saying "there was a closure
        // here". Leaving the body behind shredded it into statements of the
        // enclosing function, and the statements that followed a `return` in
        // it were reported as unreachable code.
        //
        // The literal becomes a FUNCTION of its own, with a synthetic name
        // that says where it was written, and the expression carries that
        // name -- so the spawn site and the body can be joined without
        // changing the expression domain.
        let is_async = t.text == "async"
        let start = p.peek()
        if is_async {
          ignore(p.bump())
          p.skip_all_newlines()
        }
        ignore(p.bump())
        p.skip_all_newlines()
        let params = parse_params(p)
        let mut ret_ty = "Unit"
        p.skip_all_newlines()
        if p.at_op("->") {
          ignore(p.bump())
          ret_ty = collect_type(p, false, false)
          p.skip_all_newlines()
        }
        let mut body : Array[Stmt] = []
        // The body is a NEW SCOPE, so the call-argument depth of the closure's
        // surroundings does not reach into it.
        //
        // Without this, a closure written as a call argument --
        // `tasks.push(async fn() { ... })` -- was parsed with the argument
        // depth still raised, and the parser then treated every newline
        // inside the body as a CONTINUATION of the expression before it. Two
        // statements became one, and the await point between them -- the
        // exact thing the concurrency model looks for -- disappeared.
        let saved_paren = p.paren
        p.paren = 0
        if p.at_op("=>") {
          // The short form: `fn(x) { x + 1 }` is a block, and `fn(x) => x + 1`
          // is an expression. The expression form is a single statement.
          ignore(p.bump())
          p.skip_all_newlines()
          let e = parse_expr(p, 0)
          body.push(
            Stmt::new(
              p.next_stmt_id(),
              span_from(start, p.last_tok(), p.file),
              SExpr(e),
              "fn-literal",
            ),
          )
        } else if p.at_op("{") {
          body = parse_block(p)
        }
        p.paren = saved_paren
        let stop = p.last_tok()
        let id = "<fn@" + p.file + ":" + start.line.to_string() + ">"
        p.closures.push(Func::{
          name: id,
          params,
          ret_ty,
          body,
          span: span_from(start, stop, p.file),
          file: p.file,
          is_test: false,
          is_async,
          start_line: start.line,
          end_line: stop.line,
          contract: Contract::empty(),
        })
        Expr::new(span_from(t, p.last_tok(), p.file), EFn(id, is_async))
      } else if t.text == "match" {
        // A `match` EXPRESSION is one expression, and its arms belong to it:
        // they are read as arms now, not counted and skipped (see
        // `parse_match_expr`).
        parse_match_expr(p)
      } else if t.text == "try" {
        // A `try` EXPRESSION: `try e catch { ... }`. Its VALUE is the value
        // of `e` (exceptions are not modelled, the same rule as postfix
        // `e catch { ... }`), but `e` is read as an expression of its own.
        // Before this, `try` was a NAME and everything after it up to the
        // `catch` was swallowed as an unmodelled tail: `let x = try f(args[i])
        // catch {..}` became an unknown value and every claim inside `f(...)`
        // was invisible. The catch handler is still counted, not read.
        ignore(p.bump())
        p.skip_all_newlines()
        if p.at_op("{") {
          // A BLOCK-FORM `try { ... } catch { ... }` IN EXPRESSION POSITION
          // (`let ok = try { ... } catch { ... }`). The block statements have
          // no expression node to live in, so the expression stays a
          // declared gap, exactly as before: one unmodelled expression plus
          // the catch handler's own count. (The statement form is STry and
          // is read body-first in parse_stmt.)
          skip_balanced_braces(p)
          p.try_catch_tail()
          p.note_unsupported_expression("unmodelled expression")
          Expr::unknown(span_from(t, p.last_tok(), p.file), "try-block")
        } else {
          let inner = parse_expr(p, 0)
          p.try_catch_tail()
          inner
        }
      } else {
        ignore(p.bump())
        Expr::new(span_from(t, t, p.file), EName(t.text))
      }
    _ =>
      if t.text == "(" {
        ignore(p.bump())
        p.paren = p.paren + 1
        p.skip_all_newlines()
        let first = parse_expr(p, 0)
        // A TYPE ASCRIPTION IN PARENTHESES: `(e : T)`. The type is consumed
        // and the value is `e`'s value. Without this, `e` stopped at the `:`,
        // the `)` was left behind as a token of its own, and `try (e : T)
        // catch {..}` lost its catch clause and split into extra statements.
        if p.at_op(":") {
          ignore(p.bump())
          p.skip_all_newlines()
          ignore(collect_type(p, true, false))
        }
        // `(e catch { n => h })`: the clause is part of the GROUPED
        // expression, and it is consumed HERE so the group's own `)` closes
        // normally.  Leaving it to the statement level left the `)` and the
        // clause behind as tokens of their own.
        ignore(p.catch_clauses())
        let items : Array[Expr] = [first]
        p.skip_all_newlines()
        while p.at_op(",") {
          ignore(p.bump())
          p.skip_all_newlines()
          if p.at_op(")") {
            break
          }
          items.push(parse_expr(p, 0))
          p.skip_all_newlines()
        }
        p.paren = p.paren - 1
        if p.at_op(")") {
          ignore(p.bump())
        }
        let span = span_from(t, p.last_tok(), p.file)
        if items.length() == 1 {
          Expr::new(span, items[0].kind)
        } else {
          Expr::new(span, ETuple(items))
        }
      } else if t.text == "[" {
        ignore(p.bump())
        p.paren = p.paren + 1
        p.skip_all_newlines()
        let items : Array[Expr] = []
        while !p.at_op("]") && !p.eof() {
          items.push(parse_expr(p, 0))
          p.skip_all_newlines()
          if p.at_op(",") {
            ignore(p.bump())
            p.skip_all_newlines()
          } else {
            break
          }
        }
        p.paren = p.paren - 1
        if p.at_op("]") {
          ignore(p.bump())
        }
        Expr::new(span_from(t, p.last_tok(), p.file), EArray(items))
      } else if t.text == "@" {
        let start = p.bump()
        let name = p.bump()
        let span = span_from(start, name, p.file)
        Expr::new(span, EName("@" + name.text))
      } else if t.text == "{" {
        // A struct literal is ONE expression. Before this case the parser
        // consumed the `{` alone and left every field behind, so each field
        // became a statement of its own: `return { a: 1 }` shredded into
        // `return {`, `a`, `:`, `1`, `,` -- and the fields that followed the
        // `return` were then reported as unreachable code. It also ate the
        // closing brace of the enclosing block, which truncated the function.
        let start = p.peek()
        skip_balanced_braces(p)
        Expr::new(
          span_from(start, p.last_tok(), p.file),
          EUnknown("struct literal"),
        )
      } else if t.kind == TEOF ||
        t.text == "}" ||
        t.text == ")" ||
        t.text == "]" {
        Expr::unknown(span_from(t, t, p.file), "")
      } else {
        ignore(p.bump())
        Expr::unknown(span_from(t, t, p.file), t.text)
      }
  }
}

///|
fn collect_type(p : P, stop_at_paren : Bool, stop_at_raise : Bool) -> String {
  let start = p.i
  let mut depth = 0
  while !p.eof() {
    let t = p.peek()
    if t.kind == TNewline && depth == 0 {
      break
    }
    if is_op(t, ",") && depth == 0 {
      break
    }
    if is_op(t, ")") && depth == 0 && stop_at_paren {
      break
    }
    if is_op(t, "{") && depth == 0 {
      break
    }
    // A RETURN TYPE ENDS AT A TOP-LEVEL `raise` OR `noraise`: `-> Int raise
    // Error` has the return type "Int", not "Int raise Error"; so does
    // `-> Bool noraise`. `stop_at_raise` is only set for the return-type
    // position; a `raise` inside a function-typed parameter (`() -> Unit
    // raise CfgViolation`) sits at depth > 0 and is kept there.
    if stop_at_raise &&
      depth == 0 &&
      t.kind == TIdent &&
      (t.text == "raise" || t.text == "noraise") {
      break
    }
    // The type annotation ENDS at the `=`. Without this the type ran on
    // through the initializer: `let x : Int32 = 5` recorded the type as
    // "Int32 = 5", which is not a type name and cannot be matched against
    // one. It went unnoticed because every use of the type was a `contains`
    // on the PREFIX, and the prefix was still right.
    if is_op(t, "=") && depth == 0 {
      break
    }
    if is_op(t, "(") || is_op(t, "[") || is_op(t, "<") {
      depth = depth + 1
    } else if is_op(t, ")") || is_op(t, "]") || is_op(t, ">") {
      if depth == 0 {
        break
      }
      depth = depth - 1
    }
    ignore(p.bump())
  }
  let t = render_tokens(p.toks, start, p.i)
  if t == "" {
    "Unknown"
  } else {
    t
  }
}

///|
fn skip_balanced(p : P, open : String, close : String) -> Unit {
  if !p.at_op(open) {
    return
  }
  let mut depth = 0
  while !p.eof() {
    let t = p.bump()
    if is_op(t, open) {
      depth = depth + 1
    } else if is_op(t, close) {
      depth = depth - 1
      if depth == 0 {
        return
      }
    }
  }
}

///|
fn skip_balanced_braces(p : P) -> Unit {
  skip_balanced(p, "{", "}")
}

///|
fn skip_balanced_brackets(p : P) -> Unit {
  skip_balanced(p, "[", "]")
}

///|
fn skip_balanced_parens(p : P) -> Unit {
  skip_balanced(p, "(", ")")
}

///|
/// Does the next line start with a `.`?
///
/// A method chain continues on the next line when that line starts with a
/// dot.  MEASURED with the toolchain (2026-12-12): `path` on one line and
/// `.split("/")` on the next is one expression, and the toolchain compiles
/// it.
fn P::next_line_starts_with_dot(self : P) -> Bool {
  let mut off = 0
  while off < 64 {
    let t = self.peek_at(off)
    if t.kind == TNewline {
      off = off + 1
      continue
    }
    return t.kind == TOp && t.text == "."
  }
  false
}

///|
/// Does the next line start with a `catch` keyword?
///
/// A `catch` clause belongs to the expression in front of it, and a few are
/// written on the line after the expression (`try ...\n catch { ... }`, a
/// multi-line call whose closing `)` ends a line). `catch` is a keyword, so a
/// line that starts with it cannot begin a new statement; looking past the
/// newlines is safe.
fn P::next_line_starts_with_catch(self : P) -> Bool {
  let mut off = 0
  while off < 64 {
    let t = self.peek_at(off)
    if t.kind == TNewline {
      off = off + 1
      continue
    }
    return t.kind == TIdent && t.text == "catch"
  }
  false
}

///|
/// Does the next line start with the `|>` operator?
///
/// A pipe continues on the next line when that line starts with `|>`. The
/// token is a two-character operator and cannot begin a statement, so looking
/// past the newlines is safe.
fn P::next_line_starts_with_pipe(self : P) -> Bool {
  let mut off = 0
  while off < 64 {
    let t = self.peek_at(off)
    if t.kind == TNewline {
      off = off + 1
      continue
    }
    return t.kind == TOp && t.text == "|>"
  }
  false
}

///|
/// Fold the tail of an expression the parser does not model into the statement
/// it belongs to, and report whether there was one.
///
/// An operator with no rule -- `as`, `..`, the body of an arrow lambda --
/// used to leave its right-hand side behind, and each leftover fragment became
/// a statement of its own. A fragment that followed a `return` was then
/// reported as unreachable code, and a fragment that closed a block ended the
/// function early. The statement count was wrong either way.
///
/// The tail runs to the end of the line, and on to the next line when the line
/// ends with an operator: MoonBit continues an expression when the previous
/// line ends with the operator, and the same rule has to hold here or the tail
/// is shredded at the newline instead.
///
/// `stop_at_brace` is for a condition. A condition is followed by the block it
/// guards, so the `{` there is the block and not a struct literal; a value
/// expression is followed by a struct literal, so its `{` is consumed.
fn P::swallow_expr_tail(self : P, stop_at_brace : Bool) -> Bool {
  let mut swallowed = false
  while !self.eof() {
    // THE DEPTH OF THE BRACKETS THE TAIL OWED.  A call's own closing
    // delimiter belongs to the call, and the call belongs to the tail: the
    // `)` of `.any(...)` was left behind when the tail stopped at the first
    // `)` it met, and the `)` became a statement of its own.
    let mut depth = 0
    while !self.eof() {
      let t = self.peek()
      if t.kind == TNewline ||
        is_op(t, ";") ||
        is_op(t, "}") ||
        t.text == "else" {
        break
      }
      if t.text == "catch" {
        // A `catch` CLAUSE BELONGS TO THE EXPRESSION IN FRONT OF IT, not to
        // the statement around it.  This used to be a BREAK like `else`, and
        // the clause was left behind as tokens of its own -- which the
        // statement loop then read as statements, and which made a `match`
        // whose subject has one fall back WHOLE.
        //
        // AND CONSUMING IT IS NOT "THE EXPRESSION WAS NOT UNDERSTOOD".  The
        // caller reads this function's return value as "there was more after
        // the expression", and replaces the value with an unknown when it is
        // true.  Marking a consumed clause that way is what cost four true
        // claims on the corpus: MEASURED, `@string.parse_int(args[i]) catch
        // {..}` became `unmodelled expression`, the taint of `args[i]` went
        // with it, and three `TAINT-INDEX` rows and one `INDEX-OOB` row about
        // real code disappeared.  The clause's body is counted, the
        // expression's value is its own, and `swallowed` is left alone.
        ignore(self.catch_clauses())
        continue
      }
      if is_op(t, ")") || is_op(t, "]") {
        if depth == 0 {
          // It closes a bracket the tail did not open: it belongs to the
          // construct around the statement.
          break
        }
        // It closes a bracket the tail DID open, so the tail owns it.  The
        // check has to come BEFORE the break above: the branch that used to
        // handle this sat behind a break on `)` and `]`, so it could never
        // run, and the `)` of `.any(...)` was left behind as a statement of
        // its own.
        depth = depth - 1
        ignore(self.bump())
        swallowed = true
        continue
      }
      if is_op(t, "(") || is_op(t, "[") {
        depth = depth + 1
        ignore(self.bump())
        swallowed = true
        continue
      }
      if is_op(t, "{") {
        if stop_at_brace {
          break
        }
        skip_balanced_braces(self)
        swallowed = true
        continue
      }
      ignore(self.bump())
      swallowed = true
    }
    // A METHOD CHAIN continues on the next line when that line starts with a
    // dot.  MEASURED with the toolchain (2026-12-12): `path` on one line and
    // `.split("/")` on the next is ONE expression, and the toolchain compiles
    // it.  Without this rule the chain links were left behind, each became a
    // statement of its own, and the ones that followed a `return` were
    // reported as unreachable code.
    //
    // The check comes BEFORE the `!swallowed` return below: when the
    // expression filled the line exactly, there is nothing left to swallow ON
    // that line, and the chain still continues on the next one.
    if self.peek().kind == TNewline &&
      (self.next_line_starts_with_dot() || self.next_line_starts_with_pipe()) {
      self.skip_all_newlines()
      swallowed = true
      continue
    }
    if !swallowed {
      return false
    }
    let last = self.last_tok()
    if last.kind == TOp &&
      last.text != ";" &&
      last.text != "}" &&
      last.text != ")" &&
      last.text != "]" &&
      self.peek().kind == TNewline {
      ignore(self.bump())
      continue
    }
    return true
  }
  false
}

///|
/// Consume the `catch` / `noraise` clauses after a `try` expression, allowing
/// the keyword to sit on the line after the expression. When there is no
/// clause the token position is restored, so a newline still ends the
/// expression.
///
/// `noraise { v => v }` is a handler block of its own (its body is skipped
/// and counted as `noraise handler`, like a catch handler).
fn P::try_catch_tail(self : P) -> Unit {
  let save = self.i
  self.skip_all_newlines()
  if !self.at("catch") {
    self.i = save
    return
  }
  ignore(self.catch_clauses())
  self.noraise_tail()
}

///|
/// Consume an optional `noraise { ... }` tail, counting the skipped handler
/// as `noraise handler`. When there is none the token position is restored.
fn P::noraise_tail(self : P) -> Unit {
  let save = self.i
  self.skip_all_newlines()
  if !self.at("noraise") {
    self.i = save
    return
  }
  ignore(self.bump())
  self.skip_all_newlines()
  self.note_unsupported_expression("noraise handler")
  if self.at_op("{") {
    skip_balanced_braces(self)
  } else {
    ignore(parse_expr(self, 0))
  }
}

///|
/// The `catch` clauses that follow an expression, consumed and named.
///
/// `e catch { name => handler }` is ONE expression, and the clause binds to
/// the expression in front of it.  The parser used to stop at the keyword and
/// hand the rest of the statement back, which left the clause behind as
/// tokens of its own: MEASURED on the corpus (2026-12-12), **22** `match`
/// statements are written with a `catch` in their subject and every one of
/// them fell back WHOLE -- and a `let` whose value carries one gained six
/// statements that no source line contains.
///
/// THE HANDLER IS NOT READ, AND THE VALUE IS THE EXPRESSION'S OWN.  The body
/// of the handler is skipped whole and the shape is counted as an unmodelled
/// expression, so the gap is NAMED instead of being silently dropped.  What
/// the clause does to the VALUE is left to the analyser's existing model: it
/// does not model exceptions at all (`raise` is an open blind spot), so the
/// value of `e catch {..}` is the value of `e` -- the path that continues is
/// the one where nothing was raised.
///
/// MEASURED WHY THAT MATTERS: replacing the whole expression with an UNKNOWN
/// value is sound-looking and costs real claims.  With the value unknown the
/// taint of `e` is gone too, and three claims about `args[i]` and one about an
/// allocation size disappeared from the corpus -- all of them true.  A clause
/// the analyser cannot read must not be allowed to make it SEE LESS.
fn P::catch_clauses(self : P) -> Bool {
  let mut found = false
  while self.at("catch") {
    found = true
    ignore(self.bump())
    self.skip_all_newlines()
    self.note_unsupported_expression("catch handler")
    if self.at_op("{") {
      skip_balanced_braces(self)
    } else {
      ignore(parse_expr(self, 0))
    }
  }
  found
}

///|
/// An `if` EXPRESSION, MODELLED.
///
/// `if cond { ... } else { ... }` in expression position is ONE value: the
/// condition, both branches and the statements inside them belong to it.
/// Before this both branches were parsed and THROWN AWAY, so the statements,
/// calls and claims inside them were invisible to every layer -- and were
/// not even counted as statements of the function. The branches are read
/// with the statement's own rules: a `catch` in the condition belongs to the
/// condition, `else if` recurses into another if-expression wrapped in an
/// `SExpr` statement so its VALUE reaches the enclosing expression, and a
/// missing block stays a declared `if-expression` gap.
fn parse_if_expr(p : P) -> Expr {
  let t = p.peek()
  ignore(p.bump())
  p.skip_all_newlines()
  let cond = parse_expr(p, 0)
  ignore(p.catch_clauses())
  ignore(p.swallow_expr_tail(true))
  let before_block = p.i
  p.skip_all_newlines()
  if !p.at_op("{") {
    // A MISSING BLOCK leaves the newline where it was, so the next line is
    // not swallowed into the enclosing expression's tail as if the two were
    // on the same line.
    p.i = before_block
    p.note_unsupported_expression("if-expression")
    return Expr::unknown(span_from(t, p.last_tok(), p.file), "if-expression")
  }
  let then_body = parse_block(p)
  let else_body : Array[Stmt] = []
  let after_then = p.i
  p.skip_all_newlines()
  if p.at("else") {
    ignore(p.bump())
    p.skip_all_newlines()
    if p.at("if") {
      let it = p.peek()
      let nested = parse_if_expr(p)
      else_body.push(
        Stmt::new(
          p.next_stmt_id(),
          span_from(it, p.last_tok(), p.file),
          SExpr(nested),
          "else if",
        ),
      )
    } else {
      let b = parse_block(p)
      for s in b {
        else_body.push(s)
      }
    }
  } else {
    // The newline after `}` belongs to the statement around the expression.
    p.i = after_then
  }
  Expr::new(span_from(t, p.last_tok(), p.file), EIf(cond, then_body, else_body))
}

///|
/// A `match` EXPRESSION, MODELLED.
///
/// `match subject { pat => value ... }` in expression position is ONE value:
/// the subject is an expression, and the arms are the same arms an `SMatch`
/// statement carries -- `parse_match_arms` reads each pattern's bindings, the
/// guard and the body, and counts them in the same pass. Before this the
/// block was counted and then jumped over whole (`scan_match_arms`), so the
/// statements, calls and claims inside every arm were invisible, and the
/// arms' own shapes were not even counted.
///
/// The subject follows the statement's rules: a `catch` clause belongs to the
/// subject, and an unmodelled tail is declared rather than silently dropped.
/// A `match` whose block cannot be read stays a declared gap -- one
/// `match-expression` shape and an unknown value, the old behaviour.
fn parse_match_expr(p : P) -> Expr {
  let t = p.peek()
  let match_at = p.i
  ignore(p.bump())
  p.skip_all_newlines()
  let subject = parse_expr(p, 0)
  ignore(p.catch_clauses())
  if p.swallow_expr_tail(true) {
    p.note_unsupported_expression("unmodelled expression")
  }
  p.skip_all_newlines()
  if p.at_op("{") {
    let open = p.i
    let end = p.match_block_end(open)
    if end >= 0 {
      let arms = p.parse_match_arms(open, end)
      if arms.length() > 0 {
        p.inventory.expressions = p.inventory.expressions + 1
        return Expr::new(
          span_from(t, p.last_tok(), p.file),
          EMatch(subject, arms),
        )
      }
    }
  }
  // THE BLOCK WAS NOT READ: declared gap, exactly as before.
  p.skip_match_block(match_at)
  p.note_unsupported_expression("match-expression")
  Expr::unknown(span_from(t, p.last_tok(), p.file), "match-expression")
}

///|
/// SKIP A MATCH, AND SKIP THE MATCH'S OWN BLOCK.
///
/// The parser used to walk forward to the FIRST `{` after the `match` keyword
/// and take it for the match's own block.  A brace inside the SUBJECT -- an
/// `if` with blocks, a `catch` -- is not the match's block: MEASURED on the
/// corpus (2026-12-12), **42** matches are written that way.  The parser then
/// skipped the subject's block, carried on, and the match's ARMS became
/// statements of their own -- garbage the analyser counted, and could report
/// findings about.
///
/// The block is found from the `match` keyword with the brackets tracked, and
/// the whole match -- subject and block -- is skipped.  The arms are STILL
/// not modelled: they are simply not garbage any more.
fn P::skip_match_block(self : P, match_at : Int32) -> Unit {
  let open = self.match_block_at(match_at)
  if open >= 0 {
    let end = self.match_block_end(open)
    // The stream has to be BEFORE the block's end for the jump to be a skip
    // and not a rewind.
    if end >= 0 && end >= self.i {
      self.i = end + 1
      return
    }
  }
  // THE BLOCK WAS NOT FOUND: keep the skip the parser has always done.
  skip_balanced_braces(self)
}

///|
/// A `match` STATEMENT, MODELLED.
///
/// The subject is an expression, and the arms are read as arms: each arm's
/// PATTERN gives the names it binds, its GUARD is a condition, and its BODY
/// is the arm's own scope.
///
/// The arms used to be refused whole, and the refusal made every statement
/// inside them invisible.  The count and the model are one pass now -- the
/// arms are counted as they are read -- so the two cannot drift apart.
fn parse_match_stmt(p : P, match_at : Int32) -> StmtKind {
  let subject = parse_expr(p, 0)
  // A `catch` CLAUSE IN THE SUBJECT BELONGS TO THE SUBJECT.  MEASURED on the
  // corpus (2026-12-12): 22 match statements are written
  // `match (f() catch { e => Err(e) }) { ... }`, and every one of them fell
  // back whole because the subject parser stopped at the keyword and the
  // block that follows the keyword is not the match's own.
  ignore(p.catch_clauses())
  if p.swallow_expr_tail(true) {
    p.note_unsupported_expression("unmodelled expression")
  }
  p.skip_all_newlines()
  if !p.at_op("{") {
    // THE BLOCK WAS NOT THERE: this is not a match the analyser can read.
    p.note_unsupported("match")
    p.skip_match_block(match_at)
    return SUnsupported("match")
  }
  let open = p.i
  let end = p.match_block_end(open)
  if end < 0 {
    p.note_unsupported("match")
    p.skip_match_block(match_at)
    return SUnsupported("match")
  }
  let arms = p.parse_match_arms(open, end)
  if arms.length() == 0 {
    // A BLOCK WITH NO `=>` IN IT IS NOT A MATCH'S ARMS.  A match always has
    // at least one arm, so a block without one is not the match's own.
    p.note_unsupported("match")
    p.skip_match_block(match_at)
    return SUnsupported("match")
  }
  p.inventory.statements = p.inventory.statements + 1
  SMatch(subject, arms)
}

///|
/// THE ARMS OF A MATCH, READ AS ARMS.
///
/// The arms are found from the `=>`s, exactly as the count found them: the
/// pattern ends at the `=>`, and the body ends at the separator that starts
/// the next arm.  Reading them and counting them are the same pass, so the
/// count cannot drift away from the model.
fn P::parse_match_arms(self : P, open : Int32, end : Int32) -> Array[MatchArm] {
  self.parse_arm_block(open, end, true)
}

///|
/// READ THE `{ pat => body ... }` ARMS OF A BLOCK.
///
/// The same reader serves a `match` block (`count_inventory = true`, the
/// arms are counted in the match inventory) and the handler blocks of a
/// `catch` / `noraise` clause (`count_inventory = false`: those arms are not
/// match arms, and the match inventory keeps counting what its name says).
/// Reading them and counting them are the same pass: the count cannot drift
/// away from the model.
fn P::parse_arm_block(
  self : P,
  open : Int32,
  end : Int32,
  count_inventory : Bool,
) -> Array[MatchArm] {
  let out : Array[MatchArm] = []
  let arrows = self.match_arrows(open + 1, end)
  if arrows.length() == 0 {
    return out
  }
  let mut prev_arrow = open
  for ai in 0..<arrows.length() {
    let arrow = arrows[ai]
    let lo = prev_arrow + 1
    // THE SEPARATOR that ends the arm before this one.
    let sep = self.arm_separator(lo, arrow)
    let pat_from = if sep >= 0 { sep + 1 } else { lo }
    // THE BODY of this arm ends where the NEXT arm's separator is.
    let body_to = if ai + 1 < arrows.length() {
      let next_sep = self.arm_separator(arrow + 1, arrows[ai + 1])
      if next_sep >= 0 {
        next_sep
      } else {
        arrows[ai + 1]
      }
    } else {
      end
    }
    let (pattern, guard_pos, alternatives) = self.arm_pattern(pat_from, arrow)
    let shape = classify_pattern(pattern)
    let binds = count_bindings(pattern)
    // THE GUARD: the `if` between the pattern and the `=>`.
    let guard_cond : Expr? = if guard_pos >= 0 {
      self.i = guard_pos + 1
      // THE GUARD ENDS AT THIS ARM'S ARROW: stop the postfix reader there so
      // the arrow is not read as an arrow lambda inside the guard.
      let save_stop = self.stop_arrow_at
      self.stop_arrow_at = arrow
      let g = parse_expr(self, 0)
      self.stop_arrow_at = save_stop
      if self.i > arrow {
        self.i = arrow + 1
      }
      Some(g)
    } else {
      None
    }
    // THE BODY: a block, or an expression.
    self.i = arrow + 1
    self.skip_all_newlines()
    let mut body : Array[Stmt] = []
    let mut kind = "expression"
    if self.at_op("{") {
      kind = "block"
      body = parse_block(self)
    } else if self.peek().kind == TIdent &&
      is_control_statement(self.peek().text) {
      // A CONTROL-FLOW STATEMENT IS NOT AN EXPRESSION.  `break` in an arm
      // breaks the loop the match sits in, and the analyser has to see it:
      // read as an expression it was a NAME, and the loop it sits in looked
      // like it could never end.
      //
      // MEASURED on the corpus (2026-12-12): 18 statements were reported
      // unreachable behind such a loop, and every one of them was reachable.
      match parse_stmt(self) {
        Some(s) => body.push(s)
        None => ()
      }
    } else {
      let e = parse_expr(self, 0)
      body.push(
        Stmt::new(
          self.next_stmt_id(),
          e.span,
          SExpr(e),
          render_tokens(self.toks, arrow + 1, self.i),
        ),
      )
    }
    if self.i > body_to {
      // THE BODY RAN PAST ITS OWN ARM: the arm is shorter than it was read.
      self.i = body_to
    }
    out.push(MatchArm::new(pattern_binding_names(pattern), guard_cond, body))
    // THE COUNTS: the numbers the scan counted, counted as the arms are read.
    if count_inventory {
      let n = self.inventory.shapes.get_or_default(shape, 0) + 1
      self.inventory.shapes[shape] = n
      let m = self.inventory.bodies.get_or_default(kind, 0) + 1
      self.inventory.bodies[kind] = m
      if guard_pos >= 0 {
        self.inventory.guards = self.inventory.guards + 1
      }
      if alternatives > 0 {
        self.inventory.alternatives = self.inventory.alternatives + 1
      }
      self.inventory.bindings = self.inventory.bindings + binds
      self.inventory.arms = self.inventory.arms + 1
    }
    prev_arrow = arrow
  }
  // THE STREAM: the match is consumed, the block with it.
  self.i = end + 1
  out
}

///|
/// THE ARMS OF A `catch` / `noraise` HANDLER BLOCK, READ AS ARMS.
///
/// `catch { e => Err(e) }` and `noraise { v => v }` are arm blocks written
/// the same way a `match` block is: a pattern, an optional guard and a body
/// per arm. A block with NO `=>` at the top level is not arm-shaped -- an
/// empty `catch { }` or an ordinary block body -- and is read as one arm
/// with no bindings (or no arms at all when it is empty), so its statements
/// are not lost either. The handler arms are NOT counted in the match
/// inventory: they are not match arms.
fn P::parse_handler_arms(
  self : P,
  open : Int32,
  end : Int32,
) -> Array[MatchArm] {
  let arrows = self.match_arrows(open + 1, end)
  if arrows.length() == 0 {
    self.i = open
    let body = parse_block(self)
    if body.length() == 0 {
      self.i = end + 1
      return []
    }
    return [MatchArm::new([], None, body)]
  }
  self.parse_arm_block(open, end, false)
}

///|
/// THE `=>`s AT THE TOP LEVEL OF A MATCH BLOCK.
///
/// A `=>` inside a bracket belongs to something else -- an arrow lambda in an
/// argument, a block in a body -- and it is not an arm's.
fn P::match_arrows(self : P, from : Int32, to : Int32) -> Array[Int32] {
  let arrows : Array[Int32] = []
  let mut depth = 0
  let mut j = from
  while j < to {
    let u = self.toks[j]
    if u.kind == TOp {
      if u.text == "(" || u.text == "[" || u.text == "{" {
        depth = depth + 1
      } else if u.text == ")" || u.text == "]" || u.text == "}" {
        if depth > 0 {
          depth = depth - 1
        }
      } else if u.text == "=>" && depth == 0 {
        arrows.push(j)
      }
    }
    j = j + 1
  }
  arrows
}

///|
/// THE PATTERN OF AN ARM, ITS GUARD, AND ITS ALTERNATIVES.
///
/// The pattern is everything between the separator and the `=>`, up to the
/// guard.  A `|` before the guard is an alternative pattern, and a `|` inside
/// the guard is an operator, and the two must not be confused.
///
/// The guard is reported by its POSITION in the token stream, so the guard
/// can be read as an expression from there.
fn P::arm_pattern(
  self : P,
  pat_from : Int32,
  arrow : Int32,
) -> (Array[Tok], Int32, Int32) {
  let raw : Array[Tok] = []
  let mut guard_at = -1
  let mut alternatives = 0
  let mut pdepth = 0
  for k in pat_from..<arrow {
    let u = self.toks[k]
    if u.kind == TOp && (u.text == "(" || u.text == "[" || u.text == "{") {
      pdepth = pdepth + 1
    } else if u.kind == TOp && (u.text == ")" || u.text == "]" || u.text == "}") {
      if pdepth > 0 {
        pdepth = pdepth - 1
      }
    } else if pdepth == 0 && guard_at < 0 && u.kind == TOp && u.text == "|" {
      // A `|` BEFORE the guard is an alternative pattern; a `|` inside the
      // guard is an operator, and the two must not be confused.
      alternatives = alternatives + 1
    } else if pdepth == 0 && guard_at < 0 && u.kind == TIdent && u.text == "if" {
      guard_at = k
    }
    raw.push(u)
  }
  let pat_len = if guard_at < 0 { raw.length() } else { guard_at - pat_from }
  let pattern : Array[Tok] = []
  for k in 0..<pat_len {
    pattern.push(raw[k])
  }
  (pattern, guard_at, alternatives)
}

///|
/// THE NAMES AN ARM'S PATTERN BINDS.
///
/// The names are the ones the count counts: a pattern that IS a name binds
/// that name, and a constructor or a tuple binds the names inside it.  The
/// wildcard `_` binds NOTHING -- it is the arm that says "whatever the value
/// is, do not name it" -- so it is not a binding.
///
/// The rules are the count's rules, so the bindings a model carries and the
/// bindings a count reports are the same names.
fn pattern_binding_names(toks : Array[Tok]) -> Array[String] {
  let out : Array[String] = []
  if toks.length() == 0 {
    return out
  }
  if toks.length() == 1 &&
    toks[0].kind == TIdent &&
    toks[0].text != "_" &&
    !is_upper_name(toks[0].text) &&
    toks[0].text != "true" &&
    toks[0].text != "false" {
    out.push(toks[0].text)
    return out
  }
  let mut depth = 0
  for t in toks {
    if t.kind == TOp && (t.text == "(" || t.text == "[") {
      depth = depth + 1
      continue
    }
    if t.kind == TOp && (t.text == ")" || t.text == "]") {
      depth = depth - 1
      continue
    }
    if depth > 0 &&
      t.kind == TIdent &&
      t.text != "_" &&
      !is_upper_name(t.text) &&
      t.text != "true" &&
      t.text != "false" {
      out.push(t.text)
    }
  }
  out
}

///|
/// THE `{` THAT OPENS A MATCH'S BLOCK.
///
/// Found from the `match` keyword, and not from where the parser stands: the
/// parser walks forward to the first `{`, and a brace inside the subject -- an
/// `if` with blocks, a `catch` -- is not the match's own.  MEASURED on the
/// corpus (2026-12-12): 42 matches hold such a subject.
fn P::match_block_at(self : P, match_at : Int32) -> Int32 {
  let mut depth = 0
  let mut j = match_at + 1
  while j < self.toks.length() {
    let t = self.toks[j]
    if t.kind == TEOF {
      break
    }
    if t.kind == TOp {
      if t.text == "(" || t.text == "[" {
        depth = depth + 1
      } else if t.text == ")" || t.text == "]" {
        if depth == 0 {
          break
        }
        depth = depth - 1
      } else if t.text == "{" {
        if depth == 0 {
          return j
        }
        depth = depth + 1
      } else if t.text == "}" {
        if depth == 0 {
          break
        }
        depth = depth - 1
      }
    }
    j = j + 1
  }
  -1
}

///|
/// THE `}` THAT CLOSES A MATCH'S BLOCK.
fn P::match_block_end(self : P, open : Int32) -> Int32 {
  let mut depth = 0
  let mut j = open
  while j < self.toks.length() {
    let t = self.toks[j]
    if t.kind == TEOF {
      break
    }
    if t.kind == TOp {
      if t.text == "{" {
        depth = depth + 1
      } else if t.text == "}" {
        depth = depth - 1
        if depth == 0 {
          return j
        }
      }
    }
    j = j + 1
  }
  -1
}

///|
/// THE SEPARATOR THAT ENDS THE ARM BEFORE AN ARROW.
///
/// The arms of a match are separated by a newline or a comma at the top level
/// of the match block.  The scan runs BACKWARDS from the arrow, because the
/// body of the arm before it can be many lines long, and only the LAST
/// separator before the arrow is that arm's own.
fn P::arm_separator(self : P, lo : Int32, arrow : Int32) -> Int32 {
  let mut depth = 0
  let mut i = arrow - 1
  while i >= lo {
    let t = self.toks[i]
    if t.kind == TOp && (t.text == ")" || t.text == "]" || t.text == "}") {
      depth = depth - 1
    } else if t.kind == TOp && (t.text == "(" || t.text == "[" || t.text == "{") {
      depth = depth + 1
    } else if depth == 0 &&
      (t.kind == TNewline || (t.kind == TOp && t.text == ",")) {
      return i
    }
    i = i - 1
  }
  -1
}

///|
/// THE KIND OF PATTERN AN ARM IS WRITTEN WITH.
///
/// A parser that models the three common kinds and says so about the rest is
/// a different thing from one that models everything -- and which kinds the
/// corpus uses is a question the analyser has to answer, not a probe.
fn classify_pattern(toks : Array[Tok]) -> String {
  if toks.length() == 0 {
    return "other"
  }
  let t = toks[0]
  if t.text == "_" {
    return "wildcard"
  }
  if t.kind == TOp && t.text == "(" {
    return "tuple"
  }
  if t.kind == TIdent {
    if is_upper_name(t.text) {
      return "constructor"
    }
    if t.text == "true" || t.text == "false" {
      return "literal"
    }
    return "binding"
  }
  if t.kind == TInt || t.kind == TDouble || t.kind == TString || t.kind == TChar {
    return "literal"
  }
  if t.kind == TOp && (t.text == "-" || t.text == "+") {
    return "literal"
  }
  "other"
}

///|
/// THE NAMES AN ARM'S PATTERN BINDS.
///
/// A pattern that IS a name binds that name.  A constructor or a tuple binds
/// the names inside it.  The count matters to the modelling: every one of
/// these has to be DEFINED in the arm's scope, or every use of it is a use
/// of nothing.
///
/// The wildcard `_` binds NOTHING -- it is the arm that says "whatever the
/// value is, do not name it" -- so it is not a binding.
fn count_bindings(toks : Array[Tok]) -> Int32 {
  if toks.length() == 0 {
    return 0
  }
  if toks.length() == 1 &&
    toks[0].kind == TIdent &&
    toks[0].text != "_" &&
    !is_upper_name(toks[0].text) &&
    toks[0].text != "true" &&
    toks[0].text != "false" {
    return 1
  }
  let mut n = 0
  let mut depth = 0
  for t in toks {
    if t.kind == TOp && (t.text == "(" || t.text == "[") {
      depth = depth + 1
      continue
    }
    if t.kind == TOp && (t.text == ")" || t.text == "]") {
      depth = depth - 1
      continue
    }
    if depth > 0 &&
      t.kind == TIdent &&
      t.text != "_" &&
      !is_upper_name(t.text) &&
      t.text != "true" &&
      t.text != "false" {
      n = n + 1
    }
  }
  n
}

///|
fn parse_block(p : P) -> Array[Stmt] {
  let out : Array[Stmt] = []
  p.skip_all_newlines()
  if !p.at_op("{") {
    return out
  }
  if p.depth >= MAX_PARSE_DEPTH {
    p.note_depth_limit()
    skip_balanced_braces(p)
    return out
  }
  p.depth = p.depth + 1
  ignore(p.bump())
  while !p.eof() && !p.at_op("}") {
    p.skip_newlines()
    if p.at_op("}") || p.eof() {
      break
    }
    let before = p.i
    match parse_stmt(p) {
      Some(s) => out.push(s)
      None => ()
    }
    if p.i == before {
      ignore(p.bump())
    }
  }
  if p.at_op("}") {
    ignore(p.bump())
  }
  p.depth = p.depth - 1
  out
}

///|
/// The VALUES a `break` or a `continue` carries.
///
/// MoonBit lets both of them carry values: `break input` leaves the loop
/// with `input`, and `continue i + 1, rest` leaves it with the two values
/// `i + 1` and `rest`.  MEASURED with the toolchain (2026-12-06): the shape
/// compiles.
///
/// The parser used to read the `break` as an unconditional exit and leave
/// the values behind, so each of them became a statement of its own -- and a
/// statement that follows an exit is unreachable code.  MEASURED on the
/// ecosystem corpora: **263** such statements, and the claims they produced
/// were on `moonbitlang/async@0.22.11` `src/http/utils.mbt:86`,
/// `moonbitlang/lexer@0.4.5` `lex_env.mbt:170` and
/// `moonbitlang/x@0.5.9` `src/socket/addr_utils.mbt:243`.
///
/// The values are read and DISCARDED: the analyser's model of a loop has no
/// place for the value a `break` leaves, and a value that is not modelled
/// must not become a statement.  The values are on the SAME line as the
/// `break` -- MEASURED: **all 44** of them in the forty qoder projects and
/// **all 263** of them in the three ecosystem corpora are -- so the reader
/// stops at the newline and never eats the statement after it.
fn parse_break_values(p : P) -> Unit {
  if p.peek().kind == TNewline || p.at_op(";") || p.at_op("}") || p.eof() {
    return
  }
  while true {
    ignore(parse_expr(p, 0))
    if p.at_op(",") {
      ignore(p.bump())
      // The next value is on the SAME line: a newline here ends the values,
      // and the statement after it is not part of this one.
      if p.peek().kind == TNewline || p.at_op(";") || p.at_op("}") || p.eof() {
        return
      }
      continue
    }
    break
  }
  // The tail of the values: an operator the analyser does not model.  It is
  // swallowed only when the values did not already end at the newline, so the
  // chain rule -- which continues on the next line when that line starts with
  // a dot -- can never pull a line that is not part of the values into them.
  if p.peek().kind != TNewline {
    ignore(p.swallow_expr_tail(false))
  }
}

///|
fn parse_stmt(p : P) -> Stmt? {
  p.skip_newlines()
  if p.at_op("}") || p.eof() {
    return None
  }
  let start = p.peek()
  let start_i = p.i
  let t = p.peek()
  let kind : StmtKind = if t.text == "let" {
    parse_let(p)
  } else if t.text == "if" {
    parse_if(p)
  } else if t.text == "guard" {
    parse_guard(p)
  } else if t.text == "while" {
    parse_while(p)
  } else if t.text == "for" {
    parse_for(p)
  } else if t.text == "return" {
    ignore(p.bump())
    p.skip_all_newlines()
    let e = if p.at_op("}") ||
      p.peek().kind == TNewline ||
      p.eof() ||
      p.at_op(";") {
      None
    } else {
      let x = parse_expr(p, 0)
      ignore(p.catch_clauses())
      if p.swallow_expr_tail(false) {
        p.note_unsupported("unmodelled expression")
        p.note_unsupported_expression("unmodelled expression")
        Some(Expr::unknown(x.span, "unmodelled expression"))
      } else {
        Some(x)
      }
    }
    SReturn(e)
  } else if t.text == "raise" {
    // A `raise` has type `!`: it leaves the function, and the code after it
    // does not run.
    //
    // The parser used to read `raise` as an IDENTIFIER and swallow the rest
    // of the line as an unmodelled tail, so the one statement that says
    // "this path stops here" was the one statement the analyser could not
    // see.  A branch that raises was therefore read as a branch that FALLS
    // THROUGH, and the facts the raising branch excluded were joined into
    // the state that reaches the code after the `if`.
    //
    // MEASURED (2026-12-12) on `riantr/moonbit_image@0.3.15`: the guard
    //
    //     if i == 0 { raise Failure::Failure("DEFLATE: rep with no prev") }
    //     let pv = cls[i - 1]
    //
    // was read as `i` exactly 0 at the `cls[i - 1]`, and the abstract
    // interval PROVED the index -1 out of bounds -- the ONE finding in that
    // whole run whose wording said "proves".
    //
    // The call is NAMED `raise`, so every layer can ask the one question
    // that matters about it: does this leave the function?
    let rstart = p.bump()
    p.skip_all_newlines()
    let arg = parse_expr(p, 0)
    ignore(p.catch_clauses())
    if p.swallow_expr_tail(false) {
      p.note_unsupported("unmodelled expression")
      p.note_unsupported_expression("unmodelled expression")
      SExpr(Expr::unknown(arg.span, "unmodelled expression"))
    } else {
      SExpr(
        Expr::new(
          span_from(rstart, p.last_tok(), p.file),
          ECall("raise", [arg]),
        ),
      )
    }
  } else if t.text == "break" {
    ignore(p.bump())
    parse_break_values(p)
    SBreak
  } else if t.text == "continue" {
    ignore(p.bump())
    parse_break_values(p)
    SContinue
  } else if t.text == "match" {
    let match_at = p.i
    ignore(p.bump())
    p.skip_all_newlines()
    parse_match_stmt(p, match_at)
  } else if t.text == "try" {
    ignore(p.bump())
    p.skip_all_newlines()
    if p.at_op("{") {
      let body = parse_block(p)
      p.skip_all_newlines()
      if p.at("catch") {
        ignore(p.bump())
        p.skip_all_newlines()
        skip_balanced_braces(p)
      }
      p.noraise_tail()
      STry(body)
    } else {
      // `try e catch { ... }` as a statement: one expression statement, not
      // an empty STry followed by `e` as a second statement. The catch
      // handler stays declared and its body is not read.
      let e = parse_expr(p, 0)
      p.try_catch_tail()
      if p.swallow_expr_tail(false) {
        p.note_unsupported("unmodelled expression")
        p.note_unsupported_expression("unmodelled expression")
        SExpr(Expr::unknown(e.span, "unmodelled expression"))
      } else {
        SExpr(e)
      }
    }
  } else if t.text == "struct" ||
    t.text == "enum" ||
    t.text == "impl" ||
    t.text == "trait" {
    skip_balanced_braces(p)
    p.note_unsupported(t.text)
    SUnsupported(t.text)
  } else {
    let lhs = parse_expr(p, 0)
    if p.at_op("=") {
      ignore(p.bump())
      p.skip_all_newlines()
      let parsed = parse_expr(p, 0)
      ignore(p.catch_clauses())
      if p.swallow_expr_tail(false) {
        p.note_unsupported("unmodelled expression")
        p.note_unsupported_expression("unmodelled expression")
        SAssign(lhs, Expr::unknown(parsed.span, "unmodelled expression"))
      } else {
        SAssign(lhs, parsed)
      }
    } else if p.at_op("+=") ||
      p.at_op("-=") ||
      p.at_op("*=") ||
      p.at_op("/=") ||
      p.at_op("%=") {
      let op_tok = p.bump()
      let op = if op_tok.text == "+=" {
        OpAdd
      } else if op_tok.text == "-=" {
        OpSub
      } else if op_tok.text == "*=" {
        OpMul
      } else if op_tok.text == "/=" {
        OpDiv
      } else {
        OpMod
      }
      p.skip_all_newlines()
      let parsed = parse_expr(p, 0)
      ignore(p.catch_clauses())
      if p.swallow_expr_tail(false) {
        p.note_unsupported("unmodelled expression")
        p.note_unsupported_expression("unmodelled expression")
        SAssignOp(op, lhs, Expr::unknown(parsed.span, "unmodelled expression"))
      } else {
        SAssignOp(op, lhs, parsed)
      }
    } else if p.swallow_expr_tail(false) {
      p.note_unsupported("unmodelled expression")
      p.note_unsupported_expression("unmodelled expression")
      SExpr(Expr::unknown(lhs.span, "unmodelled expression"))
    } else {
      SExpr(lhs)
    }
  }
  let stop = p.last_tok()
  let span = span_from(start, stop, p.file)
  let text = render_tokens(p.toks, start_i, p.i)
  p.parsed = p.parsed + 1
  // THE STATEMENTS THE PARSER REFUSED, counted beside the things it could not
  // model.  This used to be a no-op (`p.unsupported = p.unsupported + 0`),
  // which is why the two numbers were never published together and the
  // difference between them was invisible.
  if kind is SUnsupported(_) {
    p.unsupported_kinds = p.unsupported_kinds + 1
  }
  Some(Stmt::new(p.next_stmt_id(), span, kind, text))
}

///|
fn parse_let(p : P) -> StmtKind {
  ignore(p.bump())
  if p.at("mut") {
    ignore(p.bump())
  }
  if p.at_op("(") {
    skip_balanced_parens(p)
    if p.at_op("=") {
      ignore(p.bump())
      let e = parse_expr(p, 0)
      if p.swallow_expr_tail(false) {
        p.note_unsupported("let-destructure")
        return SUnsupported("let-destructure")
      }
      SLet("_destructured", "", e)
    } else {
      SUnsupported("let-destructure")
    }
  } else if p.at_op("[") {
    skip_balanced_brackets(p)
    if p.at_op("=") {
      ignore(p.bump())
      let e = parse_expr(p, 0)
      if p.swallow_expr_tail(false) {
        p.note_unsupported("let-destructure")
        return SUnsupported("let-destructure")
      }
      SLet("_destructured", "", e)
    } else {
      SUnsupported("let-destructure")
    }
  } else {
    let name = p.bump()
    let mut ty = ""
    if p.at_op(":") {
      ignore(p.bump())
      ty = collect_type(p, false, false)
    }
    if p.at_op("=") {
      ignore(p.bump())
      p.skip_all_newlines()
      let e = parse_expr(p, 0)
      ignore(p.catch_clauses())
      if p.swallow_expr_tail(false) {
        p.note_unsupported("unmodelled expression")
        p.note_unsupported_expression("unmodelled expression")
        SLet(name.text, ty, Expr::unknown(e.span, "unmodelled expression"))
      } else {
        SLet(name.text, ty, e)
      }
    } else if p.peek().kind == TNewline || p.at_op("}") {
      SLet(name.text, ty, Expr::unknown(span_from(name, name, p.file), ""))
    } else {
      p.skip_all_newlines()
      let e = parse_expr(p, 0)
      ignore(p.catch_clauses())
      if p.swallow_expr_tail(false) {
        p.note_unsupported("unmodelled expression")
        p.note_unsupported_expression("unmodelled expression")
        SLet(name.text, ty, Expr::unknown(e.span, "unmodelled expression"))
      } else {
        SLet(name.text, ty, e)
      }
    }
  }
}

///|
/// Parse a `guard` statement: `guard <cond> else { <body> }`.
///
/// MEASURED (2026-11-18): MoonBit's `guard` was not modelled at all. It fell
/// through to the expression branch of `parse_stmt`, so the analyzer saw an
/// unknown expression and LOST the refinement the guard establishes. The cost
/// was measured on `moonbitlang/quickcheck@0.15.1`: `format_percent` guards
/// its divisor with `guard total > 0 else { "0%" }`, and the analyzer
/// reported a division by zero on BOTH divisions -- two false positives on
/// code that cannot divide by zero.
///
/// The desugaring is exact: `guard c else { body }` IS `if c { } else {
/// body }`, and the analyzer already refines the branch it falls through
/// into. The `if` spelling of the same guard (`if total <= 0 { return 0 }`)
/// was already clean, and that is the property this preserves.
fn parse_guard(p : P) -> StmtKind {
  ignore(p.bump())
  let cond = parse_expr(p, 0)
  ignore(p.swallow_expr_tail(true))
  p.skip_all_newlines()
  if !p.at("else") {
    p.skip_to_line_end()
    p.note_unsupported("guard")
    return SUnsupported("guard")
  }
  ignore(p.bump())
  p.skip_all_newlines()
  let body = parse_block(p)
  SIf(cond, [], guard_body_returns(body))
}

///|
/// The else block of a `guard`, with its last expression turned into the
/// RETURN it is.
///
/// MEASURED on the toolchain (2026-11-18): in a function returning `String`,
/// `guard total > 0 else { "0%" }` returns "0%" when the condition is false
/// -- the else block's value IS the function's return value, and the guard's
/// else path never falls through. So the block's last expression is the
/// return, and the block ends the function.
///
/// This is what lets the abstract layer keep the guard's refinement: the
/// else branch leaves the function, so the state after the guard is the
/// then-branch's state -- the one refined by the guard's condition.
fn guard_body_returns(body : Array[Stmt]) -> Array[Stmt] {
  if body.length() == 0 {
    return body
  }
  let last = body[body.length() - 1]
  match last.kind {
    SExpr(e) => {
      let ret = Stmt::new(last.id, last.span, SReturn(Some(e)), last.text)
      body[body.length() - 1] = ret
      body
    }
    _ => body
  }
}

///|
fn parse_if(p : P) -> StmtKind {
  ignore(p.bump())
  let cond = parse_expr(p, 0)
  // A `catch` in the CONDITION binds to the condition: consumed here so the
  // block that follows the `if` is where the parser stands, and the condition
  // is unknown rather than silently the part in front of the clause.
  ignore(p.catch_clauses())
  ignore(p.swallow_expr_tail(true))
  p.skip_all_newlines()
  let then_body = parse_block(p)
  let else_body : Array[Stmt] = []
  p.skip_all_newlines()
  if p.at("else") {
    ignore(p.bump())
    p.skip_all_newlines()
    if p.at("if") {
      let nested = parse_if(p)
      else_body.push(
        Stmt::new(
          p.next_stmt_id(),
          span_from(p.peek(), p.peek(), p.file),
          nested,
          "else if",
        ),
      )
    } else {
      let b = parse_block(p)
      for s in b {
        else_body.push(s)
      }
    }
  }
  SIf(cond, then_body, else_body)
}

///|
fn parse_while(p : P) -> StmtKind {
  ignore(p.bump())
  let cond = parse_expr(p, 0)
  ignore(p.catch_clauses())
  ignore(p.swallow_expr_tail(true))
  p.skip_all_newlines()
  let body = parse_block(p)
  SWhile(cond, body)
}

///|
fn parse_update(p : P) -> Expr {
  let lhs = parse_expr(p, 0)
  if p.at_op("=") {
    ignore(p.bump())
    p.skip_all_newlines()
    let rhs = parse_expr(p, 0)
    ignore(p.swallow_expr_tail(true))
    let span = lhs.span.merge(rhs.span)
    Expr::unknown(span, lhs.render() + " = " + rhs.render())
  } else if p.at_op("+=") ||
    p.at_op("-=") ||
    p.at_op("*=") ||
    p.at_op("/=") ||
    p.at_op("%=") {
    let op = p.bump()
    p.skip_all_newlines()
    let rhs = parse_expr(p, 0)
    ignore(p.swallow_expr_tail(true))
    let span = lhs.span.merge(rhs.span)
    Expr::unknown(span, lhs.render() + " " + op.text + " " + rhs.render())
  } else {
    lhs
  }
}

///|
/// The ITERATOR of a `for .. in` loop.
///
/// A RANGE is `a..<b` or `a..<=b`. It is not a value in MoonBit -- the
/// toolchain says "Range operators are currently only supported in `for .. in`
/// loops" -- so it is read HERE, where it is legal, and it becomes an
/// `ERange` node that says which end is included.
///
/// Before this, `..<` was not read as one operator: the lexer produced `..`
/// and `<` separately, so `0..<n` looked like a `..` with a comparison after
/// it. There was then no range to read, the iterator degraded to the `0` in
/// front of it, and -- when the bound was a CALL -- the loop body was left
/// behind entirely and its statements became statements of the ENCLOSING
/// function. Both shapes were measured on the analyzer's own source: a range
/// loop over `d.params.length()` lost its body, so the two variables the body
/// assigned kept their values from before the loop, and the guards that
/// narrowed them could not narrow what was never assigned.
fn parse_for_in_iter(p : P) -> Expr {
  let start = parse_expr(p, 0)
  if p.at_op("..<") || p.at_op("..<=") {
    let inclusive = p.at_op("..<=")
    ignore(p.bump())
    let end = parse_expr(p, 0)
    Expr::new(start.span.merge(end.span), ERange(start, end, inclusive))
  } else {
    start
  }
}

///|
fn parse_for(p : P) -> StmtKind {
  ignore(p.bump())
  p.skip_all_newlines()
  let first = p.bump()
  if is_op(first, "(") {
    // `for (k, v) in entries` -- a parenthesised destructuring pattern.
    let names : Array[String] = []
    while !p.at_op(")") && !p.eof() {
      let t = p.bump()
      if t.kind == TIdent {
        names.push(t.text)
      }
    }
    if p.at_op(")") {
      ignore(p.bump())
    }
    if p.at("in") {
      ignore(p.bump())
      let iter = parse_for_in_iter(p)
      ignore(p.swallow_expr_tail(true))
      p.skip_all_newlines()
      let body = parse_block(p)
      SForIn(names, iter, body)
    } else {
      p.note_unsupported("for-pattern")
      skip_balanced_braces(p)
      SUnsupported("for-pattern")
    }
  } else if p.at("in") {
    ignore(p.bump())
    let iter = parse_for_in_iter(p)
    ignore(p.swallow_expr_tail(true))
    p.skip_all_newlines()
    let body = parse_block(p)
    SForIn([first.text], iter, body)
  } else if p.at_op(",") {
    // A destructuring pattern: `for k, v in entries`. The binders are
    // collected up to the `in`.
    //
    // This shape used to fall through to the unsupported branch, which left
    // the loop body behind as a block statement of its own: the body ran on
    // past the end of the function, and every statement in it was reported
    // as unreachable code.
    let names : Array[String] = [first.text]
    while p.at_op(",") {
      ignore(p.bump())
      p.skip_all_newlines()
      let t = p.bump()
      names.push(t.text)
    }
    if p.at("in") {
      ignore(p.bump())
      let iter = parse_for_in_iter(p)
      ignore(p.swallow_expr_tail(true))
      p.skip_all_newlines()
      let body = parse_block(p)
      SForIn(names, iter, body)
    } else {
      p.note_unsupported("for-pattern")
      skip_balanced_braces(p)
      SUnsupported("for-pattern")
    }
  } else if p.at_op("=") {
    ignore(p.bump())
    let init = parse_expr(p, 0)
    ignore(p.swallow_expr_tail(true))
    if p.at_op(",") {
      p.skip_all_newlines()
      skip_balanced_braces(p)
      p.note_unsupported("functional-for")
      return SUnsupported("functional-for")
    }
    if !p.at_op(";") {
      p.note_unsupported("for-header")
      skip_balanced_braces(p)
      return SUnsupported("for-header")
    }
    ignore(p.bump())
    let cond = parse_expr(p, 0)
    ignore(p.swallow_expr_tail(true))
    p.skip_all_newlines()
    let step = if p.at_op(";") {
      ignore(p.bump())
      parse_update(p)
    } else if p.at_op("{") {
      Expr::unknown(span_from(first, first, p.file), "")
    } else {
      parse_update(p)
    }
    p.skip_all_newlines()
    let body = parse_block(p)
    SFor(first.text, init, cond, step, body)
  } else {
    p.note_unsupported("for")
    skip_balanced_braces(p)
    SUnsupported("for")
  }
}

///|
fn parse_params(p : P) -> Array[Param] {
  let out : Array[Param] = []
  if !p.at_op("(") {
    return out
  }
  ignore(p.bump())
  p.paren = p.paren + 1
  while !p.at_op(")") && !p.eof() {
    p.skip_all_newlines()
    if p.at_op(")") || p.eof() {
      break
    }
    if p.at_op(",") {
      ignore(p.bump())
      continue
    }
    let name = p.bump()
    if name.kind != TIdent {
      if p.at_op(")") {
        break
      }
      continue
    }
    let mut param_name = name.text
    if p.at_op("~") || p.at_op("?") {
      ignore(p.bump())
    }
    let mut ty = ""
    if p.at_op(":") {
      ignore(p.bump())
      ty = collect_type(p, true, false)
    }
    let mut default : Expr? = None
    if p.at_op("=") {
      ignore(p.bump())
      default = Some(parse_expr(p, 0))
    }
    out.push(Param::new(param_name, ty, default))
    ignore(param_name)
    param_name = ""
    if p.at_op(",") {
      ignore(p.bump())
    }
  }
  p.paren = p.paren - 1
  if p.at_op(")") {
    ignore(p.bump())
  }
  out
}

///|
/// The parameter list that starts at the current position, rendered as TEXT
/// and NOT consumed.
///
/// A parameterised test block (`test (b : @bench.T) { ... }`) has no name of
/// its own, and the analyzer names a function after what it binds. The
/// parameters themselves are parsed by `parse_fn_head`, so this only LOOKS at
/// them.
fn peek_params_text(p : P) -> String {
  if !p.at_op("(") {
    return ""
  }
  let start = p.i
  let mut depth = 0
  let mut i = start
  let mut end = start
  while i < p.toks.length() {
    let tok = p.toks[i]
    if tok.text == "(" {
      depth = depth + 1
    } else if tok.text == ")" {
      depth = depth - 1
      if depth == 0 {
        end = i
        break
      }
    }
    i = i + 1
  }
  render_tokens(p.toks, start, end + 1)
}

///|
/// The HEAD of a function declaration: its name, its parameters and its
/// return type.
///
/// The body parser and the FOREIGN parser share it, so both read the same
/// declaration the same way: the name may be qualified (`Buffer::blit`),
/// the parameters may be optional (`x~`) and may carry defaults, and the
/// return type may be a qualified path.
fn parse_fn_head(
  p : P,
  is_test : Bool,
  test_name : String,
) -> (String, Array[Param], String)? {
  if p.at("fn") {
    ignore(p.bump())
  }
  p.skip_all_newlines()
  if p.at_op("[") {
    skip_balanced_brackets(p)
  }
  let mut name = if is_test { "test " + test_name } else { "" }
  if !is_test {
    let first = p.bump()
    if first.kind != TIdent {
      return None
    }
    name = first.text
    while p.at_op("::") {
      ignore(p.bump())
      let part = p.bump()
      name = name + "::" + part.text
    }
    if p.at_op("[") {
      skip_balanced_brackets(p)
    }
  }
  let params = parse_params(p)
  let mut ret_ty = "Unit"
  p.skip_all_newlines()
  if p.at_op("->") {
    ignore(p.bump())
    ret_ty = collect_type(p, false, true)
  }
  // A FUNCTION MAY DECLARE THE EXCEPTIONS IT RAISES:
  // `-> T raise Error {`, `-> T raise @pkg.Error {`, or bare `raise {`.
  // The clause is CONSUMED AND NOT MODELLED (the model tracks no exception
  // value). Before this, the typed form was swallowed by `collect_type` into
  // `ret_ty` ("Int raise Error") and the body still parsed; the bare form
  // left `raise` where the body should start, so `parse_fn_body` reported
  // "has no body" and the top-level loop skipped the whole brace block. The
  // corpus writes a real header clause on ~250 functions across 29 projects
  // (262 `fn`+`raise` lines; scan 2026-12-15). `collect_type` stops at `{`,
  // `=`, `,` and a newline, so a bare `raise {` consumes nothing and a
  // module import `=` is left alone.
  p.skip_all_newlines()
  if p.at("raise") {
    ignore(p.bump())
    ignore(collect_type(p, false, false))
  } else if p.at("noraise") {
    ignore(p.bump())
  }
  Some((name, params, ret_ty))
}

///|
/// The BODY of a function declaration, with the function it belongs to.
fn parse_fn_body(
  p : P,
  start : Tok,
  name : String,
  params : Array[Param],
  ret_ty : String,
  is_test : Bool,
) -> Func? {
  p.skip_all_newlines()
  if !p.at_op("{") {
    p.issues.push({
      file: p.file,
      line: start.line,
      message: "function '\{name}' has no body (declaration or extern)",
    })
    return None
  }
  let body = parse_block(p)
  let stop = p.last_tok()
  let span = span_from(start, stop, p.file)
  Some(Func::{
    name,
    params,
    ret_ty,
    body,
    span,
    file: p.file,
    is_test,
    is_async: false,
    start_line: start.line,
    end_line: stop.line,
    contract: Contract::empty(),
  })
}

///|
fn parse_fn(p : P, is_test : Bool, test_name : String) -> Func? {
  let start = p.peek()
  match parse_fn_head(p, is_test, test_name) {
    None => None
    Some((name, params, ret_ty)) =>
      parse_fn_body(p, start, name, params, ret_ty, is_test)
  }
}

///|
/// Parse one ATTRIBUTE: `#name` or `#name(args)`.
///
/// The attributes the analyzer has to understand are `#external` (the
/// declaration is an opaque foreign type), `#borrow(x)` / `#owned(x)` (the
/// ownership of a pointer parameter) and `#cfg(...)` (the target scope).
/// Anything else is recorded and ignored: the analyzer does not need to
/// understand every attribute to model the boundary.
///
/// AN OWNERSHIP ANNOTATION MAY NAME SEVERAL PARAMETERS, and it annotates
/// every one of them: `#borrow(dev, errbuf)` says both `dev` and `errbuf`
/// are borrowed. MEASURED on the toolchain (2026-12-06): the declaration
/// with `#borrow(dev, errbuf)` compiles, and the declaration with only
/// `#borrow(dev)` is Error [0055] `unannotated_ffi` -- "FFI parameter of
/// pointer type should be annotated with either `#borrow` or `#owned`" --
/// ON THE SECOND PARAMETER.
///
/// So the attribute is read as ONE RECORD PER NAME. Reading only the first
/// name left every other parameter of the annotation unannotated, and the
/// analyzer then reported the module's own annotation as missing.
fn parse_attr(p : P) -> Array[Attr] {
  let hash = p.bump()
  let name_tok = p.peek()
  if name_tok.kind != TIdent {
    p.skip_to_line_end()
    return []
  }
  ignore(p.bump())
  let mut arg = ""
  let mut text = ""
  if p.at_op("(") {
    let start = p.i
    skip_balanced(p, "(", ")")
    text = render_tokens(p.toks, start, p.i)
    arg = first_ident_of(text)
  }
  if (name_tok.text == "borrow" || name_tok.text == "owned") && arg != "" {
    let names = idents_of(text)
    if names.length() > 1 {
      let out : Array[Attr] = []
      for n in names {
        out.push({ name: name_tok.text, arg: n, text, line: hash.line, })
      }
      return out
    }
  }
  [{ name: name_tok.text, arg, text, line: hash.line, }]
}

///|
/// The first identifier inside a piece of text: the parameter an ownership
/// annotation names.
fn first_ident_of(text : String) -> String {
  let names = idents_of(text)
  if names.length() == 0 {
    ""
  } else {
    names[0]
  }
}

///|
/// Every identifier inside a piece of text.
///
/// An ownership annotation names one parameter or several, and each name is
/// a parameter the annotation applies to.
fn idents_of(text : String) -> Array[String] {
  let out : Array[String] = []
  let mut i = 0
  while i < text.length() {
    let c = text.get_char(i).unwrap_or(' ')
    if is_ident_start(c) {
      let start = i
      while i < text.length() {
        let d = text.get_char(i).unwrap_or(' ')
        if is_ident_char(d) {
          i = i + 1
        } else {
          break
        }
      }
      out.push(text[start:i].to_owned())
    } else {
      i = i + 1
    }
  }
  out
}

///|
/// Parse a FOREIGN declaration.
///
/// There are two forms, and the difference is the address space:
///
///   - `extern "C" fn name(args) -> Ret = "c_symbol"` -- a C function. The
///     C side gets the values, and the `= "c_symbol"` part is REQUIRED.
///   - `fn name(args) -> Ret = "pkg" "path"` -- a MODULE import. It lives in
///     the same value space as the MoonBit code, so it is not a foreign
///     call at all.
///
/// The toolchain rejects the first on wasm and the second on native, so the
/// two forms are not interchangeable.
fn parse_ffi_decl(p : P, attrs : Array[Attr]) -> FfiDecl? {
  let start = p.peek()
  let is_extern = start.text == "extern"
  ignore(p.bump())
  let mut abi = ""
  if is_extern {
    if p.peek().kind != TString {
      p.skip_to_line_end()
      return None
    }
    abi = p.bump().text
    p.skip_all_newlines()
  }
  // The C calling convention is spelled "C". Another ABI is still a foreign
  // declaration, but it is not the C boundary this model describes.
  let is_c = is_extern && abi == "C"
  if !p.at("fn") {
    p.skip_to_line_end()
    return None
  }
  match parse_fn_head(p, false, "") {
    None => {
      p.skip_to_line_end()
      return None
    }
    Some((name, params, ret_ty)) => {
      p.skip_all_newlines()
      if !p.at_op("=") {
        p.skip_to_line_end()
        return None
      }
      ignore(p.bump())
      p.skip_all_newlines()
      // The C symbol, or the package of a module import.
      if p.peek().kind != TString {
        p.skip_to_line_end()
        return None
      }
      let symbol = p.bump().text
      // A module import carries a second string: the path inside the
      // package. A C extern does not.
      if !is_extern {
        p.skip_all_newlines()
        if p.peek().kind == TString {
          ignore(p.bump())
        }
      }
      let params = ffi_params_of(params, attrs)
      let mut cfg = ""
      for a in attrs {
        if a.name == "cfg" {
          cfg = a.text
        }
      }
      Some({
        name,
        symbol,
        is_c,
        abi,
        // A declaration WITH an ABI has no link form: the ABI says which
        // target may build it.  The link form is for the declarations
        // WITHOUT one.
        link: "",
        params,
        ret_ty,
        ret_space: SScalar,
        file: p.file,
        line: start.line,
        cfg,
      })
    }
  }
}

///|
/// The parameters of a foreign declaration, with their ownership.
///
/// `#borrow(x)` and `#owned(x)` name the parameter they annotate. An
/// annotation that names a parameter the declaration does not have is
/// dropped -- the toolchain reports it as an unbound identifier (E4021) and
/// then treats the parameter as unannotated.
fn ffi_params_of(params : Array[Param], attrs : Array[Attr]) -> Array[FfiParam] {
  let out : Array[FfiParam] = []
  for p in params {
    let mut ownership = OUnannotated
    for a in attrs {
      if a.arg != p.name {
        continue
      }
      if a.name == "borrow" {
        ownership = OBorrow
      } else if a.name == "owned" {
        ownership = OOwned
      }
    }
    out.push({
      name: p.name,
      ty: p.ty,
      space: SUnclassified,
      ownership,
      optional: false,
    })
  }
  out
}

///|
/// Parse the tail of a MODULE IMPORT: `= "pkg" "path"`.
///
/// A module import is not a C call: the imported function lives in the same
/// value space as the MoonBit code, so no value crosses an address-space
/// boundary. The toolchain still separates the two forms -- it rejects a
/// module import on native and a C extern on wasm -- so the analyzer keeps
/// them apart.
fn parse_import_tail(
  p : P,
  name : String,
  params : Array[Param],
  ret_ty : String,
  attrs : Array[Attr],
  start : Tok,
) -> FfiDecl? {
  ignore(p.bump())
  p.skip_all_newlines()
  if p.peek().kind != TString {
    p.skip_to_line_end()
    return None
  }
  let symbol = p.bump().text
  p.skip_all_newlines()
  // THE LINK FORM.  A declaration without an ABI has one of three shapes,
  // and the toolchain treats the three differently.  MEASURED against
  // `moon check --target <t>` (2026-11-28), one package per cell:
  //
  //   fn f() = "%builtin"        every target      a BUILTIN
  //   fn f() = "(func ...)"      wasm and wasm-gc  INLINE WASM
  //   fn f() = "module" "sym"    all but native    a MODULE IMPORT
  //
  // The analyzer used to call all three a module import and to report it on
  // native alone.  That is wrong for two of the three: a builtin is accepted
  // on every target, so calling it a defect of the native build invents a
  // claim, and inline wasm is a defect of the native AND the js build, so
  // reporting it on native alone misses one.
  let link = if p.peek().kind == TString {
    ignore(p.bump())
    "module"
  } else if symbol.starts_with("%") {
    "builtin"
  } else {
    "wasm"
  }
  let mut cfg = ""
  for a in attrs {
    if a.name == "cfg" {
      cfg = a.text
    }
  }
  Some({
    name,
    symbol,
    is_c: false,
    // A declaration without an ABI has no ABI: it is not a foreign
    // declaration at all, and the toolchain rejects it on native for that
    // reason.  WHICH of the three shapes it is, is in `link`.
    abi: "",
    link,
    params: ffi_params_of(params, attrs),
    ret_ty,
    ret_space: SScalar,
    file: p.file,
    line: start.line,
    cfg,
  })
}

///|
/// Parse a TYPE DECLARATION: `struct Name { ... }` or `enum Name { ... }`.
///
/// The analyzer needs to know whether a user type has a heap
/// representation, because that decides whether it is a POINTER at the C
/// boundary -- and the toolchain demands an ownership annotation for a
/// pointer parameter. Measured: a `struct` always has one, an `enum` has
/// one when a constructor carries a field, and a fieldless `enum` is a
/// value.
fn parse_type_decl(p : P) -> TypeDecl? {
  let start = p.peek()
  let kind = start.text
  ignore(p.bump())
  if p.peek().kind != TIdent {
    return None
  }
  let name = p.bump().text
  p.skip_all_newlines()
  let mut is_pointer = kind == "struct"
  if p.at_op("{") {
    let body_start = p.i
    skip_balanced_braces(p)
    if kind == "enum" {
      // A constructor with a field is a `(` in the body.
      let mut j = body_start + 1
      let end = if p.i > 0 { p.i - 1 } else { 0 }
      while j < end {
        let t = p.toks[j]
        if t.kind == TOp && t.text == "(" {
          is_pointer = true
          break
        }
        j = j + 1
      }
    }
  }
  Some({ name, is_pointer, file: p.file, line: start.line, })
}

///|
/// A top-level binding: the module's GLOBAL REGION.
///
/// MoonBit has two top-level binding forms: `let` (a global) and `const` (a
/// compile-time constant). Both live in the global region, and both may read
/// each other regardless of the order they are written in -- MoonBit resolves
/// top-level bindings by DEPENDENCY, not by file order.
fn parse_global(p : P) -> Global? {
  let start = p.peek()
  let is_const = start.text == "const"
  ignore(p.bump())
  if p.at("mut") {
    ignore(p.bump())
  }
  if p.at_op("(") || p.at_op("[") {
    // A destructuring top-level binding: the analyzer cannot name the parts,
    // so it records the gap rather than guessing at them.
    if p.at_op("(") {
      skip_balanced_parens(p)
    } else {
      skip_balanced_brackets(p)
    }
    if p.at_op("=") {
      ignore(p.bump())
      p.skip_all_newlines()
      ignore(parse_expr(p, 0))
    }
    p.issues.push({
      file: p.file,
      line: start.line,
      message: "top-level destructuring binding is not modeled: its parts are unknown",
    })
    return None
  }
  if p.peek().kind != TIdent {
    return None
  }
  let name = p.bump()
  let mut ty = ""
  if p.at_op(":") {
    ignore(p.bump())
    ty = collect_type(p, false, false)
  }
  let mut init = Expr::unknown(
    span_from(start, p.last_tok(), p.file),
    "no initializer",
  )
  if p.at_op("=") {
    ignore(p.bump())
    p.skip_all_newlines()
    let e = parse_expr(p, 0)
    if p.swallow_expr_tail(false) {
      p.note_unsupported("unmodelled expression")
      p.note_unsupported_expression("unmodelled expression")
      init = Expr::unknown(e.span, "unmodelled expression")
    } else {
      init = e
    }
  }
  Some(Global::new(name.text, ty, init, p.file, start.line, is_const))
}

///|
/// HOW MANY INTERPOLATION HOLES A TOKEN STREAM DECLARES.
///
/// One `TString` can carry several holes, and THE LEXER COUNTED THEM because
/// only the lexer knows which chunk of a multi-line literal a `\{` sat in: `$|`
/// interpolates, so a hole there is a gap to declare, and `#|` is raw text, so
/// a `\{` there is two characters the author typed and is NOT a gap. Joining
/// the texts and splitting them -- what this function used to do -- could not
/// tell those apart: it declared three holes in this repository's own
/// `src/app/interp_gap_test.mbt`, whose `\{` are data inside `#|` chunk lines.
///
/// IT SITS IN ITS OWN FUNCTION FOR A MEASURED REASON. `parse_file` is at its own
/// step budget on this repository's source, and counting in place moved the
/// self-scan's `BUDGET-EXCEEDED` claim off `parse_file` and onto `parse_attr` --
/// a coverage claim about this module's own tree, moved by a change to it. The
/// call costs the analyser less than the body it replaces, so the claim stays
/// where it was.
fn interp_gap_count(toks : Array[Tok]) -> Int32 {
  let mut total = 0
  for t in toks {
    total = total + t.holes
  }
  total
}

///|
/// Is this expression one the parser MODELLED, as opposed to an `EUnknown`?
fn hole_expr_modelled(e : Expr) -> Bool {
  match e.kind {
    EUnknown(_) => false
    _ => true
  }
}

///|
/// READ THE HOLES OF ONE STRING TOKEN AS EXPRESSION SITES.
///
/// The lexer hands over each hole's body and the line the hole sits on (the
/// chunk's line, for a `$|` literal whose chunks are on different lines).
/// Each body is lexed on its own with `lex_at(body, line)` so its tokens
/// carry the SOURCE line the hole was written on -- a claim about `args[i]`
/// in a message must land on the message's line, the way the hoisted
/// statement's claim does -- and parsed with the same `parse_expr` a
/// statement's expression uses. The body counts as read only when the parse
/// consumed the whole body and produced a modelled expression: a hole holding
/// an arrow lambda or a `match` whose block has no arrows is still an
/// `EUnknown`, so it stays a DECLARED gap instead of being silently dropped.
///
/// The sub-parser's own notes are NOT merged into the parent: an unmodelled
/// hole would then be declared twice (once as `string interpolation`, once as
/// the expression shape), and the count `parse_file` declares is a count of
/// HOLES.
fn read_hole_exprs(file : String, t : Tok) -> Array[Expr] {
  let out : Array[Expr] = []
  for b in t.hole_bodies {
    let body = b.0
    let line = b.1
    if body.trim() == "" {
      continue
    }
    let htoks = lex_at(body, line)
    let hp = P::new(file, htoks)
    let e = parse_expr(hp, 0)
    hp.skip_all_newlines()
    if hp.eof() && hole_expr_modelled(e) {
      out.push(e)
    }
  }
  out
}

///|
/// TAKE BACK THE DECLARATION FOR THE HOLES THAT WERE READ.
///
/// `parse_file` declares every hole in the token stream before the loop (so
/// a hole inside a construct the parser refused is still declared). Each hole
/// `read_hole_exprs` turned into an expression is no longer a gap, so its
/// declaration is subtracted here -- after the loop, on the finished count.
/// The pre-loop declaration itself is left where it was: `parse_file` is at
/// its own step budget on this repository's source, and `selfscan_guards`
/// records which callee the trial's counter was in when it ran out.
fn P::take_back_read_interpolations(self : P) -> Unit {
  // NEVER MORE THAN DECLARED. `interp_read_at` makes this hold by
  // construction (one token's holes are taken back once, and one token's
  // bodies cannot outnumber its holes); the clamp keeps the invariant
  // `unsupported_expressions == sum(shape counts)` even if a future lexer
  // breaks the second half of that argument.
  let declared = self.unsupported_expression_shapes.get_or_default(
    "string interpolation", 0,
  )
  let k = if self.holes_read < declared { self.holes_read } else { declared }
  if k <= 0 {
    return
  }
  self.unsupported_expressions = self.unsupported_expressions - k
  let left = declared - k
  if left > 0 {
    self.unsupported_expression_shapes["string interpolation"] = left
  } else {
    ignore(self.unsupported_expression_shapes.remove("string interpolation"))
  }
}

///|
pub fn parse_file(path : String, text : String) -> SourceFile {
  let toks = lex(text)
  let p = P::new(path, toks)
  // A STRING INTERPOLATION IS A GAP, SO COUNT IT -- FROM THE TOKEN STREAM.
  //
  // `"v=\{xs[i]}"` arrives as one `TString` whose text still contains the
  // interpolation, and nothing downstream parses it: the subscript inside is
  // never an index site, so no rule reports it and no counter used to mention
  // it. The corpus writes 46 such subscripts across 19 projects, and one of
  // them (`moonbit_KuiwanCodeSecurity` `arg_or_fail`) becomes an `INDEX-OOB`
  // the moment it is hoisted into a statement.
  //
  // COUNTED FROM THE TOKEN STREAM, because a string literal inside a construct
  // the parser refused never reaches the atom parser: counting there read 30 of
  // moonbit_EDR's 38 interpolations. The counting itself lives in
  // `interp_gap_count`, for a MEASURED reason: see its comment.
  p.note_unsupported_expression_n(
    "string interpolation",
    interp_gap_count(toks),
  )
  let funcs : Array[Func] = []
  let globals : Array[Global] = []
  let ffi_decls : Array[FfiDecl] = []
  let external_types : Array[ExternalType] = []
  let types : Array[TypeDecl] = []
  // The attributes seen since the last declaration. They belong to the
  // declaration that FOLLOWS them.
  let mut attrs : Array[Attr] = []
  let mut depth = 0
  while !p.eof() {
    let t = p.peek()
    if t.text == "{" {
      depth = depth + 1
      ignore(p.bump())
    } else if t.text == "}" {
      if depth > 0 {
        depth = depth - 1
      }
      ignore(p.bump())
    } else if depth == 0 && t.kind == TOp && t.text == "#" {
      // An ATTRIBUTE: `#external`, `#borrow(x)`, `#owned(x)`, `#cfg(...)`.
      // An ownership attribute that names SEVERAL parameters is one
      // attribute PER NAME, so each name it lists reaches the declaration.
      for a in parse_attr(p) {
        attrs.push(a)
      }
    } else if depth == 0 && t.kind == TIdent && t.text == "extern" {
      // A C EXTERN: `extern "C" fn name(...) = "symbol"`.
      match parse_ffi_decl(p, attrs) {
        Some(d) => ffi_decls.push(d)
        None => ignore(p.bump())
      }
      attrs = []
    } else if depth == 0 &&
      t.kind == TIdent &&
      (t.text == "struct" || t.text == "enum") {
      // A TYPE DECLARATION: the analyzer needs to know whether the type has
      // a heap representation.
      match parse_type_decl(p) {
        Some(td) => types.push(td)
        None => ignore(p.bump())
      }
      attrs = []
    } else if depth == 0 && t.kind == TIdent && t.text == "type" {
      // An OPAQUE type. With `#external` it is a FOREIGN type: its payload
      // belongs to the C side.
      let start = p.peek()
      ignore(p.bump())
      if p.peek().kind == TIdent {
        let name = p.bump().text
        let mut is_external = false
        for a in attrs {
          if a.name == "external" {
            is_external = true
          }
        }
        if is_external {
          external_types.push({ name, file: p.file, line: start.line, })
        } else {
          // A plain opaque type is a MoonBit value with a heap
          // representation: the C side receives an address of it.
          types.push({ name, is_pointer: true, file: p.file, line: start.line, })
        }
      }
      attrs = []
    } else if depth == 0 &&
      t.kind == TIdent &&
      (t.text == "fn" || (t.text == "async" && p.peek_at(1).text == "fn")) {
      // An `async` FUNCTION. The `async` keyword used to be skipped, so an
      // `async fn` parsed as an ordinary one -- and the concurrency model
      // needs to know which functions are async, because a call to an async
      // function is an AWAIT POINT and a call to an ordinary one is not.
      let is_async = t.text == "async"
      if is_async {
        ignore(p.bump())
        p.skip_all_newlines()
      }
      p.skip_all_newlines()
      let start = p.peek()
      match parse_fn_head(p, false, "") {
        None => ignore(p.bump())
        Some((name, params, ret_ty)) => {
          p.skip_all_newlines()
          if p.at_op("=") {
            // A MODULE IMPORT: `fn name(args) -> Ret = "pkg" "path"`. It
            // lives in the same value space as the MoonBit code, so it is
            // not a foreign call -- but the toolchain rejects it on native.
            match parse_import_tail(p, name, params, ret_ty, attrs, start) {
              Some(d) => ffi_decls.push(d)
              None => ignore(p.bump())
            }
          } else {
            match parse_fn_body(p, start, name, params, ret_ty, false) {
              Some(f) => {
                f.contract = contract_above(text, path, f.start_line)
                f.is_async = is_async
                funcs.push(f)
              }
              None => ignore(p.bump())
            }
          }
        }
      }
      attrs = []
    } else if depth == 0 && t.kind == TIdent && t.text == "test" {
      ignore(p.bump())
      p.skip_all_newlines()
      let nt = p.peek()
      let tname = if nt.kind == TString {
        ignore(p.bump())
        nt.text
      } else {
        // A PARAMETERISED test block: `test (b : @bench.T) { ... }`.
        //
        // MEASURED (2026-11-18): the parameter list used to be consumed
        // HERE, so the head was parsed without it -- the function came out
        // named "test (" with no body, and the file was reported as
        // "function 'test (' has no body (declaration or extern)". The
        // parameter list is parsed by `parse_fn_head`, so it has to be left
        // for it; the block is named after the parameters it binds.
        peek_params_text(p)
      }
      p.skip_all_newlines()
      match parse_fn(p, true, tname) {
        Some(f) => funcs.push(f)
        None => ignore(p.bump())
      }
    } else if depth == 0 &&
      t.kind == TIdent &&
      (t.text == "let" || t.text == "const") {
      match parse_global(p) {
        Some(g) => globals.push(g)
        None => ignore(p.bump())
      }
    } else {
      ignore(p.bump())
    }
  }
  let issues = p.issues.copy()
  p.take_back_read_interpolations()
  let parsed = p.parsed
  let unsupported = p.unsupported
  let unsupported_shapes = p.unsupported_shapes
  let unsupported_kinds = p.unsupported_kinds
  let unsupported_expressions = p.unsupported_expressions
  let unsupported_expression_shapes = p.unsupported_expression_shapes
  let f = SourceFile::new(path, text)
  f.funcs.clear()
  for fn_name in funcs {
    f.funcs.push(fn_name)
  }
  for g in globals {
    f.globals.push(g)
  }
  for d in ffi_decls {
    f.ffi_decls.push(d)
  }
  for t in external_types {
    f.external_types.push(t)
  }
  for td in types {
    f.types.push(td)
  }
  for c in p.closures {
    f.closures.push(c)
  }
  for issue in issues {
    f.issues.push(issue)
  }
  f.parsed_stmts = parsed
  f.unsupported_stmts = unsupported
  f.unsupported_shapes = unsupported_shapes
  f.unsupported_kinds = unsupported_kinds
  f.unsupported_expressions = unsupported_expressions
  f.unsupported_expression_shapes = unsupported_expression_shapes
  f.inventory = p.inventory
  f
}

///|
pub fn parse_manifest_version(text : String) -> String {
  for line in split_lines(text) {
    let t = line.trim().to_owned()
    if t.has_prefix("version") {
      let parts = split_commas(t)
      if parts.length() > 0 && parts[0] == "version = \"\"" {
        ()
      }
      let mut i = 0
      while i < t.length() {
        if t.get_char(i) == Some('"') {
          let mut j = i + 1
          while j < t.length() && t.get_char(j) != Some('"') {
            j = j + 1
          }
          return t[i + 1:j].to_owned()
        }
        i = i + 1
      }
    }
  }
  "0.0.0"
}
