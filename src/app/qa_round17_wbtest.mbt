///|
/// ROUND 17: the QA round driven by the WorkBuddy corpus
/// (`moonbit_Semgrep`, `moonbit_Checkmarx`).
///
/// `items.is_empty()` IS `items.length() == 0`: an emptiness test is a
/// length comparison, and the branch that falls through it has length at
/// least one. Before this round the guard was never read as a length fact,
/// so
///
///     if nodes.is_empty() { return [] }
///     let root = nodes[0]
///
/// reported `INDEX-OOB` on an index the guard had already excluded -- the
/// fall-through path still held length `[0, 2147483647]`. The same shape
/// sits in `moonbit_Checkmarx` `cli.mbt` (`if args.is_empty() { return Help }`
/// then `args[0]`).
///
/// The assertions below are PAIRS: the guarded shape is not reported, and
/// the CONTROLS -- an unguarded index, and an index inside the branch where
/// the array IS empty -- still are. A repair that only stopped reporting
/// `is_empty` shapes would silence the second control too.

///|
/// A module holding one parsed file.
fn r17_ast(src : String) -> ModuleAst {
  {
    coord: "r17/local",
    version: "0.0.0",
    root: ".",
    files: [parse_file("a.mbt", src)],
    manifest_deps: [],
    manifest_target: "",
  }
}

///|
/// The out-of-bounds findings the abstract layer produced.
fn r17_index_oob(src : String) -> Array[Finding] {
  let out : Array[Finding] = []
  let l2 = run_abstract(r17_ast(src), 100, 100000)
  for f in l2.findings {
    if f.kind == FIndexOob {
      out.push(f)
    }
  }
  out
}

///|
/// THE EARLY-RETURN SHAPE (moonbit_Semgrep `taint.mbt`):
/// `if nodes.is_empty() { return 0 }` leaves `nodes` with at least one
/// element, and `nodes[0]` is in bounds.
test "r17: an index after an is_empty early return is inside the array" {
  let src =
    #|pub fn root_of(nodes : Array[Int]) -> Int {
    #|  if nodes.is_empty() {
    #|    return 0
    #|  }
    #|  nodes[0]
    #|}
    #|
  assert_eq(r17_index_oob(src).length(), 0)
}

///|
/// THE NEGATED GUARD: `!items.is_empty()` in an `if` condition says the
/// length is not zero in the then-branch.
test "r17: an index inside a !is_empty branch is inside the array" {
  let src =
    #|pub fn first_when_any(items : Array[Int]) -> Int {
    #|  let mut found = 0
    #|  if !items.is_empty() {
    #|    found = items[0]
    #|  }
    #|  found
    #|}
    #|
  assert_eq(r17_index_oob(src).length(), 0)
}

///|
/// THE SHORT-CIRCUIT SHAPE: `!items.is_empty() && items[0] > 0` evaluates
/// the index only when the first conjunct says the array is non-empty.
test "r17: an index under an is_empty short-circuit is inside the array" {
  let src =
    #|pub fn positive_first(items : Array[Int]) -> Int {
    #|  if !items.is_empty() && items[0] > 0 {
    #|    1
    #|  } else {
    #|    0
    #|  }
    #|}
    #|
  assert_eq(r17_index_oob(src).length(), 0)
}

///|
/// THE WHILE-LOOP SHAPE: `while !items.is_empty()` evaluates its body with
/// the length known to be at least one. `pop()` lowers the count, so the
/// loop terminates in the model as it does at runtime.
test "r17: an index inside a !is_empty while loop is inside the array" {
  let src =
    #|pub fn drain(items : Array[Int]) -> Int {
    #|  let mut total = 0
    #|  while !items.is_empty() {
    #|    total = total + items[0]
    #|    let _ = items.pop()
    #|  }
    #|  total
    #|}
    #|
  assert_eq(r17_index_oob(src).length(), 0)
}

///|
/// THE CONTROL: no guard, so the index may be past the end.
test "r17 control: an unguarded index is still reported" {
  let src =
    #|pub fn unguarded(items : Array[Int]) -> Int {
    #|  items[0]
    #|}
    #|
  assert_eq(r17_index_oob(src).length(), 1)
}

///|
/// THE CONTROL: inside the branch where the array IS empty, `items[0]` is
/// out of bounds for every length the branch admits.
test "r17 control: an index in the is_empty branch is still reported" {
  let src =
    #|pub fn empty_branch(items : Array[Int]) -> Int {
    #|  if items.is_empty() {
    #|    items[0]
    #|  } else {
    #|    0
    #|  }
    #|}
    #|
  let found = r17_index_oob(src)
  assert_eq(found.length(), 1)
  assert_eq(found[0].confidence, 0.95)
}

///|
/// THE CONTROL: the `length() == 0` spelling already narrowed the array,
/// and the `is_empty()` spelling must agree with it.
test "r17 control: the length() == 0 spelling still narrows the array" {
  let src =
    #|pub fn length_zero(xs : Array[Int]) -> Int {
    #|  if xs.length() == 0 {
    #|    return 0
    #|  }
    #|  xs[0]
    #|}
    #|
  assert_eq(r17_index_oob(src).length(), 0)
}

///|
/// THE CONTROL: a literal array whose length is KNOWN to be two cannot be
/// empty, so a guard that says `is_empty()` is contradictory and must not
/// WIDEN the length from [2, 2] to 0.  The branch is unreachable in reality,
/// and the array inside it is still the literal: no finding.
test "r17 control: a non-empty literal under is_empty stays non-empty" {
  let src =
    #|pub fn literal_nonempty() -> Int {
    #|  let items = [1, 2]
    #|  if items.is_empty() {
    #|    items[0]
    #|  } else {
    #|    0
    #|  }
    #|}
    #|
  assert_eq(r17_index_oob(src).length(), 0)
}

///|
/// THE CONTROL: a literal EMPTY array under `is_empty()` really is empty,
/// and indexing it is out of bounds for every length the branch admits.
test "r17 control: an empty literal under is_empty is reported" {
  let src =
    #|pub fn literal_empty() -> Int {
    #|  let items : Array[Int] = []
    #|  if items.is_empty() {
    #|    items[0]
    #|  } else {
    #|    0
    #|  }
    #|}
    #|
  let found = r17_index_oob(src)
  assert_eq(found.length(), 1)
  assert_eq(found[0].confidence, 0.95)
}
