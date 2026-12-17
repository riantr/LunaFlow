///|
/// THE LOOP'S IMPLICIT FLOW IS GONE, in the DYNAMIC layer.
///
/// The abstract layer lost its blanket rule in IFDS Phase 1: "a tainted loop
/// condition taints every NUMBER it reads" made a claim about the counter
/// that was false -- the tainted value is the BOUND, and the bound does not
/// reach the index. The dynamic layer kept the rule, and
/// `docs/qa/IFDS_PHASE1.md` recorded the difference ("the L1 still has its
/// implicit flow") and left the repair to a later release.
///
/// MEASURED on `riantr/moonbit_openssh@0.2.4`: with the rule in place, 952
/// rows of TAINT-INDEX / TAINT-INDEX-RANGE came out of loops whose index was
/// the observed 0, 1, 2, ... -- every one of them false.
///
/// The counter's value is still BOUNDED by the bound, so the index MAY be out
/// of bounds; that claim belongs to the layer that can make it, and the
/// abstract layer makes it -- `src/app/taint_labels_wbtest.mbt` pins it there.
///
/// The LENGTH is the other half of the repair, and it is a split and not a
/// blanket: an ARRAY's length is its SIZE, and the size is not the contents;
/// a STRING's length is a function of the string's OWN bytes, so the string's
/// taint IS the length's taint. The abstract layer says both
/// (`src/app/abs.mbt`, the `length` rule), and GROUND TRUTH 2 and 3 of
/// `src/app/ifds_spike_wbtest.mbt` need the string's half.
///
/// The tests are falsifiable: the first, the third and the fourth fail on the
/// code as it was before the repair, and the second and the fifth fail on a
/// repair that took the string's half away.

///|
fn loop_ast(src : String) -> ModuleAst {
  {
    coord: "loop/local",
    version: "0.0.0",
    root: ".",
    files: [parse_file("a.mbt", src)],
    manifest_deps: [],
    manifest_target: "native",
  }
}

///|
/// The SITES the dynamic layer reported for one kind: a file and a line.
///
/// The dynamic layer reports what it OBSERVED, and it observed the same line
/// once per TRIAL that reached it -- so the raw count is the number of trials
/// that saw the sink, and the site count is the thing a reader reads. The
/// site count is the stable one, and it is the one the report shows.
fn loop_sites(src : String, kind : FindingKind) -> Int32 {
  let ast = loop_ast(src)
  let opts : RunOptions = RunOptions::default()
  let run = run_module(ast, opts)
  let sites : Array[String] = []
  for f in run.findings {
    if f.kind == kind {
      let site = f.file + ":" + f.line.to_string()
      if !sites.contains(site) {
        sites.push(site)
      }
    }
  }
  sites.length()
}

///|
/// THE COUNTER IS NOT TAINTED. The bound is untrusted, the counter is not:
/// it starts at zero and is incremented by one, and nothing untrusted reaches
/// it. The claim the rule made -- "a tainted value may reach an array index"
/// -- was false, because the tainted value is the BOUND.
///
/// The bound is the LAST parameter on purpose. The analyser synthesises its
/// inputs with the LAST parameter varying fastest, so in the default eight
/// trials the FIRST parameter of a two-parameter function only ever sees two
/// of its five candidates -- with `len` first, those two are -1 and 0, and
/// `i < len` is false in every trial, so the loop body never runs and the
/// assertion would be vacuous. MEASURED: the fixture as it was written with
/// `len` first produced ZERO findings on the unrepaired code, which is a
/// passing test that proves nothing.
test "the loop counter is not tainted by the bound it is compared against" {
  let src =
    #|pub fn f(buffer : Array[Int], len : Int) -> Int {
    #|  let mut total = 0
    #|  let mut i = 0
    #|  while i < len {
    #|    total = total + buffer[i]
    #|    i = i + 1
    #|  }
    #|  total
    #|}
  inspect(loop_sites(src, FTaintIndex), content="0")
  inspect(loop_sites(src, FTaintIndexRange), content="0")
}

///|
/// THE HONEST SINK SURVIVES. The length of a tainted STRING is derived from
/// the taint -- it is a function of the string's own bytes -- so the index it
/// reaches is tainted, and that is a real sink. GROUND TRUTH 2 of
/// `ifds_spike_wbtest` is the same fact, and this is its dynamic-layer twin.
test "a tainted string's length still reaches an index" {
  let src =
    #|pub fn g(user : String, ys : Array[Int]) -> Int {
    #|  let n = user.length()
    #|  ys[n]
    #|}
  // `ys` is a caller-supplied parameter array, so the sink is the
  // parameter-assumption family (S2 of the openssl QA round); the taint
  // still reaches the index and is still reported.
  inspect(
    loop_sites(src, FTaintIndex) + loop_sites(src, FTaintIndexRange),
    content="1",
  )
}

///|
/// THE ARRAY'S LENGTH DOES NOT CARRY ITS CONTENTS' TAINT. The array holds
/// ONE element, so its length is 1 whatever that element is: the count says
/// nothing about the values in the array. The repair must not silence the
/// case the ground truth names -- but this is not that case.
test "an array's length does not carry its contents' taint" {
  let src =
    #|pub fn h(user : String, ys : Array[Int]) -> Int {
    #|  let a = [user]
    #|  let n = a.length()
    #|  ys[n]
    #|}
  inspect(
    loop_sites(src, FTaintIndex) + loop_sites(src, FTaintIndexRange),
    content="0",
  )
}

///|
/// ... and the SIZE's own taint is still reported where it is decided: at
/// the allocation. GROUND TRUTH 3 of `ifds_spike_wbtest` is the same fact.
test "a tainted allocation size is still reported" {
  let src =
    #|pub fn k(user : String) -> Array[Int] {
    #|  let n = user.length()
    #|  Array::make(n, 0)
    #|}
  inspect(loop_sites(src, FTaintAlloc), content="1")
}

///|
/// THE STRING'S LENGTH IN A LOOP BOUND, which is the shape the measurement
/// found: the bound is a tainted string's length, so the CONDITION is
/// tainted, and the counter must still be clean. This is the one the repair
/// is about -- the array's length is clean by the size/contents split, but
/// the string's length is not, so without the rule's removal the counter
/// would be tainted here and nowhere else.
test "a tainted string's length in a loop bound does not taint the counter" {
  let src =
    #|pub fn n(s : String, ys : Array[Int]) -> Int {
    #|  let mut total = 0
    #|  for i = 0; i < s.length(); i = i + 1 {
    #|    total = total + ys[i]
    #|  }
    #|  total
    #|}
  inspect(loop_sites(src, FTaintIndex), content="0")
  inspect(loop_sites(src, FTaintIndexRange), content="0")
}
