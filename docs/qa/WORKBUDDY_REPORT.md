# THE WORKBUDDY ROUND

The corpus is `D:/src/WorkBuddy` -- 67 MoonBit projects, 1073 `.mbt` files --
and this round read all of it with the analyser, judged every family of
claim against the source it is about, and repaired the analyser where the
claim was FALSE.

Three repairs came out of it. Each one is measured on the corpus, each one
has a regression test that goes RED when the repair is taken back, and the
comparison between the two analyser builds is CONTROLLED: the same driver,
the same corpus, the same 1073 files, and the driver refuses to write the
comparison if the two runs did not read the same tree.

## 1. THE CORPUS

| what | how many |
| --- | --- |
| projects in the corpus | 67 |
| projects with a module manifest | 65 |
| .mbt files the analyser reads | 1073 |
| files the before run read | 1073 |
| files the after run read | 1073 |
| projects the before run scanned | 67 |
| projects the after run scanned | 67 |

The census is the driver's own walk, not the analyser's count: the walk
reads each project's `.gitignore` the way the analyser does, because the
corpus is full of projects whose `_build` tree holds a copy of their own
sources. A corpus that counted a project's scratch tree would measure the
wrong program.

## 2. THE SWEEP

| what | before | after | delta |
| --- | --- | --- | --- |
| steps | 275265 | 274770 | -495 |
| findings | 1337 | 1321 | -16 |
| statements the frontend could not model | 4772 | 4747 | -25 |
| families | 15 | 13 | -2 |

The BEFORE column is the analyser at `79d7e65`; the AFTER column is the
analyser with this round's three repairs. Both are built from the same
source tree, and both are run by `scripts/qa/workbuddy_measure.mjs`.

The `-25` on the unmodelled statements is COVERAGE: a `match` and an
ownership annotation are not the only things the frontend used to drop. The
`is` test was dropped too -- read as the expression before it and swallowed
as a tail -- and 25 statements of the corpus are back.

The `-2` on the families is not a deletion of two families' worth of
checking. It is two families that are now EMPTY: `NONE-DEREF` and
`FFI-UNANNOTATED-OWNERSHIP` no longer fire anywhere in the corpus, because
every claim they made was false.

## 3. THE FAMILIES

| family | before | after | delta |
| --- | --- | --- | --- |
| INTEGER-OVERFLOW | 510 | 508 | -2 |
| TAINT-INDEX | 424 | 425 | 1 |
| INDEX-OOB | 204 | 201 | -3 |
| BUDGET-EXCEEDED | 51 | 51 | 0 |
| UNREACHABLE | 45 | 44 | -1 |
| TAINT-ALLOC | 41 | 41 | 0 |
| FFI-TARGET-MISMATCH | 17 | 17 | 0 |
| TAINT-INDEX-RANGE | 14 | 14 | 0 |
| DIVISION-BY-ZERO | 9 | 9 | 0 |
| RANGE-VIOLATION | 7 | 7 | 0 |
| UNSUPPORTED | 2 | 2 | 0 |
| FFI-ADDRESS-CONFLICT | 1 | 1 | 0 |
| FFI-ADDRESS-UNKNOWN | 1 | 1 | 0 |
| FFI-UNANNOTATED-OWNERSHIP | 10 | 0 | -10 |
| NONE-DEREF | 1 | 0 | -1 |

## 4. THE REPAIRS

### 4.1 THE PATTERN TEST WAS NOT AN OPERATOR

`x is None` is an operator in MoonBit. MEASURED on the toolchain: the
compiler's own diagnostic for `x is Some(v) == true` says "Operator `is` and
`==` are ambiguous, add parenthesis to disambiguate", and it reports no such
warning for `x is Some(v) && v > 0`, so `is` binds tighter than `&&` and
sits at the same level as `==`.

The LEXER reads `is` as an IDENTIFIER -- `is` starts with a letter -- and the
expression parser only looked for an operator among the operator TOKENS. So
`whole is None` was read as the expression `whole`, and `is None` was
swallowed as an unmodelled tail. The condition said nothing, so the branch
the test selects was never narrowed.

Three things were wrong with that, and all three are repaired:

1. **The parser** now reads `is` as an operator. Its right operand is a
   PATTERN, and the pattern is kept as the expression it is written as, so
   `None` and `Some(v)` are still told apart.
2. **The facts** (`eva_refine_cond`) are narrowed on each branch: `x is None`
   holding means x IS None, and `x is Some(_)` holding means x is NOT None.
   Only a name that MAY already be None is touched -- a name with no fact is
   either not an Option or an Option that is definitely `Some`, and
   narrowing it would invent a None-ness the program does not have.
3. **The join** now follows the rule the abstract state already followed: a
   branch that RETURNS does not reach the code after the `if`, so it must not
   be joined into the state that reaches it. Without this the narrowing was
   thrown away by the join -- which is exactly what the corpus claim was.

The corpus case is `moonbit_TCPDump/src/util/util.mbt:240`: `if whole is
None { return None }` three lines above a `whole.unwrap()`. The claim was
FALSE, and the `NONE-DEREF` family is now empty on the whole corpus.

### 4.2 THE REMAINDER WAS BOUNDED BY THE DIVIDEND

`v % 16` was given the range of the whole `Int32`, because the bound came
from the larger of the two magnitudes. A remainder is bounded by the
DIVISOR. MEASURED on the toolchain: `-7 % 3 = -1`, `7 % -3 = 1`,
`-7 % -3 = -1` -- the remainder keeps the sign of the DIVIDEND and its
magnitude is below the divisor's. So `v % 16` lies in `[0, 15]` when `v` is
not negative, and `digits[v % 16]` is in bounds for a sixteen-element array.

The wrong bound cost three INDEX-OOB claims and two INTEGER-OVERFLOW claims
on the corpus, and it cost one UNREACHABLE claim that was not merely wrong
but INVERTED: in `moonbit_dmalloc/types.mbt:123` the code is

    let r = v % 256
    if r < 0 {
      r + 256
    } else {
      r
    }

and the old bound said `r` is never negative, so the `then` branch was
reported as unreachable. `v % 256` is negative for a negative `v`, so that
branch is reached.

### 4.3 AN OWNERSHIP ANNOTATION NAMED ONE PARAMETER

`#borrow(dev, errbuf)` is ONE attribute that applies to BOTH parameters.
MEASURED on the toolchain: the declaration with both names compiles, and
the declaration with only `#borrow(dev)` is Error [0055] `unannotated_ffi` --
"FFI parameter of pointer type should be annotated with either `#borrow` or
`#owned`" -- ON THE SECOND PARAMETER.

The parser read the first name in the attribute's argument list and dropped
the rest, so every parameter but the first was reported as unannotated. All
TEN claims of the family on the corpus were false, and the family is now
empty.

### 4.4 THE FALSIFICATION

Each repair was put BACK into a copy of the tree and the whole package was
run there. The copy must go red on the tests that cover the repair, and the
control -- the same copy with every repair in place -- must be green.

| repair put back | the copy | the tests that went red |
| --- | --- | --- |
| the pattern test is not an operator again | 3 red | the pattern test is parsed as an operator; the `is None` guard removes the None dereference it guards; the `is Some` test says the then branch holds a Some |
| the facts are joined with a branch that returned | 1 red | the `is None` guard removes the None dereference it guards |
| the remainder is bounded by the dividend again | 1 red | the remainder of a positive value is inside the array it indexes |
| an ownership annotation names one parameter again | 1 red | an ownership annotation that names several parameters annotates all of them |

Every pair has a CONTROL on the other side -- the shape next to the repair
that it must NOT silence -- and the controls stayed green in every run,
including the runs where the repair was put back. The script is
`scripts/qa/workbuddy_falsify.mjs` and it runs in the gate.

## 5. THE VERDICTS

A verdict is a judgement, not a measurement: the check cannot say whether
it is TRUE, so it verifies that the verdict is about a family that WAS
measured, that it appears once, and that it cites a file and a line.

| family | verdict | evidence |
| --- | --- | --- |
| INTEGER-OVERFLOW | true: an unconstrained operand leaves the type's range, and MoonBit wraps it silently | moonbit_AddressSanitizer/leaks.mbt:81 |
| TAINT-INDEX | true in the taint sense: the index is derived from a parameter, which is untrusted input | moonbit_ThreadSanitizer/thread.mbt:175 |
| INDEX-OOB | mixed: three were false and are gone; most of the rest are true or are not provable from a length guard | moonbit_ASLR/cmd/main/main.mbt:24 |
| BUDGET-EXCEEDED | true, and it says what it does not know: the budget was exhausted, so no claim was decided | moonbit_AddressSanitizer/leaks.mbt:150 |
| UNREACHABLE | NOT ESTABLISHED: 35 of the 44 sit in a function whose `match` the frontend cannot model, so their truth is unknown | moonbit_ACG/acg/policy.mbt:256 |
| TAINT-ALLOC | true in the taint sense: the size is read from a tainted value | moonbit_IDA/loader.mbt:86 |
| FFI-TARGET-MISMATCH | true, and the most valuable claim of the round: the module declares `extern "C"` and publishes for wasm, where the toolchain rejects it | moonbit_AddressSanitizer/native/bridge.mbt:22 |
| TAINT-INDEX-RANGE | true: the claim says the observed index was inside the array | moonbit_ASLR/cmd/main/main.mbt:82 |
| DIVISION-BY-ZERO | mixed: the unguarded divisors are true, and the guarded ones are false because the interval domain cannot hold a hole | moonbit_Intune/util.mbt:180 |
| RANGE-VIOLATION | mixed: a size read from a parameter may be negative, and an assertion may fail | moonbit_TCPDump/src/util/util.mbt:121 |
| UNSUPPORTED | true: a tainted value reaches `abort` | moonbit_AddressSanitizer/cmd/leak4/main.mbt:17 |
| FFI-ADDRESS-CONFLICT | true as stated, and hedged: the constant 0x0 is handed to three symbols, and if it is an address at most one of them can own it | moonbit_winappdbg/process.mbt:393 |
| FFI-ADDRESS-UNKNOWN | true as stated, and hedged: the argument is computed here and constant elsewhere | moonbit_winappdbg/session.mbt:188 |
| FFI-UNANNOTATED-OWNERSHIP | every claim was FALSE: the annotation named the parameter and the parser read only its first name | moonbit_TCPDump/src/platform/platform.mbt:76 |
| NONE-DEREF | the one claim was FALSE: the Option is guarded by `if whole is None { return None }` | moonbit_TCPDump/src/util/util.mbt:240 |

## 6. THE CONTROLLED COMPARISON

The two runs read the SAME corpus, and the driver CHECKS that instead of
assuming it: it walks the corpus itself and refuses to write the comparison
if the two runs did not read the same number of files in the same project.
Two different file sets would make the comparison a comparison of two
different programs.

Claim by claim, the two sweeps differ in 18 places: 17 claims are gone and
one is new.

The 17 that are gone:

- 10 `FFI-UNANNOTATED-OWNERSHIP` -- the annotation named the parameter;
- 1 `NONE-DEREF` -- the Option is guarded;
- 3 `INDEX-OOB` -- `digits[v % 16]`, `bytes[i % 16]` and the same shape in
  `moonbit_ThreadSanitizer/model.mbt:418` and
  `moonbit_WireShark/src/capture/demo.mbt:60`;
- 2 `INTEGER-OVERFLOW` -- the remainder is smaller, so the sum after it does
  not leave the type's range;
- 1 `UNREACHABLE` -- the branch is reachable, as `v % 256` of a negative `v`
  is negative.

The one that is new is a TRUE claim that the old parser had dropped:
`moonbit_ThreadSanitizer/thread.mbt:175` ends in `.state is Finished`, and
before the repair the `is` was swallowed as a tail, which turned the WHOLE
statement into an unmodelled expression -- so the index `target.tid` was
never evaluated and never judged. The parse being right brought the code
back, and with it the claim.

AND THE TWO SIDES WERE MEASURED AGAIN AFTER THE TREE WAS FORMATTED AND
RE-MEASURED AGAIN AT THE END OF THE ROUND, and they did not move. The corpus
was swept with the binary this tree builds NOW, and the totals are the ones
above to the digit: **1073** files, **274770** steps, **1321** claims,
**4747** unmodelled statements, **13** families, and the same per-project
rows. The claim-level difference is the same **17 gone and 1 added**, with
the same rule for each. The measurement was ALSO re-run at the end of the
round with the driver `scripts/qa/workbuddy_measure.mjs`, and the artefact
it wrote is **identical** to the committed one in every counter, every
family, every layer and every row. So the numbers in this report are the
numbers this tree produces, not the numbers a tree that has since been
reformatted produced.

## 7. WHAT IS STILL OPEN

These are measured, not guessed, and they are the next round's list.

1. **A `match` the frontend cannot model leaves the facts STALE.** The
   parser skips a `match` whole -- arms, assignments and all -- and the
   abstract layer then carries the facts it had BEFORE the skip. So a name
   assigned inside a `match` keeps its old value, and a branch that the
   match could have made reachable is reported as unreachable. 35 of the 44
   `UNREACHABLE` claims are in such a function; the example is
   `moonbit_ACG/acg/policy.mbt:256`, where `allow_override = true` happens
   inside a `match` the analyser skipped. The repair is to invalidate the
   names a skipped construct may have assigned, and the parser can find
   them in the tokens it already has.
   **AND THE ROUND'S OWN REPAIRS MEASURED IT ON THE ECOSYSTEM.** With the `is`
   test parsed, `moonbitlang/x`'s `Zone::from_windows_rules` is read to its
   end for the first time, and the three `records.push(...)` calls it makes
   are inside a `match` the frontend still skips -- so the analyser believes
   the array is EMPTY (`index [0,0] vs length [0,0]`) and files one
   `UNREACHABLE` and three `INDEX-OOB` claims that are FALSE. MEASURED on a
   three-case probe: a push inside a `match` leaves the array's length at
   `[0,0]`, and the same push inside an `if` leaves it at `[0,1]`, so the
   length the analyser knows is stale. The program cannot reach that state:
   the guards that make `rules` non-empty are inside a DIFFERENT `match` --
   the one over `first_year` -- and that one is not modelled either, so the
   analyser cannot see that the loop's array is non-empty. Four false claims
   in one function, and the repair is the one this item already names.
2. **A `.length()` guard does not bound the index it guards.** The classic
   `if i + 1 < args.length() { args[i + 1] }` is reported as an
   out-of-bounds index: the refinement machinery compares a NAME with a
   number, not an expression with a length. 58 of the 201 `INDEX-OOB`
   claims have this shape.
3. **The interval domain cannot hold a hole.** `if total == 0 { 0 } else {
   (part * 100) / total }` divides by a value the domain still says may be
   zero, because "not zero" is not an interval. The `DIVISION-BY-ZERO`
   claims on such a divisor are false.
4. **The pattern's binding is not bound.** In MoonBit `x is Some(v)` binds
   `v` for the rest of the expression and for the branch. The analyser reads
   the pattern and uses the `None`/`Some` distinction, but it does not bind
   `v`, so a body that reads `v` sees an unknown value.
5. **51 functions were not decided.** The `BUDGET-EXCEEDED` family says so
   honestly -- the step budget or the recursion depth was exhausted, so no
   claim about the rest of the function was made. It is a coverage report,
   not a defect report.
