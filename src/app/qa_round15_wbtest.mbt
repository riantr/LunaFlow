///|
/// ROUND 15: the QA round driven by tesseract's and moonbit_openssl's
/// advice on 0.1.50-0.1.53.
///
///   S1  a PROVENANCE-ONLY may-claim (the message says no consequence was
///       witnessed: TAINT-INDEX.unwitnessed, TAINT-ALLOC.unwitnessed.*) is a
///       warning, not an error; every other undecided safety claim keeps the
///       fail-closed error;
///   S2  every finding carries ONE claim modality word: witnessed / proven /
///       may;
///   S3  range names the modelled value and the modelled array length;
///   S4  the tree digest is deterministic, order-independent, CRLF/LF
///       independent, and changes when the tree changes;
///   S5  the section 0 table attributes every budget row to its cap and
///       labels the sidecar and observation counts;
///   S6  the report pins the tree digest and the three budgets in section 1.

///|
test "r15 S1: a provenance-only may-claim is a warning, a safety may-claim stays an error" {
  let ti = Finding::undecided(
    FTaintIndex,
    "a.mbt",
    1,
    "f",
    "tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known)",
    "dynamic+symbolic",
    0.6,
    "xs[i] = -1 (synthesized input)",
  )
  assert_eq(ti.reason_code(), "TAINT-INDEX.unwitnessed")
  assert_eq(ti.severity(), "warning")
  let ta = Finding::undecided(
    FTaintAlloc,
    "a.mbt",
    2,
    "g",
    "tainted value reaches an allocation size; no allocation was witnessed (size is negative)",
    "L2-abstract",
    0.6,
    "x",
  )
  assert_true(ta.reason_code().has_prefix("TAINT-ALLOC.unwitnessed"))
  assert_eq(ta.severity(), "warning")
  // CONTROL: a may-parameter claim asserts a consequence on some input and
  // stays an error.
  let mp = Finding::undecided(
    FTaintIndex,
    "a.mbt",
    3,
    "h",
    "tainted value from parameter `i` may reach an array index / buffer offset",
    "L2-abstract",
    0.6,
    "x[i]",
  )
  assert_eq(mp.reason_code(), "TAINT-INDEX.may-parameter")
  assert_eq(mp.severity(), "error")
  // CONTROL: TAINT-ABORT keeps the fail-closed error.
  let ab = Finding::undecided(
    FTaintAbort,
    "a.mbt",
    4,
    "h",
    "tainted value from parameter `i` may reach an abort sink",
    "L2-abstract",
    0.6,
    "panic()",
  )
  assert_eq(ab.reason_code(), "TAINT-ABORT.may-parameter")
  assert_eq(ab.severity(), "error")
  // CONTROL: a witnessed violation stays an error.
  let wit = Finding::new(
    FTaintIndex,
    "a.mbt",
    5,
    "k",
    "tainted value reaches an array index / buffer offset",
    "dynamic+symbolic",
    0.8,
    "xs[i] = -1 (synthesized input; array length 2 as modelled)",
  )
  assert_eq(wit.severity(), "error")
  assert_true(provenance_only_reason("TAINT-INDEX.unwitnessed"))
  assert_true(
    provenance_only_reason("TAINT-ALLOC.unwitnessed.size-not-computed"),
  )
  assert_true(!provenance_only_reason("TAINT-INDEX.may-parameter"))
  assert_true(!provenance_only_reason("BUDGET-EXCEEDED.function-steps"))
}

///|
test "r15 S2: modality is one word per row, never implied by severity" {
  let may = Finding::undecided(
    FTaintIndex,
    "a.mbt",
    1,
    "f",
    "tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known)",
    "dynamic+symbolic",
    0.6,
    "xs[i] = -1 (synthesized input)",
  )
  assert_eq(may.modality(), "may")
  assert_eq(may.severity(), "warning")
  let witnessed = Finding::new(
    FTaintIndex,
    "a.mbt",
    2,
    "f",
    "tainted value reaches an array index / buffer offset",
    "dynamic+symbolic",
    0.8,
    "xs[i] = -1 (synthesized input; array length 2 as modelled)",
  )
  assert_eq(witnessed.modality(), "witnessed")
  let proven = Finding::new(
    FUnreachable,
    "a.mbt",
    3,
    "f",
    "else-branch is unreachable for the abstract input set",
    "L2-abstract",
    0.7,
    "e",
  )
  assert_eq(proven.modality(), "proven")
  // A coverage report is a may-claim too: its verdict is unknown.
  let budget = Finding::undecided(
    FBudget,
    "a.mbt",
    4,
    "f",
    "function `f` exhausted its own step budget (max_steps=2000)",
    "dynamic+symbolic",
    0.9,
    "steps=2000",
  )
  assert_eq(budget.modality(), "may")
}

///|
test "r15 S3: range names the modelled value and the modelled length" {
  let oob = Finding::undecided(
    FIndexOob,
    "a.mbt",
    1,
    "f",
    "the index may be out of bounds on some inputs",
    "L2-EVA",
    0.6,
    "index [0,0] vs length [0,2147483647]",
  )
  assert_eq(oob.range_text(), "index [0,0] vs length [0,2147483647]")
  let ti = Finding::undecided(
    FTaintIndex,
    "a.mbt",
    2,
    "f",
    "tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known)",
    "dynamic+symbolic",
    0.6,
    "xs[i] = -1 (synthesized input)",
  )
  assert_eq(
    ti.range_text(),
    "observed index -1 (modelled); array length unknown",
  )
  let tp = Finding::new(
    FTaintIndex,
    "a.mbt",
    3,
    "f",
    "tainted value reaches an array index / buffer offset",
    "dynamic+symbolic",
    0.8,
    "xs[i] = 4 (synthesized input; parameter array, length 2 as modelled, observed index is past the modelled length)",
  )
  assert_eq(
    tp.range_text(),
    "observed index 4 (modelled); array length 2 as modelled",
  )
  // CONTROL: a family with no interval leaves the field empty rather than
  // inventing one.
  let b = Finding::undecided(
    FBudget,
    "a.mbt",
    4,
    "f",
    "function `f` exhausted its own step budget (max_steps=2000)",
    "dynamic+symbolic",
    0.9,
    "steps=2000",
  )
  assert_eq(b.range_text(), "")
}

///|
fn r15_ast_of(files : Array[SourceFile]) -> ModuleAst {
  {
    coord: "demo/x",
    version: "1.0.0",
    root: ".",
    files,
    manifest_deps: [],
    manifest_target: "native",
  }
}

///|
test "r15 S4: the tree digest pins paths and lines, not file order or line endings" {
  let src =
    #|pub fn f(x : Int) -> Int {
    #|  x + 1
    #|}
  let one = r15_ast_of([
    parse_file("a.mbt", src),
    parse_file("b.mbt", "pub fn g() -> Unit { }\n"),
  ])
  let twice = r15_ast_of([
    parse_file("b.mbt", "pub fn g() -> Unit { }\n"),
    parse_file("a.mbt", src),
  ])
  let d = tree_digest(one)
  assert_eq(d.length(), 16)
  assert_eq(tree_digest(twice), d)
  let crlf = r15_ast_of([
    parse_file("a.mbt", "pub fn f(x : Int) -> Int {\r\n  x + 1\r\n}\r\n"),
    parse_file("b.mbt", "pub fn g() -> Unit { }\n"),
  ])
  assert_eq(tree_digest(crlf), d)
  let changed = r15_ast_of([
    parse_file("a.mbt", "pub fn f(x : Int) -> Int {\n  x + 2\n}\n"),
    parse_file("b.mbt", "pub fn g() -> Unit { }\n"),
  ])
  assert_true(tree_digest(changed) != d)
  let renamed = r15_ast_of([
    parse_file("a.mbt", src),
    parse_file("c.mbt", "pub fn g() -> Unit { }\n"),
  ])
  assert_true(tree_digest(renamed) != d)
  // An empty tree still has a fixed-length digest.
  assert_eq(tree_digest(r15_ast_of([])).length(), 16)
}

///|
test "r15 S5: section 0 attributes every budget row to its cap and labels the counts" {
  let b1 = Finding::undecided(
    FBudget,
    "a.mbt",
    1,
    "f",
    "function `f` exhausted its own step budget (max_steps=20)",
    "dynamic+symbolic",
    0.9,
    "steps=20",
  )
  let b2 = Finding::undecided(
    FBudget,
    "a.mbt",
    2,
    "g",
    "recursion depth limit 6 reached in `g`",
    "dynamic+symbolic",
    0.9,
    "depth=6",
  )
  let t = Finding::undecided(
    FTaintIndex,
    "a.mbt",
    3,
    "h",
    "tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (the array's length is not known)",
    "dynamic+symbolic",
    0.6,
    "xs[i] = -1 (synthesized input)",
  )
  let table = cluster_table(
    [b1, b2, t],
    max_steps=20,
    max_depth=4,
    package_budget=100,
    packages_exhausted=1,
    observations=5,
    sidecar_total=3,
  )
  assert_true(
    table.contains("**Coverage limit, not defects:** 2 of the 3 findings"),
  )
  assert_true(
    table.contains("per-function step budget `max_steps=20`: 1 row(s)"),
  )
  assert_true(table.contains("recursion depth `max_depth=4`: 1 row(s)"))
  assert_true(
    table.contains("package step budget `100`: 1 package(s) stopped by budget"),
  )
  assert_true(
    table.contains(
      "the packages reported 5 observation(s) before de-duplication",
    ),
  )
  assert_true(
    table.contains(
      "the `_findings.jsonl` sidecar holds 3 row(s) across all scopes",
    ),
  )
  // CONTROL: a clean set still names all three budgets in force.
  let clean = cluster_table(
    [t],
    max_steps=20,
    max_depth=4,
    package_budget=100,
    packages_exhausted=0,
  )
  assert_true(clean.contains("max_depth=4"))
  assert_true(clean.contains("`100` steps per package"))
}

///|
test "r15 S6: the report pins the tree digest and the three budgets in section 1" {
  let md = render_report(
    r14_input(),
    analyzer_version="0.1.54",
    command_line="LunaFlow analyze --dir .",
    tree_digest="0123456789abcdef",
    run_max_steps=2000,
    run_max_depth=6,
    run_max_package_steps=400000,
  )
  assert_true(
    md.contains(
      "| Source tree digest | `0123456789abcdef` (poly60 over the parsed paths and lines) |",
    ),
  )
  assert_true(md.contains("| Per-function step budget | `max_steps=2000` |"))
  assert_true(md.contains("| Recursion depth budget | `max_depth=6` |"))
  assert_true(md.contains("| Per-package step budget | `400000` steps |"))
  assert_true(
    md.contains(
      "the `_findings.jsonl` sidecar holds 0 row(s) across all scopes",
    ),
  )
  // CONTROL: a caller that passes no digest does not get a row claiming one.
  let bare = render_report(r14_input())
  assert_true(!bare.contains("| Source tree digest |"))
}
