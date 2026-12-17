///|
/// THE SELF-SCAN'S CLAIMS ABOUT THIS SOURCE, AND THE GUARDS THAT ANSWER
/// THEM.
///
/// MEASURED (2026-12-17), at level 3: the analyser over its own source
/// reports 341 findings in `src/` and `src/command/` -- and every one of them
/// is answered by something that is IN the source.  Most are MAY-claims
/// about an index, a divisor or an arithmetic result, answered by a guard;
/// the 165 `BUDGET-EXCEEDED` claims are COVERAGE claims, and they say
/// what they do not know: the step budget ran out, so no claim about the
/// rest of that function was decided.  None of them is a defect.
///
/// AND THE COUNT MOVED FROM 276 TO 341 IN THE ROUND THAT ANSWERS THE
/// OPENSSL QA (2026-12-17).  The step budget is now attributed to the ENTRY
/// FUNCTION whose trial owns the counter, not to the innermost callee that
/// happened to be executing when it ran out (open defect 4.1): the claim,
/// its file, line and function name are the entry function's, so 78 new
/// entry functions now carry their own budget claim and 6 callee rows leave
/// (`ffi.mbt ffi_signature`, `ffi.mbt ffi_check_signature_conflicts`,
/// `lexer.mbt hole_bodies_in`, `parser.mbt parse_attr`, `report.mbt
/// top_funcs`, `conc.mbt conc_last_part`).  The family totals move:
/// BUDGET-EXCEEDED 145 -> 165, INDEX-OOB 26 -> 71 (`report.mbt
/// cluster_table` adds 41 and `report.mbt family_table` grows 11 -> 15 for
/// the Test column), TAINT-INDEX 36 -> 35, TAINT-INDEX-RANGE 2 -> 3,
/// INTEGER-OVERFLOW 63 -> 63, INVALID-CAST 3 -> 3, DIVISION-BY-ZERO 1 -> 1.
///
/// AND THE COUNT MOVED FROM 271 TO 276 IN THE FOLLOW-UP TO THE CAUSALNEX
/// QA.  MEASURED on this tree: the early-return refinement of `if v ==
/// 2147483647 { return ... }` narrows the false branch to `v <= 2147483646`,
/// so `sat_inc`'s `v + 1` can no longer overflow -- that row leaves
/// (`abs.mbt sat_inc INTEGER-OVERFLOW` 1 -> 0).  The new unsupported-shape
/// walker adds five step-budget claims (`cfg.mbt expr_has_unknown` 5 x
/// BUDGET-EXCEEDED) and the nested-array candidate walk adds one
/// (`value.mbt array_candidates` 1 x BUDGET-EXCEEDED): +6 - 1 = +5,
/// 271 -> 276.  The new `qa_round10_wbtest.mbt` tests make no claim of their
/// own.
///
/// AND THE COUNT MOVED FROM 269 TO 271 IN THE ROUND THAT ANSWERS THE
/// CAUSALNEX QA.  MEASURED on 2026-12-16: the two new helpers in
/// `relation.mbt` that walk a product's factors make one step-budget claim
/// each (`collect_prod_factors` and `prod_is_pure_names`), and the two
/// `eva.mbt` rows moved with the walkers `abs_binop` drives
/// (`eva_width_of_expr` 3 -> 4, `eva_width_of_type` 1 -> 0).  The new
/// `qa_round10_wbtest.mbt` file makes no claim of its own.  The move is
/// 271 - 269 = +2.  The round also makes the 15 L2-abstract `TAINT-INDEX`
/// claims `unknown` instead of `certain`; the register counts claims, not
/// verdicts.
///
/// AND THE COUNT MOVED FROM 270 TO 269 WHEN THE PIPE OPERATOR BECAME A CALL.
/// MEASURED on the round that reads `|>`: the new `&& (dot || pipe)` condition
/// in `parser.mbt P::swallow_expr_tail` is folded to a known `false` by the
/// interpreter's `||` rule when both sides are unknown (its right operand
/// defaults to false), so the branch that kept the abstract loop running is
/// jumped over under the synthesized input and the function no longer
/// exhausts its 2,000-step budget; its one `BUDGET-EXCEEDED` claim is the
/// claim that leaves (`BUDGET-EXCEEDED` 138 -> 137).  The round's new source
/// -- the helper `parser.mbt P::next_line_starts_with_pipe` and the file
/// `pipe_operator_wbtest.mbt` -- adds no claim: the move is 269 - 270 = -1,
/// and every other row is where it was.
///
/// AND THE COUNT MOVED FROM 268 TO 270 WHEN THE `UL` SUFFIX AND HEX `_`
/// SEPARATORS BECAME PART OF ONE LITERAL TOKEN.  MEASURED on the round that
/// reads `0UL` as one `UInt64` literal: `take_int_suffix` gained the
/// two-character branch, so the offsets it adds carry two more
/// `INTEGER-OVERFLOW` claims (`i + 1` in the look-ahead at line 80 and the
/// returned `(i + 2, col + 2)` pair at line 81; the old single-character
/// offset is the third).  The move is 270 - 268 = +2, both in
/// `lexer.mbt take_int_suffix` (1 -> 3).
///
/// AND THE COUNT MOVED FROM 264 TO 268 WHEN `catch` / `noraise` HANDLER
/// BLOCKS BECAME ARMS (`ExprKind::ECatch`).  MEASURED on the round that reads
/// a handler block as arms: the arm reader is ONE helper again, so the three
/// `INTEGER-OVERFLOW` claims of `parser.mbt P::parse_match_arms` (3 -> 0) are
/// the three of `parser.mbt P::parse_arm_block` now (3: `open + 1`,
/// `prev_arrow + 1`, `end + 1`), and the new `parser.mbt P::parse_handler_arms`
/// carries two of its own (`open + 1`, `end + 1`; both offsets come from
/// `match_block_end`).  The walkers that now enter a handler's base and arms
/// spend steps there: `interp.mbt eval` 3 -> 4, `ifds_spike_wbtest.mbt
/// spike_taint_of` 2 -> 5 and `spike_scan_expr` 1 -> 3, and the new `ECatch`
/// arm of `try_catch_wbtest.mbt trycatch_expr_code` is itself a recursion
/// depth claim (0 -> 1), while `memory.mbt mem_collect_names` 6 -> 5 and
/// `ifds_spike_wbtest.mbt spike_union` 2 -> 0, `spike_value_taint` 1 -> 0 and
/// `spike_container_kind` 1 -> 0 stopped being where the budget ran out
/// (their callers spend it before reaching them).  The move is
/// 268 - 264 = +4: +2 `INTEGER-OVERFLOW` (3 moved + 2 new - 3 old) and
/// +2 `BUDGET-EXCEEDED` (+1 - 1 + 1 + 3 + 2 - 2 - 1 - 1 = +2).
///
/// AND THE COUNT MOVED FROM 245 TO 264 WHEN AN `if` IN EXPRESSION POSITION
/// BECAME AN EXPRESSION SITE, AND THE NINETEEN MORE THAT CAME ARE THE PRICE OF
/// READING ITS BRANCHES.  MEASURED on the round that reads `if` as an
/// expression (`ExprKind::EIf`): the then and else blocks are parsed and
/// evaluated now, so the step budget is spent on their statements -- 136 of
/// the 264 claims are `BUDGET-EXCEEDED`, all of them COVERAGE claims.  The
/// move is 264 - 245 = +19: 16 new claims on functions of the round and on
/// existing walkers that now enter the branch blocks (`conc.mbt
/// conc_last_part` 1, `ffi.mbt ffi_is_length_preserving_constructor` 1,
/// `ifds_spike_wbtest.mbt spike_union` 2, `spike_value_taint` 1,
/// `spike_container_kind` 1, `ipc.mbt ipc_is_reader_op` 1, `ipc_is_peek_op`
/// 1, `parser.mbt render_tokens` 4, `P::last_tok` 1, `P::arm_pattern` 1,
/// `eva.mbt eva_check_uninit_read` 1, `report.mbt name_list` 1); 15 more on
/// ten existing rows (`abs.mbt refine_into` 1 -> 3, `rel_upper` 1 -> 3,
/// `contract.mbt prove_expr` 1 -> 4, `eva.mbt eva_refine_cond` 1 -> 2,
/// `interp.mbt run_function` 1 -> 2, `lockstep.mbt lockstep_collect_arms` 3
/// -> 4, `memory.mbt mem_collect_names` 4 -> 6, `parser.mbt P::arm_pattern`
/// TAINT-INDEX 1 -> 2, `pkgscope.mbt pkg_targets_map` 9 -> 10, `value.mbt
/// synthesize` 1 -> 2); and 12 fewer on eight existing rows (`contract.mbt
/// eval_tri` 3 -> 1, `ifds_spike_wbtest.mbt spike_scan_expr` 3 -> 1,
/// `spike_taint_of` 4 -> 2, `interp.mbt eval` 5 -> 3, `ipc.mbt
/// ipc_find_io_call` 3 -> 2, `ipc_find_peek` 3 -> 2, `interp.mbt
/// unique_reads` 1 -> 0, `relation.mbt length_bounds_of` 1 -> 0):
/// 16 + 15 - 12 = 19.  The new arithmetic claims are the analyser's own
/// MAY-claims on the round's new source: `k = k + 1` in `eva_check_uninit_read`
/// under `k <= ih && k < len`, `names.length() - cap` in `name_list` under
/// `names.length() > cap`, and `pat_len = ... guard_at - pat_from` in
/// `P::arm_pattern`.  The two gone were COVERAGE claims whose functions were
/// shortened by the new branches: they no longer cross the step budget.
///
/// AND THE COUNT MOVED FROM 199 TO 245 WHEN A `match` IN EXPRESSION POSITION
/// BECAME AN EXPRESSION SITE.  MEASURED on the round that reads `match` as an
/// expression (`ExprKind::EMatch`): the arms of the 239 expression matches in
/// this source are parsed and evaluated now, so the step budget is spent on
/// arm bodies -- 125 of the 245 claims are `BUDGET-EXCEEDED`, all of them
/// COVERAGE claims.  The move is 245 - 199 = +46: 29 claims on nine new
/// functions of the round (`index_expr_stmts`, `expr_has_break_or_return`,
/// `expr_has_gap`, `conc_expr_sub_stmts`, `contract_collect_arms`,
/// `ffi_collect_arm_bodies`, `ipc_collect_arm_bodies`,
/// `lockstep_collect_arms`, `mem_expr_arm_bodies`), 13 claims on ten
/// existing functions that now cross their budget while walking arm bodies
/// (`expr_diverges`, `expr_ends_the_program`, `rel_upper`,
/// `conc_find_spawns_in_expr`, `interval_of`, `eva_width_of_type`,
/// `const_of_expr`, `spike_is_numeric`, `unique_reads`, `length_bounds_of`),
/// 7 more on nine existing rows that moved up or down (`absorb_fact` 1 -> 2,
/// `eval` 3 -> 5, `ffi_signature` 1 -> 2, `ipc_find_io_call` 1 -> 3,
/// `ipc_find_peek` 1 -> 3, `spike_scan_expr` 2 -> 3, `spike_taint_of` 3 -> 4,
/// `eval_tri` 5 -> 3, `run_function` 2 -> 1; `ffi_signature` moved when the
/// FFI walker's per-arm state copying lengthened the function it walks), and
/// 3 gone (`ipc_find_io_in` 1, `value.mbt
/// array_candidates` 1, and `parser.mbt P::count_match_arms` 1, whose
/// function was retired when reading the arms replaced scanning for them).
/// 29 + 13 + 7 - 3 = 46.  Every other row, including `parser.mbt
/// parse_attr`, is where it was.
///
/// AND THE COUNT MOVED FROM 198 TO 199 WHEN THE OVER-READ OF A MATCH GUARD
/// WAS ANSWERED.  A match arm's guard `if code >= 400 => call(...)` was read
/// as an arrow lambda and its body was then parsed a second time from the
/// `=>` (see `interp_read_at` in `parser.mbt`), so a hole in that body was
/// taken back twice and `unsupported_expressions` fell BELOW the shape sum.
/// Remembering the token position is one array write in `parse_primary`, and
/// the self-scan answers it with one new claim: `TAINT-INDEX` on
/// `p.interp_read_at[at]`, bounded on the same line by `at >= 0 && at <
/// p.interp_read_at.length()`.  198 + 1 = 199.
///
/// AND THE COUNT MOVED FROM 197 TO 198 WHEN THE INTERPOLATION HOLES BECAME
/// EXPRESSION SITES.  MEASURED on the round that reads a `\{...}` hole as an
/// expression: the four walkers that now recurse into a hole's expressions
/// (`expr_ffi_calls` in `ffi.mbt`, `ipc_find_io_call` in `ipc.mbt`) spend
/// steps on the holes of this source's own interpolated strings, so the
/// step-budget claim on `expr_ffi_calls` went 3 -> 4 and the crossing on
/// `ipc_find_io_call` moved into its callee `ipc_find_io_in` (3 -> 1, plus
/// 1 on `ipc_find_io_in`), and `hole_bodies_in` -- the new lexer function
/// that walks a chunk's text -- is itself a step-budget claim (1).  The
/// net is 197 - 2 + 1 + 1 + 1 = 198.  Every other row, including
/// `parser.mbt parse_attr`, is where it was: the pre-loop declaration in
/// `parse_file` was left there and the read holes are subtracted after the
/// loop, for that measured reason.
///
/// AND THE COUNT MOVED FROM 160 TO 197 WHEN THE PACKAGE'S OWN STEP BUDGET
/// MOVED FROM 100,000 TO 400,000, AND THE THIRTY-SEVEN THAT CAME ARE THE
/// PRICE OF LOOKING AT EVERY FUNCTION.  MEASURED, the analyser and the tree
/// held apart, with one variable changed: the same analyser reading THIS
/// tree at the old budget makes 160 claims and does not make the
/// thirty-seven; the same analyser reading THIS tree at the new budget makes
/// 197 and makes them.  The round that made the analyser MODEL a `match`
/// made every arm cost steps to read, and the package's budget was sized for
/// a tree that did not read them -- so the scan stopped before the end of
/// the module, and the functions past the stop said nothing at all.  A
/// function the scan never reached is not a clean function: it is a
/// function nobody looked at.  Twenty-nine of the thirty-seven are
/// `BUDGET-EXCEEDED`, and they are COVERAGE claims -- the rest of those
/// functions was not executed, so no claim about it was decided.  The other
/// eight are MAY-claims about an index, and in three of them the key is a
/// NAME -- the map is keyed by the name, not by a position, so the write is
/// into the map and not into an array.  In the others the index belongs to
/// somebody else: the line number `contract_above` walks down from, the
/// counter into the token array, and the parameter index the minimiser's own
/// two lists are built in pairs for.
///
/// AND THE FOUR THAT WENT IN THE LAST MEASUREMENT CAME BACK, AND THAT IS THE
/// POINT.  `ffi_check_signature_conflicts`, `parse_file`, `top_funcs` and
/// `chosen_value` had stopped being claimed: at the old budget the scan
/// never reached them.  A claim a smaller budget could not reach is not a
/// claim that was ANSWERED -- it is a claim that was never made, and the
/// honest reading of that is "the analyser did not look", not "the code is
/// clean".  The budget is raised, the claims are back, and they say the same
/// thing they said before: the step budget ran out inside those functions,
/// so no claim about the rest of them was decided.
///
/// AND THE COUNT MOVED FROM 116 TO 160 IN THE MATCH-MODELLING ROUND, AT THE
/// OLD BUDGET, AND THE FORTY-FOUR THAT CAME ARE THE PRICE OF READING MORE.
/// The round made the analyser MODEL a `match` -- the subject, the arms, the
/// names the patterns bind -- so the arms are read now, and the arms are
/// where this source keeps its recursion: the functions the round's own new
/// code calls are the ones that spend the step budget.  Twenty-three of the
/// new claims are `BUDGET-EXCEEDED`, and they are COVERAGE claims -- the
/// rest of those functions was not executed, so no claim about it was
/// decided.  The other twenty-one are the analyser's own MAY-claims about
/// the round's new source: the counters that walk the token array
/// (`P::match_arrows`, `P::arm_pattern`, `P::parse_match_arms`) claim what
/// the parser has always claimed about an index it walks, and the guard is
/// the same one the lexer's offsets have answered since the lexer was
/// written.
///
/// AND THE COUNT MOVED FROM 105 TO 116 IN THE MATCH-ARM ROUND, AND THE ELEVEN
/// THAT CAME ARE THE ROUND'S OWN NEW SOURCE.  The round added four functions
/// to the parser that walk the token array -- the block a `match` opens, the
/// block it closes, the arms between them, and the separator before an arm --
/// and they claim what the parser has always claimed about an index it walks:
/// the index is a counter into the token array, and the depth is a count of
/// the brackets.  The analyser cannot carry that the count is small, so it
/// makes the claim; the guard is the same one the lexer's offsets have
/// answered since the lexer was written.
///
/// AND THE COUNT MOVED FROM 109 TO 105 IN THE LENGTH-GUARD ROUND, AND THE FOUR
/// THAT WENT ARE THE REPAIR'S OWN.  The repair lets the index be provably
/// below the length -- the relation carries the MARGIN, how far below the
/// length the value is at most -- so a claim whose index a guard already
/// bounds is a claim the analyser no longer makes.  It did not make four
/// claims about THIS source any more, and every one of the four was a claim
/// whose guard was already in the source:
///
///   * `util.mbt read_line_at` read `lines[line - 1]` under the guard
///     `line >= 1 && line <= lines.length()` -- the index is inside the
///     array, and the repair says so;
///   * `command.mbt arg_value` read `args[i + 1]` under the guard
///     `i >= 0 && i + 1 < args.length()` -- the same shape;
///   * `value.mbt synthesize` read `per_param[j]` and `per_param[k]` under
///     `n = per_param.length()`, and read
///     `candidates[idxs[j] % candidates.length()]` -- the index was DERIVED
///     from the length, which is the shape the open item's predicate could
///     not reach.  Two of its three claims went; the one that stayed is
///     `idxs[k]`, whose array holds one entry per parameter and whose length
///     the analyser cannot read off the loop that fills it.
///
/// THE TAINT ROWS NEXT TO THEM STAYED, AND THAT IS THE POINT: the repair
/// silences a claim about the BOUNDS of an index, never a claim about who
/// chose it.  `read_line_at` and `arg_value` still report a tainted index,
/// because the index there is still the caller's.
///
/// THE COUNT MOVED FROM 105 TO 108, AND THE THREE THAT CAME ARE THE ROUND'S
/// OWN NEW SOURCE.  `lexer.mbt` gained two functions that take the suffix of
/// a numeric literal, and they advance the offset they are given by one --
/// the same class of claim the lexer has always made about `lex_at` and
/// `lex_block_string`, and the same guard: the index is an offset into the
/// source.  `interp.mbt numeric_result` casts a `Double` to an `Int`, and
/// `Double::to_int` SATURATES: the claim is the one the seeding is honest
/// about, and the answer is the caller's -- the value is the result of an
/// `Int` operation, and the analyser does not carry that into the callee's
/// parameter.
///
/// AND THE COUNT MOVED FROM 108 TO 109 IN THE WORKBUDDY ROUND, AND THE ONE
/// THAT CAME IS THE TREE'S PRICE AND NOT THE ANALYSER'S.  The claim is
/// `ffi_check_signature_conflicts` in `ffi.mbt`, and it says the function's
/// own step budget (2000) was exhausted -- the rest of that function was
/// not executed, so no claim about it was decided.  MEASURED, four runs,
/// with the analyser and the tree held apart: the analyser at `79d7e65`
/// reading the tree at `79d7e65` makes 108 claims and does not make this
/// one; the same analyser reading THIS tree makes 109 and makes it; the same
/// analyser reading the tree at `79d7e65` PLUS the round's new test FILE --
/// and nothing else of the round -- makes 109 and makes it as well; and the
/// analyser with the round's three repairs reading THIS tree makes exactly
/// the same 109, claim for claim, with none added and none dropped.  So the
/// REPAIRS brought no claim here, and the new TEST FILE is what tipped the
/// function over its budget: the analyser analyses its own source, and the
/// analysed program grew.  The claim is a COVERAGE claim and not a defect
/// -- the rest of that function was not looked at -- and the answer is the
/// budget, the way it is for the other six `BUDGET-EXCEEDED` rows below.
///
/// THE REGISTER IS CHECKED, NOT ONLY WRITTEN.  It had drifted: it was
/// measured against 26 claims, and the tree made 29 -- three of them in a
/// function that was added afterwards, and nobody had answered them.
/// `scripts/qa/selfscan_register.mjs` runs the analyser over this source
/// and compares what it says NOW with what the table below says: every
/// claim must be here, with the count that was measured, and every claim
/// here must still be made.
///
/// WHY IT IS 108 NOW, AND WHY THIRTY-FIVE CLAIMS CAME WITH THE SEEDING.
/// It was 35, and the thirty-five that came are all `INTEGER-OVERFLOW` or
/// `INVALID-CAST`.  They came with the parameter SEEDING, and they are the
/// honest price of it:
///
///   * the seed used to be a SAMPLE -- an `Int` parameter started in
///     [-1000000, 1000000], an array's count in [0, 64], a `String` in one of
///     three literals.  A SAMPLE made two things true that are not true of
///     the PROGRAM: that a comparison the sample could not satisfy was
///     UNREACHABLE (it is reachable -- a caller can pass 1000001), and that
///     an arithmetic on a parameter could not overflow (it can).  The seed is
///     the type's WHOLE RANGE now, so the value domain says what the TYPE
///     says, and it says it about arithmetic too.
///
///   * the claims that came are MAY-claims about the result of an arithmetic
///     on a value nobody constrained, and they are TRUE: `max_steps * 20`
///     overflows when the step budget is large enough, `start + 2` overflows
///     when the offset is, `d.to_int()` saturates when the double is larger
///     than the integer type.  The rows below answer them the way the other
///     rows are answered -- with the bound that makes each one harmless IN
///     THIS PROGRAM, named at the site it belongs to.
///
/// The other twenty-seven are not claims that were ANSWERED -- they are
/// claims the analyser STOPPED MAKING, and the two rules that made them are
/// the two this release removed:
///
///   * the DYNAMIC layer's blanket loop rule, which tainted every NUMBER a
///     tainted loop condition read.  The COUNTER of a loop is not one of the
///     tainted values -- the BOUND is -- so every claim that rested on that
///     rule was false.  The ABSTRACT layer never had the rule: its value
///     domain states the relation instead ("the counter's VALUE is bounded by
///     the bound"), so a tainted bound makes a tainted RANGE and not a
///     tainted counter.  The two layers disagreed, and the abstract one was
///     right.  See `docs/qa/IFDS_PHASE1.md`.
///
///   * the inheritance of a container's CONTENTS taint by its LENGTH.  How
///     many elements there are says nothing about the taint of the values in
///     them, so a length is the SIZE's taint and never the contents'.
///
/// THE COUNT HAS MOVED SINCE THAT ROUND: the repairs of the rounds after it
/// added claims of their own, and the gap guard of this round took one away
/// -- the false `INFINITE-LOOP` on `parse_expr`, whose `break` the parser
/// cannot see.
///
/// The claims that are LEFT are the ones that rest on neither rule: an index
/// that is tainted because the VALUE it selects is untrusted, and an index
/// that may be out of bounds because the analyser cannot relate two numbers.
/// The cross-check is in `docs/qa/IFDS_PHASE1.md`.  MEASURED on
/// `riantr/moonbit_openssh@0.2.4`: of the 500 rows the repair removed, 490
/// sit at sites where the abstract layer makes NO tainted-index claim at all
/// -- the dynamic layer had invented them -- and the 10 that do sit at sites
/// where the abstract layer's claim SURVIVES and is STRONGER: it names the
/// parameter, where the one that went away was a warning about a range.
///
/// A CLAIM THAT DISAPPEARED IS NOT A CLAIM THAT WAS ANSWERED, and this
/// table does not pretend otherwise: a row is here if and only if the
/// analyser still makes the claim, and the check FAILS when one of the two
/// disagrees.
///
/// WHY THE COUNT DOUBLED, AND WHY THAT IS THE POINT.  The default scan used
/// to enter only the first 150 functions in file order, and that is not a
/// sample of the module -- it is its FIRST DIRECTORY.  On this tree the cap
/// interpreted 8 of 64 files, all of them in `src/app/`, and made 29 claims
/// about its own source.  The default scan now enters EVERY function,
/// bounded by the module's step budget rather than by a count, so it parses
/// every file of the module and makes its claims about all of them.  The
/// claims about `parser.mbt`, `minimize.mbt`, `contract.mbt`, `analyze.mbt`
/// and `command.mbt` are claims the analyser had never made, because it had
/// never looked at that code.
///
/// AND WHY THE CLAIM COUNTS MOVED AGAIN WHEN THE PER-PACKAGE MODE CAME.
/// The per-package mode added code of its own --
/// `src/app/package.mbt` and the trace splitter in `src/command` -- and the
/// analyser made FIVE new claims about it.  FOUR of them were FIXED rather
/// than registered, because a guard can answer them:
///
///   package.mbt functions_by_package   INDEX-OOB       the read is now guarded
///                                                      by the length of the list
///                                                      that is read
///   command.mbt write_package_traces   TAINT-INDEX    the builders are a MAP
///   command.mbt write_package_traces   TAINT-INDEX-   now -- a package is
///                                  RANGE            NAMED, not indexed, and a
///   command.mbt write_package_traces   INDEX-OOB      name is not an index
///
/// The FIFTH is `parser.mbt parse_file BUDGET-EXCEEDED`, and it is
/// REGISTERED: the interpreter's own 2,000-step budget ran out inside
/// `parse_file`, which is the same family as the `is_op`, `ffi_signature`,
/// `run_function` and `top_funcs` rows below.  A budget cannot be answered
/// by a guard -- the budget IS the bound, and the claim it makes is the
/// honest one: *the rest of this function was not executed, so no claim
/// about it was decided*.  The claim appeared because the tree changed:
/// `SourceFile::new` gained a field, the entry ordinals of every function
/// after it moved, and the interpreter now exhausts its budget one statement
/// later.
///
/// AND WHY THE BUDGET CLAIMS ARE CLAIMS AT ALL.  The RECURSION DEPTH budget
/// is a CLAIM the analyser makes, not a truncation it makes silently.
/// `parser.mbt` is a recursive-descent parser: `parse_if` calls
/// `parse_expr`, and when the analyser interprets its OWN source it follows
/// THAT call chain -- its own recursion -- six levels deep before the depth
/// budget stops it.  The claim is REGISTERED, and it is the same family as
/// the step-budget rows above: a budget cannot be answered by a guard,
/// because the budget IS the bound, and the honest claim is *the call chain
/// was not followed past this depth, so no claim about the rest of it was
/// decided*.
///
/// BEFORE THE FIX, THAT TRUNCATION WAS SILENT.  The value the call would have
/// returned was simply absent, and an absent claim is indistinguishable from a
/// decided and clean one -- so a recursive module and a clean one produced the
/// same report.  The fix is in `src/app/interp.mbt`: the depth guard now
/// reports what it could not decide, with the same family and the same
/// UNDECIDED verdict as the step budget above it.
///
/// AND THE STEP-BUDGET ROW MOVED A FOURTH TIME, AND THIS TIME THE TRACE NAMES
/// THE CALL THAT DID IT.  MEASURED on the round that counted string
/// interpolations: the `parser.mbt` row below used to say `parse_file` and it
/// now says `parse_attr` -- and neither function's first statement changed.
/// The trace says why: the six events before the claim are `parse_file`
/// executing, the last of them `call parse_file src/app/parser.mbt:3157
/// parse_attr p`, and then `enter parse_attr` at 2,731; the claim is billed to
/// the callee at 2,732, its FIRST statement.  So the counter was already at
/// 2,000 when the call at 3,157 entered the callee: the row records WHERE THE
/// CROSSING HAPPENED, not a function that is hard to analyse -- which is what
/// the three earlier moves said too.
///
/// MEASURED with the two binaries crossed over the two trees, so that the tree
/// and the analyser are not the same variable -- and measured on the tree that
/// carried the declaration (`c5e92cb`), BEFORE the merge: the master binary
/// reading that tree and that tree's binary reading it agree on the whole claim
/// set (254 findings, 78 `BUDGET-EXCEEDED`, `parser.mbt` = `P::swallow_expr_tail`,
/// `parse_if`, `parse_attr`), and that tree's binary reading the `2d86a59`
/// snapshot reproduces the published row exactly (`parse_file`, 3,092).  So the
/// TREE moved the claim and the analyser did not.  A control says it is not the
/// file getting longer either: appending an unrelated function to that
/// snapshot leaves the claim on `parse_file` (256 findings, the same 78 budget
/// claims).  What moved it is work at the top of `parse_file` -- the
/// interpolation count -- spending the trial's steps before the call at 3,157.
///
/// AND THE MERGE DID NOT MOVE THE ROW BACK.  The counts above are dated to the
/// tree they were measured on; what the merged tree asserts is the register
/// below, and `scripts/qa/selfscan_register.mjs` compares it with what the
/// analyser says NOW -- on the merged tree that is 197 claims about this
/// module's own source, and "the register and the analyser agree about every
/// claim".
///
////
/// The list below is THE REGISTER: what the analyser claims, and what makes
/// the claim false.  A claim that is registered is a claim that has been
/// looked at; a claim that is NOT registered is a claim nobody has answered,
/// and that is the kind that hides a real defect.
///
///   site                                  claims                the guard
///   abs.mbt sat_dec                       INTEGER-OVERFLOW      `v == -2147483647 - 1`
///   abs.mbt run_abstract                  INTEGER-OVERFLOW      the step budget is twenty
///                                                               times a count the tool
///                                                               sets itself
///   abs.mbt record_range                  TAINT-INDEX           the name is the one the range
///                                                               was recorded for, and the
///                                                               caller chose it
///   abs.mbt refine_into                   2 x BUDGET-EXCEEDED   the interpreter's step budget
///                                                               and the recursion depth
///                                                               budget: the function is recursive
///   abs.mbt abs_eval                      2 x BUDGET-EXCEEDED   the interpreter's step budget
///                                                               and the recursion depth
///                                                               budget: the function is
///                                                               recursive, and it reads
///                                                               the arms of a match now
///   abs.mbt expr_diverges                 BUDGET-EXCEEDED       the recursion depth budget: the
///                                                               function reads the arms of a match
///                                                               expression now
///   abs.mbt expr_ends_the_program         BUDGET-EXCEEDED       the recursion depth budget, for
///                                                               the same reason
///   abs.mbt rel_upper                     2 x BUDGET-EXCEEDED   the interpreter's step budget
///                                                               and the recursion depth
///                                                               budget: the call chain passes
///                                                               through the arm walker
///   abs.mbt abs_binop                       BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   abs.mbt abs_stmt                        BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   abs.mbt index_is_below_length           BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   abs.mbt refine_cond                     BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   analyze.mbt count_expr_calls          2 x BUDGET-EXCEEDED   the interpreter's step budget
///                                                               and the recursion depth
///                                                               budget: the function counts
///                                                               the calls in an expression and
///                                                               recurses into it
///   analyze.mbt index_expr_stmts         2 x BUDGET-EXCEEDED   the interpreter's step budget
///                                                               and the recursion depth budget:
///                                                               the function walks an expression
///                                                               for statement sites and enters
///                                                               each arm's body
///   analyze.mbt count_calls_in              BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   analyze.mbt index_stmt_expr_stmts       BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   analyze.mbt index_stmts                 BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   cfg.mbt expr_has_break_or_return      2 x BUDGET-EXCEEDED   the interpreter's step budget
///                                                               and the recursion depth budget:
///                                                               the function walks an expression
///                                                               for a break or a return and
///                                                               enters each arm's body
///   cfg.mbt expr_has_gap                  2 x BUDGET-EXCEEDED   the same walk, for a gap that
///                                                               ends a block
///   cfg.mbt expr_has_unknown              2 x BUDGET-EXCEEDED   the interpreter's step budget:
///                                                               the walker recurses into
///                                                               every expression shape
///   cfg.mbt arms_have_unknown               BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   cfg.mbt exprs_have_unknown              BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   cfg.mbt has_break_or_return             BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   cfg.mbt has_gap                         BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   cfg.mbt stmt_expr_has_break_or_return   BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   cfg.mbt stmt_expr_has_gap               BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   cfg.mbt stmt_has_unknown                BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   cfg.mbt stmts_have_unknown              BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   if_expr_wbtest.mbt ifexpr_ffi_count     BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   match_expr_wbtest.mbt matchexpr_ffi_count  BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   package_wbtest.mbt two_package_ast      BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   plus_size_wbtest.mbt plus_contents_srcs  BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   plus_size_wbtest.mbt plus_count         BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   plus_size_wbtest.mbt plus_count_bounded  BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   plus_size_wbtest.mbt plus_eval          BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   plus_size_wbtest.mbt plus_size_srcs     BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   qa_round11_wbtest.mbt r11_ffi_count     BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   qa_round11_wbtest.mbt r11_ffi_model     BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   util.mbt read_line_at                 TAINT-INDEX-RANGE     `line >= 1 &&`
///                                         TAINT-INDEX           `line <= length`
///   util.mbt format_double                2 x INVALID-CAST      the `d.abs() < 1.0e15`
///                                                               guard bounds the cast
///   value.mbt array_candidates            BUDGET-EXCEEDED       the interpreter's step budget:
///                                                               the function walks a
///                                                               nested array type's
///                                                               element candidates
///   value.mbt synthesize                  2 x INDEX-OOB         `idxs` holds one
///                                                               entry per parameter,
///                                                               so `k` is inside it;
///                                                               the analyser cannot
///                                                               read that length off
///                                                               the loop that fills it
///   interp.mbt sort_values                4 x INDEX-OOB         `j + 1 < len - i`
///   interp.mbt numeric_result             INVALID-CAST          the cast
///                                                               `Double::to_int`
///                                                               saturates; the value is
///                                                               the result of an `Int`
///                                                               operation at the call
///                                                               site, and the analyser
///                                                               does not carry that into
///                                                               the callee's parameter
///   interp.mbt run_function               BUDGET-EXCEEDED   the interpreter's step budget
///   interp.mbt eval                       2 x BUDGET-EXCEEDED   the interpreter's step budget
///                                                               and the recursion depth budget: the arms of a match expression and the branches of an if expression are read now
///   interp.mbt exec_stmt                    BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   interp.mbt run_function_by_name         BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   conc.mbt conc_cycle_key               TAINT-INDEX           `(min+i) % len`
///                                         INDEX-OOB             and `len != 0`
///                                         INTEGER-OVERFLOW      `(min+i) % len` is one
///                                                               index in `0..<len`
///   conc.mbt conc_cycle_walk              DIVISION-BY-ZERO      the loop bound
///                                         2 x INDEX-OOB         `0..<len`
///                                         INTEGER-OVERFLOW      `(min+i) % len` is one
///                                                               index in `0..<len`
///   conc.mbt conc_collect_calls_in        2 x BUDGET-EXCEEDED   the interpreter's step budget
///   conc.mbt conc_param_cells_in_expr     2 x BUDGET-EXCEEDED   the interpreter's step budget
///   conc.mbt conc_expr_sub_stmts          2 x BUDGET-EXCEEDED   the interpreter's step budget
///                                                               and the recursion depth budget:
///                                                               the function collects the
///                                                               statement lists inside an
///                                                               expression's match arms
///   conc.mbt conc_find_spawns_in_expr     2 x BUDGET-EXCEEDED       the recursion depth budget: the
///                                                               function reads the arms of a match
///                                                               expression now
///   contract.mbt contract_above           5 x INTEGER-OVERFLOW  `k >= 0 && k < lines.len`:
///                                                               the line number is the index
///                                         2 x TAINT-INDEX       the index is derived from
///                                                               `start_line`, a parameter of a
///                                                               published function, so the
///                                                               taint is the caller's
///   contract.mbt prove_expr               2 x BUDGET-EXCEEDED   the interpreter's step budget
///                                                               and the recursion depth
///                                                               budget: the function is recursive
///   contract.mbt bound_lo                 TAINT-INDEX           the key is a name, and the map
///                                                               is keyed by the name rather
///                                                               than by a position
///   contract.mbt bound_hi                 TAINT-INDEX           the key is a name, and the map
///                                                               is keyed by the name rather
///                                                               than by a position
///   contract.mbt absorb_fact              2 x BUDGET-EXCEEDED   the interpreter's step budget
///                                                               and the recursion depth budget
///   contract.mbt eval_tri                 2 x BUDGET-EXCEEDED       the interpreter's step budget
///                                                               and the recursion depth
///                                                               budget: the triangle is
///                                                               evaluated over the expression
///   contract.mbt subst                    2 x BUDGET-EXCEEDED   the interpreter's step budget
///                                                               and the recursion depth
///                                                               budget: the substitution is
///                                                               walked over the expression
///   contract.mbt contract_collect_arms    2 x BUDGET-EXCEEDED   the interpreter's step budget
///                                                               and the recursion depth budget:
///                                                               the function collects the
///                                                               statement lists of an expression's
///                                                               match arms
///   contract.mbt interval_of              2 x BUDGET-EXCEEDED   the recursion depth budget: the
///                                                               function evaluates an expression
///                                                               that now reads match arms
///   contract.mbt add_vc                     BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   contract.mbt assigned_names             BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   contract.mbt assigned_names_of_stmt     BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   contract.mbt collect_expr_vcs           BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   contract.mbt contract_stmt_arm_bodies   BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   contract.mbt prove_from_facts           BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   command.mbt arg_value                 TAINT-INDEX           `i >= 0 &&`
///                                         2 x INTEGER-OVERFLOW  `i >= 0 &&`
///   eva.mbt eva_width_of_expr             2 x BUDGET-EXCEEDED   the interpreter's step budget
///                                                               and the recursion depth
///                                                               budget
///   eva.mbt eva_refine_cond               2 x BUDGET-EXCEEDED   the interpreter's step budget
///                                                               and the recursion depth
///                                                               budget
///   eva.mbt eva_check_uninit_read         INTEGER-OVERFLOW      `k <= ih && k < len`: the
///                                                               counter `k = k + 1` is bounded
///                                                               by the range and the length
///   eva.mbt eva_check_overflow              BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   ffi.mbt ffi_is_length_preserving_constructor
///                                          BUDGET-EXCEEDED       the recursion depth budget: the
///                                                               call chain passes through
///                                                               norm_name
///   ffi.mbt expr_ffi_calls                BUDGET-EXCEEDED   the interpreter's step budget;
///                                                               one more after it recursed into a
///                                                               hole's expressions
///   ffi.mbt expr_mentions                 BUDGET-EXCEEDED       the recursion depth budget
///   ffi.mbt find_decl                     BUDGET-EXCEEDED       the recursion depth budget
///   ffi.mbt root_name                     BUDGET-EXCEEDED       the recursion depth budget
///   ffi.mbt const_of_expr                 2 x BUDGET-EXCEEDED   the interpreter's step budget
///                                                               and the recursion depth budget:
///                                                               the constant folder walks an
///                                                               expression
///   ffi.mbt ffi_collect_arm_bodies        2 x BUDGET-EXCEEDED   the interpreter's step budget
///                                                               and the recursion depth budget:
///                                                               the helper collects the statements
///                                                               of an expression's match arms
///   ffi.mbt analyze_ffi                     BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   ffi.mbt ffi_expr_arm_bodies             BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   ffi.mbt ffi_region_base                 BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   ffi.mbt ffi_scan_allocation             BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   ffi.mbt ffi_scan_stmt                   BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   ffi.mbt ffi_stmt_calls                  BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   ffi.mbt ffi_visit_stmt                  BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   ifds_spike_wbtest.mbt spike_get       BUDGET-EXCEEDED       the recursion depth budget
///   ifds_spike_wbtest.mbt spike_taint_of  BUDGET-EXCEEDED   the interpreter's step budget
///   ifds_spike_wbtest.mbt spike_collect_names
///                                         2 x BUDGET-EXCEEDED   the interpreter's step budget
///                                                               and the recursion depth
///                                                               budget: the names are collected
///                                                               by walking the expression
///   ifds_spike_wbtest.mbt spike_scan_expr 2 x BUDGET-EXCEEDED   the interpreter's step budget
///                                                               and the recursion depth
///                                                               budget: the expression is
///                                                               walked for tainted names
///   ifds_spike_wbtest.mbt spike_is_numeric BUDGET-EXCEEDED      the interpreter's step budget
///   ifds_spike_wbtest.mbt spike_report_index
///                                         TAINT-INDEX           the key is a name the tool
///                                                               built itself, and the map is
///                                                               keyed by the name rather than
///                                                               by a position
///   ifds_spike_wbtest.mbt spike_apply_rule  BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   ifds_spike_wbtest.mbt spike_bind        BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   ifds_spike_wbtest.mbt spike_bind_op     BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   ifds_spike_wbtest.mbt spike_edge_adjust  BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   ifds_spike_wbtest.mbt spike_names_of    BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   ifds_spike_wbtest.mbt spike_transfer    BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   ifds_spike_wbtest.mbt spike_value_taint  BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   ipc.mbt ipc_last_part                 TAINT-INDEX-RANGE     `i >= 0`
///   ipc.mbt ipc_base_name                 2 x BUDGET-EXCEEDED   the interpreter's step budget
///   ipc.mbt ipc_find_peek                 BUDGET-EXCEEDED   the interpreter's step budget
///                                                               and the recursion depth budget:
///                                                               the function reads the arms of
///                                                               a match expression now
///   ipc.mbt ipc_is_reader_op              BUDGET-EXCEEDED       the recursion depth budget: the
///                                                               call chain passes through
///                                                               ipc_reader_ops
///   ipc.mbt ipc_is_peek_op                BUDGET-EXCEEDED       the recursion depth budget: the
///                                                               call chain passes through
///                                                               ipc_peek_ops
///   ipc.mbt ipc_find_io_call              BUDGET-EXCEEDED   the interpreter's step budget
///                                                               and the recursion depth budget:
///                                                               the function reads the arms of
///                                                               a match expression now
///   ipc.mbt ipc_collect_arm_bodies        2 x BUDGET-EXCEEDED   the interpreter's step budget
///                                                               and the recursion depth budget:
///                                                               the helper collects the statements
///                                                               of an expression's match arms
///   ipc.mbt ipc_exprs_in                  2 x BUDGET-EXCEEDED   the interpreter's step budget
///   ipc.mbt ipc_expr_mentions             2 x BUDGET-EXCEEDED   the interpreter's step budget
///   ipc.mbt ipc_args_mention                BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   ipc.mbt ipc_call_of                     BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   ipc.mbt ipc_exprs_in_stmt               BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   ipc.mbt ipc_exprs_mention               BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   ipc.mbt ipc_exprs_of                    BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   ipc.mbt ipc_find_io_in                  BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   ipc.mbt ipc_find_peek_in                BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   ipc.mbt ipc_fns_in_stmt                 BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   ipc.mbt ipc_io_buffers                  BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   ipc.mbt ipc_opt_mentions                BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   ipc.mbt ipc_stmt_mentions               BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   ipc.mbt ipc_stmts_mention               BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   lexer.mbt lex_at                      2 x INTEGER-OVERFLOW  the index is an offset into
///                                                               the source
///   lexer.mbt lex_block_string            17 x INTEGER-OVERFLOW BUDGET-EXCEEDED the same offsets; the budget claim is this entry function's own trial step budget
///   lexer.mbt lex_quoted                  10 x INTEGER-OVERFLOW the same offsets, in the
///                                                               literal reader: `i` and
///                                                               `i + 1` are offsets
///   lexer.mbt read_unicode_escape         2 x INTEGER-OVERFLOW  `code * 16 + v`, and both
///                                                               are counted here
///   lexer.mbt take_int_suffix             3 x INTEGER-OVERFLOW  the index is an offset into
///                                                               the source, and the
///                                                               function advances it by
///                                                               one or two: the look-ahead
///                                                               `i + 1`, the returned
///                                                               `(i + 2, col + 2)`, and the
///                                                               single-character
///                                                               `(i + 1, col + 1)`
///   lexer.mbt take_double_suffix          INTEGER-OVERFLOW      the same offsets, in the
///                                                               suffix reader of a
///                                                               double literal
///   lockstep.mbt lockstep_collect_arms    2 x BUDGET-EXCEEDED   the interpreter's step budget
///                                                               and the recursion depth budget:
///                                                               the helper collects the statements
///                                                               of an expression's match arms
///   lockstep.mbt lockstep_pairs             BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   lockstep.mbt lockstep_scan              BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   lockstep.mbt lockstep_stmt_arm_bodies   BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   memory.mbt mem_collect_names          2 x BUDGET-EXCEEDED   the interpreter's step budget
///   memory.mbt mem_expr_arm_bodies        2 x BUDGET-EXCEEDED   the interpreter's step budget
///                                                               and the recursion depth budget:
///                                                               the helper collects the statements
///                                                               of an expression's match arms
///   memory.mbt nested_escaping            2 x BUDGET-EXCEEDED   the interpreter's step budget
///   memory.mbt growth_expr                BUDGET-EXCEEDED   the interpreter's step budget
///   memory.mbt alloc_names                  BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   memory.mbt escaping_names               BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   memory.mbt global_deps                  BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   memory.mbt growth_for_bounded           BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   memory.mbt growth_iterable_bounded      BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   memory.mbt growth_stmt                  BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   memory.mbt mem_collect_names_stmts      BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   memory.mbt mem_stmt_arm_bodies          BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   memory.mbt walk_alloc_stmt              BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   minimize.mbt Minimizer::minimize_for  INDEX-OOB             `i < trials.len`
///   minimize_wbtest.mbt chosen_value      2 x TAINT-INDEX       the analyser's own indices:
///                                                               the parameter list and the
///                                                               candidate list are built in
///                                                               pairs, one for each parameter
///   model.mbt Coverage::add               TAINT-INDEX           the index is the caller's
///   parser.mbt P::peek                    TAINT-INDEX           `i >= 0 && i < toks.len`
///   parser.mbt P::peek_at                 TAINT-INDEX           `j >= 0 && j < toks.len`
///   parser.mbt P::last_tok                TAINT-INDEX           `j < self.toks.length()`, and `j`
///                                                               is `self.i - 1` clamped at zero
///   parser.mbt render_tokens              2 x TAINT-INDEX       `j < to && j < toks.length()`,
///                                                               `start` clamped at zero, and
///                                                               `toks[j - 1]` read only when
///                                                               `j > start`
///   parser.mbt parse_primary              TAINT-INDEX           `at >= 0 && at < p.interp_read_at.length()`
///                                                               the token-position array is written
///                                                               once per string token whose holes
///                                                               were read, so the same token is not
///                                                               taken back twice
///   parser.mbt parse_if                   BUDGET-EXCEEDED       the recursion depth budget
///   parser.mbt P::match_block_at          TAINT-INDEX           the index is a counter into the
///                                         2 x INTEGER-OVERFLOW  token array, and the loop is
///                                                               behind the bound on its
///                                                               length; the depth counts the
///                                                               brackets
///   parser.mbt P::match_block_end         TAINT-INDEX           the same counter, in the scan for
///                                         INTEGER-OVERFLOW      the brace that closes the block
///   parser.mbt P::match_arrows            TAINT-INDEX           the same counter, in the scan for
///                                                               the `=>`s of the match
///   parser.mbt P::arm_pattern             2 x TAINT-INDEX       the same counter, in the scan for
///                                         INTEGER-OVERFLOW      the pattern and its guard; the
///                                         INDEX-OOB             index is into the pattern's
///                                                               own token list, and the
///                                                               length it is compared with
///                                                               is that list's length; `pat_len`
///                                                               is `guard_at - pat_from`
///   parser.mbt P::arm_separator           TAINT-INDEX           the same counter, in the scan
///                                         2 x INTEGER-OVERFLOW  backwards for the separator before
///                                                               an arm
///   parser.mbt P::parse_arm_block         3 x INTEGER-OVERFLOW  the counters are offsets into the
///                                                               token array, and the loop is
///                                                               behind the bound on its length
///   parser.mbt P::parse_handler_arms       2 x INTEGER-OVERFLOW  the counters are offsets into the
///                                                               token array, and the calls are
///                                                               behind the bound on its length
///   parser.mbt parse_fn                     BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   parser.mbt parse_fn_head                BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   parser.mbt parse_stmt                   BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   pkgscope.mbt pkg_skip_newlines        TAINT-INDEX-RANGE     the index is a counter into the
///                                         TAINT-INDEX           token array, and the guard is
///                                         INDEX-OOB             `j < toks.length()`: the count
///                                         INTEGER-OVERFLOW      of tokens is the bound
///   pkgscope.mbt pkg_targets_map          10 x TAINT-INDEX      the same counter, and every
///                                                               read of it is behind the
///                                                               `i < n` bound
///   relation.mbt collect_prod_factors     BUDGET-EXCEEDED       the interpreter's step budget
///   relation.mbt prod_is_pure_names       BUDGET-EXCEEDED       the interpreter's step budget
///   report.mbt rule_dimension_matrix      3 x INDEX-OOB         `a < len` and `b < len`
///   report.mbt abstract_coverage          INTEGER-OVERFLOW      `universe - analysed`, and
///                                                               both are counted here
///   report.mbt cfg_coverage               INTEGER-OVERFLOW      `total - have`, and both
///                                                               are counted here
///   report.mbt findings_table             INTEGER-OVERFLOW      `fs.length() - cap`
///   report.mbt name_list                  INTEGER-OVERFLOW      `names.length() > cap`: the
///                                                               subtraction runs only there
///   report.mbt family_table               15 x INDEX-OOB        `at < codes.length()`, and
///                                                               `j` and `k` walk the
///                                                               three arrays the
///                                                               table keeps
///   report.mbt cluster_table              41 x INDEX-OOB        `i < rules.length()`, `k in 0..<rules.length()`, and `j > 0` before `j - 1`: every index is a loop counter bounded by the array it indexes
///   report.mbt render_report                BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///   try_catch_wbtest.mbt trycatch_expr_code
///                                         BUDGET-EXCEEDED       the interpreter's recursion depth
///                                                               budget: the helper walks the
///                                                               ECatch base and arm counts
///   workbuddy_round_wbtest.mbt wbd_ffi_count  BUDGET-EXCEEDED       the entry function's own trial step budget: the claim names the entry function (the budget's owner), a coverage claim, not a defect
///
/// TWO OF THE CLAIMS BELOW POINTED AT SOMETHING THAT WAS FIXED.  The claims
/// themselves STAY -- the analyser cannot discharge a taint, and it will keep
/// saying it -- but the defect each one pointed at is gone:
///
///   contract.mbt  contract_above  the loop that walks UP from the line
///                 above            above had no UPPER bound, while the
///                                   loop below it had one.  `start_line` is
///                                   a parameter of a PUBLISHED function, so
///                                   a caller could name a line past the end
///                                   of the text and the read would go past
///                                   the end of `lines`.  The bound was
///                                   added.
///   parser.mbt    P::peek         the lower bound was an INVARIANT rather
///                                 than a check -- `self.i` starts at 0 and
///                                 `bump` only increments it -- and
///                                 `P::peek_at` stated it.  It is stated
///                                 now.
///
/// THE `srcs_label` CLAIM IS GONE, AND WHY THAT IS A REPAIR.  Its answer
/// was never a guard in the source: it was `String::split`'s contract.
/// MEASURED on the toolchain this tree is written against: `"".split(":")`
/// has length 1 -- `split` yields at least one part for every input -- so
/// `parts[parts.length() - 1]` is `parts[0]`, and it reads inside the
/// array.  The claim was a MAY-claim the analyser could not discharge,
/// because the index was the array's LENGTH and the length inherited the
/// array's CONTENTS' taint.  The length has no taint of its own now: it is
/// the SIZE, and the size says nothing about the values in the array.  The
/// claim is gone for the same reason the other twenty-six are, and the test
/// below still pins the guard.
///
/// ONE MORE CLAIM CAME WITH THE COUNTEREXAMPLE FIX, and it is gone as well.
/// The minimisation reads the candidate index of every input BEFORE it runs
/// anything -- the function under analysis may WRITE INTO the array it was
/// given, and then the value is no longer the value the walk chose -- and
/// that read is `trials[i]`, with the loop's own `i < trials.length()` as
/// its guard.  The claim rested on the length's taint, and the length has
/// no taint of its own now.
///
/// TWO OF THEM WERE NOT answered when this register was written, and both
/// were FIXED rather than registered:
///
///   parser.mbt   render_tokens   TAINT-INDEX + INDEX-OOB  the range is now
///                                                           clamped at ZERO
///   command.mbt  arg_value       (that claim's lower       `i >= 0` is now
///                                 bound, which moved)       part of the guard
///
/// WHAT THIS FILE PINS, AND WHAT IT DOES NOT.  A test below exists for
/// every guard this package can reach WITHOUT a fake: `read_line_at`,
/// `render_tokens`, `sort_values`, `conc_cycle_key`, `synthesize`,
/// `srcs_label`, `branch_diverges`, `last_node`, `ipc_last_part`,
/// `cfg_findings`, `ffi_join`, `ffi_check_signature_conflicts` and
/// `conc_cycle_walk` -- and, since the default scan entered every function,
/// `contract_above`, `P::peek`, `P::peek_at`, `value_arr_eq`,
/// `candidate_index` and `guard_body_returns` -- and NOT
/// `minimize_for`, whose claim is the loop's own bound and reaches no test
/// the package can write honestly.
///
/// SOME OF THOSE GUARDS NO LONGER ANSWER A CLAIM.  The analyser does not
/// ask about `srcs_label`, `branch_diverges`, `last_node`, `cfg_findings`,
/// `ffi_join`, `ffi_check_signature_conflicts`, `value_arr_eq`,
/// `candidate_index` or `guard_body_returns` any more, so the tests below
/// no longer answer a live question: they PIN the guard, which is what the
/// reader of this file wants to know.  A guard that holds and is not asked
/// about is not a claim nobody answered -- it is a claim the analyser
/// stopped making, and the table above says so.
///
/// WHAT THE FIXES DID TO THESE CLAIMS.  `render_tokens` had TWO claims
/// (`TAINT-INDEX` + `INDEX-OOB`), and both are GONE from the self-scan.
/// `arg_value`'s claim SURVIVES -- the analyser still cannot prove the
/// array's length -- but its evidence moved from
/// `index [-999999,1000001]` to `index [1,1000001]`, which is the analyser
/// SEEING the new lower bound.  `contract_above`'s and `P::peek`'s claims
/// SURVIVE as well, and for the same reason: a taint is not a range, and
/// the analyser cannot discharge one.  What changed is that the read is now
/// inside the array by the guard's own terms, and a test below says so.
///
/// WHAT IS NOT PINNED HERE, STATED RATHER THAN PAPERED OVER.
/// `arg_value`, `cli_args` and `parse_args` live in `src/command`, and
/// `src/app` cannot import that package: this file has NO test for them, and
/// that is a recorded gap.  `parse_expr` makes NO claim any more -- its
/// `INFINITE-LOOP` was false, and the guard that refused it is pinned in
/// `loop_gap_test.mbt` -- and the `BUDGET-EXCEEDED` family -- which
/// covers `ffi_signature`, `run_function`, `is_op` and `top_funcs` -- in
/// `verdict_wbtest.mbt`, where it is the UNDECIDED claim the verdict exists
/// for.  `slice_graph`, `conc_reach_from`, `call_user`, `tail_value` and
/// `ffi_escaped_names` make NO claim any more -- the repair took them away
/// -- so there is nothing there to pin; before the repair their guards were
/// loop bounds and empty checks that a test would have to fake to reach.
///
/// The limit is stated rather than papered over: a guard is pinned by a test
/// only where a test can reach it honestly.

///|
fn tok(text : String) -> Tok {
  { kind: TChar, text, line: 1, col: 1, holes: 0, hole_bodies: [], }
}

///|
test "the self-scan: a line outside the file reads nothing" {
  let lines = ["one", "two"]
  inspect(read_line_at(lines, 1), content="one")
  inspect(read_line_at(lines, 2), content="two")
  // The guard is `line >= 1 && line <= lines.length()`: both ends.  Remove
  // either and one of these reads out of bounds.
  inspect(read_line_at(lines, 0), content="")
  inspect(read_line_at(lines, 3), content="")
  inspect(read_line_at(lines, -1), content="")
}

///|
test "the self-scan: a token range past the end renders nothing" {
  let toks = [tok("a"), tok("b")]
  inspect(render_tokens(toks, 0, 2), content="a b")
  // The range is clamped at zero, so a start past the end renders NOTHING
  // rather than reading past the last token.
  inspect(render_tokens(toks, 5, 9), content="")
  inspect(render_tokens(toks, -1, 2), content="a b")
}

///|
test "the self-scan: sorting does not read past the end" {
  let empty : Array[Value] = []
  sort_values(empty)
  let one = [VInt(1)]
  sort_values(one)
  let three = [VInt(3), VInt(1), VInt(2)]
  sort_values(three)
  // The guard is the loop's own bound, `j + 1 < xs.length() - i`.
  match three[0] {
    VInt(n) => inspect(n, content="1")
    _ => fail("expected an int")
  }
  match three[2] {
    VInt(n) => inspect(n, content="3")
    _ => fail("expected an int")
  }
}

///|
test "the self-scan: a cycle key stays inside the cycle" {
  // The guard is `(min + i) % cyc.length()` -- and the empty cycle is
  // answered before the modulo can divide by zero.
  inspect(conc_cycle_key([]), content="")
  inspect(conc_cycle_key(["a"]), content="a|")
  inspect(conc_cycle_key(["b", "a"]), content="a|b|")
}

///|
test "the self-scan: synthesizing inputs does not read past the end" {
  let f = parse_file("t.mbt", "fn f(a : Int, b : Int) -> Int {\n  a\n}").funcs[0]
  let sets = synthesize(f, 4)
  // The guards are `j < n` and `k >= 0`, where n is the number of
  // parameters.
  inspect(sets.length() >= 1, content="true")
  inspect(sets.length() <= 4, content="true")
}

///|
test "the self-scan: a source label names the parameter" {
  // The guard is `parts[parts.length() - 1]`, and `split` always yields at
  // least one part.  MEASURED on this toolchain: `"".split(":")` has
  // length 1, so the index is 0 and the read is inside the array.
  inspect(srcs_label(["param:len"]), content="parameter `len`")
  inspect(srcs_label(["param:a", "param:b"]), content="parameters `a` and `b`")
  // The EMPTY source, which is the input the minimiser's counterexample
  // names: `split` still yields one part, so the label is read, not
  // skipped and not read past the end.
  inspect(srcs_label([""]), content="parameter ``")
}

///|
test "the self-scan: an empty statement list has no last node" {
  // The guards are the `length == 0` checks, in both of these.
  let empty : Array[Stmt] = []
  inspect(branch_diverges(empty), content="false")
  inspect(last_node(Builder::new("f", "f.mbt"), empty, -1), content="-1")
}

///|
test "the self-scan: the last part of a name is inside the name" {
  // The guard is the loop's own bound, `i >= 0`.
  inspect(ipc_last_part("@io.write"), content="write")
  inspect(ipc_last_part("write"), content="write")
}

///|
test "the self-scan: the CFG finding pass stays inside its node list" {
  // The guard is `i < cfg.nodes.length()`, and the bound is `cfg.nodes`.
  let f = parse_file("t.mbt", "fn f() -> Int {\n  return 1\n}").funcs[0]
  let cfg = build_cfg(f)
  let findings = cfg_findings(cfg)
  // The function only has to RETURN; the point is that it does not read the
  // node list past its end, whatever its size.
  inspect(findings.length() >= 0, content="true")
}

///|
test "the self-scan: a cycle with no edges has no cycle to report" {
  // The guards are the modulo and the loop bounds inside the walker; an empty
  // graph reaches neither.
  let ast : ModuleAst = {
    coord: "demo/x",
    version: "1.0.0",
    root: ".",
    files: [parse_file("c.mbt", "pub fn f() -> Unit {\n}\n")],
    manifest_deps: [],
    manifest_target: "native",
  }
  let m = analyze_conc(ast)
  inspect(m.findings.length(), content="0")
}

///|
test "the self-scan: the FFI name helpers stay inside their lists" {
  // The guards are `length == 0` in two places and the body's own bound in
  // the third. The empty case reads "none" -- that is the function's own
  // wording, and it is why the loop below never runs on an empty list.
  inspect(ffi_join([]), content="none")
  inspect(ffi_join(["a"]), content="'a'")
  inspect(ffi_join(["a", "b"]), content="'a', 'b'")
}

///|
test "the self-scan: a module with no C declaration has no signature to judge" {
  // `ffi_signature` renders from the declaration's own `params` list, and
  // `ffi_check_signature_conflicts` compares signatures within the module. A
  // module with no declaration reaches neither loop.
  let ast : ModuleAst = {
    coord: "demo/x",
    version: "1.0.0",
    root: ".",
    files: [parse_file("c.mbt", "pub fn f() -> Int {\n  0\n}\n")],
    manifest_deps: [],
    manifest_target: "native",
  }
  let m = analyze_ffi(ast)
  inspect(m.findings.length(), content="0")
}

///|
test "the self-scan: a signature conflict is reported against its own list" {
  // The guard is `decls` being the list being compared -- the conflict is
  // found by comparing a declaration WITH the others, so that list is
  // non-empty by construction.
  let src =
    #|extern "C" fn read_reg(r : UInt32) -> UInt32 = "read_reg"
    #|
    #|extern "C" fn read_reg(r : UInt32) -> UInt64 = "read_reg"
  let ast : ModuleAst = {
    coord: "demo/x",
    version: "1.0.0",
    root: ".",
    files: [parse_file("c.mbt", src)],
    manifest_deps: [],
    manifest_target: "native",
  }
  let m = analyze_ffi(ast)
  let mut n = 0
  for f in m.findings {
    if f.kind == FFfiSignatureConflict {
      n = n + 1
    }
  }
  // One symbol, two different return types: the conflict is found on both.
  inspect(n, content="2")
}

///|
test "the self-scan: a contract line past the end of the text reads nothing" {
  let src =
    #|//@ requires n < 10;
    #|fn f(n : Int) -> Int {
    #|  n
    #|}
  // The guard is `k >= 0 && k < lines.length()`.  The UPPER bound was ADDED
  // in this round: `start_line` is a parameter of a PUBLISHED function, so a
  // caller could name a line past the end of the text, and the loop that
  // walks upwards from it had no upper bound -- while the loop below it had
  // one.  This is the test that says the read stays inside `lines`.
  let c = contract_above(src, "f.mbt", 99)
  inspect(c.requires.length(), content="0")
  // The same text, named at a line that IS in it: the contract is found.
  let ok = contract_above(src, "f.mbt", 2)
  inspect(ok.requires.length(), content="1")
}

///|
test "the self-scan: peeking past the end of the tokens reads nothing" {
  let p = P::new("t.mbt", [tok("a")])
  // The guards are `self.i >= 0 && self.i < self.toks.length()` and
  // `j >= 0 && j < self.toks.length()`.
  inspect(p.peek().kind == TChar, content="true")
  ignore(p.bump())
  // The token list is exhausted, so the peek reads nothing.
  inspect(p.peek().kind == TEOF, content="true")
  // A negative offset is out of bounds at the OTHER end.
  inspect(p.peek_at(-5).kind == TEOF, content="true")
}

///|
test "the self-scan: comparing two arrays reads neither past its end" {
  // The guard is `i < a.length()` for the first array and the
  // `i >= b.length()` check for the second: the analyser cannot relate two
  // arrays' lengths, so the check is what makes the read of `b` decidable.
  inspect(value_arr_eq([VInt(1)], [VInt(1)]), content="true")
  inspect(value_arr_eq([VInt(1)], [VInt(1), VInt(2)]), content="false")
  inspect(value_arr_eq([], []), content="true")
}

///|
test "the self-scan: a value that is not a candidate has no index" {
  // The guard is the loop's own bound, `i < cands.length()`.
  inspect(candidate_index(VInt(9), [VInt(1)]), content="-1")
  inspect(candidate_index(VInt(1), [VInt(1)]), content="0")
}

///|
test "the self-scan: a body with no statements has no last statement" {
  // The guard is `body.length() == 0`.
  let empty : Array[Stmt] = []
  inspect(guard_body_returns(empty).length(), content="0")
}
