///|
/// THE RAISE THAT LEAVES THE FUNCTION.
///
/// `raise` has type `!`: it propagates to the CALLER and the code after it
/// does not run.  A branch that raises therefore does not reach the code
/// after the `if` -- and the facts the raising branch EXCLUDED must not be
/// joined into the state that reaches it.
///
/// MEASURED (2026-12-12) on `riantr/moonbit_image@0.3.15`: the guard
///
///     if i == 0 { raise Failure::Failure("DEFLATE: rep with no prev") }
///     let pv = cls[i - 1]
///
/// reached the `cls[i - 1]` with `i` EXACTLY 0 -- the facts of the raising
/// branch -- and the abstract interval PROVED the index -1 out of bounds.
/// It was the ONE finding in that whole run whose wording said "proves",
/// and the guard says `i` is not 0 there.
///
/// The assertions below are PAIRS: the guarded shape is not reported as a
/// PROVEN defect, and the CONTROL -- the same index without the guard --
/// still is.  A repair that silenced the family would silence the control
/// too, and the control is what says so.

///|
fn raise_ast(src : String) -> ModuleAst {
  {
    coord: "raise/local",
    version: "0.0.0",
    root: ".",
    files: [parse_file("a.mbt", src)],
    manifest_deps: [],
    manifest_target: "",
  }
}

///|
/// The INDEX-OOB findings whose evidence PROVES the index is out of bounds.
fn raise_proven_index_oob(src : String) -> Int32 {
  let l2 = run_abstract(raise_ast(src), 100, 100000)
  let mut n = 0
  for f in l2.findings {
    if f.kind == FIndexOob && f.confidence >= 0.9 {
      n = n + 1
    }
  }
  n
}

///|
/// The INDEX-OOB findings of any confidence.
fn raise_index_oob(src : String) -> Int32 {
  let l2 = run_abstract(raise_ast(src), 100, 100000)
  let mut n = 0
  for f in l2.findings {
    if f.kind == FIndexOob {
      n = n + 1
    }
  }
  n
}

///|
/// THE SHAPE THE CORPUS HAS: a counter that is zero on the first turn of
/// the loop, a guard that raises when it is still zero, and an index that
/// reads the PREVIOUS element.
test "the removal: a raise guard leaves the function, so the index after it is not proven out of bounds" {
  let src =
    #|pub fn read_dyn_header(nl : Int, ndist : Int) -> Int {
    #|  let cls = Array::make(nl + ndist, 0)
    #|  let mut i = 0
    #|  while i < nl + ndist {
    #|    let sym = 16
    #|    if sym < 16 {
    #|      cls[i] = sym
    #|      i = i + 1
    #|    } else if sym == 16 {
    #|      if i == 0 {
    #|        raise Failure::Failure("DEFLATE: rep with no prev")
    #|      }
    #|      let pv = cls[i - 1]
    #|      pv
    #|    } else {
    #|      0
    #|    }
    #|  }
    #|  0
    #|}
    #|
  assert_eq(raise_proven_index_oob(src), 0)
}

///|
/// THE CONTROL: the same index WITHOUT the guard.
///
/// The claim this family makes -- an index that escapes its array -- is
/// still made when nothing excludes it, and the repair must not take it
/// away.
test "the removal: the same index without the guard is still reported" {
  let src =
    #|pub fn read_dyn_header(nl : Int, ndist : Int) -> Int {
    #|  let cls = Array::make(nl + ndist, 0)
    #|  let mut i = 0
    #|  while i < nl + ndist {
    #|    let pv = cls[i - 1]
    #|    pv
    #|  }
    #|  0
    #|}
    #|
  assert_eq(raise_index_oob(src), 1)
}

///|
/// A `return` guard is the same shape, and it was already handled: the code
/// after it is not analysed with the facts the guard excluded.
test "the removal: a return guard leaves the function too" {
  let src =
    #|pub fn read_dyn_header(nl : Int, ndist : Int) -> Int {
    #|  let cls = Array::make(nl + ndist, 0)
    #|  let mut i = 0
    #|  while i < nl + ndist {
    #|    if i == 0 {
    #|      return 0
    #|    }
    #|    let pv = cls[i - 1]
    #|    pv
    #|  }
    #|  0
    #|}
    #|
  assert_eq(raise_proven_index_oob(src), 0)
}
