///|
/// ROUND 11: the QA round driven by `moonbit_openssl`.
///
/// Every suggestion answered here has a CONTROL next to it, because a repair
/// that only silences a family proves nothing:
///
///   S1  a compiler intrinsic or runtime helper is not a C address-space
///       symbol, and a real C extern still reports;
///   S2  an unconstrained index into a caller-supplied (parameter) array is a
///       modelled assumption (undecided), while a computed local array keeps
///       the certain taint finding;
///   S3  `raise` terminates the dynamic path: no allocation witness is emitted
///       past a guard, and the abstract layer refines the length;
///   S4  a non-deterministic primitive returns a fresh value per call, so the
///       `while octet == 0` loop terminates instead of reporting a budget;
///   S5  `% 256U`, `& 31U` and `<< 1U` bound the index interval, and a raw
///       byte index into the table still reports;
///   S6  `certain` is true only when something was witnessed; a hedged FFI
///       message is undecided and carries its assumption separately;
///   S7  the four TAINT-ALLOC wordings are four stable reason codes;
///   S8  a test file is its own scope in the tables and the summary, and the
///       budget-undecided functions are reported as a coverage row;
///   S9  the cluster table groups by rule, reason, message shape and evidence
///       shape, and lists dependency findings apart;
///   S10 the run is deterministic: the same module produces the same rows.

///|
fn r11_ffi_model(src : String) -> FfiModel {
  analyze_ffi({
    coord: "r11/local",
    version: "0.0.0",
    root: ".",
    files: [parse_file("c.mbt", src)],
    manifest_deps: [],
    manifest_target: "native",
  })
}

///|
fn r11_ffi_count(src : String, kind : FindingKind) -> Int32 {
  let m = r11_ffi_model(src)
  let mut n = 0
  for f in m.findings {
    if f.kind == kind {
      n = n + 1
    }
  }
  n
}

///|
fn r11_alloc_reason(msg : String) -> String {
  Finding::undecided(FTaintAlloc, "t.mbt", 1, "f", msg, "L2-abstract", 0.6, "e").reason_code()
}

///|
test "r11 S1: compiler intrinsics and runtime helpers are not C symbols" {
  assert_true(ffi_is_compiler_intrinsic("%fixedarray.make"))
  assert_true(ffi_is_compiler_intrinsic("%fixedarray.make_uninit"))
  assert_true(ffi_is_compiler_intrinsic("%identity"))
  assert_true(ffi_is_compiler_intrinsic("moonbit_rt_init_ip_addr"))
  assert_true(!ffi_is_compiler_intrinsic("poke"))
  let src =
    #|pub fn FixedArray::make_uninit(len : Int32) -> FixedArray[Int32] = "%fixedarray.make_uninit"
    #|
    #|pub fn moonbit_rt_init_ip_addr(n : Int32) -> Int32 = "moonbit_rt_init_ip_addr"
    #|
    #|pub fn f(base : Int32) -> Unit {
    #|  FixedArray::make_uninit(0)
    #|  FixedArray::make_uninit(base)
    #|  moonbit_rt_init_ip_addr(0)
    #|  moonbit_rt_init_ip_addr(base)
    #|}
  inspect(r11_ffi_count(src, FFfiAddressUnknown), content="0")
  inspect(r11_ffi_count(src, FFfiAddressConflict), content="0")
  // The C boundary itself still answers.
  let c_src =
    #|extern "C" fn poke(base : UInt64, value : UInt32) -> Unit = "poke"
    #|
    #|pub fn f(base : UInt64) -> Unit {
    #|  poke(1073741824, 7)
    #|  poke(base, 7)
    #|}
  inspect(r11_ffi_count(c_src, FFfiAddressUnknown), content="1")
}

///|
test "r12 S3: a negative or past-length parameter index is TAINT-INDEX evidence, not an assumption" {
  // ROUND 12 S3 supersedes round 11's parameter-array assumption: when the
  // synthesized index is negative (the first Int candidate is -1) or past
  // the modelled array length, that is out-of-range evidence and the finding
  // is TAINT-INDEX.  "index assumed in bounds" must not hide it.
  let param =
    #|pub fn at(a : FixedArray[Byte], i : Int32) -> Byte {
    #|  a[i]
    #|}
    #|
  let run = run_module(r10_mod(param), RunOptions::default())
  let rows = unique_findings_exact(run.findings)
  let mut assumed = 0
  let mut taint = 0
  let mut range = 0
  for f in rows {
    if f.kind == FTaintIndexRange {
      assumed = assumed + 1
    }
    if f.kind == FTaintIndex {
      taint = taint + 1
      assert_true(f.verdict == VerdictCertain)
      assert_true(f.message.contains("tainted value reaches an array index"))
      assert_true(f.evidence.contains("parameter array"))
      assert_true(f.evidence.contains("observed index is negative"))
      assert_true(!f.evidence.contains("index assumed in bounds"))
      assert_eq(f.reason_code(), "TAINT-INDEX.witnessed")
      assert_eq(f.witnessed(), "yes")
    }
    if f.kind == FRangeViolation {
      range = range + 1
    }
  }
  assert_eq(assumed, 0)
  assert_eq(taint, 1)
  assert_eq(range, 0)
  // CONTROL: a computed local array keeps the certain taint finding and the
  // out-of-bounds witness.
  let loc_src =
    #|pub fn local(i : Int32) -> Byte {
    #|  let a = FixedArray::make(4, b'\x00')
    #|  a[i]
    #|}
    #|
  let lrows = unique_findings_exact(
    run_module(r10_mod(loc_src), RunOptions::default()).findings,
  )
  let mut local_taint = 0
  let mut local_range = 0
  for f in lrows {
    if f.kind == FTaintIndex && f.verdict == VerdictCertain {
      local_taint = local_taint + 1
    }
    if f.kind == FRangeViolation && f.verdict == VerdictCertain {
      local_range = local_range + 1
    }
  }
  assert_true(local_taint >= 1)
  assert_true(local_range >= 1)
}

///|
test "r11 S3: raise terminates the dynamic path and the abstract layer refines the length" {
  let guarded =
    #|pub fn guarded_alloc(n : Int32) -> Int32 {
    #|  if n < 0 {
    #|    raise Failure::Failure("bad length")
    #|  }
    #|  FixedArray::make(n, b'\x00').length()
    #|}
    #|
  let res = run_module(r10_mod(guarded), RunOptions::default())
  let mut unallocated = 0
  for f in res.findings {
    if f.kind == FTaintAlloc &&
      f.message.contains("no allocation was witnessed") {
      unallocated = unallocated + 1
    }
  }
  assert_eq(unallocated, 0)
  let mut abs_range = 0
  for f in run_abstract(r10_mod(guarded), 100, 100000).findings {
    if f.kind == FRangeViolation &&
      f.message.contains("allocation size may be negative") {
      abs_range = abs_range + 1
    }
  }
  assert_eq(abs_range, 0)
  // CONTROL: without the guard both layers report.
  let open =
    #|pub fn open_alloc(n : Int32) -> Int32 {
    #|  FixedArray::make(n, b'\x00').length()
    #|}
    #|
  let mut open_unallocated = 0
  for f in run_module(r10_mod(open), RunOptions::default()).findings {
    if f.kind == FTaintAlloc &&
      f.message.contains("no allocation was witnessed") {
      open_unallocated = open_unallocated + 1
    }
  }
  assert_true(open_unallocated >= 1)
  let mut open_range = 0
  for f in run_abstract(r10_mod(open), 100, 100000).findings {
    if f.kind == FRangeViolation &&
      f.message.contains("allocation size may be negative") {
      open_range = open_range + 1
    }
  }
  assert_true(open_range >= 1)
}

///|
test "r11 S4: a fresh value per call makes the zero-retry loop terminate" {
  let src =
    #|pub fn octet() -> Byte {
    #|  let mut o = (@random.uint32() & 0xffU).to_byte()
    #|  while o == b'\x00' {
    #|    o = (@random.uint32() & 0xffU).to_byte()
    #|  }
    #|  o
    #|}
    #|
  let run = run_module(r10_mod(src), RunOptions::default())
  let mut budget = 0
  let mut infinite = 0
  for f in run.findings {
    if f.kind == FBudget {
      budget = budget + 1
    }
    if f.kind == FInfinite {
      infinite = infinite + 1
    }
  }
  assert_eq(budget, 0)
  assert_eq(infinite, 0)
  // The result is deterministic: two runs produce the same rows.
  let run2 = run_module(r10_mod(src), RunOptions::default())
  assert_eq(run.findings.length(), run2.findings.length())
  let rows1 = unique_findings_exact(run.findings)
  let rows2 = unique_findings_exact(run2.findings)
  assert_eq(rows1.length(), rows2.length())
}

///|
test "r11 S10: an exhausted budget is attributed to the entry function, not the callee" {
  let src =
    #|fn leaf(n : Int32) -> Int32 {
    #|  let mut s = 0
    #|  for i in 0..<8 {
    #|    s = s + i
    #|  }
    #|  s + n
    #|}
    #|
    #|pub fn caller(n : Int32) -> Int32 {
    #|  let mut s = 0
    #|  for i in 0..<64 {
    #|    s = s + leaf(i)
    #|  }
    #|  s + n
    #|}
    #|
  let small : RunOptions = {
    trials: 2,
    max_steps: 20,
    max_depth: 4,
    max_functions: 0,
    entry_filter: "",
  }
  let run = run_module(r10_mod(src), small)
  let mut on_caller = 0
  let mut on_leaf = 0
  for f in run.findings {
    if f.kind == FBudget && f.message.contains("own step budget") {
      if f.fn_name == "caller" {
        on_caller = on_caller + 1
        assert_eq(f.reason_code(), "BUDGET-EXCEEDED.function-steps")
        assert_true(f.verdict == VerdictUnknown)
        assert_eq(f.file, "t.mbt")
      }
      if f.fn_name == "leaf" {
        on_leaf = on_leaf + 1
      }
    }
  }
  assert_true(on_caller >= 1)
  assert_eq(on_leaf, 0)
  // The counter stays the trial's shared counter: each entry function spends
  // at most max_steps (20) per trial, so both entries stay bounded.
  assert_true(run.steps <= 2 * 20 + 8)
  // CONTROL: with the default budgets neither function runs out.
  let big = run_module(r10_mod(src), RunOptions::default())
  let mut big_budget = 0
  for f in big.findings {
    if f.kind == FBudget && f.message.contains("own step budget") {
      big_budget = big_budget + 1
    }
  }
  assert_eq(big_budget, 0)
}

///|
test "r11 S5: bitwise, modulo and shift bounds keep table lookups clean" {
  let src =
    #|let table : FixedArray[Byte] = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32]
    #|
    #|pub fn pick_mask(b : Byte) -> Byte {
    #|  let i = (b.to_uint() & 31U).reinterpret_as_int()
    #|  table[i]
    #|}
    #|
    #|pub fn pick_mod(b : Byte) -> Byte {
    #|  let i = (b.to_uint() % 32U).reinterpret_as_int()
    #|  table[i]
    #|}
    #|
    #|pub fn pick_shift(b : Byte) -> Byte {
    #|  let i = ((b.to_uint() << 1U) & 31U).reinterpret_as_int()
    #|  table[i]
    #|}
    #|
    #|pub fn pick_raw(b : Byte) -> Byte {
    #|  table[b.to_int()]
    #|}
    #|
  let mod = r10_mod(src)
  let run = run_module(mod, RunOptions::default())
  let rows = unique_findings_exact(run.findings)
  let mut clean_dynamic = 0
  let mut raw_dynamic = 0
  for f in rows {
    let ok = f.fn_name == "pick_mask" ||
      f.fn_name == "pick_mod" ||
      f.fn_name == "pick_shift"
    if ok &&
      (
        f.kind == FTaintIndex ||
        (f.kind == FTaintIndexRange && f.verdict == VerdictUnknown) ||
        f.kind == FRangeViolation
      ) {
      clean_dynamic = clean_dynamic + 1
    }
    if f.fn_name == "pick_raw" {
      raw_dynamic = raw_dynamic + 1
    }
  }
  assert_eq(clean_dynamic, 0)
  // A certain in-range finding says what was observed; it must not carry the
  // old "no ... witnessed" hedge (S6).
  for f in rows {
    if f.kind == FTaintIndexRange && f.verdict == VerdictCertain {
      assert_true(!f.message.contains("no out-of-bounds access was witnessed"))
      assert_eq(f.witnessed(), "yes")
      assert_eq(f.reason_code(), "TAINT-INDEX-RANGE.observed-in-range")
    }
  }
  assert_true(raw_dynamic >= 1)
  // The abstract layer bounds the masked indices too, and the raw byte index
  // is still reported.
  let abs = run_abstract(mod, 100, 100000)
  let mut clean_oob = 0
  let mut raw_oob = 0
  for f in abs.findings {
    if f.kind == FIndexOob {
      if f.fn_name == "pick_mask" ||
        f.fn_name == "pick_mod" ||
        f.fn_name == "pick_shift" {
        clean_oob = clean_oob + 1
      }
      if f.fn_name == "pick_raw" {
        raw_oob = raw_oob + 1
      }
    }
  }
  assert_eq(clean_oob, 0)
  assert_true(raw_oob >= 1)
}

///|
test "r11 S6: assumption, witnessed and model_state are separate fields" {
  let dyn_f = Finding::new(
    FTaintIndexRange,
    "t.mbt",
    1,
    "f",
    "untrusted input determines an array index; the observed index was inside the modelled array",
    "dynamic",
    0.8,
    "synthesized input",
  )
  assert_eq(dyn_f.reason_code(), "TAINT-INDEX-RANGE.observed-in-range")
  assert_eq(dyn_f.witnessed(), "yes")
  assert_eq(dyn_f.model_state(), "dynamic execution over synthesized inputs")
  assert_true(dyn_f.assumption().contains("observed tainted index fell inside"))
  let unk = Finding::undecided(
    FTaintIndexRange,
    "t.mbt",
    1,
    "f",
    "untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input)",
    "dynamic+symbolic",
    0.6,
    "synthesized input; parameter array (length as modelled, index assumed in bounds)",
  )
  assert_eq(unk.reason_code(), "TAINT-INDEX-RANGE.parameter-assumed-in-bounds")
  assert_eq(unk.witnessed(), "no")
  assert_true(unk.assumption().contains("symbolic length N"))
  // A certain may-claim over the abstract input space is static, not observed.
  let may = Finding::new(
    FIndexOob,
    "t.mbt",
    1,
    "f",
    "index may be out of bounds on some inputs",
    "L2-abstract",
    0.6,
    "index [0,255] vs length [0,32]",
  )
  assert_eq(may.witnessed(), "static")
  assert_eq(may.reason_code(), "INDEX-OOB.may-out-of-bounds")
  assert_eq(
    may.model_state(),
    "abstract interpretation over the modelled input space",
  )
  assert_true(may.assumption().contains("abstract interval"))
  // A hedged FFI message is undecided, and its assumption carries the IF.
  let ffi_src =
    #|extern "C" fn poke(base : UInt64, value : UInt32) -> Unit = "poke"
    #|
    #|pub fn f(base : UInt64) -> Unit {
    #|  poke(1073741824, 7)
    #|  poke(base, 7)
    #|}
  let m = r11_ffi_model(ffi_src)
  let mut hedged = 0
  for f in m.findings {
    if f.kind == FFfiAddressUnknown {
      hedged = hedged + 1
      assert_true(f.verdict == VerdictUnknown)
      assert_eq(f.witnessed(), "no")
      assert_eq(f.reason_code(), "FFI-ADDRESS-UNKNOWN.constant-elsewhere")
      assert_true(f.assumption().contains("IF that slot carries an address"))
    }
  }
  assert_eq(hedged, 1)
}

///|
test "r11 S7: the TAINT-ALLOC conditions carry distinct stable reason codes" {
  assert_eq(
    r11_alloc_reason(
      "tainted value from parameter `n` may control an allocation size",
    ),
    "TAINT-ALLOC.may-parameter",
  )
  assert_eq(
    r11_alloc_reason(
      "tainted value controls an allocation size; no allocation was witnessed (the analyser's own size is negative)",
    ),
    "TAINT-ALLOC.unwitnessed.size-negative",
  )
  assert_eq(
    r11_alloc_reason(
      "tainted value controls an allocation size; no allocation was witnessed (the size is not a number the analyser computed)",
    ),
    "TAINT-ALLOC.unwitnessed.size-not-computed",
  )
  assert_eq(
    r11_alloc_reason(
      "tainted value controls an allocation size; no allocation was witnessed (the analyser's own size is outside the range the analyser models)",
    ),
    "TAINT-ALLOC.unwitnessed.size-out-of-model",
  )
  let witnessed = Finding::new(
    FTaintAlloc,
    "t.mbt",
    1,
    "f",
    "tainted value controls an allocation size",
    "dynamic",
    0.8,
    "synthesized input",
  )
  assert_eq(witnessed.reason_code(), "TAINT-ALLOC.witnessed")
  assert_eq(witnessed.witnessed(), "yes")
}

///|
test "r11 S8: test files are their own scope and budget rows name the undecided functions" {
  assert_eq(scope_of("md/a.mbt"), "project")
  assert_eq(scope_of("md/a_test.mbt"), "test")
  assert_eq(scope_of("md/a_wbtest.mbt"), "test")
  assert_eq(scope_of(".ref/core/a.mbt"), "dependency")
  let fs = [
    Finding::new(
      FIndexOob,
      "md/a.mbt",
      1,
      "f",
      "index may be out of bounds on some inputs",
      "L2-abstract",
      0.6,
      "index [0,255] vs length [0,32]",
    ),
    Finding::new(
      FIndexOob,
      "md/a_test.mbt",
      2,
      "f",
      "index may be out of bounds on some inputs",
      "L2-abstract",
      0.6,
      "index [0,255] vs length [0,32]",
    ),
    Finding::new(
      FIndexOob,
      ".ref/core/a.mbt",
      3,
      "f",
      "index may be out of bounds on some inputs",
      "L2-abstract",
      0.6,
      "index [0,255] vs length [0,32]",
    ),
  ]
  let fam = family_count_table(fs)
  assert_true(fam.contains("| Family | Project | Test | Dependency | Total |"))
  assert_true(fam.contains("| INDEX-OOB | 1 | 1 | 1 | 3 |"))
  let sf = scope_family_table(fs)
  assert_true(
    sf.contains(
      "| Family | Project findings | Test findings | Dependency findings | Total |",
    ),
  )
  assert_true(sf.contains("| INDEX-OOB | 1 | 1 | 1 | 3 |"))
  // The budget coverage row counts distinct functions, not rows.
  let bf = [
    Finding::undecided(
      FBudget,
      "md/sha3.mbt",
      1,
      "keccak_f1600",
      "this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided",
      "dynamic",
      0.6,
      "function step budget max_steps=2000",
    ),
    Finding::undecided(
      FBudget,
      "md/sha3.mbt",
      9,
      "keccak_f1600",
      "this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided",
      "dynamic",
      0.6,
      "function step budget max_steps=2000",
    ),
    Finding::undecided(
      FBudget,
      "md/sha3.mbt",
      20,
      "absorb",
      "this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided",
      "dynamic",
      0.6,
      "function step budget max_steps=2000",
    ),
  ]
  let row = budget_undecided_row(unique_findings_exact(bf))
  assert_true(
    row.contains("| Budget-undecided functions | 2: keccak_f1600, absorb |"),
  )
  assert_eq(bf[0].reason_code(), "BUDGET-EXCEEDED.function-steps")
}

///|
test "r11 S9: the cluster table groups by shape and lists dependencies apart" {
  let a = Finding::undecided(
    FTaintIndex,
    "md/a.mbt",
    1,
    "f",
    "tainted value from parameter `x` may reach an array index / buffer offset",
    "L2-abstract",
    0.6,
    "x[0]",
  )
  let b = Finding::undecided(
    FTaintIndex,
    "md/b.mbt",
    9,
    "g",
    "tainted value from parameter `salt` may reach an array index / buffer offset",
    "L2-abstract",
    0.6,
    "x[7]",
  )
  let dep = Finding::undecided(
    FTaintIndex,
    ".ref/core/a.mbt",
    3,
    "h",
    "tainted value from parameter `y` may reach an array index / buffer offset",
    "L2-abstract",
    0.6,
    "y[1]",
  )
  assert_eq(
    a.cluster_message(),
    "tainted value from parameter `X` may reach an array index / buffer offset",
  )
  assert_eq(a.cluster_evidence(), "x[N]")
  let table = cluster_table([a, b, dep])
  assert_true(table.has_prefix("## 0. Finding clusters\n"))
  assert_true(table.contains("### 0.1 Project and test findings (2)"))
  assert_true(table.contains("### 0.2 Dependency findings (1)"))
  assert_true(
    table.contains(
      "| C1 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | x[N] | 2 | 0 | 2 |",
    ),
  )
  assert_true(
    table.contains(
      "| C2 | TAINT-INDEX | TAINT-INDEX.may-parameter | tainted value from parameter `X` may reach an array index / buffer offset | y[N] | 1 |",
    ),
  )
  // A test-file finding lands in the project/test table's Test column.
  let tst = Finding::new(
    FIntOverflow,
    "md/a_test.mbt",
    4,
    "f",
    "the result may leave the range of its integer type, and MoonBit wraps it silently",
    "L2-abstract",
    0.6,
    "result [0,255] vs type [-128,127]",
  )
  let t2 = cluster_table([tst])
  assert_true(t2.contains("### 0.1 Project and test findings (1)"))
  assert_true(t2.contains("| C1 |"))
  assert_true(t2.contains("| 0 | 1 | 1 |"))
}
