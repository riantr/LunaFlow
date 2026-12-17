///|
/// ROUND 10: the QA round driven by `moonbit_causalnex`.
///
/// Every rule below answers a claim measured on `moonbit_causalnex`
/// (2026-12-15). Each has a CONTROL, because a repair that silenced the
/// family would satisfy the first half and prove nothing:
///
///   S1  a `for x in xs` whose collection is not modelled is a GAP event and
///       a skipped body, and a `while` that reaches the iteration cap with a
///       skipped body is an UNDECIDED claim -- while a loop whose body is
///       fully modelled stays a certain finding;
///   S2  an L2 may-claim (`may reach an array index`, `may control an
///       allocation size`, `may reach abort/panic`, `assertion may fail`,
///       `allocation size may be negative`) carries the UNDECIDED verdict;
///   S3  a divisor that is a factor of a loop's bound is not zero inside the
///       body -- and a divisor that is not stays reported, and reassigning
///       the factor drops the fact;
///   S4  the assertion vocabulary in a `*_test.mbt` / `*_wbtest.mbt` file is
///       not a finding -- the same source outside a test file still reports;
///   S6  the counterexample partition counts rows, and undecided or budget
///       findings are counted apart instead of being minimised.

///|
/// A module built from one parsed source file.
fn r10_mod(text : String) -> ModuleAst {
  r10_mod_file("t.mbt", text)
}

///|
fn r10_mod_file(file : String, text : String) -> ModuleAst {
  {
    coord: "r10/local",
    version: "0.0.0",
    root: ".",
    files: [parse_file(file, text)],
    manifest_deps: [],
    manifest_target: "",
  }
}

///|
test "r10 S1: an unmodelled for-in is a gap, and the loop cap is undecided" {
  let src =
    #|pub fn spin_on_unknown(n : Int32) -> Int32 {
    #|  let count = unknown_zeros(n)
    #|  let mut max_seen = 0
    #|  while true {
    #|    for c in count {
    #|      if c > max_seen {
    #|        max_seen = c
    #|      }
    #|    }
    #|    if max_seen >= 5 {
    #|      break
    #|    }
    #|  }
    #|  max_seen
    #|}
    #|
  let run = run_module(r10_mod(src), RunOptions::default())
  let mut gaps = 0
  for ev in run.events {
    if ev.kind == EvUnsupported && ev.name == "for-in" {
      gaps = gaps + 1
    }
  }
  assert_true(gaps > 0)
  // The function has a parameter, so the module run tried it on several
  // synthesized inputs and each trial filed the same row: deduplicate the way
  // the findings sidecar does.
  let rows = unique_findings_exact(run.findings)
  let mut infinite = 0
  let mut undecided = 0
  for f in rows {
    if f.kind == FInfinite {
      infinite = infinite + 1
      if f.verdict == VerdictUnknown {
        undecided = undecided + 1
      }
    }
  }
  assert_eq(infinite, 1)
  assert_eq(undecided, 1)
}

///|
test "r10 S1: a loop whose body is fully modelled stays a certain finding" {
  let src =
    #|pub fn spin() -> Int32 {
    #|  let mut n = 0
    #|  while true {
    #|    n = n + 1
    #|  }
    #|  n
    #|}
    #|
  let run = run_module(r10_mod(src), RunOptions::default())
  let mut certain = 0
  for f in run.findings {
    if f.kind == FInfinite && f.verdict == VerdictCertain {
      certain = certain + 1
    }
  }
  assert_eq(certain, 1)
}

///|
test "r10 S2: an L2 may-claim about a tainted index is undecided" {
  let src =
    #|pub fn read_at(values : Array[Int32], index : Int32) -> Int32 {
    #|  values[index]
    #|}
    #|
  let l2 = run_abstract(r10_mod(src), 100, 100000)
  let mut taint = 0
  let mut undecided = 0
  for f in l2.findings {
    if f.kind == FTaintIndex {
      taint = taint + 1
      if f.verdict == VerdictUnknown {
        undecided = undecided + 1
      }
    }
  }
  assert_eq(taint, 1)
  assert_eq(undecided, 1)
}

///|
test "r10 S3: a divisor that is a factor of the loop bound is not zero" {
  let src =
    #|pub fn lag_sum(num_nodes : Int32, p : Int32) -> Int32 {
    #|  let n_rows = p * num_nodes
    #|  let mut total = 0
    #|  for i in 0..<n_rows {
    #|    total = total + i / num_nodes
    #|  }
    #|  total
    #|}
    #|
  let l2 = run_abstract(r10_mod(src), 100, 100000)
  let mut divzero = 0
  for f in l2.findings {
    if f.kind == FDivZero {
      divzero = divzero + 1
    }
  }
  assert_eq(divzero, 0)
}

///|
test "r10 S3: a C-style for loop whose bound is d * d keeps d non-zero" {
  let src =
    #|pub fn lasso_sum(d : Int32) -> Int32 {
    #|  let d2 = d * d
    #|  let mut total = 0
    #|  for i = 0; i < d2; i = i + 1 {
    #|    total = total + i / d
    #|  }
    #|  total
    #|}
    #|
  let l2 = run_abstract(r10_mod(src), 100, 100000)
  let mut divzero = 0
  for f in l2.findings {
    if f.kind == FDivZero {
      divzero = divzero + 1
    }
  }
  assert_eq(divzero, 0)
}

///|
test "r10 S3: a divisor that does not divide the loop bound is still reported" {
  let src =
    #|pub fn avg_sum(n : Int32, d : Int32) -> Int32 {
    #|  let mut total = 0
    #|  for i in 0..<n {
    #|    total = total + i / d
    #|  }
    #|  total
    #|}
    #|
  let l2 = run_abstract(r10_mod(src), 100, 100000)
  let mut divzero = 0
  for f in l2.findings {
    if f.kind == FDivZero {
      divzero = divzero + 1
    }
  }
  assert_true(divzero >= 1)
}

///|
test "r10 S3: reassigning the factor drops the non-zero fact" {
  let src =
    #|pub fn rebound(p : Int32, num_nodes : Int32) -> Int32 {
    #|  let n_rows = p * num_nodes
    #|  let mut total = 0
    #|  for i in 0..<n_rows {
    #|    num_nodes = num_nodes + 1
    #|    total = total + i / num_nodes
    #|  }
    #|  total
    #|}
    #|
  let l2 = run_abstract(r10_mod(src), 100, 100000)
  let mut divzero = 0
  for f in l2.findings {
    if f.kind == FDivZero {
      divzero = divzero + 1
    }
  }
  assert_true(divzero >= 1)
}

///|
test "r10 S4: the test-file classification follows the toolchain suffix" {
  assert_true(is_test_helper_file("src/x/foo_test.mbt"))
  assert_true(is_test_helper_file("src/x/foo_wbtest.mbt"))
  assert_true(!is_test_helper_file("src/x/foo.mbt"))
  assert_true(!is_test_helper_file("src/x/test_foo.mbt"))
}

///|
test "r10 S4: assertion helpers in a test file are not findings, outside one they are" {
  let src =
    #|pub fn assert_close(actual : Int32, expected : Int32) -> Unit {
    #|  if actual != expected {
    #|    abort(actual.to_string())
    #|  }
    #|}
    #|pub fn check_positive(actual : Int32) -> Unit {
    #|  require actual > 0
    #|}
    #|
  let helper_findings = fn(file : String) -> Int32 {
    let l2 = run_abstract(r10_mod_file(file, src), 100, 100000)
    let mut n = 0
    for f in l2.findings {
      if f.kind == FUnsupported ||
        (
          f.kind == FRangeViolation &&
          f.message == "assertion may fail on some inputs"
        ) {
        n = n + 1
      }
    }
    n
  }
  assert_eq(helper_findings("helper_test.mbt"), 0)
  assert_true(helper_findings("helper.mbt") >= 1)
}

///|
test "r10 S6: undecided and budget findings are counted apart, not minimised" {
  let ast = r10_mod("pub fn f(x : Int32) -> Int32 {\n  x + 1\n}\n")
  let budget = Finding::undecided(
    FBudget,
    "t.mbt",
    1,
    "f",
    "budget",
    "dynamic",
    0.6,
    "e",
  )
  let undec = Finding::undecided(
    FInfinite,
    "t.mbt",
    2,
    "f",
    "loop reached the iteration cap, but part of its body was not modelled so it may terminate",
    "dynamic",
    0.7,
    "iterations=64; unmodelled loop body skipped",
  )
  let l2 = Finding::new(
    FRangeViolation,
    "t.mbt",
    3,
    "f",
    "an L2 claim",
    "L2-abstract",
    0.6,
    "e",
  )
  let res = minimize_counterexamples(
    ast,
    RunOptions::default(),
    [budget, undec, l2],
    10,
    1000,
  )
  // ROUND 12 S6: BUDGET-EXCEEDED is counted apart from `requested`.
  assert_eq(res.requested, 1)
  assert_eq(res.budget, 1)
  assert_eq(res.not_input, 1)
  assert_eq(res.minimised, 0)
  assert_eq(res.without, 0)
  assert_eq(res.skipped, 0)
  assert_eq(res.tried, 0)
  assert_eq(res.requested - res.minimised - res.without - res.skipped, 1)
  assert_eq(res.requested + res.budget + res.not_input, 3)
}

///|
test "r10 S6: two messages at one site are two rows of the partition" {
  let ast = r10_mod("pub fn f(x : Int32) -> Int32 {\n  x + 1\n}\n")
  let a = Finding::new(
    FRangeViolation,
    "t.mbt",
    1,
    "f",
    "message a",
    "L2-abstract",
    0.6,
    "e",
  )
  let b = Finding::new(
    FRangeViolation,
    "t.mbt",
    1,
    "f",
    "message b",
    "L2-abstract",
    0.6,
    "e",
  )
  let res = minimize_counterexamples(
    ast,
    RunOptions::default(),
    [a, b],
    10,
    1000,
  )
  assert_eq(res.not_input, 2)
  assert_eq(res.requested, 0)
}

///|
/// `gp_index`: `if n == 0 { return }` narrows the length alias `n`, and the
/// lower bound propagates to `x`, so `x[0]` after the early return is not an
/// out-of-bounds claim. The unguarded control still reports.
test "r10 S2: an early return on a length alias bounds the array" {
  let guarded =
    #|pub fn first(x : Array[Int32]) -> Int32 {
    #|  let n = x.length()
    #|  if n == 0 {
    #|    return 0
    #|  }
    #|  x[0]
    #|}
    #|
  let bad =
    #|pub fn first(x : Array[Int32]) -> Int32 {
    #|  x[0]
    #|}
    #|
  let mut guarded_oob = 0
  for f in run_abstract(r10_mod(guarded), 100, 100000).findings {
    if f.kind == FIndexOob {
      guarded_oob = guarded_oob + 1
    }
  }
  let mut bad_oob = 0
  for f in run_abstract(r10_mod(bad), 100, 100000).findings {
    if f.kind == FIndexOob {
      bad_oob = bad_oob + 1
    }
  }
  assert_eq(guarded_oob, 0)
  assert_true(bad_oob > 0)
}

///|
/// `array_split`: a private callee whose every call site passes a positive
/// divisor is re-analysed on the call-site premise, so `data / k` is not a
/// division by zero; the same callee with a full-range caller keeps it.
test "r10 S2: a private callee narrows to its call-site premise" {
  let narrowed =
    #|fn divide(data : Int32, k : Int32) -> Int32 {
    #|  data / k
    #|}
    #|pub fn caller(n : Int32) -> Int32 {
    #|  if n <= 0 {
    #|    return 0
    #|  }
    #|  let k = n / n + 1
    #|  divide(32, k)
    #|}
    #|
  let open =
    #|fn divide(data : Int32, k : Int32) -> Int32 {
    #|  data / k
    #|}
    #|pub fn caller(n : Int32) -> Int32 {
    #|  divide(32, n)
    #|}
    #|
  let mut narrowed_div = 0
  for f in run_abstract(r10_mod(narrowed), 100, 100000).findings {
    if f.kind == FDivZero {
      narrowed_div = narrowed_div + 1
    }
  }
  let mut open_div = 0
  for f in run_abstract(r10_mod(open), 100, 100000).findings {
    if f.kind == FDivZero {
      open_div = open_div + 1
    }
  }
  assert_eq(narrowed_div, 0)
  assert_true(open_div > 0)
}

///|
/// `select_columns`: a nested array parameter is synthesised as arrays of
/// arrays, so the guarded read inside `if ix >= 0 && ix < row.length()`
/// observes the index inside the row and is not an undecided TAINT-INDEX
/// error. The unguarded control still reports.
test "r10 S3: a guard on row.length() observes the read inside" {
  let guarded =
    #|pub fn pick(data : Array[Array[Double]], indices : Array[Int]) -> Array[Double] {
    #|  let out : Array[Double] = []
    #|  for row in data {
    #|    for ix in indices {
    #|      if ix >= 0 && ix < row.length() {
    #|        out.push(row[ix])
    #|      }
    #|    }
    #|  }
    #|  out
    #|}
    #|
  let bad =
    #|pub fn pick(data : Array[Array[Double]], indices : Array[Int]) -> Array[Double] {
    #|  let out : Array[Double] = []
    #|  for row in data {
    #|    for ix in indices {
    #|      out.push(row[ix])
    #|    }
    #|  }
    #|  out
    #|}
    #|
  let mut guarded_err = 0
  for f in run_module(r10_mod(guarded), RunOptions::default()).findings {
    if f.kind == FTaintIndex {
      guarded_err = guarded_err + 1
    }
  }
  let mut bad_err = 0
  for f in run_module(r10_mod(bad), RunOptions::default()).findings {
    if f.kind == FTaintIndex {
      bad_err = bad_err + 1
    }
  }
  assert_eq(guarded_err, 0)
  assert_true(bad_err > 0)
}
