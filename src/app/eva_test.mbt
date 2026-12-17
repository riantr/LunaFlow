///|
/// The EVOLVED VALUE ANALYSIS.
///
/// Every claim in this file was settled by RUNNING the real toolchain, not by
/// reading it:
///
///  - `Int::MAX_VALUE + 1` is `-2147483648`: MoonBit's integer arithmetic
///    WRAPS and does not trap, so an overflow is a silent wrong value.
///  - `100 / 0` is `RuntimeError: divide by zero`, and `100 % 0` is
///    `RuntimeError: remainder by zero`.
///  - `a[5]` on a three-element array is `RuntimeError: unreachable` at
///    `Array::at`, and so is `a[-1]`.
///  - `None.unwrap()` is `RuntimeError: unreachable` at `Option::unwrap`.
///  - a read of an `UninitializedArray` element before it is written returns
///    an INDETERMINATE value and does NOT panic.
///  - `Double::to_int` SATURATES: 3000000000.0 becomes 2147483647.
///
/// The tests below pin BOTH directions: the defect is reported, and the
/// ordinary shape next to it is not.

///|
fn eva_ast(src : String) -> @app.ModuleAst {
  {
    coord: "demo/x",
    version: "1.0.0",
    root: ".",
    files: [@app.parse_file("c.mbt", src)],
    manifest_deps: [],
    manifest_target: "native",
  }
}

///|
fn eva_count(src : String, kind : @app.FindingKind) -> Int32 {
  let ast = eva_ast(src)
  let abs = @app.run_abstract(ast, 10, 1000)
  let mut n = 0
  for f in abs.findings {
    if f.kind == kind {
      n = n + 1
    }
  }
  n
}

///|
fn eva_all(src : String) -> Array[@app.Finding] {
  let ast = eva_ast(src)
  let abs = @app.run_abstract(ast, 10, 1000)
  abs.findings
}

///|
test "an integer overflow is reported, because MoonBit wraps it silently" {
  let src =
    #|pub fn f() -> Int {
    #|  let a = 2147483647
    #|  a + 1
    #|}
  inspect(eva_count(src, @app.FIntOverflow), content="1")
}

///|
test "an arithmetic that stays inside the type is not reported" {
  let src =
    #|pub fn f() -> Int {
    #|  let a = 100
    #|  let b = 200
    #|  a + b
    #|}
  inspect(eva_count(src, @app.FIntOverflow), content="0")
}

///|
test "a division by a zero divisor is reported" {
  let src =
    #|pub fn f(n : Int) -> Int {
    #|  100 / n
    #|}
  inspect(eva_count(src, @app.FDivZero), content="1")
}

///|
test "a division by a divisor that is not zero is not reported" {
  let src =
    #|pub fn f() -> Int {
    #|  let d = 10
    #|  100 / d
    #|}
  inspect(eva_count(src, @app.FDivZero), content="0")
}

///|
test "an index past the end of the array is reported" {
  let src =
    #|pub fn f() -> Int {
    #|  let a = [1, 2, 3]
    #|  a[5]
    #|}
  inspect(eva_count(src, @app.FIndexOob), content="1")
}

///|
test "an index inside the array is not reported" {
  let src =
    #|pub fn f() -> Int {
    #|  let a = [1, 2, 3]
    #|  a[0]
    #|}
  inspect(eva_count(src, @app.FIndexOob), content="0")
}

///|
test "a guard that excludes a zero divisor is not a division by zero" {
  // MEASURED (2026-11-18): `guard total > 0 else { 0 }` never falls through
  // when the condition is false -- the else block's value is the function's
  // RETURN value (measured on the toolchain: `f(0)` returned "0%") -- so the
  // divisor is positive after the guard.
  //
  // Before the guard was modelled, the analyzer reported a division by zero
  // HERE. That false positive was measured on `moonbitlang/quickcheck@0.15.1`,
  // whose `format_percent` guards its divisor exactly this way.
  let src =
    #|pub fn f(total : Int32, count : Int32) -> Int32 {
    #|  guard total > 0 else { 0 }
    #|  count / total
    #|}
  inspect(eva_count(src, @app.FDivZero), content="0")
}

///|
test "a divisor without a guard is still a division by zero" {
  // The ordinary shape next to the guarded one: the analyzer must not have
  // learned to ignore divisors.
  let src =
    #|pub fn f(total : Int32, count : Int32) -> Int32 {
    #|  count / total
    #|}
  inspect(eva_count(src, @app.FDivZero), content="1")
}

///|
test "the `if` spelling of the same guard excludes the zero divisor" {
  // The property the guard has to match: the analyzer already knew this one.
  let src =
    #|pub fn f(total : Int32, count : Int32) -> Int32 {
    #|  if total <= 0 {
    #|    return 0
    #|  }
    #|  count / total
    #|}
  inspect(eva_count(src, @app.FDivZero), content="0")
}

///|
test "an out-of-bounds index is filed as an evolved value finding" {
  let src =
    #|pub fn f() -> Int {
    #|  let a = [1, 2, 3]
    #|  a[5]
    #|}
  let findings = eva_all(src)
  let mut eva = 0
  let mut classic = 0
  for f in findings {
    if f.kind == @app.FIndexOob {
      if f.mode == "L2-EVA" {
        eva = eva + 1
      } else {
        classic = classic + 1
      }
    }
  }
  // The class is in the roster as an EVOLVED value family, so the report has
  // to list it with the other evolved findings and not among the classic ones.
  inspect(eva, content="1")
  inspect(classic, content="0")
}

///|
test "unwrapping a None is reported" {
  let src =
    #|pub fn f() -> Int {
    #|  let x : Option[Int] = None
    #|  x.unwrap()
    #|}
  inspect(eva_count(src, @app.FNoneDeref), content="1")
}

///|
test "the shorthand Option spelling is recognised too" {
  // `Int32?` and `Option[Int32]` are the SAME type, and `moon fmt` rewrites
  // one into the other. A check that only knows the first spelling silently
  // stops working the moment the file is formatted.
  let src =
    #|pub fn f() -> Int32 {
    #|  let x : Int32? = None
    #|  x.unwrap()
    #|}
  inspect(eva_count(src, @app.FNoneDeref), content="1")
}

///|
test "unwrapping a Some is not reported" {
  let src =
    #|pub fn f() -> Int {
    #|  let x = Some(1)
    #|  x.unwrap()
    #|}
  inspect(eva_count(src, @app.FNoneDeref), content="0")
}

///|
test "the mutable Option assigned on every branch is not a None dereference" {
  // The facts are FLOW-SENSITIVE, so this is the shape that a monotone
  // accumulation would get wrong: `None` goes in, and `Some` comes out on
  // both branches.
  let src =
    #|pub fn f(flag : Bool) -> Int {
    #|  let mut x : Option[Int] = None
    #|  if flag {
    #|    x = Some(1)
    #|  } else {
    #|    x = Some(2)
    #|  }
    #|  x.unwrap()
    #|}
  inspect(eva_count(src, @app.FNoneDeref), content="0")
}

///|
test "a read of an uninitialized element is reported" {
  let src =
    #|pub fn f() -> Int {
    #|  let a = UninitializedArray::make(3)
    #|  a[0]
    #|}
  inspect(eva_count(src, @app.FUninitRead), content="1")
}

///|
test "a read of an element that was written is not reported" {
  let src =
    #|pub fn f() -> Int {
    #|  let a = UninitializedArray::make(3)
    #|  a.set(0, 7)
    #|  a[0]
    #|}
  inspect(eva_count(src, @app.FUninitRead), content="0")
}

///|
test "a conversion that saturates is reported" {
  let src =
    #|pub fn f() -> Int {
    #|  let d = 3000000000.0
    #|  d.to_int()
    #|}
  inspect(eva_count(src, @app.FInvalidCast), content="1")
}

///|
test "a conversion that fits is not reported" {
  let src =
    #|pub fn f() -> Int {
    #|  let d = 3.5
    #|  d.to_int()
    #|}
  inspect(eva_count(src, @app.FInvalidCast), content="0")
}

///|
test "the EVA findings carry their own mode" {
  let src =
    #|pub fn f() -> Int {
    #|  let a = 2147483647
    #|  a + 1
    #|}
  let findings = eva_all(src)
  let mut eva = 0
  for f in findings {
    if f.mode == "L2-EVA" {
      eva = eva + 1
    }
  }
  assert_true(eva >= 1)
}

///|
test "the RESERVED families are in the roster and are never produced" {
  // The defect classes MoonBit's type system makes impossible are in the
  // roster so that `--explain` can answer for them, and their contracts say
  // why they never fire.
  let reserved = [
    @app.FUseAfterFree,
    @app.FPointerArithmetic,
    @app.FMemoryLeak,
    @app.FFormatString,
  ]
  for k in reserved {
    let mut in_roster = false
    for r in @app.family_roster() {
      if r == k {
        in_roster = true
      }
    }
    assert_true(in_roster)
    assert_true(@app.family_property(k).length() > 0)
    assert_true(@app.family_assumption(k).contains("NOT APPLICABLE"))
  }
  // And they are never produced by an analysis.
  let src =
    #|pub fn f() -> Int {
    #|  let a = 2147483647
    #|  a + 1
    #|}
  let findings = eva_all(src)
  for f in findings {
    assert_true(f.kind != @app.FUseAfterFree)
    assert_true(f.kind != @app.FPointerArithmetic)
    assert_true(f.kind != @app.FMemoryLeak)
    assert_true(f.kind != @app.FFormatString)
  }
}

///|
test "every family in the roster has a contract and a code" {
  let roster = @app.family_roster()
  // 21 families up to the EVA roster (TAINT-ABORT joined in 0.1.53), plus the
  // 12 FOREIGN ADDRESS SPACE ones, the 4 CONCURRENCY ones, the 4 IPC AND
  // BUFFER ones and the 1 MEMORY LAYOUT one.
  inspect(roster.length(), content="42")
  for k in roster {
    assert_true(k.code().length() > 0)
    assert_true(@app.family_title(k).length() > 0)
    assert_true(@app.family_property(k).length() > 0)
    assert_true(@app.family_assumption(k).length() > 0)
    assert_true(@app.family_excluded(k).length() > 0)
  }
}

///|
test "the family profile selects the EVA families by their code" {
  let findings = @app.filter_findings(
    [
      @app.Finding::new(
        @app.FIntOverflow,
        "c.mbt",
        1,
        "f",
        "m",
        "L2-EVA",
        0.9,
        "e",
      ),
      @app.Finding::new(@app.FDivZero, "c.mbt", 2, "f", "m", "L2-EVA", 0.9, "e"),
    ],
    ["INTEGER-OVERFLOW"],
    [],
  )
  inspect(findings.length(), content="1")
  assert_true(findings[0].kind == @app.FIntOverflow)
}

///|
/// THE ONE FAMILY THE AUDIT FOUND WITH NO TEST AT ALL.
///
/// `FTaintAbort` is the family `family.mbt` titles `TaintedAbort` and
/// documents as "a tainted value may reach abort/panic": abort, panic and
/// `fail` are SINKS the L2 treats specially, because the parser does not
/// model what they do to control flow.  Since round 14 the abort/panic sink
/// has its own family; `UNSUPPORTED` stays in the roster for compatibility
/// and no longer receives this claim.
///
/// THE VALUE HAS TO BE TAINTED FOR THE CLAIM TO BE MADE. The sink alone is
/// not enough, or every `abort` in every module would be reported -- the
/// control below pins that too, with a literal argument that must stay
/// silent.
test "a tainted value that reaches abort is reported as TAINT-ABORT" {
  // The taint comes from `idx` being used as an ARRAY INDEX: that is how
  // the L2 decides a value is untrusted. `v` then carries it.
  let tainted =
    #|pub fn pick(values : Array[Int], idx : Int) -> Unit {
    #|  let v = values[idx]
    #|  abort(v.to_string())
    #|}
  let mut taint_abort = 0
  let mut unsupported = 0
  for f in eva_all(tainted) {
    if f.kind == @app.FTaintAbort {
      taint_abort = taint_abort + 1
      // The message names the parameters whose values could reach the sink,
      // so the reader can see WHERE the taint entered the function.
      assert_true(f.message.contains("may reach abort/panic"))
      assert_true(f.message.contains("idx"))
      // The evidence is the CALLEE: which sink the value reached.
      inspect(f.evidence, content="abort")
      // Filed by the abstract layer, not by the evolved value analysis.
      inspect(f.mode, content="L2-abstract")
      inspect(f.fn_name, content="pick")
      assert_eq(f.reason_code(), "TAINT-ABORT.may-parameter")
      // An undecided safety claim is an error under the fail-closed policy.
      assert_eq(f.severity(), "error")
    }
    if f.kind == @app.FUnsupported {
      unsupported = unsupported + 1
    }
  }
  // Exactly one, so a second copy of the finding cannot pass this arm.
  inspect(taint_abort, content="1")
  // The old generic family no longer receives the abort/panic claim.
  inspect(unsupported, content="0")
  // THE CONTROL, in the same test: the SAME sink with an argument that
  // carries no taint must produce no claim at all. Without it, a rule that
  // reported every `abort` would pass the arm above.
  let literal =
    #|pub fn stop() -> Unit {
    #|  abort("literal")
    #|}
  inspect(eva_count(literal, @app.FTaintAbort), content="0")
  inspect(eva_count(literal, @app.FUnsupported), content="0")
}

///|
/// TAINT-ALLOC, driven from a SOURCE STRING rather than from the abstract
/// layer's internals.
///
/// The family means "a tainted value may control an allocation size": a
/// parameter is an untrusted value, so `Array::make(n, 0)` hands the runtime
/// a COUNT the program does not control. The size is read from the tainted
/// value; that is the whole claim.
///
/// UNTIL THIS TEST IT WAS WHITEBLOCK-ONLY -- `alloc_rules_wbtest.mbt` drove
/// it, and no blackbox test did. It is not a weaker claim in a blackbox file:
/// both helpers call `run_abstract(ast, 10, 1000)`, so the same source is
/// measured by the same layer. Only the file kind differed.
test "an allocation whose size comes from a parameter is TAINT-ALLOC" {
  let src =
    #|pub fn make_window(n : Int) -> Array[Int] {
    #|  Array::make(n, 0)
    #|}
  let findings = eva_all(src)
  let mut alloc = 0
  for f in findings {
    if f.kind == @app.FTaintAlloc {
      alloc = alloc + 1
      // The message names the parameter the size came from, so the reader
      // can see WHERE the count was taken from.
      assert_true(f.message.contains("may control an allocation size"))
      assert_true(f.message.contains("n"))
      inspect(f.mode, content="L2-abstract")
      inspect(f.fn_name, content="make_window")
    }
  }
  inspect(alloc, content="1")
}

///|
/// THE CONTROL for TAINT-ALLOC: a CONSTANT size is not tainted, and the
/// family must stay silent. Without this arm a rule that flagged every
/// allocation would pass the test above.
test "an allocation with a constant size is not TAINT-ALLOC" {
  let src =
    #|pub fn make_window() -> Array[Int] {
    #|  Array::make(4, 0)
    #|}
  inspect(eva_count(src, @app.FTaintAlloc), content="0")
}

///|
/// RANGE-VIOLATION, from the same source and the same layer -- a DIFFERENT
/// claim about it.
///
/// `TAINT-ALLOC` says the size is untrusted; this says the size may be
/// NEGATIVE, which the runtime cannot satisfy. Both are true of
/// `Array::make(n, 0)` with an untrusted `n`, and they are separate families
/// because they are separate defects: a size can be tainted and still
/// provably non-negative, and it can be untainted and still negative.
test "an allocation whose size may be negative is a RANGE-VIOLATION" {
  let src =
    #|pub fn make_window(n : Int) -> Array[Int] {
    #|  Array::make(n, 0)
    #|}
  let findings = eva_all(src)
  let mut negative = 0
  for f in findings {
    if f.kind == @app.FRangeViolation {
      negative = negative + 1
      // The message is the NEGATIVE-SIZE one, not the other production
      // site of this family (an assertion that may fail), so the test pins
      // WHICH range violation it found.
      assert_true(f.message.contains("allocation size may be negative"))
      inspect(f.mode, content="L2-abstract")
    }
  }
  inspect(negative, content="1")
}

///|
/// THE CONTROL for RANGE-VIOLATION: a constant size cannot be negative, so
/// the same defect must not be claimed for `Array::make(4, 0)`.
test "an allocation with a constant size cannot be a negative range" {
  let src =
    #|pub fn make_window() -> Array[Int] {
    #|  Array::make(4, 0)
    #|}
  inspect(eva_count(src, @app.FRangeViolation), content="0")
}
