///|
/// THE COUNT THAT GOES DOWN, AND THE LOOP THAT ENDS WITH IT.
///
/// The abstract layer models the length of an array as an INTERVAL.  It grew
/// that interval by one when the array was pushed to, and it did not SHRINK
/// it when an element was taken out -- so a loop that emptied its own stack
/// never emptied it in the abstract state, the condition `stack.length() > 0`
/// held for the whole abstract input set, and the loop was reported
/// INFINITE-LOOP.  The loop always ends.
///
/// MEASURED (2026-12-12) on `riantr/moonbit_dowhy@0.0.118`: the family holds
/// six findings, and FIVE of them are this one shape -- a `while` whose
/// condition reads the length of an array and whose body pops that array.
/// Every one of the five was false.
///
/// The assertions below are PAIRS, and that is the point: the SAFE shape is
/// not reported, and the CONTROL -- a loop that really does not end -- still
/// is.  A repair that silenced the family would silence the control too, and
/// the control is what says so.

///|
/// A module built from parsed files.
fn pop_ast(src : String) -> ModuleAst {
  {
    coord: "pop/local",
    version: "0.0.0",
    root: ".",
    files: [parse_file("a.mbt", src)],
    manifest_deps: [],
    manifest_target: "",
  }
}

///|
/// The INFINITE-LOOP claims the abstract layer made.
fn pop_infinite(src : String) -> Int32 {
  let mut n = 0
  let l2 = run_abstract(pop_ast(src), 100, 100000)
  for f in l2.findings {
    if f.kind == FInfinite {
      n = n + 1
    }
  }
  n
}

///|
/// THE SAFE SHAPE: the loop empties its own stack.
///
/// `pop` takes the LAST element out, so the count goes down by one on every
/// turn, and the condition is false before the array is empty.
test "the removal: a loop that empties its own stack is not infinite" {
  let src =
    #|pub fn safe(node : String) -> Int {
    #|  let stack : Array[String] = [node]
    #|  let mut count = 0
    #|  while stack.length() > 0 {
    #|    let current = stack[stack.length() - 1]
    #|    let _ = stack.pop()
    #|    count = count + 1
    #|  }
    #|  count
    #|}
    #|
  assert_eq(pop_infinite(src), 0)
}

///|
/// THE CONTROL: the SAME loop, without the removal.
///
/// Nothing takes an element out of the array, so the count never goes down
/// and the condition holds for the whole abstract input set.  The family is
/// not dead, and this is what says so.
test "the removal: a loop that takes nothing out is still infinite" {
  let src =
    #|pub fn control(node : String) -> Int {
    #|  let stack : Array[String] = [node]
    #|  let mut count = 0
    #|  while stack.length() > 0 {
    #|    let current = stack[0]
    #|    count = count + 1
    #|  }
    #|  count
    #|}
    #|
  assert_eq(pop_infinite(src), 1)
}

///|
/// THE CONTROL WITHOUT AN ARRAY: the loop that never ends at all.
///
/// The count is not what decides this one, and the finding must survive the
/// repair: a repair that silenced the family would silence this too.
test "the removal: a loop that never ends is still infinite" {
  let src =
    #|pub fn endless() -> Int {
    #|  let mut n = 0
    #|  while true {
    #|    n = n + 1
    #|  }
    #|  n
    #|}
    #|
  assert_eq(pop_infinite(src), 1)
}

///|
/// A METHOD THAT RETURNS A NEW COLLECTION DOES NOT SHRINK THE RECEIVER.
///
/// `copy` hands back a new array and leaves the one it was called on alone, so
/// the count of the receiver does not go down and the loop does not end.  The
/// removals that shrink the receiver and the methods that do not are two
/// different families, and the model has to tell them apart.
test "the removal: a method that returns a new collection does not shrink the receiver" {
  let src =
    #|pub fn copied(node : String) -> Int {
    #|  let stack : Array[String] = [node]
    #|  let mut count = 0
    #|  while stack.length() > 0 {
    #|    let _ = stack.copy()
    #|    count = count + 1
    #|  }
    #|  count
    #|}
    #|
  assert_eq(pop_infinite(src), 1)
}

///|
/// `clear` empties the array, so the count goes to ZERO and the loop ends.
test "the removal: a loop that clears its own stack is not infinite" {
  let src =
    #|pub fn cleared(node : String) -> Int {
    #|  let stack : Array[String] = [node]
    #|  let mut count = 0
    #|  while stack.length() > 0 {
    #|    let _ = stack.clear()
    #|    count = count + 1
    #|  }
    #|  count
    #|}
    #|
  assert_eq(pop_infinite(src), 0)
}

///|
/// `remove` takes ONE element out -- and the element may not be there, so the
/// count goes down by AT MOST one.  The count still goes down, so the loop
/// ends, and the loop is not reported.
test "the removal: a loop that removes from its own stack is not infinite" {
  let src =
    #|pub fn removed(node : String) -> Int {
    #|  let stack : Array[String] = [node]
    #|  let mut count = 0
    #|  while stack.length() > 0 {
    #|    let _ = stack.remove(node)
    #|    count = count + 1
    #|  }
    #|  count
    #|}
    #|
  assert_eq(pop_infinite(src), 0)
}

///|
/// `truncate(n)` sets the count to `min(old, n)`, so the count of the call is
/// read off the call itself.  `truncate(0)` empties the array, so the loop
/// ends.
test "the removal: a loop that truncates its own stack is not infinite" {
  let src =
    #|pub fn truncated(node : String) -> Int {
    #|  let stack : Array[String] = [node]
    #|  let mut count = 0
    #|  while stack.length() > 0 {
    #|    let _ = stack.truncate(0)
    #|    count = count + 1
    #|  }
    #|  count
    #|}
    #|
  assert_eq(pop_infinite(src), 0)
}

///|
/// THE COUNT OF A `truncate` THAT IS NOT A CONSTANT.
///
/// The count the model cannot read is a count it cannot state, and the array
/// may be EMPTIED by it -- `truncate(0)` empties it -- so the count's lower
/// bound goes to ZERO.  The loop may end, and the loop is not reported.
test "the removal: a loop that truncates its own stack by an unknown count is not infinite" {
  let src =
    #|pub fn truncated_by_param(node : String, n : Int) -> Int {
    #|  let stack : Array[String] = [node]
    #|  let mut count = 0
    #|  while stack.length() > 0 {
    #|    let _ = stack.truncate(n)
    #|    count = count + 1
    #|  }
    #|  count
    #|}
    #|
  assert_eq(pop_infinite(src), 0)
}
