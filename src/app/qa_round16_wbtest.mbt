///|
/// ROUND 16: the QA round driven by LunaPack's advice on 0.1.50-0.1.54.
///
///   S1  a C-symbol signature conflict is compared WITHIN ONE MODULE: two
///       modules are two link units, and the same symbol declared differently
///       in each is not a conflict.  `ffi_cross_module_pairs` counts the
///       pairs that span modules and were therefore not compared.
///   S2  `--fail-on <mode>` is the gate policy: none / witnessed / certain /
///       actionable / coverage / strict; analysis-state rows
///       (BUDGET-EXCEEDED, UNSUPPORTED) are never counted by a defect mode.
///   S3  `coverage_complete` is the single coverage verdict the `coverage`
///       and `strict` modes read.
///   S4  a `#borrow(p, q, r)` annotation names every pointer parameter in the
///       list, not only the first two.

///|
fn r16_ast(
  src_a : String,
  root_a : String,
  src_b : String,
  root_b : String,
) -> ModuleAst {
  let a = parse_file("launcher.mbt", src_a)
  a.set_module_root(root_a)
  let b = parse_file("runtime/proc.mbt", src_b)
  b.set_module_root(root_b)
  {
    coord: "demo/x",
    version: "1.0.0",
    root: ".",
    files: [a, b],
    manifest_deps: [],
    manifest_target: "native",
  }
}

///|
fn r16_src_ast(src : String) -> ModuleAst {
  {
    coord: "demo/x",
    version: "1.0.0",
    root: ".",
    files: [parse_file("c.mbt", src)],
    manifest_deps: [],
    manifest_target: "native",
  }
}

///|
fn r16_ffi_count(ast : ModuleAst, kind : FindingKind) -> Int32 {
  let m = analyze_ffi(ast)
  let mut n = 0
  for f in m.findings {
    if f.kind == kind {
      n = n + 1
    }
  }
  n
}

///|
test "r16 S1: the same symbol with two signatures in ONE module is a conflict" {
  let a =
    #|extern "C" fn create_process_w(a : Int32) -> Int32 = "CreateProcessW"
  let b =
    #|extern "C" fn real_create_process_w(a : Int64) -> Int64 = "CreateProcessW"
  let ast = r16_ast(a, "", b, "")
  assert_eq(r16_ffi_count(ast, FFfiSignatureConflict), 2)
  assert_eq(ffi_cross_module_pairs(ast), 0)
}

///|
test "r16 S1: the same symbol in TWO modules is not compared and is counted" {
  // The LunaPack shape: root `launcher.mbt` and `runtime/proc.mbt` both bind
  // CreateProcessW (plus WriteFile and GetModuleFileNameW), each with its own
  // signature, and `runtime/moon.mod` makes the second a module of its own.
  let a =
    #|extern "C" fn create_process_w(a : Int32) -> Int32 = "CreateProcessW"
  let b =
    #|extern "C" fn real_create_process_w(a : Int64) -> Int64 = "CreateProcessW"
  let ast = r16_ast(a, "", b, "runtime")
  assert_eq(r16_ffi_count(ast, FFfiSignatureConflict), 0)
  assert_eq(ffi_cross_module_pairs(ast), 1)
}

///|
test "r16 S1: a cross-module pair with the SAME signature is still not compared" {
  let a =
    #|extern "C" fn create_process_w(a : Int32) -> Int32 = "CreateProcessW"
  let b =
    #|extern "C" fn real_create_process_w(a : Int32) -> Int32 = "CreateProcessW"
  let ast = r16_ast(a, "", b, "runtime")
  assert_eq(r16_ffi_count(ast, FFfiSignatureConflict), 0)
  assert_eq(ffi_cross_module_pairs(ast), 1)
}

///|
test "r16 S4: #borrow(p, q, r) annotates all three pointer parameters" {
  let src =
    #|#borrow(in_buf, out_buf, scratch)
    #|extern "C" fn copy3(
    #|  in_buf : FixedArray[Byte],
    #|  out_buf : FixedArray[Byte],
    #|  scratch : FixedArray[Byte],
    #|) -> Int32 = "demo_copy3"
  assert_eq(r16_ffi_count(r16_src_ast(src), FFfiUnannotatedOwnership), 0)
}

///|
test "r16 S4 control: #borrow(p, q) leaves the third pointer reported" {
  let src =
    #|#borrow(in_buf, out_buf)
    #|extern "C" fn copy3(
    #|  in_buf : FixedArray[Byte],
    #|  out_buf : FixedArray[Byte],
    #|  scratch : FixedArray[Byte],
    #|) -> Int32 = "demo_copy3"
  assert_eq(r16_ffi_count(r16_src_ast(src), FFfiUnannotatedOwnership), 1)
}

///|
test "r16 S2: analysis state is not a defect kind" {
  assert_true(analysis_state_kind(FBudget))
  assert_true(analysis_state_kind(FUnsupported))
  assert_false(analysis_state_kind(FIndexOob))
  assert_false(analysis_state_kind(FIntOverflow))
  assert_false(analysis_state_kind(FFfiSignatureConflict))
}

///|
test "r16 S2: fail_on counts only what its mode names" {
  let witnessed = Finding::new(
    FIndexOob,
    "a.mbt",
    1,
    "f",
    "m",
    "dynamic",
    0.9,
    "e",
  )
  let proven = Finding::new(FUnreachable, "a.mbt", 2, "f", "m", "cfg", 0.9, "e")
  let may = Finding::undecided(
    FIndexOob,
    "a.mbt",
    3,
    "f",
    "m",
    "L2-abstract",
    0.6,
    "e",
  )
  let budget = Finding::undecided(
    FBudget,
    "a.mbt",
    4,
    "f",
    "m",
    "L2-abstract",
    0.6,
    "e",
  )
  let unsupported = Finding::undecided(
    FUnsupported,
    "a.mbt",
    5,
    "f",
    "m",
    "L2-abstract",
    0.6,
    "e",
  )
  let fs : Array[Finding] = [witnessed, proven, may, budget, unsupported]
  assert_eq(witnessed.modality(), "witnessed")
  assert_eq(proven.modality(), "proven")
  assert_eq(may.modality(), "may")
  assert_eq(fail_on_count(fs, "none", true), 0)
  assert_eq(fail_on_count(fs, "witnessed", true), 1)
  assert_eq(fail_on_count(fs, "certain", true), 2)
  // 3 = witnessed + proven + may; the budget and unsupported rows are
  // analysis state and are never counted by a defect mode.
  assert_eq(fail_on_count(fs, "actionable", true), 3)
  assert_eq(fail_on_count(fs, "coverage", true), 0)
  assert_eq(fail_on_count(fs, "coverage", false), 1)
  assert_eq(fail_on_count(fs, "strict", true), 2)
  assert_eq(fail_on_count(fs, "strict", false), 3)
}

///|
test "r16 S3: coverage_complete is false on each of the four coverage gaps" {
  assert_true(coverage_complete(10, 10, 0, 0, false))
  // cfg pass covered less than its universe
  assert_false(coverage_complete(9, 10, 0, 0, false))
  // a function with unsupported statements / expressions
  assert_false(coverage_complete(10, 10, 1, 0, false))
  // a BUDGET-EXCEEDED row
  assert_false(coverage_complete(10, 10, 0, 1, false))
  // the file walk stopped at the file limit
  assert_false(coverage_complete(10, 10, 0, 0, true))
}

///|
test "r16 S2: only the six documented fail-on modes are valid" {
  assert_true(valid_fail_on_mode("none"))
  assert_true(valid_fail_on_mode("witnessed"))
  assert_true(valid_fail_on_mode("certain"))
  assert_true(valid_fail_on_mode("actionable"))
  assert_true(valid_fail_on_mode("coverage"))
  assert_true(valid_fail_on_mode("strict"))
  assert_false(valid_fail_on_mode(""))
  assert_false(valid_fail_on_mode("certain,coverage"))
  assert_false(valid_fail_on_mode("true"))
}
