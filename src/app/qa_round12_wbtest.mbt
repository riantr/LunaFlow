///|
/// ROUND 12: the QA round driven by `moonbit_causalnex`.
///
/// Every suggestion answered here has a CONTROL next to it:
///
///   S1  each finding carries its entry source (`public_entry`, `test_entry`,
///       `standalone_synthesized`); a dynamic witness from a private helper's
///       standalone entry is lowered to undecided, while a public-entry run
///       of the same site keeps `certain`;
///   S2  an observed in-range tainted index is NOT a finding (it is legal),
///       and is not counted as a certain violation;
///   S3  a negative or past-length index into a parameter array is
///       TAINT-INDEX evidence, not an "assumed in bounds" range claim (pinned
///       in `qa_round11_wbtest.mbt` under S3);
///   S4  every L2-EVA claim is a may-claim: unknown verdict, unwitnessed, and
///       the reason code says may vs proven;
///   S5  test-scope findings are excluded from the default findings tables and
///       collected apart; `--include-tests` puts them back;
///   S6  a TAINT-INDEX finding is minimised by default even when undecided,
///       and the minimal input keeps the negative index that triggers it;
///   S7  the CFG pass covers every function by default (`--max-cfg-functions
///       0`) and `cfg_coverage` says so.

///|
test "r12 S1: entry source is tagged and a standalone private witness is lowered" {
  // A private helper that no public function calls: the run can only enter it
  // by synthesizing its parameters, so a witness there is not a witness any
  // public caller can reach.  The verdict drops to unknown and the tag says
  // where it came from.
  let priv_src =
    #|fn helper(a : FixedArray[Byte], i : Int32) -> Byte {
    #|  a[i]
    #|}
    #|
  let rows = unique_findings_exact(
    run_module(r10_mod(priv_src), RunOptions::default()).findings,
  )
  let mut priv_taint = 0
  for f in rows {
    if f.kind == FTaintIndex {
      priv_taint = priv_taint + 1
      assert_eq(f.entry_source_tag(), "standalone_synthesized")
      assert_true(f.verdict == VerdictUnknown)
      assert_eq(f.witnessed(), "no")
      assert_eq(f.reason_code(), "TAINT-INDEX.unwitnessed")
    }
  }
  assert_true(priv_taint >= 1)

  // CONTROL 1: a pub function keeps the certain witness and its tag is
  // public_entry.
  let public =
    #|pub fn at(a : FixedArray[Byte], i : Int32) -> Byte {
    #|  a[i]
    #|}
    #|
  let prows = unique_findings_exact(
    run_module(r10_mod(public), RunOptions::default()).findings,
  )
  let mut pub_taint = 0
  for f in prows {
    if f.kind == FTaintIndex {
      pub_taint = pub_taint + 1
      assert_eq(f.entry_source_tag(), "public_entry")
      assert_true(f.verdict == VerdictCertain)
      assert_eq(f.witnessed(), "yes")
    }
  }
  assert_true(pub_taint >= 1)

  // CONTROL 2: a function in a test file is a test_entry and stays certain.
  let test_src =
    #|fn h(a : FixedArray[Byte], i : Int32) -> Byte {
    #|  a[i]
    #|}
    #|
  let trows = unique_findings_exact(
    run_module(r10_mod_file("t_test.mbt", test_src), RunOptions::default()).findings,
  )
  let mut test_taint = 0
  for f in trows {
    if f.kind == FTaintIndex {
      test_taint = test_taint + 1
      assert_eq(f.entry_source_tag(), "test_entry")
      assert_true(f.verdict == VerdictCertain)
    }
  }
  assert_true(test_taint >= 1)

  // CONTROL 3: the same private helper called from a pub wrapper is reached
  // by a public entry, and the certain copy replaces the standalone one in
  // the deduplicated set.
  let wrapped =
    #|fn helper(a : FixedArray[Byte], i : Int32) -> Byte {
    #|  a[i]
    #|}
    #|
    #|pub fn wrapper(a : FixedArray[Byte], i : Int32) -> Byte {
    #|  helper(a, i)
    #|}
    #|
  let wrows = unique_findings_exact(
    run_module(r10_mod(wrapped), RunOptions::default()).findings,
  )
  let mut helper_certain = 0
  for f in wrows {
    if f.kind == FTaintIndex && f.fn_name == "helper" {
      assert_eq(f.entry_source_tag(), "public_entry")
      assert_true(f.verdict == VerdictCertain)
      helper_certain = helper_certain + 1
    }
  }
  assert_true(helper_certain >= 1)
}

///|
test "r12 S2: an observed in-range tainted index is not a finding" {
  // With 64 trials the candidate walk reaches a non-empty array at index 0;
  // the guard lets the read through, the index is inside the modelled array,
  // and round 12 files no finding at all for a legal access.
  let src =
    #|pub fn safe_at(a : Array[Int32], i : Int32) -> Int32 {
    #|  if i < 0 || i >= a.length() {
    #|    return 0
    #|  }
    #|  a[i]
    #|}
    #|
  let opts : RunOptions = {
    trials: 64,
    max_steps: 2000,
    max_depth: 6,
    max_functions: 0,
    entry_filter: "",
  }
  let rows = unique_findings_exact(run_module(r10_mod(src), opts).findings)
  let mut in_range = 0
  let mut taint = 0
  for f in rows {
    if f.kind == FTaintIndexRange {
      in_range = in_range + 1
    }
    if f.kind == FTaintIndex {
      taint = taint + 1
    }
  }
  assert_eq(in_range, 0)
  assert_eq(taint, 0)
  // CONTROL: without the guard the same read is out of range on the empty
  // array candidate and stays a certain TAINT-INDEX finding.
  let bad =
    #|pub fn bad_at(a : Array[Int32], i : Int32) -> Int32 {
    #|  a[i]
    #|}
    #|
  let brows = unique_findings_exact(run_module(r10_mod(bad), opts).findings)
  let mut bad_taint = 0
  for f in brows {
    if f.kind == FTaintIndex && f.verdict == VerdictCertain {
      bad_taint = bad_taint + 1
      assert_eq(f.reason_code(), "TAINT-INDEX.witnessed")
      assert_true(f.witnessed() == "yes")
    }
  }
  assert_true(bad_taint >= 1)
}

///|
test "r12 S4: every L2-EVA claim is a may-claim, and the reason code says may vs proven" {
  let src =
    #|pub fn bad_div(x : Int32) -> Int32 {
    #|  x / (2 - 2)
    #|}
    #|
    #|pub fn bad_add(x : Int32) -> Int32 {
    #|  x + 2147483647
    #|}
    #|
  let abs = run_abstract(verdict_ast(src), 10, 10000)
  let mut eva_n = 0
  let mut certain_n = 0
  let mut witnessed_n = 0
  for f in abs.findings {
    if f.mode == "L2-EVA" {
      eva_n = eva_n + 1
      if f.verdict == VerdictCertain {
        certain_n = certain_n + 1
      }
      if f.witnessed() != "no" {
        witnessed_n = witnessed_n + 1
      }
    }
  }
  assert_true(eva_n >= 1)
  assert_eq(certain_n, 0)
  assert_eq(witnessed_n, 0)
  // The stable reason codes separate a may-claim from a proven one.
  let may_ov = Finding::undecided(
    FIntOverflow,
    "t.mbt",
    1,
    "f",
    "the result may leave the range of its integer type, and MoonBit wraps it silently",
    "L2-EVA",
    0.7,
    "e",
  )
  assert_eq(may_ov.reason_code(), "INTEGER-OVERFLOW.may-overflow")
  let proven_ov = Finding::undecided(
    FIntOverflow,
    "t.mbt",
    1,
    "f",
    "the result leaves the range of its integer type, and MoonBit wraps it silently",
    "L2-EVA",
    0.95,
    "e",
  )
  assert_eq(proven_ov.reason_code(), "INTEGER-OVERFLOW.proven-overflow")
  let may_div = Finding::undecided(
    FDivZero,
    "t.mbt",
    1,
    "f",
    "the divisor may be zero, and the runtime turns that into a panic",
    "L2-EVA",
    0.7,
    "e",
  )
  assert_eq(may_div.reason_code(), "DIVISION-BY-ZERO.may-zero")
  let proven_div = Finding::undecided(
    FDivZero,
    "t.mbt",
    1,
    "f",
    "the divisor is zero, and the runtime turns that into a panic",
    "L2-EVA",
    0.95,
    "e",
  )
  assert_eq(proven_div.reason_code(), "DIVISION-BY-ZERO.proven-zero")
  let may_oob = Finding::undecided(
    FIndexOob,
    "t.mbt",
    1,
    "f",
    "index may be out of bounds on some inputs",
    "L2-abstract",
    0.6,
    "e",
  )
  assert_eq(may_oob.reason_code(), "INDEX-OOB.may-out-of-bounds")
  let proven_oob = Finding::undecided(
    FIndexOob,
    "t.mbt",
    1,
    "f",
    "abstract interval proves the index is out of bounds",
    "L2-abstract",
    0.95,
    "e",
  )
  assert_eq(proven_oob.reason_code(), "INDEX-OOB.proven-out-of-bounds")
}

///|
test "r12 S5: test-scope findings are excluded from the default tables and collected apart" {
  let proj = Finding::new(
    FTaintIndex,
    "src/a.mbt",
    3,
    "f",
    "m",
    "dynamic",
    0.8,
    "e",
  )
  let testf = Finding::new(
    FTaintIndex,
    "src/a_wbtest.mbt",
    4,
    "g",
    "m",
    "dynamic",
    0.8,
    "e",
  )
  let include_tests = false
  let sink : Array[Finding] = []
  let test_out : Array[Finding] = []
  let md = findings_table([proj, testf], 10, sink, include_tests~, test_out~)
  assert_eq(sink.length(), 1)
  assert_eq(test_out.length(), 1)
  assert_true(sink[0].file == "src/a.mbt")
  assert_true(test_out[0].file == "src/a_wbtest.mbt")
  assert_true(md.contains("src/a.mbt"))
  assert_true(!md.contains("src/a_wbtest.mbt"))
  // CONTROL: `--include-tests` (include_tests = true) puts the test finding
  // back into the table and its sink, leaving nothing in test_out.
  let include_tests = true
  let sink2 : Array[Finding] = []
  let test_out2 : Array[Finding] = []
  let md2 = findings_table(
    [proj, testf],
    10,
    sink2,
    include_tests~,
    test_out=test_out2,
  )
  assert_eq(sink2.length(), 2)
  assert_eq(test_out2.length(), 0)
  assert_true(md2.contains("src/a_wbtest.mbt"))
  // Only a test finding: the default table says how many were excluded and
  // names the flag, instead of looking like a clean module.
  let include_tests = false
  let sink3 : Array[Finding] = []
  let test_out3 : Array[Finding] = []
  let md3 = findings_table(
    [testf],
    10,
    sink3,
    include_tests~,
    test_out=test_out3,
  )
  assert_eq(sink3.length(), 0)
  assert_eq(test_out3.length(), 1)
  assert_true(md3.contains("--include-tests"))
}

///|
test "r12 S6: a TAINT-INDEX finding keeps the negative index that triggers it" {
  let src = "pub fn pick(a : Array[Int32], i : Int32) -> Int32 {\n  a[i]\n}\n"
  let ast = r10_mod(src)
  let opts = RunOptions::default()
  let run = run_module(ast, opts)
  let res = minimize_counterexamples(ast, opts, run.findings, 10, 500)
  assert_eq(res.requested, 1)
  assert_eq(res.budget, 0)
  assert_eq(res.minimised, 1)
  assert_eq(res.without, 0)
  let cx = res.counterexamples[0]
  assert_eq(cx.kind.code(), "TAINT-INDEX")
  assert_eq(cx.args[0], "[]")
  assert_eq(cx.args[1], "-1")
  assert_eq(cx.indices[1], 0)
  assert_eq(cx.tried, 1)
}

///|
test "r12 S6: an undecided TAINT-INDEX entry is attempted, not counted as not minimised" {
  let src = "pub fn pick(a : Array[Int32], i : Int32) -> Int32 {\n  a[i]\n}\n"
  let ast = r10_mod(src)
  let opts = RunOptions::default()
  let earlier = Finding::new(
    FTaintIndexRange,
    "t.mbt",
    1,
    "pick",
    "untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input)",
    "dynamic+symbolic",
    0.6,
    "e",
  )
  let undecided = Finding::undecided(
    FTaintIndex,
    "t.mbt",
    2,
    "pick",
    "tainted value reaches an array index / buffer offset",
    "dynamic+symbolic",
    0.8,
    "e",
  )
  let res = minimize_counterexamples(ast, opts, [earlier, undecided], 10, 500)
  // Both dynamic rows are requested; the TAINT-INDEX-RANGE row is attempted
  // (it is an undecided taint range claim too), and neither is classified
  // not-minimised because of its verdict alone.
  assert_eq(res.requested, 2)
  assert_eq(res.budget, 0)
  assert_eq(res.requested - res.minimised - res.without - res.skipped, 0)
}

///|
test "r12 S7: the CFG coverage line says every function when the universe is covered" {
  assert_true(cfg_coverage(1427, 1427).contains("every function"))
  assert_true(cfg_coverage(600, 1427).contains("the first 600"))
  assert_true(cfg_coverage(600, 1427).contains("827 functions had no CFG"))
}
