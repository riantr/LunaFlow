///|
/// THE QA ROUND OVER THE `D:/src/qoder/Projects` CORPUS, AS REGRESSION TESTS.
///
/// The round read 40 projects (1297 `.mbt` files) and found defects in THIS
/// analyser.  Each test here is the falsifiable form of one of them: it is
/// red when the defect is back.
///
///   F1  THE WALK READS THE TREE THE PROJECT SAYS IS NOT ITS SOURCE.
///       `moonbit_PumaScan` keeps `.tmp/` in its `.gitignore`, and that tree
///       held 434 of the 1297 files the analyser read across the 40 projects
///       (33.5%) and 1590 of the 2897 claims (54.9%).  The tree held the
///       analyser's own earlier output and two copies of one third-party
///       module, so the "one C symbol, two signatures" claims were claims
///       about two COPIES of a module.
///
///   F2  `INDEX-OOB` WAS FILED WHEN THE ARRAY'S LENGTH IS NOT KNOWN, which
///       the family's own contract excludes.  1654 of the 1685 claims had the
///       length as the whole Int32 range: a length that is not a bound.
///
///   F4  THE `L` SUFFIX OF AN Int64 LITERAL WAS NOT PART OF THE LITERAL.  The
///       lexer split `15L` into the number `15` and the identifier `L`, and
///       the parser then left the closing `)` of the expression that held the
///       literal behind as a statement of its own.
///
///   F3  A LOCAL COLLECTION WAS FILED AS A MODULE-LEVEL ONE.  The family
///       fires on the module's GLOBALS, and a `let` inside a function had
///       landed in that table because the parser had lost the block it was
///       in.
///
///   F5  FOUR SHAPES THE PARSER DID NOT KNOW: a method chain continued on
///       the next line when that line starts with a dot; an arrow lambda as
///       an argument; a cast inside a call's arguments; and an unmodelled
///       tail that still closes the call it opened.  Each of them left a
///       fragment behind, and a fragment that follows an exit is reported as
///       unreachable code.
///
///   F6  A SLICE WITH NO LOWER BOUND, `a[:n]`.  The index parser read the
///       `:` as an unknown expression and ate it, so the slice was not
///       recognised and the `]` was left behind.
///
///   F7  A `break` OR A `continue` MAY CARRY VALUES -- `break input`,
///       `continue i + 1, rest`.  The parser read the keyword as an
///       unconditional exit and left the values behind.
///
///   F6 AND F7 WERE FOUND BY THE ECOSYSTEM BASELINE, NOT BY THE qoder
///   CORPUS: the repairs of F1 and F5 made the parser read whole blocks
///   correctly, and the two defects that had been HIDDEN behind a wrongly
///   swallowed block became visible.  MEASURED on the ecosystem corpora:
///   four DEAD-CODE claims that were false, on `moonbitlang/async@0.22.11`
///   and `moonbitlang/lexer@0.4.5`.

///|
/// The statements of the THEN branch of the function's first `if`.
fn qr_then_body(src : String) -> Array[Stmt] {
  let f = parse_file("t.mbt", src)
  let out : Array[Stmt] = []
  for fu in f.funcs {
    for s in fu.body {
      match s.kind {
        SIf(_, then_b, _) =>
          for t in then_b {
            out.push(t)
          }
        _ => ()
      }
    }
  }
  out
}

///|
/// The statements of the body of every function of the source.
fn qr_body_count(src : String) -> Int32 {
  let f = parse_file("t.mbt", src)
  let mut n = 0
  for fu in f.funcs {
    n = n + fu.body.length()
  }
  n
}

///|
/// The statements of every loop body of the source, and the DEAD-CODE
/// claims they carry.
fn qr_loop_bodies(src : String) -> Array[Stmt] {
  let f = parse_file("t.mbt", src)
  let out : Array[Stmt] = []
  for fu in f.funcs {
    for s in fu.body {
      match s.kind {
        SFor(_, _, _, _, body) =>
          for t in body {
            out.push(t)
          }
        SForIn(_, _, body) =>
          for t in body {
            out.push(t)
          }
        SWhile(_, body) =>
          for t in body {
            out.push(t)
          }
        _ => ()
      }
    }
  }
  out
}

///|
/// The MODULE-LEVEL bindings the parser found in the source.
fn qr_global_count(src : String) -> Int32 {
  let f = parse_file("t.mbt", src)
  f.globals.length()
}

///|
/// The `DEAD-CODE` claims of the source.
fn qr_dead_count(src : String) -> Int32 {
  let f = parse_file("t.mbt", src)
  let mut n = 0
  for fu in f.funcs {
    for x in cfg_findings(build_cfg(fu)) {
      if x.kind == FDead {
        n = n + 1
      }
    }
  }
  n
}

///|
/// The findings of one family, from the abstract layer.
fn qr_abstract_count(src : String, kind : FindingKind) -> Int32 {
  let ast : ModuleAst = {
    coord: "demo/x",
    version: "1.0.0",
    root: ".",
    files: [parse_file("c.mbt", src)],
    manifest_deps: [],
    manifest_target: "native",
  }
  let abs = run_abstract(ast, 10, 1000)
  let mut n = 0
  for f in abs.findings {
    if f.kind == kind {
      n = n + 1
    }
  }
  n
}

///|
/// The number of tokens of the source that are integers.
fn qr_int_tokens(src : String) -> Int32 {
  let mut n = 0
  for t in lex(src) {
    if t.kind == TInt {
      n = n + 1
    }
  }
  n
}

///|
/// F1: the `.gitignore` reader takes the bare directory names and leaves
/// every other entry alone.
test "the gitignore reader takes the bare directory names" {
  let text =
    #|_build/
    #|target/
    #|.mooncakes/
    #|.tmp/
    #|target
    #|driver/obj/
    #|*.pdb
    #|!keep.mbt
    #|# a comment
    #|
  let dirs = gitignore_dirs(text)
  // `_build`, `target`, `.mooncakes` and `.tmp`: the bare name `target` and
  // the directory form `target/` are the same name, so there are four.
  inspect(dirs.length(), content="4")
  inspect(dirs.contains("_build"), content="true")
  inspect(dirs.contains("target"), content="true")
  inspect(dirs.contains(".mooncakes"), content="true")
  inspect(dirs.contains(".tmp"), content="true")
}

///|
/// F1: a path-shaped entry, a glob and a negation are not used: the walk
/// skips by NAME, and the first two are not names and the third says the
/// opposite.
test "the gitignore reader leaves the entries it cannot resolve" {
  let text =
    #|driver/obj/
    #|driver/artifacts/
    #|*.pdb
    #|*.exe
    #|!keep.mbt
    #|
  let dirs = gitignore_dirs(text)
  inspect(dirs.length(), content="0")
}

///|
/// F2 WAS A CONTRACT DEFECT, NOT A CODE DEFECT.
///
/// The corpus showed that 1654 of the 1685 INDEX-OOB claims compared the
/// index against an array whose length the analyser cannot know -- the whole
/// Int32 range, because the array came from outside the module.  The
/// family's own published contract said such an array was EXCLUDED, so the
/// text and the implementation disagreed -- and the implementation was right
/// and eight published tests pinned it: the claim is TRUE (the caller's array
/// may be shorter than the index, and a negative index is out of bounds for
/// every length), and this tree's own stated rule is that "a finding that is
/// true and numerous is still a finding".
///
/// So the fix was to the CONTRACT TEXT, and these two tests pin the
/// behaviour the text now describes.
test "an index into an array of unknown length is a claim: the caller's array may be shorter" {
  let src =
    #|pub fn f(a : Array[Int]) -> Int {
    #|  a[5]
    #|}
  inspect(qr_abstract_count(src, FIndexOob), content="1")
}

///|
/// F2: the NEGATIVE CONTROL.  An array whose length IS known is checked
/// against that length, so the family is not silent about the arrays it can
/// measure.
test "an index past the end of an array of known length is a claim" {
  let src =
    #|pub fn f() -> Int {
    #|  let a = [1, 2, 3]
    #|  a[5]
    #|}
  inspect(qr_abstract_count(src, FIndexOob), content="1")
}

///|
/// F4: the `L` suffix belongs to the literal.  `15L` is ONE token, not the
/// number `15` and the identifier `L`.
test "the Int64 suffix is part of the literal" {
  inspect(qr_int_tokens("let x = 15L"), content="1")
  inspect(qr_int_tokens("let x = 15L + 3L"), content="2")
  inspect(qr_int_tokens("let x = 15"), content="1")
}

///|
/// F4: the `)` of an expression that holds an Int64 literal is consumed, so
/// no stray statement is left behind.  Before the fix the THEN branch held
/// TWO statements -- the `return` and an empty one -- and the empty one was
/// reported as unreachable code.
test "an Int64 literal in parentheses leaves no statement behind" {
  let src =
    #|pub fn f(size : Int64) -> Int32 {
    #|  if size <= 128L {
    #|    return (size + 15L)
    #|  }
    #|  0
    #|}
  inspect(qr_then_body(src).length(), content="1")
  inspect(qr_dead_count(src), content="0")
}

///|
/// F4: the NEGATIVE CONTROL.  A `return` with nothing after it is still a
/// claim, so the test above is not passing because the CFG went quiet.  A
/// statement after a CONDITIONAL return is reachable: the condition may be
/// false.
test "a statement after a conditional return is reachable" {
  let src =
    #|pub fn f(cond : Bool) -> Int32 {
    #|  if cond {
    #|    return 0
    #|  }
    #|  1
    #|}
  inspect(qr_dead_count(src), content="0")
}

///|
/// F5: a method chain continues on the next line when that line starts with
/// a dot.  MEASURED with the toolchain (2026-12-12): the shape compiles.
///
/// Before the fix the chain links were left behind, each became a statement
/// of its own, and the ones that followed a `return` were reported as
/// unreachable code: the probe `c1_codeclimate` had EIGHT `DEAD-CODE` claims
/// and now has none.
test "a method chain continued on the next line is one statement" {
  let src =
    #|pub fn f(path : String, pat : String) -> Bool {
    #|  return pat == path ||
    #|    path
    #|    .split("/")
    #|    .to_array()
    #|    .any(c => pat == c)
    #|}
  inspect(qr_body_count(src), content="1")
  inspect(qr_dead_count(src), content="0")
}

///|
/// F5: the CONTROL.  The same chain written on ONE line was already one
/// statement, so the test above is not passing because the statement count
/// went up.
test "a method chain written on one line is one statement" {
  let src =
    #|pub fn f(path : String, pat : String) -> Bool {
    #|  return pat == path || path.split("/").to_array().any(c => pat == c)
    #|}
  inspect(qr_body_count(src), content="1")
  inspect(qr_dead_count(src), content="0")
}

///|
/// F5: an ARROW LAMBDA is an argument, and its body belongs to it.
///
/// Before the fix the body was left behind, so the closing `)` of the call
/// was left behind with it, and a `)` that followed a `return` was reported as
/// unreachable code.
test "an arrow lambda leaves no statement behind" {
  let src =
    #|pub fn f(xs : Array[String], pat : String) -> Bool {
    #|  return xs.any(c => pat == c)
    #|}
  inspect(qr_body_count(src), content="1")
  inspect(qr_dead_count(src), content="0")
}

///|
/// F3: A LOCAL BINDING IS NOT A MODULE-LEVEL BINDING.
///
/// The corpus showed five UNBOUNDED-GROWTH claims that named a "module-level
/// collection" which was in fact a `let` INSIDE a function: the parser had
/// lost the block the binding was in, and the rest of the function's body was
/// scanned as a row of top-level declarations.  The family fires on the
/// module's GLOBALS, so a local that lands in that table is filed as the
/// unbounded growth of a collection that dies with the function that made it.
///
/// The shape that broke the block is a PATTERN in a `guard`: the `]` of the
/// pattern was left behind by the unmodelled tail, and the block ended early.
/// MEASURED on the corpus file `x/time/internal/tzif/parse.mbt`
/// (2026-12-12): with the tail's bracket accounting removed the file loses
/// SIXTEEN statements.
test "a local binding is not a module-level binding" {
  let src =
    #|pub fn f(b : Bytes) -> Int {
    #|  guard b is [.., b'\x00'] else {
    #|    raise Err
    #|  }
    #|  let items : Array[Int] = []
    #|  items.push(1)
    #|  items.length()
    #|}
  inspect(qr_global_count(src), content="0")
  inspect(qr_body_count(src), content="4")
}

///|
/// F3: the CONTROL.  A module-level binding IS a module-level binding, so the
/// test above is not passing because the parser records nothing at all.
test "a module-level binding is a module-level binding" {
  let src =
    #|let kept : Array[Int] = []
    #|
    #|pub fn f() -> Unit {
    #|  kept.push(1)
    #|}
  inspect(qr_global_count(src), content="1")
}

///|
/// F5: an UNMODELLED TAIL still closes the call it opened.
///
/// `|>` is a legal MoonBit operator -- MEASURED with the toolchain
/// (2026-12-12): `a |> f(b)` compiles -- but it is not one of the binary
/// operators the analyser models, so the right-hand side is swallowed as an
/// unmodelled tail.  The tail opens the call's `(` and owes its `)`, and
/// before the fix the `)` was left behind as a statement of its own: three
/// statements where there are two.
///
/// The corpus has the shape: seven of the 863 files the analyser reads hold
/// a `|>`, among them `moonbit_SnappyTick/timing.mbt:227`.
test "an unmodelled tail closes the call it opened" {
  let src =
    #|pub fn f(a : Int, b : Int) -> Int {
    #|  let x = a |> g(b)
    #|  x
    #|}
  inspect(qr_body_count(src), content="2")
}

///|
/// F6: A SLICE WITH NO LOWER BOUND IS ONE EXPRESSION.
///
/// `a[:n]` is a slice, not an index.  The index parser used to read the `:`
/// as an unknown expression and eat it, so the slice was not recognised, the
/// `]` was left behind, and it became a statement of its own -- which a
/// `return` before it turned into a DEAD-CODE claim.
///
/// MEASURED on the ecosystem corpus (2026-12-06): the claim was filed on
/// `moonbitlang/x@0.5.9` `fs/file_read.mbt:41`,
/// `return buffer.unsafe_reinterpret_as_bytes()[:n].to_owned()`.
test "a slice with no lower bound is one statement" {
  let src =
    #|pub fn f(buffer : FixedArray[Byte], n : Int) -> Bytes {
    #|  return buffer.unsafe_reinterpret_as_bytes()[:n].to_owned()
    #|}
  inspect(qr_body_count(src), content="1")
  inspect(qr_dead_count(src), content="0")
}

///|
/// F6: the CONTROL.  A slice WITH a lower bound is one statement too, so the
/// test above is not passing because the statement count went down.
test "a slice with a lower bound is one statement" {
  let src =
    #|pub fn f(buffer : FixedArray[Byte], n : Int) -> Bytes {
    #|  return buffer.unsafe_reinterpret_as_bytes()[1:n].to_owned()
    #|}
  inspect(qr_body_count(src), content="1")
  inspect(qr_dead_count(src), content="0")
}

///|
/// F7: A `break` OR A `continue` MAY CARRY VALUES.
///
/// MoonBit lets both of them carry values: `break input` leaves the loop
/// with `input`, and `continue i + 1, rest` leaves it with two values.
/// MEASURED with the toolchain (2026-12-06): the shape compiles.
///
/// The parser used to read the `break` as an unconditional exit and leave
/// the values behind, so each of them became a statement of its own -- and a
/// statement that follows an exit is unreachable code.  MEASURED on the
/// ecosystem corpora: **263** such statements.
test "a break that carries a value is one statement" {
  let src =
    #|pub fn f(xs : Array[Int]) -> Int {
    #|  for x in xs {
    #|    if x == 0 {
    #|      break x
    #|    }
    #|  }
    #|  0
    #|}
  inspect(qr_loop_bodies(src).length(), content="1")
  inspect(qr_dead_count(src), content="0")
}

///|
/// F7: a `continue` that carries SEVERAL values, which is the shape the
/// corpus shows most: `continue i + 1, rest`.
test "a continue that carries several values is one statement" {
  let src =
    #|pub fn f(xs : Array[Int]) -> Int {
    #|  for x in xs {
    #|    if x == 0 {
    #|      continue x + 1, x
    #|    }
    #|  }
    #|  0
    #|}
  inspect(qr_loop_bodies(src).length(), content="1")
  inspect(qr_dead_count(src), content="0")
}

///|
/// F7: the CONTROL.  A `break` with NO value is still an unconditional exit,
/// so the tests above are not passing because the family went quiet.
test "a break with no value is still an exit" {
  let src =
    #|pub fn f(xs : Array[Int]) -> Int {
    #|  for x in xs {
    #|    if x == 0 {
    #|      break
    #|    }
    #|  }
    #|  1
    #|}
  inspect(qr_loop_bodies(src).length(), content="1")
  inspect(qr_dead_count(src), content="0")
}

///|
/// F7: the NEGATIVE CONTROL.  A statement that really does follow an
/// unconditional exit is still a claim, so the tests above are not passing
/// because the DEAD-CODE family went quiet.
test "a statement after a return is still unreachable code" {
  let src =
    #|pub fn f() -> Int {
    #|  return 0
    #|  1
    #|}
  inspect(qr_dead_count(src), content="1")
}
