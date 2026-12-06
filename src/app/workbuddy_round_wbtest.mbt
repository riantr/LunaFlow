///|
/// THE WORKBUDDY ROUND: THREE REPAIRS, each measured on a real corpus.
///
/// The corpus is `D:/src/WorkBuddy` -- 67 MoonBit projects, 1073 `.mbt`
/// files -- and the round's first adjudicated claim was a FALSE POSITIVE:
/// the analyzer reported a None dereference on
/// `moonbit_TCPDump/src/util/util.mbt:240`, where the Option is guarded by
/// `if whole is None { return None }` three lines above.
///
/// 1. THE PATTERN TEST WAS NOT AN OPERATOR. `x is None` is an operator in
///    MoonBit -- MEASURED on the toolchain (2026-12-06): the compiler's own
///    diagnostic for `x is Some(v) == true` says "Operator `is` and `==` are
///    ambiguous, add parenthesis to disambiguate". The LEXER reads `is` as an
///    IDENTIFIER, and the expression parser only looked for an operator among
///    the operator TOKENS, so the test was dropped: the condition said
///    nothing, the branch the test selects was not narrowed, and the Option
///    the test guards was reported as possibly None.
///
/// 2. THE REMAINDER WAS BOUNDED BY THE DIVIDEND. `v % 16` was given the
///    range of the whole Int32, so `digits[v % 16]` was reported as an index
///    that may be out of bounds on a 16-element array. MEASURED on the
///    toolchain: `-7 % 3 = -1`, `7 % -3 = 1`, `-7 % -3 = -1` -- the remainder
///    keeps the sign of the DIVIDEND and its magnitude is below the
///    DIVISOR's.
///
/// 3. AN OWNERSHIP ANNOTATION THAT NAMES SEVERAL PARAMETERS ANNOTATED ONE.
///    `#borrow(dev, errbuf)` is one attribute that applies to both
///    parameters. MEASURED on the toolchain: the declaration with both names
///    compiles, and the declaration with only `#borrow(dev)` is Error [0055]
///    `unannotated_ffi` ON THE SECOND PARAMETER. The parser read the first
///    name only, so every other parameter of the annotation was reported as
///    unannotated.
///
/// Every test below is paired with a CONTROL: the shape next to it that the
/// repair must NOT silence. A test without its control would pass on an
/// analyzer that reported nothing at all.

///|
fn wbd_ast(src : String) -> ModuleAst {
  {
    coord: "demo/x",
    version: "1.0.0",
    root: ".",
    files: [parse_file("c.mbt", src)],
    manifest_deps: [],
    manifest_target: "native",
  }
}

///|
fn wbd_count(src : String, kind : FindingKind) -> Int32 {
  let abs = run_abstract(wbd_ast(src), 10, 1000)
  let mut n = 0
  for f in abs.findings {
    if f.kind == kind {
      n = n + 1
    }
  }
  n
}

///|
fn wbd_ffi_count(src : String, kind : FindingKind) -> Int32 {
  let m = analyze_ffi(wbd_ast(src))
  let mut n = 0
  for f in m.findings {
    if f.kind == kind {
      n = n + 1
    }
  }
  n
}

///|
test "the pattern test is parsed as an operator, not swallowed as a tail" {
  let src =
    #|pub fn f(x : Option[Int]) -> Int {
    #|  if x is None {
    #|    return 0
    #|  }
    #|  1
    #|}
  let f = parse_file("c.mbt", src).funcs[0]
  match f.body[0].kind {
    SIf(cond, _, _) =>
      match cond.kind {
        EBin(OpIs, recv, pat) => {
          inspect(recv.render(), content="x")
          inspect(pat.render(), content="None")
        }
        _ => inspect(cond.render(), content="not a pattern test")
      }
    _ => inspect("not an if", content="not a pattern test")
  }
}

///|
test "the statements after a pattern test are still statements" {
  // The test used to be read as the expression `x`, and the rest of the line
  // was swallowed as an unmodelled tail. The body after the `if` must still
  // be the body.
  let src =
    #|pub fn f(x : Option[Int]) -> Int {
    #|  if x is None {
    #|    return 0
    #|  }
    #|  1
    #|}
  let f = parse_file("c.mbt", src).funcs[0]
  inspect(f.body.length(), content="2")
}

///|
test "the `is None` guard removes the None dereference it guards" {
  // The corpus case: `moonbit_TCPDump/src/util/util.mbt:240`.
  let src =
    #|pub fn f(x : Option[Int]) -> Int {
    #|  if x is None {
    #|    return 0
    #|  }
    #|  x.unwrap()
    #|}
  inspect(wbd_count(src, FNoneDeref), content="0")
}

///|
test "the control: without the guard the unwrap is reported" {
  // The guard above must be what silences the finding. Without it the same
  // unwrap on the same Option IS a None dereference.
  let src =
    #|pub fn f(x : Option[Int], flag : Bool) -> Int {
    #|  if flag {
    #|    return 0
    #|  }
    #|  x.unwrap()
    #|}
  inspect(wbd_count(src, FNoneDeref), content="1")
}

///|
test "the `is Some` test says the then branch holds a Some" {
  let src =
    #|pub fn f(x : Option[Int]) -> Int {
    #|  if x is Some(v) {
    #|    x.unwrap()
    #|  } else {
    #|    0
    #|  }
    #|}
  inspect(wbd_count(src, FNoneDeref), content="0")
}

///|
test "the `is Some` test says the else branch holds a None" {
  let src =
    #|pub fn f(x : Option[Int]) -> Int {
    #|  if x is Some(v) {
    #|    0
    #|  } else {
    #|    x.unwrap()
    #|  }
    #|}
  inspect(wbd_count(src, FNoneDeref), content="1")
}

///|
test "a name that cannot be None is not turned into one by the test" {
  // The narrowing only touches a name that MAY be None. A name bound to
  // `Some` is not one, and the test `x is None` cannot make it one.
  let src =
    #|pub fn f() -> Int {
    #|  let x = Some(1)
    #|  if x is None {
    #|    return 0
    #|  }
    #|  x.unwrap()
    #|}
  inspect(wbd_count(src, FNoneDeref), content="0")
}

///|
test "the remainder of a positive value is inside the array it indexes" {
  // The corpus case: `moonbit_ApplicationVerifier/diagnostic.mbt:72`, where
  // `digits[v % 16]` indexes a sixteen-element array.
  let src =
    #|pub fn f(value : Int) -> String {
    #|  let digits = ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "a", "b", "c", "d", "e", "f"]
    #|  let mut v = value
    #|  let mut out = ""
    #|  while v > 0 {
    #|    out = digits[v % 16] + out
    #|    v = v / 16
    #|  }
    #|  out
    #|}
  inspect(wbd_count(src, FIndexOob), content="0")
}

///|
test "the control: a remainder can leave a sixteen-element array" {
  // The bound is the DIVISOR's: `v % 17` reaches 16, which is outside a
  // sixteen-element array. The rule must not silence this.
  let src =
    #|pub fn f(value : Int) -> String {
    #|  let digits = ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "a", "b", "c", "d", "e", "f"]
    #|  let mut v = value
    #|  let mut out = ""
    #|  while v > 0 {
    #|    out = digits[v % 17] + out
    #|    v = v / 16
    #|  }
    #|  out
    #|}
  inspect(wbd_count(src, FIndexOob), content="1")
}

///|
test "an ownership annotation that names several parameters annotates all of them" {
  // The corpus case: `moonbit_TCPDump/src/platform/platform.mbt:76`, where
  // `#borrow(dev, errbuf)` annotates two pointer parameters.
  let src =
    #|#borrow(dev, errbuf)
    #|extern "C" fn capture(
    #|  dev : FixedArray[Byte],
    #|  errbuf : FixedArray[Byte],
    #|) -> Int32 = "mb_capture"
  inspect(wbd_ffi_count(src, FFfiUnannotatedOwnership), content="0")
}

///|
test "the control: a pointer parameter the annotation does not name is reported" {
  // The toolchain's own E0055 fires on exactly this shape, so the analyzer
  // must report it too.
  let src =
    #|#borrow(dev)
    #|extern "C" fn capture(
    #|  dev : FixedArray[Byte],
    #|  errbuf : FixedArray[Byte],
    #|) -> Int32 = "mb_capture"
  inspect(wbd_ffi_count(src, FFfiUnannotatedOwnership), content="1")
}
