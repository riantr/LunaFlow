///|
/// THE GUARD THAT ENDS THE PROGRAM, AND THE DIVISION THAT FOLLOWS IT.
///
/// A guard that ends the program -- `abort`, `panic` or `fail` -- says the
/// value it checks is out of the domain the code after it works with.  The
/// abstract layer used to read such a branch as a branch that FALLS THROUGH,
/// so the join of that branch and the branch that continues threw the
/// narrowing of the guard away -- and the division that the guard had
/// excluded was reported as a division by zero.
///
/// MEASURED (2026-12-12) on `riantr/moonbit_dowhy@0.0.118`: the division and
/// the modulo after
///
///     if n_splits <= 0 {
///       abort("the number of the splits has to be positive")
///     }
///
/// were reported as DIVISION-BY-ZERO -- `src/gcm/divergence.mbt:574` and
/// `:575` -- and both of them were false.
///
/// The rule is NOT the one of a branch that RETURNS, and the difference is
/// the point:
///
///  * a branch that RETURNS leaves the function, so the code after the `if`
///    is unreachable and the state there is the ELSE branch's state;
///  * a branch that ABORTS ends the PROGRAM, and the code after the `if` is
///    reached from the branch that continues -- so the state there is that
///    branch's state, refined by the condition.  The bindings made before the
///    guard are still known, which is what `bool_literal_wbtest.mbt` pins.
///
/// The assertions below are PAIRS, and that is the point: the safe shape is
/// not reported, and the CONTROLS -- a division with no guard, and a division
/// whose guard does NOT exclude zero -- still are.  A repair that silenced
/// the family would silence the controls too, and the controls are what say
/// so.

///|
/// A module built from parsed files.
fn abort_guard_ast(src : String) -> ModuleAst {
  {
    coord: "abort/local",
    version: "0.0.0",
    root: ".",
    files: [parse_file("a.mbt", src)],
    manifest_deps: [],
    manifest_target: "",
  }
}

///|
/// The DIVISION-BY-ZERO claims the abstract layer made.
fn abort_guard_divzero(src : String) -> Int32 {
  let mut n = 0
  let l2 = run_abstract(abort_guard_ast(src), 100, 100000)
  for f in l2.findings {
    if f.kind == FDivZero {
      n = n + 1
    }
  }
  n
}

///|
/// THE SAFE SHAPE: the guard ends the program, so the divisor is positive.
///
/// The guard says the divisor is not positive, so the division that follows
/// it cannot divide by zero.
test "abort guard: a divisor the aborting guard excludes is not a division by zero" {
  let src =
    #|pub fn kfold_splits(n : Int32, n_splits : Int32) -> Int32 {
    #|  if n_splits <= 0 {
    #|    abort("the number of the splits has to be positive")
    #|  }
    #|  let fold_size = n / n_splits
    #|  let remainder = n % n_splits
    #|  fold_size + remainder
    #|}
    #|
  assert_eq(abort_guard_divzero(src), 0)
}

///|
/// THE CONTROL: the SAME division without the guard is still reported.
///
/// The family is not dead, and this is what says so: a repair that silenced
/// every division would silence this one too.
test "abort guard: a divisor without the guard is still a division by zero" {
  let src =
    #|pub fn plain(n : Int32, n_splits : Int32) -> Int32 {
    #|  n / n_splits
    #|}
    #|
  assert_eq(abort_guard_divzero(src), 1)
}

///|
/// THE CONTROL WITH THE SAME SHAPE: the guard ends the program, but it does
/// NOT exclude zero -- `n_splits` may still be zero after it.
///
/// This is the arm that says the fix reads the GUARD and not the abort: a
/// repair that silenced every division after an aborting guard would silence
/// this one too.
test "abort guard: an aborting guard that does not exclude zero still reports the division" {
  let src =
    #|pub fn wrong_guard(n : Int32, n_splits : Int32) -> Int32 {
    #|  if n_splits < 0 {
    #|    abort("the number of the splits has to be positive")
    #|  }
    #|  n / n_splits
    #|}
    #|
  assert_eq(abort_guard_divzero(src), 1)
}

///|
/// THE OTHER TWO NAMES: `panic` and `fail` end the program as well.
///
/// The interpreter records all three as a sink, and the fix reads the same
/// three.
test "abort guard: a panic that excludes the divisor is not a division by zero" {
  let src =
    #|pub fn panicking(n : Int32, n_splits : Int32) -> Int32 {
    #|  if n_splits <= 0 {
    #|    panic("the number of the splits has to be positive")
    #|  }
    #|  n / n_splits
    #|}
    #|
  assert_eq(abort_guard_divzero(src), 0)
}

///|
test "abort guard: a failure that excludes the divisor is not a division by zero" {
  let src =
    #|pub fn failing(n : Int32, n_splits : Int32) -> Int32 {
    #|  if n_splits <= 0 {
    #|    fail("the number of the splits has to be positive")
    #|  }
    #|  n / n_splits
    #|}
    #|
  assert_eq(abort_guard_divzero(src), 0)
}

///|
/// THE BINDINGS SURVIVE THE GUARD.
///
/// The state that reaches the code after an aborting guard is the state of
/// the branch that continues, so the array that was made before the guard is
/// still known -- and the index that may be out of bounds is still reported.
/// This is the shape `bool_literal_wbtest.mbt` pins, and it is here because
/// the repair above touches the same rule.
test "abort guard: the bindings before an aborting guard are still known after it" {
  let src =
    #|pub fn after_guard(limit : Int32) -> Int32 {
    #|  let acc : Array[Int32] = Array::make(limit, 0)
    #|  let mut succeeded = false
    #|  if !succeeded {
    #|    abort("never")
    #|  }
    #|  let mut total = 0
    #|  for i = 0; i < limit; i = i + 1 {
    #|    total = total + acc[i]
    #|  }
    #|  total
    #|}
    #|
  let mut n = 0
  let l2 = run_abstract(abort_guard_ast(src), 100, 100000)
  for f in l2.findings {
    if f.kind == FIndexOob {
      n = n + 1
    }
  }
  assert_eq(n, 1)
}
