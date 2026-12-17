///|
pub(all) struct RunOptions {
  trials : Int32
  max_steps : Int32
  max_depth : Int32
  /// The COUNT cap on the functions that are entered. It is OFF by default
  /// (0): a count of functions is not a bound on WORK, and the bound that IS
  /// on is the module-wide STEP BUDGET (`DEFAULT_MAX_TOTAL_STEPS`).
  max_functions : Int32
  entry_filter : String
}

///|
pub fn RunOptions::default() -> RunOptions {
  {
    trials: 8,
    max_steps: 2000,
    max_depth: 6,
    max_functions: 0,
    entry_filter: "",
  }
}

///|
/// The MODULE-WIDE STEP BUDGET of the dynamic layer, in interpreted steps.
///
/// This is the default bound of the default scan, and it REPLACED a count of
/// functions. The count was the wrong shape for a bound: the same 150
/// functions cost 3,011 steps on this tree and 47,835 on
/// `riantr/moonbit_doubleML@0.164.64` -- a 16x difference -- so the count
/// bounded the WORK sixteen times over depending on which functions came
/// first in file order. And the count was taken in file order, so it took
/// whole DIRECTORIES and left whole directories uninterpreted: on this tree
/// the 150-function cap interpreted 8 of 64 files, all of them in `src/app/`.
///
/// The budget is the shape the ABSTRACT LAYER already uses (`run_abstract`):
/// a bound on the work, not on the number of things.
///
/// ITS SIZE IS MEASURED, IN BOTH DIRECTIONS:
///
///   * it has to COVER a module. This tree's `src/app` package -- 855
///     functions -- costs 169,078 steps now, so the default covers every one
///     of them with 2.4x headroom. A module of about 2,000 functions costs
///     about 400,000 steps at the same density -- which is the size of the
///     module that asked for this.
///   * it has to FIT the artefact budget. The events a step produces are
///     stable across corpora (4.5 to 5.6 events per step) and an event is
///     about 158 bytes, so 400,000 steps is about 310 MB of trace at the
///     documented `--trials 4` recipe, and about 560 MB at the default
///     `--trials 8`. The trace ceiling (A12) follows the coverage.
///
/// The budget is checked BEFORE each function is entered, so the scan
/// overshoots it by at most one function's own budget (2,000 steps).
///
/// WHY IT WAS RAISED FROM 100,000, AND WHAT THAT COST. Modelling a `match`
/// statement made every function dearer to analyse: the arms are walked on
/// every invocation of the function that holds them, and the tree's own
/// package went from 45,953 steps to 170,405. At 100,000 the default scan
/// entered 547 of that package's 855 functions and LOST 37 findings, and
/// the corpus's `moonbit_KuiwanCodeSecurity` -- 170,234 steps -- was cut in
/// the same place. The bound is calibrated to the tree this analyser
/// ships: it was 100,000 against a cost of 45,953 (2.2x), and it is
/// 400,000 against a cost of 169,078 (2.4x). The cost of the raise is
/// published where it is paid: a big module is now scanned further before
/// the bound stops it, and its evidence is bigger.
pub const DEFAULT_MAX_TOTAL_STEPS : Int32 = 400000

///|
pub(all) enum Signal {
  Normal
  Returned(Val)
  BreakLoop
  ContinueLoop
}

///|
struct Interp {
  funcs : Map[String, Func]
  /// The FOREIGN declarations: the calls that cross the C boundary.
  ffi : Map[String, FfiDecl]
  events : Array[TraceEvent]
  findings : Array[Finding]
  ranges : Ranges
  mut trial : Int32
  /// The steps of the ENTRY function's trial: one counter for the whole call
  /// chain it enters.  The budget belongs to the entry function, and the
  /// finding names it (S8/S10 of the openssl QA round).
  mut steps : Int32
  /// The function the trial was entered for.  A budget finding is attributed
  /// to THIS function -- the budget's owner -- not to the innermost callee
  /// that happened to be executing when the counter ran out.
  mut entry_name : String
  mut entry_file : String
  mut entry_line : Int32
  /// A per-call ordinal for non-deterministic primitives: every call to a
  /// `@random.*` source gets a FRESH varying value instead of a constant
  /// (S4 of the openssl QA round).
  mut fresh : Int32
  /// A `raise` ended the current path: no statement after it in the same
  /// function may run (S3 of the openssl QA round).
  mut raised : Bool
  /// The NAMES that hold CALLER-SUPPLIED ARRAYS in the current function
  /// frame: its parameters.  A parameter array is modelled from the
  /// synthesized candidates, one of which has length 0, so an index into
  /// it is assumed to be within the caller's array, not witnessed out of
  /// bounds (S2 of the openssl QA round).
  mut param_names : Map[String, Bool]
  max_steps : Int32
  max_depth : Int32
  mut depth : Int32
  mut budget : Bool
  /// The RECURSION DEPTH budget was exhausted: the call chain was not
  /// followed any deeper.  Like the step budget, it is reported ONCE, and
  /// like the step budget it is a claim the analyser could NOT DECIDE.
  mut depth_budget : Bool
  reads : Array[String]
  mut func_name : String
  mut file : String
  /// The module's GLOBAL REGION: the values of the top-level bindings.
  mut global_values : Map[String, Val]
  /// The value of each expression statement, by statement id.
  expr_values : Map[Int32, Val]
  /// A `return`, `break` or `continue` raised INSIDE an expression (a `match`
  /// expression's arm body). `eval` returns a value, not a control signal, so
  /// the signal is parked here and the enclosing `exec_block` hands it to the
  /// statement loop.
  mut pending : Signal?
  /// How many loop bodies were SKIPPED because the collection the loop walks
  /// was not modelled as a concrete array.  A `for x in xs` whose `xs`
  /// evaluates to `?` runs zero times in the model, and zero times is not
  /// "the body ran and changed nothing": it is "the body did not run, and
  /// the model does not know what it would have done".  The counter is what
  /// lets the iteration cap tell a loop the body proved infinite apart from a
  /// loop whose exit could have been inside the unmodelled body -- the
  /// second is a claim the analyser could NOT DECIDE, not a witnessed loop.
  mut unmodelled_skips : Int32
}

///|
fn Interp::new(
  funcs : Map[String, Func],
  opts : RunOptions,
  trial : Int32,
  ffi : Map[String, FfiDecl],
) -> Interp {
  {
    funcs,
    ffi,
    events: [],
    findings: [],
    ranges: Ranges::new(),
    trial,
    steps: 0,
    entry_name: "",
    entry_file: "",
    entry_line: 0,
    fresh: 0,
    raised: false,
    param_names: Map([]),
    max_steps: opts.max_steps,
    max_depth: opts.max_depth,
    depth: 0,
    budget: false,
    depth_budget: false,
    reads: [],
    func_name: "",
    file: "",
    global_values: Map([]),
    expr_values: Map([]),
    pending: None,
    unmodelled_skips: 0,
  }
}

///|
/// Evaluate the module's GLOBAL REGION: the top-level bindings, in DEPENDENCY
/// order.
///
/// MoonBit resolves top-level bindings by dependency, not by file order, so a
/// global may read a global declared later in the file. The globals are
/// computed ONCE, outside the trials: they are constants of the module, so
/// their value does not depend on the input the analyzer happened to sample.
///
/// A global that is MUTATED somewhere in the module is left unknown: its
/// value at the point of use is not the value of its initializer, and
/// guessing would be a lie the report could not defend.
pub fn eval_globals(
  funcs : Map[String, Func],
  opts : RunOptions,
  ast : ModuleAst,
) -> (Map[String, Val], Array[TraceEvent]) {
  let table = globals_of(ast)
  let (order, _unresolved) = global_order(table)
  let mutated = globals_mutated(ast)
  let values : Map[String, Val] = Map([])
  let events : Array[TraceEvent] = []
  let p = Interp::new(funcs, opts, 0, ffi_map(ast))
  p.func_name = "<global>"
  for name in order {
    match table.get(name) {
      Some(g) => {
        let env : Map[String, Val] = Map([])
        for other in order {
          if other != name {
            match values.get(other) {
              Some(v) => env[other] = v
              None => ()
            }
          }
        }
        let v = if mutated.contains(name) {
          clean(VUnknown)
        } else {
          eval(p, env, g.init)
        }
        values[name] = v
        events.push(
          TraceEvent::new(
            EvDef,
            "<global>",
            g.file,
            g.line,
            0,
            name,
            v.v.repr(),
            false,
            0,
            "global",
          ),
        )
      }
      None => ()
    }
  }
  for e in p.events {
    events.push(e)
  }
  (values, events)
}

///|
pub struct RunResult {
  events : Array[TraceEvent]
  findings : Array[Finding]
  ranges : Ranges
  steps : Int32
  trials : Int32
  functions_run : Int32
  functions_skipped : Array[String]
  /// The MODULE-WIDE STEP BUDGET that was in force (0 = no budget), and
  /// WHETHER it is what stopped the scan. A reader who sees a truncated
  /// scan has to be able to tell a budget from a count from a filter.
  max_total_steps : Int32
  stopped_by_budget : Bool
  stopped_by_count : Bool
}

///|
fn unique_reads(p : Interp) -> String {
  let out : Array[String] = []
  for r in p.reads {
    if !out.contains(r) {
      out.push(r)
    }
  }
  out.join(",")
}

///|
fn seed_reads(p : Interp, csv : String) -> Unit {
  p.reads.clear()
  for r in csv.split(",") {
    let t = r.trim().to_owned()
    if t != "" {
      p.reads.push(t)
    }
  }
}

///|

///|
fn numeric_of(v : Val) -> Double? {
  v.v.numeric()
}

///|
/// The integer a value holds, when it holds one.
///
/// A range's end is an integer in the source. When the value computed for it
/// is not an integer -- it is unknown, or the expression failed -- there is
/// no trip count to run, and the loop does not run.
fn int_of_value(v : Value) -> Int32 {
  match v {
    VInt(n) => n
    VDouble(d) => d.to_int()
    _ => 0
  }
}

///|
/// Whether a value is a NUMBER the range loop can walk.  `int_of_value`
/// reads anything else as 0, and a range whose bound is 0 runs zero times --
/// which would be indistinguishable from a range that really is empty.
fn is_numeric_value(v : Value) -> Bool {
  match v {
    VInt(_) => true
    VDouble(_) => true
    _ => false
  }
}

///|
/// Bind the binders of a `for` loop. A plain binder takes the element; a
/// destructuring binder takes the parts of a tuple element, one name per
/// part. An element that is not a tuple leaves every name unknown rather
/// than guessing.
fn bind_for_binders(
  p : Interp,
  env : Map[String, Val],
  names : Array[String],
  item : Value,
  tainted : Bool,
  span : Span,
  stmt : Int32,
) -> Unit {
  if names.length() == 1 {
    let v = Val::new(item, tainted)
    env[names[0]] = v
    observe_def(p, names[0], v, span, stmt)
    return
  }
  let parts = match item {
    VTuple(xs) => xs
    _ => []
  }
  let mut i = 0
  for n in names {
    let v = if i < parts.length() {
      Val::new(parts[i], tainted)
    } else {
      Val::new(VUnknown, tainted)
    }
    env[n] = v
    observe_def(p, n, v, span, stmt)
    i = i + 1
  }
}

///|
fn observe_def(
  p : Interp,
  name : String,
  val : Val,
  span : Span,
  stmt : Int32,
) -> Unit {
  let site = span.to_string()
  p.events.push(
    TraceEvent::new(
      EvDef,
      p.func_name,
      p.file,
      span.start_line,
      stmt,
      name,
      val.v.repr(),
      val.tainted,
      p.trial,
      unique_reads(p),
    ),
  )
  match numeric_of(val) {
    Some(d) => p.ranges.observe(p.func_name, name, d, val.v.repr(), site)
    None => ()
  }
}

///|
fn arith(op : BinOp, a : Val, b : Val) -> Val {
  let t = a.tainted || b.tainted
  let na = a.v.numeric()
  let nb = b.v.numeric()
  match (na, nb) {
    (Some(x), Some(y)) =>
      match op {
        OpAdd =>
          if a.v is VStr(_) || b.v is VStr(_) {
            let sv = match a.v {
              VStr(s) => s
              _ => a.v.repr()
            }
            let tv = match b.v {
              VStr(s) => s
              _ => b.v.repr()
            }
            Val::new(VStr(sv + tv), t)
          } else if a.v is VInt(_) && b.v is VInt(_) {
            Val::new(VInt(x.to_int() + y.to_int()), t)
          } else {
            Val::new(VDouble(x + y), t)
          }
        OpSub => Val::new(numeric_result(x - y, a, b), t)
        OpMul => Val::new(numeric_result(x * y, a, b), t)
        OpDiv =>
          if y == 0.0 {
            Val::new(VUnknown, t)
          } else {
            Val::new(numeric_result(x / y, a, b), t)
          }
        OpMod =>
          if y == 0.0 {
            Val::new(VUnknown, t)
          } else {
            Val::new(VInt(x.to_int() % y.to_int()), t)
          }
        OpEq => Val::new(VBool(x == y), t)
        OpNe => Val::new(VBool(x != y), t)
        OpLt => Val::new(VBool(x < y), t)
        OpLe => Val::new(VBool(x <= y), t)
        OpGt => Val::new(VBool(x > y), t)
        OpGe => Val::new(VBool(x >= y), t)
        OpBitAnd => Val::new(VInt(x.to_int() & y.to_int()), t)
        OpBitOr => Val::new(VInt(x.to_int() | y.to_int()), t)
        OpBitXor => Val::new(VInt(x.to_int() ^ y.to_int()), t)
        OpShl => Val::new(VInt(x.to_int() << y.to_int()), t)
        OpShr => Val::new(VInt(x.to_int() >> y.to_int()), t)
        OpAnd | OpOr => Val::new(VBool(x != 0.0), t)
        // THE PATTERN TEST: `x is None`. The model does not hold Option
        // values -- `None` and `Some` are not modelled as values -- so the
        // test's outcome is unknown, and an unknown condition takes both
        // branches.
        OpIs => Val::new(VUnknown, t)
      }
    _ =>
      if op == OpAdd && (a.v is VStr(_) || b.v is VStr(_)) {
        Val::new(VStr(a.v.repr() + b.v.repr()), t)
      } else if op == OpEq || op == OpNe {
        // A BYTE/CHAR LITERAL COMPARED WITH AN INTEGER: `octet == b'\x00'`.
        // The byte literal is a one-character string in this model, and an
        // unknown comparison made a `while octet == 0` loop take its body
        // on every check (S4 of the openssl QA round).
        let eq = match (a.v, b.v) {
          (VInt(x), VStr(s)) =>
            if s.length() == 1 {
              Some(x == s.get_char(0).unwrap_or(' ').to_int())
            } else {
              None
            }
          (VStr(s), VInt(x)) =>
            if s.length() == 1 {
              Some(x == s.get_char(0).unwrap_or(' ').to_int())
            } else {
              None
            }
          _ => None
        }
        match eq {
          Some(same) =>
            Val::new(VBool(if op == OpEq { same } else { !same }), t)
          None => Val::new(VUnknown, t)
        }
      } else {
        Val::new(VUnknown, t)
      }
  }
}

///|
fn arith_unsigned(op : BinOp, a : Val, b : Val) -> Val {
  let t = a.tainted || b.tainted
  match (a.v, b.v) {
    (VInt(x), VInt(y)) =>
      match op {
        OpMod =>
          if y == 0 {
            Val::new(VUnknown, t)
          } else {
            Val::new(
              VInt(
                (x.reinterpret_as_uint() % y.reinterpret_as_uint()).reinterpret_as_int(),
              ),
              t,
            )
          }
        OpDiv =>
          if y == 0 {
            Val::new(VUnknown, t)
          } else {
            Val::new(
              VInt(
                (x.reinterpret_as_uint() / y.reinterpret_as_uint()).reinterpret_as_int(),
              ),
              t,
            )
          }
        OpShr =>
          Val::new(VInt((x.reinterpret_as_uint() >> y).reinterpret_as_int()), t)
        OpLt =>
          Val::new(VBool(x.reinterpret_as_uint() < y.reinterpret_as_uint()), t)
        OpLe =>
          Val::new(VBool(x.reinterpret_as_uint() <= y.reinterpret_as_uint()), t)
        OpGt =>
          Val::new(VBool(x.reinterpret_as_uint() > y.reinterpret_as_uint()), t)
        OpGe =>
          Val::new(VBool(x.reinterpret_as_uint() >= y.reinterpret_as_uint()), t)
        _ => arith(op, a, b)
      }
    _ => arith(op, a, b)
  }
}

///|
fn numeric_result(d : Double, a : Val, b : Val) -> Value {
  if a.v is VInt(_) && b.v is VInt(_) {
    VInt(d.to_int())
  } else {
    VDouble(d)
  }
}

///|
fn eval(p : Interp, env : Map[String, Val], e : Expr) -> Val {
  match e.kind {
    EInt(n) => clean(VInt(n))
    ETypedInt(n, _) =>
      if n >= 0L && n <= 2147483647L {
        clean(VInt(n.to_int()))
      } else {
        clean(VUnknown)
      }
    EDouble(d) => clean(VDouble(d))
    EBool(b) => clean(VBool(b))
    EString(s) => clean(VStr(s))
    // THE HOLES ARE EVALUATED, THE VALUE IS STILL THE LITERAL TEXT. Each
    // hole runs through `eval` where the literal runs, so an index inside
    // `"\{xs[i]}"` pushes the same `EvIndex` event and dynamic findings the
    // same subscript in a statement does. The holes' taint is not folded
    // into the string value; the prior model of the string is unchanged.
    EInterp(s, holes) => {
      for h in holes {
        ignore(eval(p, env, h))
      }
      clean(VStr(s))
    }
    EBytes(s) => clean(VStr(s))
    EName(n) => {
      p.reads.push(n)
      match env.get(n) {
        Some(v) => v
        None =>
          // A name that is not local may be a GLOBAL: the module's global
          // region, whose value was computed once in dependency order.
          match p.global_values.get(n) {
            Some(g) => g
            None => clean(VUnknown)
          }
      }
    }
    EBin(OpAnd, l, r) => {
      let lv = eval(p, env, l)
      match lv.v.bool_of() {
        Some(false) => clean(VBool(false))
        _ => {
          let rv = eval(p, env, r)
          Val::new(
            VBool(rv.v.bool_of().unwrap_or(true)),
            lv.tainted || rv.tainted,
          )
        }
      }
    }
    EBin(OpOr, l, r) => {
      let lv = eval(p, env, l)
      match lv.v.bool_of() {
        Some(true) => clean(VBool(true))
        _ => {
          let rv = eval(p, env, r)
          Val::new(
            VBool(rv.v.bool_of().unwrap_or(false)),
            lv.tainted || rv.tainted,
          )
        }
      }
    }
    EBin(op, l, r) => {
      let lv = eval(p, env, l)
      let rv = eval(p, env, r)
      // An operand written as UNSIGNED (`to_uint()`, `0xffU`, `reinterpret_as_uint`)
      // gives the operation unsigned semantics.  Without this `(b.to_uint() % 256U)`
      // on the signed bit pattern -1 stayed -1 instead of 255 (S5).
      if expr_is_unsigned_int(l) || expr_is_unsigned_int(r) {
        arith_unsigned(op, lv, rv)
      } else {
        arith(op, lv, rv)
      }
    }
    EUn(UnNeg, x) => {
      let v = eval(p, env, x)
      match v.v.numeric() {
        Some(d) => Val::new(numeric_result(-d, v, v), v.tainted)
        None => Val::new(VUnknown, v.tainted)
      }
    }
    EUn(UnNot, x) => {
      let v = eval(p, env, x)
      match v.v.bool_of() {
        Some(b) => Val::new(VBool(!b), v.tainted)
        None => Val::new(VUnknown, v.tainted)
      }
    }
    EIndex(base, idx) => {
      let bv = eval(p, env, base)
      let iv = eval(p, env, idx)
      p.events.push(
        TraceEvent::new(
          EvIndex,
          p.func_name,
          p.file,
          e.span.start_line,
          0,
          base.render(),
          iv.v.repr(),
          iv.tainted,
          p.trial,
          unique_reads(p),
        ),
      )
      // A PARAMETER ARRAY is caller-supplied: its length is a symbolic N,
      // not the length of the synthesized candidate (the first candidate is
      // empty).  An index outside the modelled candidate is therefore an
      // ASSUMPTION that it lies in [0, N), not a witnessed out-of-bounds
      // access (S2 of the openssl QA round).
      let is_param_array = match base.kind {
        EName(n) => p.param_names.contains(n)
        _ => false
      }
      if iv.tainted {
        // The alarm is about the OUT-OF-BOUNDS risk, and the strong finding is
        // the claim that the risk was WITNESSED.  There are three cases, and
        // they are three different claims:
        //
        //   * the observed index was INSIDE the observed array -- the risk was
        //     not witnessed, and the honest finding is the weaker claim
        //     (untrusted input selects the element);
        //   * the observed index was OUTSIDE the observed array -- the risk
        //     WAS witnessed, and the strong finding is right;
        //   * the array's LENGTH IS NOT KNOWN, or the index is not a number
        //     the analyser computed -- NOTHING was witnessed, and the strong
        //     finding would rest on the analyser's own array.
        //
        // The third case used to be filed as the strong finding, because the
        // "was the index inside?" question had only two answers and the
        // unknown took the second one.
        //
        // MEASURED (2026-12-12) on `riantr/moonbit_image@0.3.15`: 89 of the
        // 143 dynamic TAINT-INDEX findings carried an index the analyser could
        // not even compute -- the evidence says "?" -- and every one of them
        // was filed as the strong, DECIDED error.
        let len = bv.v.len_of()
        let witnessed = match (len, iv.v.numeric()) {
          (Some(n), Some(d)) => {
            let i = d.to_int()
            Some(i >= 0 && i < n)
          }
          _ => None
        }
        let not_witnessed_because = match (len, iv.v.numeric()) {
          (None, _) => "the array's length is not known"
          (Some(_), None) => "the index is not a number the analyser computed"
          _ => ""
        }
        // The evidence names the SOURCE's index expression, and then the VALUE
        // the model computed for it -- and it says that the value is the
        // model's.
        //
        // The old evidence printed the model's value where a reader looks for
        // the source's: `b[-1] of length 0` for a `b[off]` in a function
        // whose `b` is a parameter with content in it. That reads as a claim
        // about the code -- the array is empty, the index is minus one --
        // and it is a claim about the SYNTHESIZED INPUT the interpreter ran
        // with. An index that is a constant in the source (`buf[64]`) was
        // printed the same way, so one field carried two meanings: the
        // source's value when the source had one, and the model's when it
        // did not.
        //
        // The format now says which is which:
        //
        //   b[off] = -1 (synthesized input; array length 0 as modelled)
        //   buf[n] = 64 (synthesized input)
        //
        // The index expression is the SOURCE's, so the reader can find it in
        // the code; the value is the model's, and it is marked as such; and
        // the length is marked `as modelled` -- it is the length the analyser
        // had, and for a PARAMETER array that is not the length the source
        // declares. The QA round measured exactly that: `of length 0` on
        // arrays whose source has content in it.
        //
        // The value is the analyser's own. A tainted index is a value that
        // came out of a tainted input, and the tainted inputs are the
        // synthesized ones, so the value is what the analyser computed on
        // those inputs -- never a number the source states.
        let evidence = base.render() +
          "[" +
          idx.render() +
          "] = " +
          iv.v.repr() +
          (match len {
            Some(n) =>
              if is_param_array {
                " (synthesized input; parameter array, length " +
                n.to_string() +
                " as modelled, index assumed in bounds)"
              } else {
                " (synthesized input; array length " +
                n.to_string() +
                " as modelled)"
              }
            None => " (synthesized input)"
          })
        match witnessed {
          Some(true) =>
            p.findings.push(
              Finding::new(
                FTaintIndexRange,
                p.file,
                e.span.start_line,
                p.func_name,
                "untrusted input determines an array index; the observed index was inside the modelled array",
                "dynamic+symbolic",
                0.5,
                evidence,
              ),
            )
          Some(false) =>
            if is_param_array {
              p.findings.push(
                Finding::undecided(
                  FTaintIndexRange,
                  p.file,
                  e.span.start_line,
                  p.func_name,
                  "untrusted input selects an element of a caller-supplied array; the index is assumed to be within its length (synthesized input)",
                  "dynamic+symbolic",
                  0.6,
                  evidence,
                ),
              )
            } else {
              p.findings.push(
                Finding::new(
                  FTaintIndex,
                  p.file,
                  e.span.start_line,
                  p.func_name,
                  "tainted value reaches an array index / buffer offset",
                  "dynamic+symbolic",
                  0.8,
                  evidence,
                ),
              )
            }
          None =>
            // NOTHING was witnessed: the claim is an UNDECIDED one, and it
            // says why.  The policy in `policy.mbt` still calls it an error --
            // "we could not decide" is not "it is fine" -- but the report now
            // says that the analyser could not decide, instead of saying that
            // it saw an out-of-bounds access it never saw.
            p.findings.push(
              Finding::undecided(
                FTaintIndex,
                p.file,
                e.span.start_line,
                p.func_name,
                "tainted value reaches an array index / buffer offset; no out-of-bounds access was witnessed (" +
                not_witnessed_because +
                ")",
                "dynamic+symbolic",
                0.6,
                evidence,
              ),
            )
        }
      }
      match (bv.v, iv.v.numeric()) {
        (VArr(xs), Some(d)) => {
          let i = d.to_int()
          if i < 0 || i >= xs.length() {
            // The modelled length of a caller-supplied array is not the
            // caller's length: the out-of-candidate index is assumed in
            // bounds, not witnessed out of bounds (S2).
            if !is_param_array {
              p.findings.push(
                Finding::new(
                  FRangeViolation,
                  p.file,
                  e.span.start_line,
                  p.func_name,
                  "index out of bounds in an observed execution",
                  "dynamic",
                  1.0,
                  "index " +
                  i.to_string() +
                  " vs length " +
                  xs.length().to_string(),
                ),
              )
            }
            Val::new(VUnknown, bv.tainted || iv.tainted)
          } else {
            let elem = xs[i]
            Val::new(
              elem,
              bv.tainted || iv.tainted || elem_is_tainted(elem, bv),
            )
          }
        }
        _ => Val::new(VUnknown, bv.tainted || iv.tainted)
      }
    }
    ESlice(base, start, end) => {
      let bv = eval(p, env, base)
      let sv = match start {
        Some(x) => eval(p, env, x)
        None => clean(VInt(0))
      }
      let ev = match end {
        Some(x) => Some(eval(p, env, x))
        None => None
      }
      let tainted = bv.tainted ||
        sv.tainted ||
        (match ev {
          Some(v) => v.tainted
          None => false
        })
      // The bounds are used to build the value, not to raise a range
      // violation: a slice out of range is clamped by the runtime, so it
      // never reads out of bounds the way an index does.
      match
        (
          bv.v,
          sv.v.numeric(),
          match ev {
            Some(v) => v.v.numeric()
            None => None
          },
        ) {
        (VArr(xs), Some(sd), Some(ed)) => {
          let lo = if sd.to_int() < 0 { 0 } else { sd.to_int() }
          let hi = if ed.to_int() > xs.length() {
            xs.length()
          } else {
            ed.to_int()
          }
          let sub : Array[Value] = []
          let mut i = lo
          while i < hi {
            sub.push(xs[i])
            i = i + 1
          }
          Val::new(VArr(sub), tainted)
        }
        (VArr(xs), Some(sd), None) => {
          let lo = if sd.to_int() < 0 { 0 } else { sd.to_int() }
          let sub : Array[Value] = []
          let mut i = lo
          while i < xs.length() {
            sub.push(xs[i])
            i = i + 1
          }
          Val::new(VArr(sub), tainted)
        }
        _ => Val::new(VUnknown, tainted)
      }
    }
    ECall(name, args) => eval_call(p, env, name, args, e.span)
    EMethod(recv, m, args) => eval_method(p, env, recv, m, args, e.span)
    EField(base, _) => {
      let v = eval(p, env, base)
      Val::new(VUnknown, v.tainted)
    }
    EArray(xs) => {
      let out : Array[Value] = []
      let mut t = false
      for x in xs {
        let v = eval(p, env, x)
        out.push(v.v)
        t = t || v.tainted
      }
      Val::new(VArr(out), t)
    }
    ETuple(xs) => {
      let out : Array[Value] = []
      let mut t = false
      for x in xs {
        let v = eval(p, env, x)
        out.push(v.v)
        t = t || v.tainted
      }
      Val::new(VTuple(out), t)
    }
    ERange(_, _, _) =>
      // A RANGE is not a value: the toolchain says "Range operators are
      // currently only supported in `for .. in` loops". It is read by the
      // `for` loop itself, so evaluating one here means the range was used
      // somewhere it cannot be used.
      clean(VUnknown)
    EFn(_, _) => clean(VUnknown)
    EMatch(subject, arms) => {
      // THE SUBJECT is evaluated for its effects: it may call, and the call
      // is what the trace is about.
      ignore(eval(p, env, subject))
      // THE ARMS are alternatives: the pattern is not interpreted, so each
      // arm is executed in turn -- the rule `SMatch` follows -- and the value
      // is the one every arm agrees on, or unknown with the union of the
      // arms' taint. An arm that returns, breaks or continues parks its
      // signal for the enclosing statement and stops the match.
      let mut first = true
      let mut all_same = true
      let mut first_val : Value = VUnknown
      let mut taint = false
      let mut stopped = false
      for arm in arms {
        for name in arm.bindings {
          env[name] = clean(VUnknown)
        }
        match arm.guard_cond {
          Some(g) => ignore(eval(p, env, g))
          None => ()
        }
        let (sig, v) = eval_arm_value(p, env, arm.body, p.func_name)
        match sig {
          Normal => ()
          _ => {
            match p.pending {
              None => p.pending = Some(sig)
              Some(_) => ()
            }
            stopped = true
            break
          }
        }
        if first {
          first_val = v.v
          taint = v.tainted
          first = false
        } else {
          if v.v.repr() != first_val.repr() {
            all_same = false
          }
          taint = taint || v.tainted
        }
      }
      if stopped {
        clean(VUnknown)
      } else if first {
        clean(VUnit)
      } else if all_same {
        Val::new(first_val, taint)
      } else {
        Val::new(VUnknown, taint)
      }
    }
    EIf(cond, then_body, else_body) => {
      // THE CONDITION decides which branch runs when its value is known: a
      // known-true condition runs only the then branch, a known-false one
      // only the else branch, the rule `SIf` follows. When the condition is
      // unknown both branches are alternatives: each runs in turn and the
      // value is the one both branches agree on, or unknown with the union
      // of their taint. A branch that returns, breaks or continues parks its
      // signal for the enclosing statement.
      let cv = eval(p, env, cond)
      match cv.v.bool_of() {
        Some(true) => {
          let (sig, v) = eval_arm_value(p, env, then_body, p.func_name)
          match sig {
            Normal => v
            _ => {
              match p.pending {
                None => p.pending = Some(sig)
                Some(_) => ()
              }
              clean(VUnknown)
            }
          }
        }
        Some(false) => {
          let (sig, v) = eval_arm_value(p, env, else_body, p.func_name)
          match sig {
            Normal => v
            _ => {
              match p.pending {
                None => p.pending = Some(sig)
                Some(_) => ()
              }
              clean(VUnknown)
            }
          }
        }
        None => {
          let (sig_a, va) = eval_arm_value(p, env, then_body, p.func_name)
          match sig_a {
            Normal => {
              let (sig_b, vb) = eval_arm_value(p, env, else_body, p.func_name)
              match sig_b {
                Normal =>
                  if va.v.repr() == vb.v.repr() {
                    Val::new(va.v, va.tainted || vb.tainted)
                  } else {
                    Val::new(VUnknown, va.tainted || vb.tainted)
                  }
                _ => {
                  match p.pending {
                    None => p.pending = Some(sig_b)
                    Some(_) => ()
                  }
                  clean(VUnknown)
                }
              }
            }
            _ => {
              match p.pending {
                None => p.pending = Some(sig_a)
                Some(_) => ()
              }
              clean(VUnknown)
            }
          }
        }
      }
    }
    ECatch(base, catch_arms, noraise_arms) => {
      // THE BASE is evaluated first: on the path where nothing was raised
      // its value is the value of the expression. THE ARMS are alternatives,
      // the rule `EMatch` follows: the catch arms are executed in turn with
      // their pattern's bindings unknown, and a `noraise` arm gets the
      // base's value in its single binding (`v => v` is the identity). The
      // value is the one every path agrees on, or unknown with the union of
      // their taint; an arm that returns, breaks or continues parks its
      // signal for the enclosing statement and stops the handler.
      let saved_raised = p.raised
      p.raised = false
      let bv = eval(p, env, base)
      p.raised = false
      let first_val = bv.v
      let mut taint = bv.tainted
      let mut all_same = true
      let mut stopped = false
      for arm in catch_arms {
        for name in arm.bindings {
          env[name] = clean(VUnknown)
        }
        match arm.guard_cond {
          Some(g) => ignore(eval(p, env, g))
          None => ()
        }
        let (sig, v) = eval_arm_value(p, env, arm.body, p.func_name)
        match sig {
          Normal => {
            if v.v.repr() != first_val.repr() {
              all_same = false
            }
            taint = taint || v.tainted
          }
          _ => {
            match p.pending {
              None => p.pending = Some(sig)
              Some(_) => ()
            }
            stopped = true
            break
          }
        }
      }
      if !stopped {
        for arm in noraise_arms {
          if arm.bindings.length() == 1 {
            env[arm.bindings[0]] = bv
          } else {
            for name in arm.bindings {
              env[name] = clean(VUnknown)
            }
          }
          match arm.guard_cond {
            Some(g) => ignore(eval(p, env, g))
            None => ()
          }
          let (sig, v) = eval_arm_value(p, env, arm.body, p.func_name)
          match sig {
            Normal => {
              if v.v.repr() != first_val.repr() {
                all_same = false
              }
              taint = taint || v.tainted
            }
            _ => {
              match p.pending {
                None => p.pending = Some(sig)
                Some(_) => ()
              }
              stopped = true
              break
            }
          }
        }
      }
      let arm_raised = p.raised
      p.raised = saved_raised || arm_raised
      if stopped {
        clean(VUnknown)
      } else if all_same {
        Val::new(first_val, taint)
      } else {
        Val::new(VUnknown, taint)
      }
    }
    EUnknown(_) => clean(VUnknown)
  }
}

///|
/// Execute an arm body of a `match` expression and return the value it yields.
///
/// The last statement is an `SExpr` for the usual `pat => expr` arm: it is
/// evaluated here and its value is returned without evaluating it twice. Any
/// other last statement is run through the statement loop and the arm yields
/// Unit; a `return`, `break` or `continue` comes back as its signal.
fn eval_arm_value(
  p : Interp,
  env : Map[String, Val],
  stmts : Array[Stmt],
  fn_name : String,
) -> (Signal, Val) {
  if stmts.length() == 0 {
    return (Normal, clean(VUnit))
  }
  let last_i = stmts.length() - 1
  let prefix : Array[Stmt] = []
  for i in 0..<last_i {
    prefix.push(stmts[i])
  }
  let sig = exec_block(p, env, prefix, fn_name)
  match sig {
    Normal => ()
    _ => return (sig, clean(VUnit))
  }
  match p.pending {
    Some(_) => return (Normal, clean(VUnit))
    None => ()
  }
  let last = stmts[last_i]
  match last.kind {
    SExpr(e) => {
      p.steps = p.steps + 1
      let v = eval(p, env, e)
      p.expr_values[last.id] = v
      // A `return`/`break`/`continue` parked while the expression ran is the
      // signal of this arm, not a value: hand it back so the match stops.
      match p.pending {
        Some(sig) => (sig, v)
        None => (Normal, v)
      }
    }
    _ => {
      let sig2 = exec_stmt(p, env, last, fn_name)
      match sig2 {
        Normal => (Normal, clean(VUnit))
        _ => (sig2, clean(VUnit))
      }
    }
  }
}

///|
fn elem_is_tainted(elem : Value, container : Val) -> Bool {
  ignore(elem)
  ignore(container)
  false
}

///|
fn eval_method(
  p : Interp,
  env : Map[String, Val],
  recv : Expr,
  m : String,
  args : Array[Expr],
  span : Span,
) -> Val {
  // A MODULE's function written as a method call: `Array.make(n, 0)`. The
  // parser reads a qualified path `Array::make` as a field access and then
  // a call, so the two spellings of the SAME call reach the analyzer by
  // different routes -- and the allocation rule has to answer to both, or
  // the same call is analysed two ways.
  if p.raised {
    return clean(VUnknown)
  }
  let owner = match recv.kind {
    EName(n) => n
    _ => ""
  }
  if (m == "make" || m == "new") && (owner == "Array" || owner == "FixedArray") {
    return eval_call(p, env, owner + "." + m, args, span)
  }
  // A NON-DETERMINISTIC PRIMITIVE RETURNS A FRESH VALUE PER CALL.
  //
  // `@random.uint32()` is not a constant.  Modelled as an unknown, the
  // `while octet == b'\x00'` loop that rejects a zero octet took its body on
  // every check and a long caller burned the step budget inside it (S4 of
  // the openssl QA round).  The sequence is deterministic -- derived from
  // the trial, the call ordinal and a FIXED base -- so two runs of the same
  // tree agree, and every call is a different value.
  if owner == "@random" &&
    (
      m == "uint32" ||
      m == "uint64" ||
      m == "int32" ||
      m == "next_uint32" ||
      m == "next_uint64" ||
      m == "next_int32"
    ) {
    p.fresh = p.fresh + 1
    let fresh = (p.fresh * 97 + p.trial * 31 + 17) % 254 + 1
    return Val::new(VInt(fresh), false)
  }
  let rv = eval(p, env, recv)
  if m == "to_byte" {
    match rv.v {
      VInt(n) => Val::new(VInt(n & 255), rv.tainted)
      _ => Val::new(VUnknown, rv.tainted)
    }
  } else if m == "to_uint" ||
    m == "to_int" ||
    m == "reinterpret_as_int" ||
    m == "reinterpret_as_uint" {
    match rv.v {
      VInt(n) => Val::new(VInt(n), rv.tainted)
      _ => Val::new(VUnknown, rv.tainted)
    }
  } else if m == "length" {
    // The LENGTH is the container's SIZE, and the size is not the contents.
    //
    // MEASURED on `riantr/moonbit_openssh@0.2.4`: the length inherited the
    // CONTENTS' taint, so `for i = 0; i < s.length(); i = i + 1 { s[i] }` over
    // a container that came from the network made the LOOP COUNTER tainted --
    // the counter was compared with a tainted bound and incremented by one --
    // and every `s[i]` in the body then fired TAINT-INDEX. With the rule in
    // place the two taint-index families held 952 rows on the wasm artifact of
    // that module; the repair took 500 of them away, 490 of them at sites
    // where the abstract layer makes no tainted-index claim at all. See
    // `docs/qa/OPENSSH_REPORT.md`.
    //
    // The abstract layer already says what the right rule is, in
    // `src/app/abs.mbt`, and it says it in TWO parts:
    //
    //   - an ARRAY's length takes the SIZE's taint -- "the sources that
    //     decide HOW MANY elements there are. It is NOT the contents' taint"
    //     (`abs.mbt`, the `length` rule, `AArr`);
    //   - a STRING's length takes the STRING's OWN taint -- `AStr` hands back
    //     the receiver's taint, because a string's length is a function of
    //     the string's own bytes.
    //
    // This layer has no separate size taint to carry, so an ARRAY's length
    // it hands back is clean; the size's own taint is still reported where
    // it is decided, at the allocation (TAINT-ALLOC), and the abstract layer
    // still carries it.
    //
    // The string keeps its taint, and that is not a guess: GROUND TRUTH 2 of
    // `ifds_spike_wbtest` -- `let n = user.length(); ys[n]` -- is a real
    // sink, and GROUND TRUTH 3 -- `Array::make(user.length(), 0)` -- is a
    // real tainted allocation. Both need the string's length to carry the
    // string's taint.
    match rv.v {
      VStr(_) =>
        match rv.v.len_of() {
          Some(n) => Val::new(VInt(n), rv.tainted)
          None => Val::new(VUnknown, rv.tainted)
        }
      _ =>
        match rv.v.len_of() {
          Some(n) => clean(VInt(n))
          None => clean(VUnknown)
        }
    }
  } else if m == "to_string" {
    Val::new(VStr(rv.v.repr()), rv.tainted)
  } else if m == "to_array" {
    // `String::to_array` is modelled with the REAL characters. Without it the
    // result was an unknown value, and an unknown value has no LENGTH -- so
    // every index into a string was an index of unknown bounds, and the
    // taint alarm on it could never be resolved either way.
    match rv.v {
      VStr(s) => {
        let xs : Array[Value] = []
        for ch in s.to_array() {
          xs.push(VStr(ch.to_string()))
        }
        Val::new(VArr(xs), rv.tainted)
      }
      _ => Val::new(VUnknown, rv.tainted)
    }
  } else if m == "copy" {
    match rv.v {
      VArr(xs) => Val::new(VArr(xs.copy()), rv.tainted)
      _ => Val::new(VUnknown, rv.tainted)
    }
  } else if m == "push" {
    let arg = if args.length() > 0 {
      eval(p, env, args[0])
    } else {
      clean(VUnknown)
    }
    match rv.v {
      VArr(xs) => xs.push(arg.v)
      _ => ()
    }
    clean(VUnit)
  } else if m == "get" {
    let idx = if args.length() > 0 {
      eval(p, env, args[0])
    } else {
      clean(VUnknown)
    }
    match (rv.v, idx.v.numeric()) {
      (VArr(xs), Some(d)) =>
        if d.to_int() >= 0 && d.to_int() < xs.length() {
          Val::new(xs[d.to_int()], rv.tainted || idx.tainted)
        } else {
          Val::new(VUnknown, rv.tainted || idx.tainted)
        }
      _ => Val::new(VUnknown, rv.tainted || idx.tainted)
    }
  } else if m == "sort" || m == "stable_sort" {
    match rv.v {
      VArr(xs) => sort_values(xs)
      _ => ()
    }
    clean(VUnit)
  } else {
    let mut t = rv.tainted
    for a in args {
      let av = eval(p, env, a)
      t = t || av.tainted
    }
    p.events.push(
      TraceEvent::new(
        EvCall,
        p.func_name,
        p.file,
        recv.span.start_line,
        0,
        "." + m,
        "?",
        t,
        p.trial,
        unique_reads(p),
      ),
    )
    Val::new(VUnknown, t)
  }
}

///|
fn sort_values(xs : Array[Value]) -> Unit {
  let mut i = 0
  while i < xs.length() {
    let mut j = 0
    while j + 1 < xs.length() - i {
      let a = xs[j].numeric().unwrap_or(0.0)
      let b = xs[j + 1].numeric().unwrap_or(0.0)
      if a > b {
        let tmp = xs[j]
        xs[j] = xs[j + 1]
        xs[j + 1] = tmp
      }
      j = j + 1
    }
    i = i + 1
  }
}

///|
fn eval_call(
  p : Interp,
  env : Map[String, Val],
  name : String,
  args : Array[Expr],
  span : Span,
) -> Val {
  // A raised path does not evaluate further calls.
  if p.raised {
    return clean(VUnknown)
  }
  // The parser renders a qualified path with a DOT -- `Array::make(n)`
  // becomes the call name `Array.make` -- so the `::` spelling never
  // arrives here, and a rule that matches only that spelling is DEAD.
  // Both are accepted, because a caller may build the expression itself.
  if name == "Array.make" ||
    name == "Array::make" ||
    name == "FixedArray.make" ||
    name == "FixedArray::make" ||
    name == "Array.new" ||
    name == "Array::new" {
    let size = if args.length() > 0 {
      eval(p, env, args[0])
    } else {
      clean(VInt(0))
    }
    let init = if args.length() > 1 {
      eval(p, env, args[1])
    } else {
      clean(VUnknown)
    }
    let size_value = size.v.numeric()
    // The allocation is MODELLED when the size is a number the analyser can
    // use: the array is then really built, and the tainted size really
    // reached a real allocation.  A size the analyser could not compute, or
    // one outside the range it models, means the allocation was NOT performed
    // -- and a claim about an allocation that was not witnessed is not a
    // decided claim.
    let allocation_modelled = match size_value {
      Some(d) => {
        let n = d.to_int()
        n >= 0 && n <= 64
      }
      None => false
    }
    if size.tainted {
      // The size is the ANALYSER'S OWN value. A size that untrusted input
      // controls is never a literal the source states -- a literal is never
      // tainted -- so the number printed here is what the analyser computed
      // on its synthesized inputs.
      //
      // The index family says exactly that in its own evidence
      // ("synthesized input"), and this one has to say it too: without the
      // marker, a reader takes "[0,64]" for a number the program wrote, and
      // the finding reads as a claim about the SOURCE rather than about the
      // analyser. MEASURED 2026-12-12 on `riantr/moonbit_openssl@0.1.0`: the
      // 116 TAINT-ALLOC findings carried the bare value, and NOT ONE of them
      // said where the value came from, while the index family's 273 all did.
      //
      // And the same rule the index family follows applies here: the strong
      // claim needs a WITNESS.  When the analyser did not model the
      // allocation, the evidence is a value the analyser made up, and the
      // claim is an UNDECIDED one.
      //
      // MEASURED (2026-12-12) on `riantr/moonbit_image@0.3.15`: 41 of the 55
      // dynamic TAINT-ALLOC findings carried a size the analyser could not
      // compute ("?" in the evidence), and every one of them was filed as a
      // DECIDED error.
      let alloc_reason = match size_value {
        None => "the size is not a number the analyser computed"
        Some(d) => {
          let n = d.to_int()
          if n < 0 {
            "the analyser's own size is negative"
          } else {
            "the analyser's own size is outside the range the analyser models"
          }
        }
      }
      if allocation_modelled {
        p.findings.push(
          Finding::new(
            FTaintAlloc,
            p.file,
            span.start_line,
            p.func_name,
            "tainted value controls an allocation size",
            "dynamic+symbolic",
            0.8,
            name + "(" + size.v.repr() + ", ...) (synthesized input)",
          ),
        )
      } else {
        p.findings.push(
          Finding::undecided(
            FTaintAlloc,
            p.file,
            span.start_line,
            p.func_name,
            "tainted value controls an allocation size; no allocation was witnessed (" +
            alloc_reason +
            ")",
            "dynamic+symbolic",
            0.6,
            name + "(" + size.v.repr() + ", ...) (synthesized input)",
          ),
        )
      }
      p.events.push(
        TraceEvent::new(
          EvAlloc,
          p.func_name,
          p.file,
          span.start_line,
          0,
          name,
          size.v.repr(),
          true,
          p.trial,
          unique_reads(p),
        ),
      )
    }
    match size_value {
      Some(d) =>
        if allocation_modelled {
          let xs : Array[Value] = []
          let mut i = 0
          while i < d.to_int() {
            xs.push(init.v)
            i = i + 1
          }
          Val::new(VArr(xs), size.tainted || init.tainted)
        } else {
          Val::new(VUnknown, size.tainted)
        }
      None => Val::new(VUnknown, size.tainted)
    }
  } else if name == "abort" || name == "panic" || name == "fail" {
    let mut t = false
    for a in args {
      let av = eval(p, env, a)
      t = t || av.tainted
    }
    p.events.push(
      TraceEvent::new(
        EvAbort,
        p.func_name,
        p.file,
        span.start_line,
        0,
        name,
        "",
        t,
        p.trial,
        unique_reads(p),
      ),
    )
    clean(VUnit)
  } else if name == "raise" {
    // A `raise` TERMINATES THE PATH: the statements after it in this
    // function -- and in its callers, until a catch -- do not run.  Without
    // this, a guard such as `if len < 0 { raise ... }` fell through to
    // `FixedArray::make(len)` in the model (S3 of the openssl QA round).
    for a in args {
      let _ = eval(p, env, a)
    }
    p.raised = true
    clean(VUnknown)
  } else if name == "require" || name == "assert_true" || name == "assert_eq" {
    let _ = if args.length() > 0 { eval(p, env, args[0]) } else { clean(VUnit) }
    clean(VUnit)
  } else if name == "println" || name == "print" || name == "inspect" {
    for a in args {
      let _ = eval(p, env, a)
    }
    clean(VUnit)
  } else if name.has_prefix("@env.args") || name == "@process" {
    p.events.push(
      TraceEvent::new(
        EvSource,
        p.func_name,
        p.file,
        span.start_line,
        0,
        name,
        "argv",
        true,
        p.trial,
        "",
      ),
    )
    Val::new(VStr("tainted-argv"), true)
  } else if name == "Int.to_string" ||
    name == "Int::to_string" ||
    name == "Double.to_string" ||
    name == "Double::to_string" {
    let v = if args.length() > 0 {
      eval(p, env, args[0])
    } else {
      clean(VUnknown)
    }
    Val::new(VStr(v.v.repr()), v.tainted)
  } else if name == "Int.from_string" ||
    name == "Int::from_string" ||
    name == "Double.from_string" ||
    name == "Double::from_string" {
    let v = if args.length() > 0 {
      eval(p, env, args[0])
    } else {
      clean(VUnknown)
    }
    Val::new(VInt(0), v.tainted)
  } else {
    let arg_vals : Array[Val] = []
    let mut t = false
    for a in args {
      let av = eval(p, env, a)
      arg_vals.push(av)
      t = t || av.tainted
    }
    p.events.push(
      TraceEvent::new(
        EvCall,
        p.func_name,
        p.file,
        span.start_line,
        0,
        name,
        arg_vals.length().to_string(),
        t,
        p.trial,
        unique_reads(p),
      ),
    )
    match p.funcs.get(name) {
      Some(target) =>
        if p.depth < p.max_depth {
          call_user(p, target, arg_vals, span)
        } else {
          // The RECURSION DEPTH budget was exhausted, so the call chain was
          // NOT followed any deeper.  The value the call would have returned
          // is unknown, and everything computed from it is unknown too, so
          // nothing about the rest of the chain was decided.
          //
          // That is a claim the analyser could NOT DECIDE -- not a claim about
          // the module -- and it is reported as such, with the same family and
          // the same verdict as the step budget above.
          //
          // BEFORE THIS, THE TRUNCATION WAS SILENT.  A recursive module and a
          // clean one produced the same report: the value that could not be
          // computed was simply absent, and an absent claim is
          // indistinguishable from a decided and clean one.
          if !p.depth_budget {
            p.depth_budget = true
            p.findings.push(
              Finding::undecided(
                FBudget,
                p.file,
                span.start_line,
                p.func_name,
                "the recursion depth budget was exhausted: the call chain was not followed past this depth, so no claim about the rest of it was decided",
                "dynamic",
                0.6,
                "max_depth=" +
                p.max_depth.to_string() +
                " depth=" +
                p.depth.to_string() +
                " call=" +
                name,
              ),
            )
            p.events.push(
              TraceEvent::new(
                EvBudget,
                p.func_name,
                p.file,
                span.start_line,
                0,
                name,
                "",
                false,
                p.trial,
                "depth budget",
              ),
            )
          }
          Val::new(VUnknown, t)
        }
      None =>
        // A call that crosses the C boundary. The value it returns is a
        // FOREIGN value: it lives in the other address space, and the
        // analyzer knows only which symbol produced it.
        match ffi_lookup(p.ffi, name) {
          Some(d) => Val::new(VForeign(d.symbol), t)
          None => Val::new(VUnknown, t)
        }
    }
  }
}

///|
fn call_user(p : Interp, target : Func, args : Array[Val], span : Span) -> Val {
  let saved_func = p.func_name
  let saved_file = p.file
  let saved_reads = p.reads.copy()
  let saved_params = p.param_names
  let params : Map[String, Bool] = Map([])
  for prm in target.params {
    params[prm.name] = true
  }
  p.param_names = params
  p.depth = p.depth + 1
  p.func_name = target.name
  p.file = target.file
  p.reads.clear()
  let env : Map[String, Val] = Map([])
  let mut i = 0
  while i < target.params.length() && i < args.length() {
    env[target.params[i].name] = args[i]
    i = i + 1
  }
  p.events.push(
    TraceEvent::new(
      EvEnter,
      target.name,
      target.file,
      target.span.start_line,
      0,
      target.name,
      args.length().to_string(),
      false,
      p.trial,
      "",
    ),
  )
  let sig = exec_block(p, env, target.body, target.name)
  let result = match sig {
    Returned(v) => v
    _ => clean(VUnit)
  }
  p.depth = p.depth - 1
  p.func_name = saved_func
  p.file = saved_file
  p.param_names = saved_params
  for r in saved_reads {
    p.reads.push(r)
  }
  ignore(span)
  result
}

///|
fn is_literal_true(e : Expr) -> Bool {
  match e.kind {
    EBool(true) => true
    EName(n) => n == "true"
    _ => false
  }
}

///|
fn exec_block(
  p : Interp,
  env : Map[String, Val],
  stmts : Array[Stmt],
  fn_name : String,
) -> Signal {
  for s in stmts {
    if p.raised {
      return Normal
    }
    if p.steps >= p.max_steps {
      if !p.budget {
        p.budget = true
        // The execution budget ran out, so the rest of this function was NOT
        // executed.  Nothing about it was decided -- that is the difference
        // between this finding and a claim about the module, and the verdict
        // is what says so.
        //
        // THE NAME OF THIS BUDGET.  There are TWO step budgets in this tool and
        // they are not the same one: the MODULE's total-step budget, which is
        // what the report's section 2 names and what `stopped_by` reports, and
        // the FUNCTION's own `max_steps`, which is what this finding is
        // about.  Both were called "the budget", and a reader who met the
        // report's "the step budget (100000 steps) was not reached" and this
        // finding's "the execution budget was exhausted" could not tell which
        // one had run out.  So this finding names its own.
        // THE BUDGET'S OWNER, not the innermost callee (open defect 4.1 of
        // STATUS): the counter belongs to the entry function's trial, so the
        // claim and its event are filed against the entry function.
        p.findings.push(
          Finding::undecided(
            FBudget,
            p.entry_file,
            p.entry_line,
            p.entry_name,
            "this function's own step budget was exhausted: the rest of this function was not executed, so no claim about it was decided",
            "dynamic",
            0.6,
            "function step budget max_steps=" + p.max_steps.to_string(),
          ),
        )
        p.events.push(
          TraceEvent::new(
            EvBudget,
            p.entry_name,
            p.entry_file,
            p.entry_line,
            s.id,
            "",
            "",
            false,
            p.trial,
            "",
          ),
        )
      }
      return Normal
    }
    p.reads.clear()
    match p.pending {
      Some(sig) => {
        p.pending = None
        return sig
      }
      None => ()
    }
    let sig = exec_stmt(p, env, s, fn_name)
    match sig {
      Normal =>
        match p.pending {
          Some(sig2) => {
            p.pending = None
            return sig2
          }
          None => ()
        }
      _ => return sig
    }
  }
  Normal
}

///|
fn exec_stmt(
  p : Interp,
  env : Map[String, Val],
  s : Stmt,
  fn_name : String,
) -> Signal {
  p.steps = p.steps + 1
  match s.kind {
    SLet(name, _, e) => {
      let v = eval(p, env, e)
      env[name] = v
      observe_def(p, name, v, s.span, s.id)
      Normal
    }
    SAssign(lhs, rhs) => {
      let v = eval(p, env, rhs)
      match lhs.kind {
        EName(n) => {
          env[n] = v
          observe_def(p, n, v, s.span, s.id)
        }
        EIndex(base, idx) => {
          let iv = eval(p, env, idx)
          match base.kind {
            EName(n) =>
              match env.get(n) {
                Some(bv) =>
                  match bv.v {
                    VArr(xs) => {
                      match iv.v.numeric() {
                        Some(d) =>
                          if d.to_int() >= 0 && d.to_int() < xs.length() {
                            xs[d.to_int()] = v.v
                          } else if !p.param_names.contains(n) {
                            p.findings.push(
                              Finding::new(
                                FRangeViolation,
                                p.file,
                                s.span.start_line,
                                fn_name,
                                "store index out of bounds in an observed execution",
                                "dynamic",
                                1.0,
                                n + "[" + d.to_int().to_string() + "]",
                              ),
                            )
                          }
                        None => ()
                      }
                      observe_def(p, n, Val::new(bv.v, v.tainted), s.span, s.id)
                    }
                    _ => ()
                  }
                None => ()
              }
            _ => ()
          }
        }
        _ => ()
      }
      Normal
    }
    SAssignOp(op, lhs, rhs) => {
      let rhs_v = eval(p, env, rhs)
      match lhs.kind {
        EName(n) => {
          let cur = env.get(n).unwrap_or(clean(VInt(0)))
          let v = arith(op, cur, rhs_v)
          env[n] = v
          observe_def(p, n, v, s.span, s.id)
        }
        _ => ()
      }
      Normal
    }
    SIf(cond, then_b, else_b) => {
      let cv = eval(p, env, cond)
      p.events.push(
        TraceEvent::new(
          EvCond,
          fn_name,
          p.file,
          s.span.start_line,
          s.id,
          "if",
          cv.v.repr(),
          cv.tainted,
          p.trial,
          unique_reads(p),
        ),
      )
      match cv.v.bool_of() {
        Some(true) => exec_block(p, env, then_b, fn_name)
        Some(false) => exec_block(p, env, else_b, fn_name)
        None => {
          let sig = exec_block(p, env, then_b, fn_name)
          match sig {
            Normal => exec_block(p, env, else_b, fn_name)
            _ => sig
          }
        }
      }
    }
    SWhile(cond, body) => {
      let mut iterations = 0
      let mut result = Normal
      let skips_before = p.unmodelled_skips
      while iterations < 64 && p.steps < p.max_steps && !p.raised {
        let cv = eval(p, env, cond)
        p.events.push(
          TraceEvent::new(
            EvCond,
            fn_name,
            p.file,
            s.span.start_line,
            s.id,
            "while",
            cv.v.repr(),
            cv.tainted,
            p.trial,
            unique_reads(p),
          ),
        )
        // The loop's TRIP COUNT may depend on untrusted data. That is a claim
        // about how many times the body runs -- not a claim that the body's
        // values carry the taint.
        //
        // The rule that used to be here -- "a tainted loop condition taints
        // every NUMBER it reads" -- is the same false claim that was removed
        // from the abstract layer in IFDS Phase 1: "the tainted value is the
        // BOUND, and the counter does not carry the bound's taint". The
        // dynamic layer kept it, and `docs/qa/IFDS_PHASE1.md` recorded the
        // difference and left the repair to a later release. The difference
        // was never a semantic one: the dynamic layer reports what it
        // OBSERVED, and the value it observed for the counter was 0, 1, 2,
        // ... -- clean.
        //
        // MEASURED on `riantr/moonbit_openssh@0.2.4`: with the rule in place,
        // the two taint-index families held 952 rows on the wasm artifact --
        // 600 `TAINT-INDEX` and 352 `TAINT-INDEX-RANGE`. The repair took 500
        // of them away: 490 sat at sites where the abstract layer makes NO
        // tainted-index claim at all -- the dynamic layer had invented those
        // -- and 10 sat at sites where its claim survives in the STRONGER
        // form. The families hold 449 rows now, 227 of them the abstract
        // layer's own.
        //
        // What survives the rule is the honest claim, and the layer that can
        // make it is the abstract one: the counter's value is BOUNDED by the
        // bound, so the index MAY be out of bounds.
        match cv.v.bool_of() {
          Some(false) => {
            result = Normal
            break
          }
          _ => {
            let sig = exec_block(p, env, body, fn_name)
            p.events.push(
              TraceEvent::new(
                EvLoop,
                fn_name,
                p.file,
                s.span.start_line,
                s.id,
                "iter",
                iterations.to_string(),
                cv.tainted,
                p.trial,
                "",
              ),
            )
            iterations = iterations + 1
            match sig {
              BreakLoop => {
                result = Normal
                break
              }
              ContinueLoop => continue
              Normal => ()
              Returned(v) => return Returned(v)
            }
            if is_literal_true(cond) && iterations >= 64 && !has_gap(body) {
              // The cap was reached, but only a body the model fully
              // understands proves the loop is infinite. A body with an
              // unmodelled construct in it may break out of the loop, and
              // then the cap says nothing about the program.
              //
              // A body that RAN to the cap can still hold a loop whose
              // collection was not modelled: `for x in xs` with `xs = ?`
              // executes zero times in the model (each time through the
              // outer loop), and the exit it never got to execute may be
              // the exit the real program takes.  The cap is then a fact
              // about the MODEL, not about the program, and the finding
              // says so by carrying the undecided verdict the policy
              // already knows how to report.
              if p.unmodelled_skips > skips_before {
                p.findings.push(
                  Finding::undecided(
                    FInfinite,
                    p.file,
                    s.span.start_line,
                    fn_name,
                    "loop reached the iteration cap, but part of its body was not modelled so it may terminate",
                    "dynamic",
                    0.7,
                    "iterations=64; unmodelled loop body skipped",
                  ),
                )
              } else {
                p.findings.push(
                  Finding::new(
                    FInfinite,
                    p.file,
                    s.span.start_line,
                    fn_name,
                    "loop did not terminate within the iteration cap (possible infinite loop)",
                    "dynamic",
                    0.7,
                    "iterations=64",
                  ),
                )
              }
            }
          }
        }
      }
      result
    }
    SFor(name, init, cond, step, body) => {
      let iv = eval(p, env, init)
      env[name] = iv
      let mut iterations = 0
      while iterations < 64 && p.steps < p.max_steps && !p.raised {
        let cv = eval(p, env, cond)
        // The loop's TRIP COUNT may depend on untrusted data. That is a claim
        // about how many times the body runs -- not a claim that the body's
        // values carry the taint.
        //
        // The rule that used to be here -- "a tainted loop condition taints
        // every NUMBER it reads" -- is the same false claim that was removed
        // from the abstract layer in IFDS Phase 1: "the tainted value is the
        // BOUND, and the counter does not carry the bound's taint". The
        // dynamic layer kept it, and `docs/qa/IFDS_PHASE1.md` recorded the
        // difference and left the repair to a later release. The difference
        // was never a semantic one: the dynamic layer reports what it
        // OBSERVED, and the value it observed for the counter was 0, 1, 2,
        // ... -- clean.
        //
        // MEASURED on `riantr/moonbit_openssh@0.2.4`: with the rule in place,
        // the two taint-index families held 952 rows on the wasm artifact --
        // 600 `TAINT-INDEX` and 352 `TAINT-INDEX-RANGE`. The repair took 500
        // of them away: 490 sat at sites where the abstract layer makes NO
        // tainted-index claim at all -- the dynamic layer had invented those
        // -- and 10 sat at sites where its claim survives in the STRONGER
        // form. The families hold 449 rows now, 227 of them the abstract
        // layer's own.
        //
        // What survives the rule is the honest claim, and the layer that can
        // make it is the abstract one: the counter's value is BOUNDED by the
        // bound, so the index MAY be out of bounds.
        match cv.v.bool_of() {
          Some(false) => break
          _ => {
            let sig = exec_block(p, env, body, fn_name)
            match sig {
              BreakLoop => break
              Returned(v) => return Returned(v)
              _ => ()
            }
            let _ = eval(p, env, step)
            iterations = iterations + 1
          }
        }
      }
      Normal
    }
    SForIn(names, iter, body) => {
      match iter.kind {
        ERange(start_e, end_e, inclusive) => {
          // A RANGE loop: `for i in a..<b`.
          //
          // The end is evaluated ONCE, before the loop. MEASURED against the
          // toolchain: `for i in 0..<next(0)` yields ONE value, not one per
          // call -- a bound that the body changes does not change the trip
          // count.
          let sv = eval(p, env, start_e)
          let ev = eval(p, env, end_e)
          let range_reads = unique_reads(p)
          // A range whose bound is not a number the model knows is not a
          // range over zero elements: `int_of_value` would read `?` as 0 and
          // run the body zero times, which is the same silent skip a
          // non-array iterable gets below.  It is recorded as an unmodelled
          // region so the iteration cap can tell the two apart.
          if !is_numeric_value(sv.v) || !is_numeric_value(ev.v) {
            p.events.push(
              TraceEvent::new(
                EvUnsupported,
                fn_name,
                p.file,
                s.span.start_line,
                s.id,
                "for-in",
                sv.v.repr() + ".." + ev.v.repr(),
                sv.tainted || ev.tainted,
                p.trial,
                "unmodelled range bound: loop body not executed; " + s.text,
              ),
            )
            p.unmodelled_skips = p.unmodelled_skips + 1
          } else {
            let lo = int_of_value(sv.v)
            let hi = int_of_value(ev.v)
            let tainted = sv.tainted || ev.tainted
            let mut i = lo
            while (if inclusive { i <= hi } else { i < hi }) &&
                  p.steps < p.max_steps &&
                  !p.raised {
              seed_reads(p, range_reads)
              bind_for_binders(p, env, names, VInt(i), tainted, s.span, s.id)
              let sig = exec_block(p, env, body, fn_name)
              match sig {
                BreakLoop => break
                Returned(v) => return Returned(v)
                _ => ()
              }
              i = i + 1
            }
          }
        }
        _ => {
          let src = eval(p, env, iter)
          let src_names = unique_reads(p)
          match src.v {
            VArr(xs) => {
              let mut i = 0
              while i < xs.length() && p.steps < p.max_steps && !p.raised {
                seed_reads(p, src_names)
                bind_for_binders(
                  p,
                  env,
                  names,
                  xs[i],
                  src.tainted,
                  s.span,
                  s.id,
                )
                let sig = exec_block(p, env, body, fn_name)
                match sig {
                  BreakLoop => break
                  Returned(v) => return Returned(v)
                  _ => ()
                }
                i = i + 1
              }
            }
            _ => {
              // THE ITERABLE IS NOT A CONCRETE ARRAY.  Running the body
              // zero times would say the loop did nothing; the truth is the
              // model does not know what the body would have done.  The
              // trace records the skipped region and the decision the
              // iteration cap reads is recorded by the counter.
              p.events.push(
                TraceEvent::new(
                  EvUnsupported,
                  fn_name,
                  p.file,
                  s.span.start_line,
                  s.id,
                  "for-in",
                  src.v.repr(),
                  src.tainted,
                  p.trial,
                  "unmodelled iterable: loop body not executed; " + s.text,
                ),
              )
              p.unmodelled_skips = p.unmodelled_skips + 1
            }
          }
        }
      }
      Normal
    }
    SReturn(e) => {
      let v = match e {
        Some(x) => eval(p, env, x)
        None => clean(VUnit)
      }
      p.events.push(
        TraceEvent::new(
          EvReturn,
          fn_name,
          p.file,
          s.span.start_line,
          s.id,
          "return",
          v.v.repr(),
          v.tainted,
          p.trial,
          unique_reads(p),
        ),
      )
      Returned(v)
    }
    SBreak => BreakLoop
    SContinue => ContinueLoop
    SExpr(e) => {
      let v = eval(p, env, e)
      // The value of an expression statement is remembered by its statement
      // id, so a function body that ENDS with an expression can return it --
      // which is what MoonBit does: `fn f() -> Int { 42 }` returns 42.
      p.expr_values[s.id] = v
      Normal
    }
    SBlock(inner) => exec_block(p, env, inner, fn_name)
    STry(inner) => exec_block(p, env, inner, fn_name)
    SMatch(subject, arms) => {
      // THE SUBJECT is evaluated for its effects: it may call, and the call
      // is what the trace is about.
      ignore(eval(p, env, subject))
      // THE ARMS are alternatives, and the interpreter does not know which
      // one runs -- the pattern is not interpreted.  That is the same
      // situation as an `if` whose condition it cannot decide, and it gets
      // the same answer: the alternatives are executed in turn.
      let mut sig = Normal
      for arm in arms {
        // THE ARM'S BINDINGS are defined in the arm's scope, and their value
        // is not known: the pattern is not interpreted.
        for name in arm.bindings {
          env[name] = clean(VUnknown)
        }
        match arm.guard_cond {
          Some(g) => ignore(eval(p, env, g))
          None => ()
        }
        sig = exec_block(p, env, arm.body, fn_name)
        match sig {
          Normal => ()
          _ => break
        }
      }
      sig
    }
    SUnsupported(what) => {
      p.events.push(
        TraceEvent::new(
          EvUnsupported,
          fn_name,
          p.file,
          s.span.start_line,
          s.id,
          what,
          "",
          false,
          p.trial,
          s.text,
        ),
      )
      Normal
    }
  }
}

///|
/// The value of a function body that ENDS with an expression.
///
/// MoonBit gives a block the value of its last expression, so `fn f() -> Int
/// { 42 }` returns 42 and not Unit. The value was already computed while the
/// statement ran, so it is looked up by the statement's id rather than
/// evaluated a second time -- evaluating it twice would run its side effects
/// twice.
fn tail_value(p : Interp, body : Array[Stmt]) -> Val? {
  if body.length() == 0 {
    return None
  }
  let last = body[body.length() - 1]
  match last.kind {
    SExpr(_) =>
      match p.expr_values.get(last.id) {
        Some(v) => Some(v)
        None => None
      }
    _ => None
  }
}

///|
/// `inputs` is the INPUT SET to run, and it is optional: with no `inputs` the
/// function is run on the synthesized trials, exactly as before. With one, the
/// function is run on THAT input and on no other.
///
/// This is the seam the counterexample minimiser needs: a single input has to
/// be executable on its own, and the trial list cannot say which trial
/// produced a finding -- the finding carries no trial number, because the
/// finding's IDENTITY is its family, its place and its function, and the
/// evidence (which carries the observed value) changes with the input.
///
/// The published signature of this function is unchanged for a caller that
/// does not use it: the argument is optional.
pub fn run_function(
  fn_name : Func,
  funcs : Map[String, Func],
  opts : RunOptions,
  trial : Int32,
  global_values~ : Map[String, Val] = Map([]),
  ffi~ : Map[String, FfiDecl] = Map([]),
  inputs~ : Array[InputSet] = [],
) -> RunResult {
  let p = Interp::new(funcs, opts, trial, ffi)
  p.func_name = fn_name.name
  p.file = fn_name.file
  // THE BUDGET'S OWNER: the entry function.  A budget finding names this
  // function and its declaration line, not the innermost callee that was
  // executing when the counter ran out (open defect 4.1).
  p.entry_name = fn_name.name
  p.entry_file = fn_name.file
  p.entry_line = fn_name.span.start_line
  p.global_values = global_values
  let env : Map[String, Val] = Map([])
  let trials = if inputs.length() > 0 {
    inputs
  } else {
    synthesize(fn_name, opts.trials)
  }
  let param_names : Map[String, Bool] = Map([])
  for prm in fn_name.params {
    param_names[prm.name] = true
  }
  p.param_names = param_names
  let mut i = 0
  let mut run = 0
  while i < trials.length() {
    let input = trials[i]
    p.trial = i
    p.steps = 0
    p.fresh = 0
    p.raised = false
    let n = if input.args.length() < fn_name.params.length() {
      input.args.length()
    } else {
      fn_name.params.length()
    }
    let mut j = 0
    while j < n {
      env[fn_name.params[j].name] = input.args[j]
      p.events.push(
        TraceEvent::new(
          EvSource,
          fn_name.name,
          fn_name.file,
          fn_name.span.start_line,
          0,
          fn_name.params[j].name,
          input.args[j].v.repr(),
          true,
          i,
          "parameter",
        ),
      )
      j = j + 1
    }
    p.events.push(
      TraceEvent::new(
        EvEnter,
        fn_name.name,
        fn_name.file,
        fn_name.span.start_line,
        0,
        fn_name.name,
        input.args.length().to_string(),
        true,
        i,
        "",
      ),
    )
    let sig = exec_block(p, env, fn_name.body, fn_name.name)
    let rv = match sig {
      Returned(v) => v
      _ =>
        // MoonBit: the value of a function body is the value of its LAST
        // EXPRESSION, so a body that ends in an expression returns it rather
        // than Unit.
        match tail_value(p, fn_name.body) {
          Some(v) => v
          None => clean(VUnit)
        }
    }
    observe_def(p, "<ret>", rv, fn_name.span, -1)
    run = run + 1
    i = i + 1
  }
  let skipped : Array[String] = []
  {
    events: p.events,
    findings: p.findings,
    ranges: p.ranges,
    steps: p.steps,
    trials: run,
    functions_run: if run > 0 {
      1
    } else {
      0
    },
    functions_skipped: skipped,
    max_total_steps: 0,
    stopped_by_budget: false,
    stopped_by_count: false,
  }
}

///|
pub fn run_function_by_name(
  ast : ModuleAst,
  name : String,
  opts : RunOptions,
) -> RunResult {
  let funcs : Map[String, Func] = Map([])
  for f in ast.all_funcs_including_tests() {
    if !funcs.contains(f.name) {
      funcs[f.name] = f
    }
  }
  match funcs.get(name) {
    Some(f) => {
      let (global_values, _) = eval_globals(funcs, opts, ast)
      run_function(f, funcs, opts, 0, global_values~, ffi=ffi_map(ast))
    }
    None =>
      {
        events: [],
        findings: [],
        ranges: Ranges::new(),
        steps: 0,
        trials: 0,
        functions_run: 0,
        functions_skipped: [name],
        max_total_steps: 0,
        stopped_by_budget: false,
        stopped_by_count: false,
      }
  }
}

///|
/// Run the module, entering each function as an entry point.
///
/// THE DEFAULT SCAN ENTERS EVERY FUNCTION. The bound that stops it is a
/// WORK budget -- `max_total_steps`, the module-wide number of interpreted
/// steps -- and not a count of functions. The count was the wrong shape: it
/// bounded the work sixteen times over depending on which functions came
/// first in file order, and because it was taken in file order it took whole
/// DIRECTORIES and left whole directories uninterpreted.
///
/// `max_functions` is still honoured when it is set (it is 0 by default, and
/// 0 means "no count cap"), so an explicit `--max-functions` keeps working.
///
/// `per_function` lifts BOTH bounds: every function in the module is entered,
/// with no budget at all. It is an optional argument, so the published
/// signature of this function is unchanged for a caller that does not use it.
///
/// `max_total_steps` is an optional argument too, and it defaults to
/// `DEFAULT_MAX_TOTAL_STEPS`; 0 means "no budget".
///
/// THIS IS THE MODULE-WIDE RUNNER, and it stays that one.  The budget here is
/// the MODULE's: one budget for the whole module, spent on the first packages
/// in file order.  The per-package mode -- one budget per package -- is
/// `run_module_packages`, and it is what the command-line tool uses by
/// default.  The two are kept apart on purpose: `max_total_steps` means "the
/// module's budget" in THIS function, and a caller that already passes it
/// must keep getting what it asked for.  A budget that silently became a
/// per-package one would change what the number MEANS, and no signature check
/// would catch that.
///
/// THE COST IS REAL and it was measured: on `riantr/moonbit_doubleML@0.164.64`
/// (2,529 functions) the capped run took 11.4 s and 47,835 steps, and the
/// uncapped one 123.2 s and 465,001 steps, with 2,103,552 trace events
/// instead of 243,472. The budget is what keeps a large module cheap -- and
/// unlike the count it bounds the TRACE too, because the events a step
/// produces are stable across corpora (4.5 to 5.6 events per step).
pub fn run_module(
  ast : ModuleAst,
  opts : RunOptions,
  per_function~ : Bool = false,
  max_total_steps~ : Int32 = DEFAULT_MAX_TOTAL_STEPS,
) -> RunResult {
  let (result, _packages) = run_module_packages(
    ast,
    opts,
    per_function~,
    max_total_steps~,
    // The MODULE-WIDE runner, whatever the per-package runner's own default
    // is.  `max_total_steps` is documented here as the MODULE's budget, and a
    // budget that silently became a per-package one would change what the
    // number MEANS for every caller that already uses it -- a change no
    // signature check would catch.  The per-package runner is
    // `run_module_packages`, whose default is the per-package mode.
    per_package=false,
  )
  result
}

///|
/// Run the module PACKAGE BY PACKAGE, and say what each package cost.
///
/// THE MODE, AND WHY IT EXISTS.  The step budget is a bound on the WORK, and
/// the work of a module is the work of its PACKAGES.  A module-wide budget is
/// therefore a bound on the FIRST packages in file order: it is spent on the
/// first directory, and the rest of the tree is never interpreted.  MEASURED
/// on `riantr/moonbit_static_analysis@0.5.4` (17 packages): the module-wide
/// budget entered 711 of 1,437 functions and stopped inside `src/flow`,
/// while this mode entered 1,212 and reached every other package whole.
///
/// Per package, each package gets its own budget, so a module of N packages
/// has a budget of N times the one.  What is left over in one package does
/// NOT carry over to the next: each package's budget is spent on that
/// package, and that is the point -- a package's work is its own.
///
/// THE COUNT CAP STAYS MODULE-WIDE.  `--max-functions` bounds how many
/// functions are entered, and it is OFF by default; a per-package count
/// would multiply it the same way the budget is multiplied, and a reader who
/// asked for "150 functions" did not ask for "150 functions per package".
/// So the count is module-wide and the budget is per package.
///
/// THE ENTRY ORDINAL IS THE PACKAGE-MAJOR ONE.  The scan enters the
/// functions package by package, so the n-th entry of this run is not the
/// n-th function in file order.  The ordinal labels the events; the INPUTS
/// of a function are synthesized from the function itself and not from the
/// ordinal, so the FINDINGS of the two modes are the same.
///
/// The returned breakdown is EMPTY when `per_package` is false: there was no
/// per-package run, so there is no per-package result to report.
///
/// `per_package` DEFAULTS TO TRUE: the per-package mode is the default scan.
/// It became the default because the measurement says it is the better
/// default -- a module-wide budget is a bound on the FIRST packages in file
/// order, so the rest of the tree is never interpreted, and the per-package
/// budget reaches the whole module.  MEASURED on
/// `riantr/moonbit_static_analysis@0.5.4` (17 packages): the module-wide
/// budget entered 711 of 1,437 functions, and this mode entered 1,212 and
/// reached every other package whole.
///
/// `run_module` is the module-wide runner and says so: it passes
/// `per_package=false` explicitly, because its `max_total_steps` is the
/// MODULE's budget.
///
pub fn run_module_packages(
  ast : ModuleAst,
  opts : RunOptions,
  per_function~ : Bool = false,
  max_total_steps~ : Int32 = DEFAULT_MAX_TOTAL_STEPS,
  per_package~ : Bool = true,
) -> (RunResult, Array[PackageRun]) {
  let funcs : Map[String, Func] = Map([])
  for f in ast.all_funcs_including_tests() {
    if !funcs.contains(f.name) {
      funcs[f.name] = f
    }
  }
  let all_events : Array[TraceEvent] = []
  let all_findings : Array[Finding] = []
  let ranges = Ranges::new()
  let mut total_steps = 0
  let skipped : Array[String] = []
  let mut count = 0
  let mut stopped_by_budget = false
  let mut stopped_by_count = false
  // The GROUPS: one per package in the per-package mode, and ONE group that
  // holds the whole module otherwise.  The loop below is the same either
  // way -- the difference is that the budget is read from the GROUP's
  // counter, and a group is a package.
  let names : Array[String] = if per_package {
    module_packages(ast)
  } else {
    [""]
  }
  let groups : Map[String, Array[Func]] = if per_package {
    functions_by_package(ast)
  } else {
    let one : Map[String, Array[Func]] = Map([])
    one[""] = ast.all_funcs()
    one
  }
  // The GLOBAL REGION is computed once, before any function runs: the
  // top-level bindings are constants of the module.  Its events belong to
  // the package that DECLARES them, and they are counted before the run so
  // that a package's own count includes them.
  let (global_values, global_events) = eval_globals(funcs, opts, ast)
  for e in global_events {
    all_events.push(e)
  }
  let global_counts = count_events_by_package(ast, global_events)
  // The per-package rows, one per package, in the order the packages were
  // met.
  let packages : Array[PackageRun] = []
  for pkg_name in names {
    let pkg_funcs : Array[Func] = match groups.get(pkg_name) {
      Some(g) => g
      None => []
    }
    // The budget of THIS group.  In the module-wide mode there is one group,
    // so this is the module's budget, read from the same counter as before.
    let mut pkg_steps = 0
    let mut pkg_run = 0
    let mut pkg_skipped = 0
    let mut pkg_findings = 0
    let mut pkg_events = match global_counts.get(pkg_name) {
      Some(n) => n
      None => 0
    }
    let mut pkg_stopped = false
    for f in pkg_funcs {
      if opts.entry_filter != "" && f.name != opts.entry_filter {
        continue
      }
      // The COUNT cap: an explicit bound on how many functions are entered.
      // It is OFF by default, and what stops the default scan is the budget
      // below.
      if !per_function && opts.max_functions > 0 && count >= opts.max_functions {
        skipped.push(f.name)
        stopped_by_count = true
        pkg_skipped = pkg_skipped + 1
        continue
      }
      // The STEP BUDGET: the bound on WORK.  It is checked before a function
      // is entered, so the scan overshoots it by at most one function's own
      // budget.  In the per-package mode it is the GROUP's steps that are
      // compared, so the budget is spent per package.
      if !per_function && max_total_steps > 0 && pkg_steps >= max_total_steps {
        skipped.push(f.name)
        stopped_by_budget = true
        pkg_stopped = true
        pkg_skipped = pkg_skipped + 1
        continue
      }
      if f.body.length() == 0 {
        skipped.push(f.name)
        pkg_skipped = pkg_skipped + 1
        continue
      }
      let r = run_function(
        f,
        funcs,
        opts,
        count,
        global_values~,
        ffi=ffi_map(ast),
      )
      count = count + 1
      pkg_run = pkg_run + 1
      total_steps = total_steps + r.steps
      pkg_steps = pkg_steps + r.steps
      pkg_events = pkg_events + r.events.length()
      for e in r.events {
        all_events.push(e)
      }
      for finding in r.findings {
        all_findings.push(finding)
        pkg_findings = pkg_findings + 1
      }
      ranges.merge_from(r.ranges)
    }
    if per_package {
      packages.push({
        name: pkg_name,
        functions_run: pkg_run,
        functions_skipped: pkg_skipped,
        steps: pkg_steps,
        events: pkg_events,
        findings: pkg_findings,
        stopped_by_budget: pkg_stopped,
      })
    }
  }
  (
    {
      events: all_events,
      findings: all_findings,
      ranges,
      steps: total_steps,
      trials: count,
      functions_run: count,
      functions_skipped: skipped,
      max_total_steps: if per_function {
        0
      } else {
        max_total_steps
      },
      stopped_by_budget,
      stopped_by_count,
    },
    packages,
  )
}
