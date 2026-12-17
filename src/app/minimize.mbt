///|
/// THE COUNTEREXAMPLE: one finding, and the smallest input that reproduces it.
///
/// The word "smallest" here is a claim with a boundary, and the boundary is
/// this file: the input is minimal over the ANALYSER'S OWN CANDIDATE SET --
/// the values `value.mbt` synthesizes for a parameter's type, in the order
/// that file lists them. It is NOT a globally minimal program, and it is not
/// a minimal SOURCE either: it is the smallest input, in the analyser's own
/// order, that still reproduces the finding.
///
/// "In the analyser's own order" is a precise thing: the candidates of a
/// parameter form a list, and the lists of the parameters form a PRODUCT,
/// and the analyser walks that product with the LAST parameter varying
/// fastest. The counterexample is the FIRST input in that walk that
/// reproduces the finding, so every input before it was tried and did not.
///
/// The walk is the analyser's own (`synthesize`), so the order cannot drift
/// from the order the analyser itself uses.  The walk here is LONGER than
/// the analyser's: the analyser samples a bounded number of trials, and a
/// finding raised in a CALLEE can need an input past that bound.  Finding it
/// is the part of this that is worth the re-runs.
///
/// The entry is the function the finding sits in, entered on its own.  The
/// finding is raised there, so entering that function with a tainted argument
/// is what raises it again, and the reproduction is checked by the finding's
/// SITE -- its family, its file, its line and its function -- and not by its
/// message or its evidence, because the evidence carries the observed value
/// and the observed value is exactly what the smaller input changes.
pub(all) struct Counterexample {
  /// The function that was entered to reproduce the finding.
  entry : String
  /// The finding's family.
  kind : FindingKind
  /// Where the finding sits.
  file : String
  line : Int32
  /// The function the finding was raised in.
  fn_name : String
  /// The entry function's parameters, in order.
  params : Array[String]
  /// The entry function's parameter types, in order.
  types : Array[String]
  /// The analyser's own candidate list for each parameter, rendered. It is
  /// what "smaller" means here, so it travels with the counterexample: a
  /// reader can see the whole set the input was chosen from.
  candidates : Array[Array[String]]
  /// The minimal input: one rendered value per parameter.
  args : Array[String]
  /// The candidate index each argument took, in the analyser's own order.
  indices : Array[Int32]
  /// How many inputs were tried before this one reproduced the finding.  It
  /// is the position of this input in the analyser's own candidate order,
  /// plus one: every input before it was tried and did not reproduce.
  tried : Int32
}

///|
/// What the minimisation did, and what it could not do.
pub(all) struct MinimizeResult {
  counterexamples : Array[Counterexample]
  /// The findings the report shows that an EXECUTION produced: the ones a
  /// counterexample could exist for.  Includes the findings the minimiser
  /// did not attempt (`not_minimised` = `requested - minimised - without -
  /// skipped`), so that `requested + not_input` is the finding set and the
  /// partition of §5.12 adds up to it.
  requested : Int32
  /// The findings that are not claims about an input -- the CFG families
  /// (a claim about the program's shape) and the L2 families (a may-claim
  /// over the whole input set). They have no input to minimise.
  not_input : Int32
  /// The findings that got a counterexample.
  minimised : Int32
  /// The findings no single input reproduced.
  without : Int32
  /// The findings no single input reproduced, so the report can NAME them
  /// instead of only counting them.
  without_findings : Array[Finding]
  /// The findings that were not attempted, because the limit was reached.
  skipped : Int32
  /// The inputs the minimisation tried, in total.
  tried : Int32
  /// Whether the run budget stopped the minimisation.
  truncated : Bool
  /// ROUND 12 S6: the execution findings that are BUDGET-EXCEEDED coverage
  /// reports.  They are not claims about an input, so they are counted apart
  /// from `requested` instead of inflating its denominator.  The partition
  /// is `requested + not_input + budget == findings in the report`.
  budget : Int32
}

///|
/// The method that means "an execution produced this". The interpreter's
/// findings carry it; the CFG pass ("static") and the abstract layers
/// ("L2-abstract", "L2-EVA") do not, and a claim that is not about an input
/// has no input to minimise.
fn is_dynamic(f : Finding) -> Bool {
  f.mode.has_prefix("dynamic")
}

///|
fn value_eq(a : Value, b : Value) -> Bool {
  match (a, b) {
    (VInt(x), VInt(y)) => x == y
    (VDouble(x), VDouble(y)) => x == y
    (VBool(x), VBool(y)) => x == y
    (VStr(x), VStr(y)) => x == y
    (VChar(x), VChar(y)) => x == y
    (VUnit, VUnit) => true
    (VUnknown, VUnknown) => true
    (VForeign(x), VForeign(y)) => x == y
    (VArr(x), VArr(y)) => value_arr_eq(x, y)
    (VTuple(x), VTuple(y)) => value_arr_eq(x, y)
    _ => false
  }
}

///|
fn value_arr_eq(a : Array[Value], b : Array[Value]) -> Bool {
  if a.length() != b.length() {
    return false
  }
  let mut i = 0
  while i < a.length() {
    // The two lengths are equal, so this never fires -- and the analyser
    // cannot relate two arrays' lengths, so the guard is what makes the
    // read of `b` decidable instead of a MAY-claim.
    if i >= b.length() {
      return false
    }
    if !value_eq(a[i], b[i]) {
      return false
    }
    i = i + 1
  }
  true
}

///|
/// The index of a value in the candidate list, or -1 when it is not one of
/// them. The index is what "smaller" means here: the candidate list has an
/// order, and the minimisation walks it.
fn candidate_index(v : Value, cands : Array[Value]) -> Int32 {
  let mut i = 0
  while i < cands.length() {
    if value_eq(cands[i], v) {
      return i
    }
    i = i + 1
  }
  -1
}

///|
/// THE MINIMISER: the functions it may run, the budget it may spend, and the
/// runs it has spent.
struct Minimizer {
  funcs : Map[String, Func]
  opts : RunOptions
  globals : Map[String, Val]
  ffi : Map[String, FfiDecl]
  mut runs : Int32
  budget : Int32
  /// How many inputs ONE finding may spend. The budget is shared out, so
  /// that one finding whose reproduction is far away cannot spend it all
  /// and leave the others with nothing.
  per_finding : Int32
}

///|
/// Does this input reproduce the finding ON ITS OWN? One function, one input,
/// one execution -- and the finding has to come back at the same site.
///
/// When the budget is spent the answer is NO, and the caller says so: a
/// budget that ran out is not a reproduction that failed.
fn Minimizer::reproduces(
  self : Minimizer,
  g : Func,
  input : InputSet,
  target : Finding,
) -> Bool {
  if self.runs >= self.budget {
    return false
  }
  let r = run_function(
    g,
    self.funcs,
    self.opts,
    0,
    global_values=self.globals,
    ffi=self.ffi,
    inputs=[input],
  )
  self.runs = self.runs + 1
  for f in r.findings {
    // ROUND 12 S6: reproduction means the SAME claim came back, not merely a
    // finding at the same line: the verdict and the reason code have to
    // match.  Without this, a guarded function whose fixed input now yields
    // an undecided claim at the site was reported as reproducing the defect
    // with a trivial input (`[0], [0]`).
    //
    // The entry-source lowering of round 12 S1 is applied here too: a
    // finding whose entry was `standalone_synthesized` was reported as
    // undecided by the module run, and `run_function` here enters the same
    // function the same way.  Without the same lowering the witness would
    // compare certain against unknown and never match.
    let observed = if target.entry_source_tag() == "standalone_synthesized" &&
      f.verdict == VerdictCertain &&
      f.mode.has_prefix("dynamic") {
      f.as_standalone_may("standalone_synthesized")
    } else {
      f
    }
    if same_site(observed, target) &&
      observed.verdict == target.verdict &&
      observed.reason_code() == target.reason_code() {
      return true
    }
  }
  false
}

///|
/// One counterexample, or None when no input in the analyser's candidate
/// order reproduced the finding.
///
/// The walk is the analyser's own: `synthesize` produces the candidate
/// product in the analyser's order, with the last parameter varying fastest.
/// The counterexample is the first of those inputs that reproduces the
/// finding, so every input before it was tried and did not.
fn Minimizer::minimize_for(
  self : Minimizer,
  target : Finding,
) -> Counterexample? {
  let g = match self.funcs.get(target.fn_name) {
    Some(f) => f
    None => return None
  }
  // The walk.  It is the analyser's own enumeration -- `synthesize` produces
  // the candidate product in the analyser's order, with the last parameter
  // varying fastest -- capped by this finding's share of the budget.
  let before = self.runs
  let trials = synthesize(g, self.per_finding)
  // The candidate index of every parameter of every input -- read BEFORE
  // anything runs, and that is the whole point of reading them here.
  //
  // The index is what "smaller" means: the candidate list has an order, and
  // the walk goes through it.  It cannot be recovered from the value once the
  // walk has run, because the function under analysis may WRITE INTO the
  // array it was given -- MoonBit's arrays are mutable and aliased, and the
  // walk hands the SAME candidate to more than one input.  After one run has
  // written into it, the value is no longer the candidate the walk chose, and
  // a lookup by value answers -1 for an input the walk made.
  //
  // So the indices are read first, while every candidate is still the value
  // the walk handed over.
  let indices_of : Array[Array[Int32]] = []
  for t in trials {
    let row : Array[Int32] = []
    let mut p = 0
    for a in t.args {
      if p < g.params.length() {
        row.push(candidate_index(a.v, candidates_for(g.params[p].ty)))
      }
      p = p + 1
    }
    indices_of.push(row)
  }
  let mut found : (InputSet, Array[Int32])? = None
  let mut tried = 0
  let mut i = 0
  while i < trials.length() {
    if self.runs >= self.budget {
      break
    }
    if self.reproduces(g, trials[i], target) {
      found = Some((trials[i], indices_of[i]))
      tried = self.runs - before
      break
    }
    i = i + 1
  }
  match found {
    None => None
    Some(best) => {
      let params : Array[String] = []
      let types : Array[String] = []
      let candidates : Array[Array[String]] = []
      let args : Array[String] = []
      let indices : Array[Int32] = []
      let mut p = 0
      while p < g.params.length() && p < best.0.args.length() {
        let cands = candidates_for(g.params[p].ty)
        let rendered : Array[String] = []
        for c in cands {
          rendered.push(c.repr())
        }
        params.push(g.params[p].name)
        types.push(g.params[p].ty)
        candidates.push(rendered)
        // The INPUT, as the walk chose it: the candidate AT the index the walk
        // used, and not what the array holds now -- the function under
        // analysis may have written into it.
        let walked = best.1[p]
        let idx = if walked >= 0 && walked < cands.length() {
          walked
        } else {
          candidate_index(best.0.args[p].v, cands)
        }
        let chosen = if idx >= 0 && idx < cands.length() {
          cands[idx].repr()
        } else {
          best.0.args[p].v.repr()
        }
        args.push(chosen)
        indices.push(idx)
        p = p + 1
      }
      Some({
        entry: g.name,
        kind: target.kind,
        file: target.file,
        line: target.line,
        fn_name: target.fn_name,
        params,
        types,
        candidates,
        args,
        indices,
        tried,
      })
    }
  }
}

///|
/// THE COUNTEREXAMPLE MINIMISATION.
///
/// For every finding an execution produced, the smallest input -- over the
/// analyser's own candidate set -- that reproduces it on its own.
///
/// `targets` are the findings the report shows. They are the right targets
/// because a counterexample is only useful for a claim the reader can see.
///
/// `max_findings` bounds how many findings are minimised and `max_runs`
/// bounds how many inputs the minimisation may try. Both bounds are
/// reported, because a bound that is reached is a fact about the result and
/// not a detail of the implementation.
pub fn minimize_counterexamples(
  ast : ModuleAst,
  opts : RunOptions,
  targets : Array[Finding],
  max_findings : Int32,
  max_runs : Int32,
) -> MinimizeResult {
  let funcs : Map[String, Func] = Map([])
  for f in ast.all_funcs_including_tests() {
    if !funcs.contains(f.name) {
      funcs[f.name] = f
    }
  }
  let (globals, _) = eval_globals(funcs, opts, ast)
  // The targets: the report's own findings, deduplicated the way the
  // findings sidecar deduplicates them -- by family, place, function AND
  // message.  A row is a claim the reader can see.  The previous rule
  // deduplicated by SITE only, and a site carrying two rows with different
  // messages then contributed one row to the partition and two to the
  // findings sidecar -- which is how §5.12's numbers stopped adding up to
  // the findings count.  MEASURED on `moonbit_causalnex` (2026-12-15):
  // 472 findings, 312 of them news from a non-execution layer sitting at 309
  // distinct sites -- the partition said 469.
  let rows = unique_findings_exact(targets)
  let wanted : Array[Finding] = []
  let mut not_input = 0
  let mut dynamic_rows = 0
  let mut budget_rows = 0
  for t in rows {
    if !is_dynamic(t) {
      not_input = not_input + 1
      continue
    }
    // ROUND 12 S6: the budget report is a COVERAGE claim, not a claim about
    // an input.  It is counted apart (`budget`) and never enters `requested`.
    if t.kind == FBudget {
      budget_rows = budget_rows + 1
      continue
    }
    dynamic_rows = dynamic_rows + 1
    // A TAINT-INDEX / TAINT-INDEX-RANGE finding with a candidate input is
    // minimised by default even when its verdict is undecided (round 12
    // S6): the candidate walk is what decides whether a concrete input
    // reproduces it.  Other undecided execution claims stay not attempted.
    let attempt = t.verdict != VerdictUnknown ||
      t.kind == FTaintIndex ||
      t.kind == FTaintIndexRange
    if !attempt {
      continue
    }
    wanted.push(t)
  }
  let mz = {
    funcs,
    opts,
    globals,
    ffi: ffi_map(ast),
    runs: 0,
    budget: max_runs,
    per_finding: if wanted.length() == 0 {
      1
    } else {
      let share = max_runs / wanted.length()
      if share < 1 {
        1
      } else {
        share
      }
    },
  }
  let counterexamples : Array[Counterexample] = []
  let mut without = 0
  let without_findings : Array[Finding] = []
  let mut skipped = 0
  let mut i = 0
  while i < wanted.length() {
    if counterexamples.length() >= max_findings {
      skipped = wanted.length() - i
      break
    }
    let t = wanted[i]
    i = i + 1
    match mz.minimize_for(t) {
      Some(cx) => counterexamples.push(cx)
      None => {
        without = without + 1
        without_findings.push(t)
      }
    }
  }
  {
    counterexamples,
    requested: dynamic_rows,
    not_input,
    minimised: counterexamples.length(),
    without,
    without_findings,
    skipped,
    tried: mz.runs,
    truncated: mz.runs >= mz.budget,
    budget: budget_rows,
  }
}

///|
/// The input, rendered for a reader: one `name = value` per parameter.
pub fn Counterexample::input_text(self : Counterexample) -> String {
  if self.params.length() == 0 {
    return "_no arguments_"
  }
  let parts : Array[String] = []
  let mut i = 0
  while i < self.params.length() && i < self.args.length() {
    parts.push("`" + self.params[i] + " = " + self.args[i] + "`")
    i = i + 1
  }
  parts.join(", ")
}
