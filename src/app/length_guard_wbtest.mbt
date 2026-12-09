///|
/// THE LENGTH GUARD, AND THE INDEX THAT CAME FROM IT.
///
/// A `.length()` guard does not bound the index it guards -- not in the
/// interval domain, which cannot hold the relation between an index and a
/// length, and not in the layer that files the claim: it compares the
/// index's upper bound with the length's lower bound, two INDEPENDENT
/// numbers, and says the index may be past the end.
///
/// The relation is the other way round.  The index's value came FROM the
/// length -- `count = xs.length() - 1`, `for i in 0..<count` -- and then the
/// index is at most `len(xs) - 2`, which is inside the array whatever the
/// length is.  The relation carries a MARGIN for that: how far below the
/// length the value is at most.
///
/// MEASURED (2026-12-09): the corpus the round measured carries 209
/// `INDEX-OOB` claims, and this shape is a whole family of them: the claim
/// fires on an index the code had already excluded.
///
/// The assertions below are PAIRS, and that is the point: the safe shape is
/// not reported, and the CONTROL -- an index that really is past the end --
/// still is.  A repair that silenced the family would silence the control
/// too, and the control is what says so.

///|
/// A module built from parsed files.
fn guard_ast(src : String) -> ModuleAst {
  {
    coord: "guard/local",
    version: "0.0.0",
    root: ".",
    files: [parse_file("a.mbt", src)],
    manifest_deps: [],
    manifest_target: "",
  }
}

///|
/// The out-of-bounds findings the abstract layer produced.
fn guard_index_oob(src : String) -> Array[Finding] {
  let out : Array[Finding] = []
  let l2 = run_abstract(guard_ast(src), 100, 100000)
  for f in l2.findings {
    if f.kind == FIndexOob {
      out.push(f)
    }
  }
  out
}

///|
/// THE SAFE SHAPE: the index comes from the length.
///
/// `count` holds `xs.length() - 1`, and the loop runs to `count`, so every
/// index is at most `len(xs) - 2`: inside the array, whatever the length is.
test "length guard: an index that comes from the length is inside the array" {
  let src =
    #|pub fn derived(xs : Array[Int]) -> Int {
    #|  let count = xs.length() - 1
    #|  let mut total = 0
    #|  for i in 0..<count {
    #|    total = total + xs[i]
    #|  }
    #|  total
    #|}
    #|
  assert_eq(guard_index_oob(src).length(), 0)
}

///|
/// THE CONTROL: the index is AT the length.
///
/// `xs[xs.length()]` is one past the last element, always.  The family is
/// not dead, and this is what says so.
test "length guard: an index at the length is still reported" {
  let src =
    #|pub fn control(xs : Array[Int]) -> Int {
    #|  xs[xs.length()]
    #|}
    #|
  assert_eq(guard_index_oob(src).length(), 1)
}

///|
/// THE SHIFTED INDEX: `i + 1` under a guard that says `i + 1 < xs.length()`.
///
/// The guard names the SHIFTED index, not the counter, so the relation has
/// to survive the shift: the counter is two below the length, and the
/// shifted index is one below it.
test "length guard: a shifted index under its own guard is inside the array" {
  let src =
    #|pub fn shifted(xs : Array[Int]) -> Int {
    #|  let mut total = 0
    #|  for i in 0..<xs.length() {
    #|    if i + 1 < xs.length() {
    #|      total = total + xs[i + 1]
    #|    }
    #|  }
    #|  total
    #|}
    #|
  assert_eq(guard_index_oob(src).length(), 0)
}

///|
/// THE UNRELATED LENGTH: the loop's bound is not the length of the array.
///
/// `hist` is indexed by a counter that runs to `n`, and `n` says nothing
/// about `hist`'s length -- so the claim is TRUE, and the repair must not
/// take it back.
test "length guard: an index bounded by another array's length is still reported" {
  let src =
    #|pub fn unrelated(hist : Array[Int], n : Int) -> Int {
    #|  let mut total = 0
    #|  for i in 0..<n {
    #|    total = total + hist[i]
    #|  }
    #|  total
    #|}
    #|
  assert_eq(guard_index_oob(src).length(), 1)
}

///|
/// THE GUARDED EMPTY ARRAY: the length is known to be at least one, and the
/// index is derived from it.
///
/// `xs.length() == 0` returns early, so the array holds at least one
/// element, and the derived index is inside it.
test "length guard: a derived index under an empty guard is inside the array" {
  let src =
    #|pub fn guarded(xs : Array[Int]) -> Int {
    #|  if xs.length() == 0 {
    #|    return 0
    #|  }
    #|  let last = xs.length() - 1
    #|  let mut total = 0
    #|  for i in 0..<last {
    #|    total = total + xs[i]
    #|  }
    #|  total
    #|}
    #|
  assert_eq(guard_index_oob(src).length(), 0)
}
