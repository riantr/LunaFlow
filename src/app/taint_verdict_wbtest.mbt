///|
/// THE CLAIM THAT WAS WITNESSED, AND THE CLAIM THAT WAS NOT.
///
/// The dynamic layer's two taint families are the loudest claims the tool
/// makes: an ERROR, and a DECIDED verdict.  A decided verdict says the
/// analyser SAW the thing it claims.  When it did not see it -- the array's
/// length is not known, the size is not a number the analyser computed --
/// the claim is an UNDECIDED one, and the report has to say so.
///
/// MEASURED (2026-12-12) on `riantr/moonbit_image@0.3.15`: 89 of the 143
/// dynamic TAINT-INDEX findings carried an index the analyser could not even
/// compute, and 41 of the 55 dynamic TAINT-ALLOC findings carried a size it
/// could not compute.  Every one of them was filed as a decided error, and
/// every one of them rested on a value the analyser made up.
///
/// The assertions below are PAIRS: the unwitnessed claim is undecided, and
/// the WITNESSED claim -- the same family, the same site, an index or a size
/// the analyser really computed -- is still decided.  A repair that silenced
/// the family would silence the control too, and the control is what says so.

///|
fn tv_ast(src : String) -> ModuleAst {
  {
    coord: "tv/local",
    version: "0.0.0",
    root: ".",
    files: [parse_file("a.mbt", src)],
    manifest_deps: [],
    manifest_target: "",
  }
}

///|
fn tv_findings(src : String, kind : FindingKind) -> Array[Finding] {
  let opts : RunOptions = RunOptions::default()
  let r = run_module(tv_ast(src), opts)
  let out : Array[Finding] = []
  for f in r.findings {
    if f.kind == kind {
      out.push(f)
    }
  }
  out
}

///|
fn tv_decided(fs : Array[Finding]) -> Int32 {
  let mut n = 0
  for f in fs {
    if f.verdict == VerdictCertain {
      n = n + 1
    }
  }
  n
}

///|
fn tv_undecided(fs : Array[Finding]) -> Int32 {
  let mut n = 0
  for f in fs {
    if f.verdict == VerdictUnknown {
      n = n + 1
    }
  }
  n
}

///|
/// THE INDEX WHOSE ARRAY HAS NO LENGTH.
///
/// The array comes out of a call the analyser does not model, so its length
/// is not known -- and the index the tainted value selects cannot be placed
/// inside or outside an array of unknown size.  Nothing was witnessed.
test "the removal: an index into an array of unknown length is an undecided claim" {
  let src =
    #|pub fn f(xs : Array[Int], i : Int) -> Int {
    #|  let ys = mystery(xs)
    #|  ys[i]
    #|}
    #|
  let fs = tv_findings(src, FTaintIndex)
  assert_true(fs.length() > 0)
  assert_eq(tv_undecided(fs), fs.length())
  assert_eq(tv_decided(fs), 0)
}

///|
/// THE CONTROL: the index whose array HAS a length.
///
/// The same family, the same site, an array the analyser modelled -- and an
/// index that was observed OUTSIDE it.  That risk WAS witnessed, and the
/// claim stays a decided error.
test "the removal: an index observed outside an array of known length is still a decided claim" {
  // The array is ALLOCATED IN THE FUNCTION, not a caller-supplied
  // parameter: a parameter array is symbolic (S2 of the openssl QA round)
  // and its out-of-candidate index is an assumption, not a witness.
  let src =
    #|pub fn f(i : Int) -> Int {
    #|  let xs = Array::make(2, 0)
    #|  xs[i]
    #|}
    #|
  let fs = tv_findings(src, FTaintIndex)
  assert_true(fs.length() > 0)
  assert_true(tv_decided(fs) > 0)
}

///|
/// THE ALLOCATION WHOSE SIZE THE ANALYSER COULD NOT COMPUTE.
///
/// The size is the analyser's own value and it is not a number at all, so no
/// allocation was performed and nothing about it was witnessed.
test "the removal: an allocation whose size the analyser could not compute is an undecided claim" {
  let src =
    #|pub fn f(xs : Array[Int]) -> Array[Int] {
    #|  let n = mystery(xs)
    #|  Array::make(n, 0)
    #|}
    #|
  let fs = tv_findings(src, FTaintAlloc)
  assert_true(fs.length() > 0)
  assert_eq(tv_undecided(fs), fs.length())
  assert_eq(tv_decided(fs), 0)
}

///|
/// THE CONTROL: the allocation the analyser DID perform.
///
/// The size is a number the analyser computed and the array was really
/// built, so the tainted size really reached a real allocation.
test "the removal: an allocation the analyser performed is still a decided claim" {
  let src =
    #|pub fn f(n : Int) -> Array[Int] {
    #|  Array::make(n, 0)
    #|}
    #|
  let fs = tv_findings(src, FTaintAlloc)
  assert_true(fs.length() > 0)
  assert_true(tv_decided(fs) > 0)
}
