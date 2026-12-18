///|
/// The LAYOUT STABILITY self-check.
///
/// The same analysis, re-sampled with different sample sizes, and the findings
/// compared row by row. A finding class whose rows appear in EVERY run does
/// not depend on the sample; one that appears in SOME of them does, and the
/// report says so instead of presenting it as a property of the program.
///
/// The MAIN run is part of the comparison: a class that only the main run
/// found is exactly the class a reader would mistake for a property of the
/// program, so it has to be in the table.
///
/// The abstract layer's findings are passed as the CONSTANT set: they are a
/// may-analysis over the whole input abstraction, so they do not depend on
/// the sample and re-running them would only re-measure what is already
/// known. The interpreter's findings are the ones the sample decides.
///
/// The cost is one extra interpreter run per sample size, so the check is
/// opt-in.
fn stability_check(
  ast : @app.ModuleAst,
  run_opts : @app.RunOptions,
  per_function : Bool,
  per_package : Bool,
  max_total_steps : Int32,
  family_include : Array[String],
  family_exclude : Array[String],
  constant : Array[@app.Finding],
  main_findings : Array[@app.Finding],
) -> @app.StabilityResult {
  let sizes : Array[Int32] = [1, 2, 4]
  let runs : Array[Array[@app.Finding]] = []
  for s in sizes {
    let o : @app.RunOptions = {
      trials: s,
      max_steps: run_opts.max_steps,
      max_depth: run_opts.max_depth,
      max_functions: run_opts.max_functions,
      entry_filter: run_opts.entry_filter,
    }
    // The SAME MODE as the main run.  The check compares the main run with
    // the re-sampled ones, so a re-sample that scanned a DIFFERENT set of
    // functions would be comparing two different analyses and calling the
    // difference "instability".
    let (r, _packages) = @app.run_module_packages(
      ast,
      o,
      per_function~,
      max_total_steps~,
      per_package~,
    )
    runs.push(@app.filter_findings(r.findings, family_include, family_exclude))
  }
  sizes.push(run_opts.trials)
  runs.push(main_findings)
  @app.compare_runs(sizes, runs, constant~)
}

///|
struct Opts {
  mut coord : String
  mut dir : String
  mut out : String
  mut trials : Int32
  /// The COUNT cap on entered functions. 0 = no count cap: the default bound
  /// is the module-wide step budget below.
  mut max_functions : Int32
  /// The MODULE-WIDE STEP BUDGET of the dynamic layer. 0 = no budget.
  mut max_total_steps : Int32
  mut slice : String
  mut direction : String
  mut coverage_path : String
  mut max_cfg : Int32
  mut max_cfg_functions : Int32
  mut max_taint : Int32
  mut max_slice : Int32
  /// The rows a findings table may show. The findings the table does not
  /// show are in the report's `_findings.jsonl` sidecar, so the bound costs
  /// the reader nothing.
  mut max_findings : Int32
  mut quiet : Bool
  mut function_name : String
  mut list_functions : Bool
  mut level : String
  mut funnel : Bool
  /// Directory NAMES to skip during the walk. Repeatable.
  excludes : Array[String]
  /// The family profile: which finding codes are reported.
  family_include : Array[String]
  family_exclude : Array[String]
  /// A CONTRACT REQUEST, not a scan: `--explain <code>` prints one family's
  /// contract and stops, `--explain-all` prints the roster and stops.
  mut explain_code : String
  mut explain_all : Bool
  /// Print the ADEQUACY block.
  mut metrics : Bool
  /// Enter EVERY function as an entry point, with no `--max-functions` cap.
  mut per_function : Bool
  /// Scan PACKAGE BY PACKAGE, each package with its own step budget.  This
  /// is the DEFAULT: the measurement says it is the better default, because a
  /// module-wide budget is spent on the first packages in file order and the
  /// rest of the tree is never interpreted.
  mut per_package : Bool
  /// Re-sample the analysis and report which findings depend on the sample.
  mut stability : Bool
  /// Re-run each finding an execution produced on its own input, and shrink
  /// that input to the smallest one that still reproduces it.
  mut counterexamples : Bool
  /// How many findings the counterexample minimisation may cover.
  mut counterexample_limit : Int32
  /// Emit `//@ requires` / `//@ ensures` templates for the highest-risk
  /// functions that have no contract yet.
  mut contracts_template : Bool
  /// Include test-scope findings in the report, sidecar and summary. The
  /// default keeps production and test findings apart: test-scope claims are
  /// excluded from the default gate/summary counts (round 12 S5).
  mut include_tests : Bool
  /// The actual argv, joined by single spaces, so the artefacts can state the
  /// command that produced them (round 14 S1). Not shell-quoted.
  mut command_line : String
  /// THE GATE POLICY (round 16; LunaPack QA): which rows make the process
  /// exit non-zero.  `none` (the default) keeps the exit code 0 that every
  /// existing caller and gate expects.  See `@app.fail_on_count`.
  mut fail_on : String
}

///|
fn Opts::default() -> Opts {
  {
    coord: "",
    dir: "",
    // THE DEFAULT OUTPUT DIRECTORY IS A BUILD DIRECTORY, NOT `reports`.
    //
    // MEASURED 2026-11-28: a bare `moonx riantr/LunaFlow@latest` wrote 13
    // files into `reports/` -- which, in THIS repository, is the COMMITTED
    // CORPUS: the report, the sidecar and the summary of the two corpora and
    // of the fixture. A self-check therefore overwrote the evidence it was
    // supposed to be compared against, and the overwrite looked like a change
    // in the analysis.
    //
    // The default now lives under `_build/`, which is what a build directory
    // is for: it is disposable, it is never tracked, and a run that nobody
    // asked to keep leaves nothing behind in the tree it was pointed at.
    //
    // The corpus is still WRITTEN there, deliberately, by the measurement
    // driver, which passes `--out reports` on purpose.
    out: "_build/qa/lunaflow",
    trials: 8,
    max_functions: 0,
    max_total_steps: @app.DEFAULT_MAX_TOTAL_STEPS,
    slice: "",
    direction: "backward",
    coverage_path: "",
    max_cfg: 8,
    max_cfg_functions: 0,
    max_taint: 40,
    max_slice: 40,
    max_findings: 300,
    quiet: false,
    function_name: "",
    list_functions: false,
    level: "1",
    funnel: false,
    excludes: [],
    family_include: [],
    family_exclude: [],
    explain_code: "",
    explain_all: false,
    metrics: false,
    per_function: false,
    per_package: true,
    stability: false,
    counterexamples: false,
    // WHY 256 AND NOT 64.  The limit stops the minimisation once it has
    // covered that many findings, and a finding left out is a finding nobody
    // looked at.  Modelling the `match` arms made this tree produce 105
    // findings an execution produced, so 64 left six of them unlooked-at.  The
    // bound that actually costs is the RUN budget (4,000 inputs), and the
    // minimisation used 395 of them, so the finding limit is the one that has
    // to stop binding.
    counterexample_limit: 256,
    contracts_template: false,
    include_tests: false,
    command_line: "",
    fail_on: "none",
  }
}

///|
fn usage() -> String {
  (
    #|LunaFlow — dynamic-first CFG / taint / range / slicing visualizer
    #|
    #|Usage:
    #|  LunaFlow [analyze] [<target>] [options]
    #|  LunaFlow analyze --dir <path> [options]
    #|  LunaFlow <author>/<module>[@<version>|@latest] [options]
    #|
    #|  <target>   a registry coordinate (author/module[@version]) OR a local
    #|             directory. With NO target at all, the CURRENT DIRECTORY is
    #|             analysed — the same rule the peer analyzer uses, so the two
    #|             tools take the same invocation.
    #|
    #|The last form is "analyze" with the coordinate where the subcommand
    #|would be. It exists because "moonx" hands the TARGET to the program as
    #|its first argument: "moonx riantr/LunaFlow@latest riantr/LunaFlow@latest"
    #|runs this binary with "riantr/LunaFlow@latest" as argv[1].
    #|
    #|Options:
    #|  --dir <path>        analyze a local directory (same as a path target)
    #|  --out <dir>         report directory (default: _build/qa/lunaflow); every
    #|                      output file is named
    #|                      <module>_<version>_lunaflow-<tool version>.*
    #|  --trials <n>        synthesized input trials per function (default: 8)
    #|  --max-functions <n> cap on interpreted functions (default: 0, no cap;
    #|                      the default scan enters EVERY function)
    #|  --max-total-steps <n>
    #|                      the step budget of the dynamic layer: EACH PACKAGE's
    #|                      own by default, and the MODULE's own under
    #|                      --module-wide (default: 100000; 0 = no budget)
    #|  --slice <crit>      slice criterion: <var>@<fn>, <fn>:<line>, or <var>
    #|  --function <fn>     interpret only this function (default: all)
    #|  --level <1|2|3>     proof strength: 1 interpreter, 2 values, 3 contracts (default 1)
    #|  --funnel            run L1 -> L2 -> L3 with escalation (implies level 3)
    #|  --forward           forward slice (default: backward)
    #|  --coverage <xml>    import a Cobertura XML from `moon coverage report`
    #|  --max-cfg <n>       CFG diagrams to render (default: 8)
    #|  --max-cfg-functions <n>
    #|                      functions the CFG pass covers (default: 0 = every
    #|                      function; a positive n covers the FIRST n in file
    #|                      order, leaving the rest with no CFG)
    #|  --exclude <name>    a directory name to skip, repeatable
    #|  --max-findings <n>  rows a findings table may show (default: 300); the
    #|                      findings it does not show are in the report's
    #|                      _findings.jsonl sidecar, and the table says how
    #|                      many of each family there are in the whole set
    #|  --families <codes>  report ONLY these finding codes (comma or space
    #|                      separated); --exclude-families drops them instead
    #|  --explain <code>    print one family's contract and STOP -- no scan
    #|  --explain-all       print the family roster and STOP -- no scan
    #|  --metrics           print the ADEQUACY block: what was read, what was
    #|                      understood, what was entered, what was found
    #|  --per-function      enter EVERY function as an entry point, with the
    #|                      step budget and the --max-functions cap lifted
    #|  --per-package       scan PACKAGE BY PACKAGE, each package with its own
    #|                      step budget, and write one trace per package.  This
    #|                      is the DEFAULT; the flag states it explicitly
    #|  --module-wide       one step budget for the WHOLE MODULE, spent on the
    #|                      first packages in file order, and one trace file for
    #|                      the module.  This is what the scan used to do by
    #|                      default
    #|  --counterexamples   re-run each finding an execution produced on its own
    #|                      input, and shrink that input to the smallest one
    #|                      that still reproduces it (report 5.12)
    #|  --counterexample-limit <n>
    #|                      how many findings the minimisation may cover
    #|                      (default 256)
    #|  --include-tests     include test-scope findings in the report, the
    #|                      sidecar and the summary (default: project findings
    #|                      only; test findings are counted apart)
    #|  --fail-on <mode>    exit 1 when the run violates the policy (default:
    #|                      none, exit 0).  Modes: none | witnessed | certain |
    #|                      actionable | coverage | strict.  witnessed = a
    #|                      finding a concrete execution observed; certain = a
    #|                      decided defect; actionable = any finding that is
    #|                      not analysis state; coverage = the scan did not
    #|                      cover its tree (cfg_functions < cfg_universe, an
    #|                      unsupported function, a BUDGET-EXCEEDED row, or a
    #|                      truncated walk); strict = certain + coverage.
    #|                      BUDGET-EXCEEDED and UNSUPPORTED are analysis
    #|                      state and never fail a defect mode
    #|  --contracts-template
    #|                      write //@ requires / //@ ensures templates for the
    #|                      highest-risk contract-less functions to
    #|                      <out>/<stem>_contracts_template.txt
    #|  --quiet             only print the report path
  )
}

///|
fn arg_value(args : Array[String], i : Int32) -> String {
  // The index is bounded at BOTH ends. The upper bound was there; the lower
  // one was not, and it came from the callers -- every one of which passes an
  // index into `args`, so a negative one would read before the first
  // argument. MEASURED: the self-scan reported `index may be out of bounds on
  // some inputs` here, with the evidence `index [-999999,1000001]`.
  if i >= 0 && i + 1 < args.length() {
    args[i + 1]
  } else {
    ""
  }
}

///|
/// Value of a path/criterion option. An absent or empty value keeps the default
/// (before this, `--out` with no value silently wrote artefacts into the
/// working directory instead of failing or falling back to the default
/// output directory).
fn arg_or(args : Array[String], i : Int32, fallback : String) -> String {
  let v = arg_value(args, i)
  if v == "" {
    fallback
  } else {
    v
  }
}

///|
/// True when `s` is a registry coordinate: `<author>/<module>` or
/// `<author>/<module>@<version>`.
///
/// This shape is recognised because `moonx` passes the TARGET as the first
/// program argument — `moonx riantr/LunaFlow@latest riantr/LunaFlow@latest`
/// runs the module's root package with `riantr/LunaFlow@latest` as argv[1].
/// Without this, that invocation would print the usage text and analyse
/// nothing, which looks like a tool that does not work.
///
/// A local path is NOT a coordinate: `./fixtures` and `C:/tmp` both contain a
/// slash but are not `<author>/<module>`, so the author part has to be a plain
/// name, and the module part has to survive the optional `@version` suffix.
/// The author rule is what separates a coordinate from a path: a path's first
/// segment starts with a dot or a drive letter, and neither is a name.
fn is_coord(s : String) -> Bool {
  let parts = s.split("/").to_array()
  if parts.length() != 2 {
    return false
  }
  let author = parts[0].to_owned()
  let module_part = parts[1].to_owned()
  if author.length() == 0 || module_part.length() == 0 {
    return false
  }
  for ch in author {
    let code = ch.to_int()
    let digit = code >= 48 && code <= 57
    let upper = code >= 65 && code <= 90
    let lower = code >= 97 && code <= 122
    if !(digit || upper || lower || code == 45 || code == 95) {
      return false
    }
  }
  let name = match module_part.find("@") {
    Some(i) => module_part[0:i].to_owned()
    None => module_part
  }
  name.length() > 0
}

///|
/// Parse the command line.
///
/// The TARGET SLOT follows the peer analyzer's rule, so the two tools take
/// the same invocation:
///
///   * no target at all → the CURRENT DIRECTORY is analysed;
///   * a target that is a coordinate → it is fetched and analysed;
///   * a target that is NOT a coordinate → it is a local path, and it is
///     analysed where it stands.
///
/// The difference from the peer is that this analyzer still has an `analyze`
/// subcommand, and that `--dir` still names a tree. Both are kept: they are
/// in the published documentation and in every QA harness.
fn parse_args(args : Array[String]) -> (String, Opts)? {
  let o = Opts::default()
  o.command_line = args.join(" ")
  // NO TARGET IS NOT AN ERROR. The current directory is the default, and the
  // peer analyzer defaults the same way.
  if args.length() < 2 {
    return Some(("analyze", o))
  }
  let mut cmd = args[1]
  if cmd == "help" || cmd == "--help" || cmd == "-h" {
    return Some(("help", Opts::default()))
  }
  let mut i = 1
  if cmd == "analyze" {
    i = 2
  } else if !cmd.has_prefix("--") {
    // THE TARGET SLOT. A coordinate is fetched; anything else is a path.
    if is_coord(cmd) {
      o.coord = cmd
    } else {
      o.dir = cmd
    }
    i = 2
  }
  cmd = "analyze"
  while i < args.length() {
    let a = args[i]
    if a == "--dir" {
      o.dir = arg_or(args, i, o.dir)
      i = i + 2
    } else if a == "--out" {
      o.out = arg_or(args, i, o.out)
      i = i + 2
    } else if a == "--trials" {
      o.trials = @app.parse_int(arg_value(args, i), o.trials)
      i = i + 2
    } else if a == "--max-functions" {
      o.max_functions = @app.parse_int(arg_value(args, i), o.max_functions)
      i = i + 2
    } else if a == "--max-total-steps" {
      o.max_total_steps = @app.parse_int(arg_value(args, i), o.max_total_steps)
      i = i + 2
    } else if a == "--slice" {
      o.slice = arg_or(args, i, o.slice)
      i = i + 2
    } else if a == "--forward" {
      o.direction = "forward"
      i = i + 1
    } else if a == "--backward" {
      o.direction = "backward"
      i = i + 1
    } else if a == "--coverage" {
      o.coverage_path = arg_or(args, i, o.coverage_path)
      i = i + 2
    } else if a == "--max-cfg" {
      o.max_cfg = @app.parse_int(arg_value(args, i), o.max_cfg)
      i = i + 2
    } else if a == "--max-cfg-functions" {
      o.max_cfg_functions = @app.parse_int(
        arg_value(args, i),
        o.max_cfg_functions,
      )
      i = i + 2
    } else if a == "--max-taint" {
      o.max_taint = @app.parse_int(arg_value(args, i), o.max_taint)
      i = i + 2
    } else if a == "--max-slice" {
      o.max_slice = @app.parse_int(arg_value(args, i), o.max_slice)
      i = i + 2
    } else if a == "--max-findings" {
      o.max_findings = @app.parse_int(arg_value(args, i), o.max_findings)
      i = i + 2
    } else if a == "--quiet" {
      o.quiet = true
      i = i + 1
    } else if a == "--function" {
      o.function_name = arg_or(args, i, o.function_name)
      i = i + 2
    } else if a == "--list-functions" {
      o.list_functions = true
      i = i + 1
    } else if a == "--level" {
      o.level = arg_or(args, i, o.level)
      i = i + 2
    } else if a == "--funnel" {
      o.funnel = true
      o.level = "3"
      i = i + 1
    } else if a == "--exclude" {
      // A DIRECTORY NAME to skip. Repeatable.
      let v = arg_value(args, i)
      if v == "" {
        println("ERROR\t--exclude needs a directory name")
        return None
      }
      o.excludes.push(v)
      i = i + 2
    } else if a == "--families" {
      // The family PROFILE: report ONLY these finding codes.
      let v = arg_value(args, i)
      if v == "" {
        println("ERROR\t--families needs a list of family codes")
        return None
      }
      for c in @app.split_codes(v) {
        o.family_include.push(c)
      }
      i = i + 2
    } else if a == "--exclude-families" {
      // Report everything EXCEPT these finding codes.
      let v = arg_value(args, i)
      if v == "" {
        println("ERROR\t--exclude-families needs a list of family codes")
        return None
      }
      for c in @app.split_codes(v) {
        o.family_exclude.push(c)
      }
      i = i + 2
    } else if a == "--explain" {
      o.explain_code = arg_value(args, i)
      if o.explain_code == "" {
        println(
          "ERROR\t--explain needs a family code; --explain-all lists them",
        )
        return None
      }
      i = i + 2
    } else if a == "--explain-all" {
      o.explain_all = true
      i = i + 1
    } else if a == "--metrics" {
      o.metrics = true
      i = i + 1
    } else if a == "--per-function" {
      o.per_function = true
      i = i + 1
    } else if a == "--per-package" {
      o.per_package = true
      i = i + 1
    } else if a == "--module-wide" {
      // The MODULE-WIDE budget: ONE budget for the whole module, spent on the
      // first packages in file order.  This is what the scan used to do by
      // default, and it is still the right choice when the modules compared
      // are of very different sizes -- then the per-package budget multiplies
      // the work by the package count.
      o.per_package = false
      i = i + 1
    } else if a == "--stability" {
      o.stability = true
      i = i + 1
    } else if a == "--counterexamples" {
      o.counterexamples = true
      i = i + 1
    } else if a == "--counterexample-limit" {
      o.counterexample_limit = @app.parse_int(
        arg_value(args, i),
        o.counterexample_limit,
      )
      i = i + 2
    } else if a == "--contracts-template" {
      o.contracts_template = true
      i = i + 1
    } else if a == "--include-tests" {
      o.include_tests = true
      i = i + 1
    } else if a == "--fail-on" {
      // THE GATE POLICY.  A value the tool does not know is an ERROR and not
      // a silent `none`: a gate that does not gate is the failure mode this
      // option exists to prevent.
      let v = arg_value(args, i)
      if !@app.valid_fail_on_mode(v) {
        println(
          "ERROR\t--fail-on needs one of: none, witnessed, certain, actionable, coverage, strict",
        )
        // A GATE THAT SILENTLY PASSES IS THE FAILURE MODE THIS OPTION EXISTS
        // TO PREVENT: an unknown mode exits 2 instead of continuing as
        // `none`.  Every other bad argument keeps the old exit code.
        @env.exit(2)
      }
      o.fail_on = v
      i = i + 2
    } else if a.has_prefix("--") {
      i = i + 1
    } else {
      // A TARGET after the first slot. The first one wins; a coordinate that
      // follows a `--dir` LABELS the local scan, which is what it did before
      // the target slot learned about paths.
      if o.coord == "" && o.dir == "" {
        if is_coord(a) {
          o.coord = a
        } else {
          o.dir = a
        }
      } else if o.coord == "" && is_coord(a) {
        o.coord = a
      }
      i = i + 1
    }
  }
  Some((cmd, o))
}

///|
#cfg(any(target="native", target="wasm"))
async fn write_text(path : String, text : String) -> Bool {
  @fs.write_text(path, text) catch {
    _ => return false
  }
  true
}

///|
#cfg(any(target="native", target="wasm"))
async fn read_text(path : String) -> String? {
  let text = @fs.read_text(path) catch { _ => return None }
  Some(text)
}

///|
fn event_json(ev : @app.TraceEvent) -> String {
  let out = StringBuilder()
  out.write_string("{\"k\":\"")
  out.write_string(ev.kind.tag())
  out.write_string("\",\"fn\":\"")
  out.write_string(@app.json_escape(ev.fn_name))
  out.write_string("\",\"file\":\"")
  out.write_string(@app.json_escape(ev.file))
  out.write_string("\",\"line\":")
  out.write_string(ev.line.to_string())
  out.write_string(",\"stmt\":")
  out.write_string(ev.stmt.to_string())
  out.write_string(",\"name\":\"")
  out.write_string(@app.json_escape(ev.name))
  out.write_string("\",\"value\":\"")
  out.write_string(@app.json_escape(ev.value))
  out.write_string("\",\"tainted\":")
  out.write_string(if ev.tainted { "true" } else { "false" })
  out.write_string(",\"trial\":")
  out.write_string(ev.trial.to_string())
  out.write_string(",\"detail\":\"")
  out.write_string(@app.json_escape(ev.detail))
  out.write_string("\"}\n")
  out.to_string()
}

///|
fn traces_jsonl(events : Array[@app.TraceEvent]) -> String {
  let out = StringBuilder()
  for ev in events {
    out.write_string(event_json(ev))
  }
  out.to_string()
}

///|
/// The name of a package, as a FILE NAME.
///
/// The module's ROOT package is "", and a file name cannot end in nothing, so
/// the root package is called "root".  The rest is the package's path with
/// the separators flattened, so `src/app` becomes `src_app` -- and
/// `safe_stem` is what makes the result safe to append under `--out`.
fn package_stem(name : String) -> String {
  if name == "" {
    "root"
  } else {
    @app.safe_stem(name)
  }
}

///|
/// The trace, SPLIT BY PACKAGE: one file per package.
///
/// THE SPLIT IS THE POINT.  A trace the registry has to read is a file with
/// a SIZE, and the largest archive the registry has served held one
/// 39,479,846-byte entry -- so a single trace of 77 MB cannot be published at
/// all, whatever it compresses to.  Split by package, every entry is one
/// package's own trace, and the module's evidence becomes a SET of entries
/// instead of one oversized one.
///
/// The events are written in ONE pass into one builder per package, so the
/// memory is the size of the trace and not the size of the trace PLUS a copy
/// of it.  MEASURED on the toolchain this tree is written against: a
/// `StringBuilder` held in an `Array` keeps the writes -- `arr[0].write(..)`
/// twice reads back as both writes, not as the last one.
///
/// THE BUILDERS ARE A MAP, AND THAT IS DELIBERATE.  A package is named, not
/// indexed, and a builder in an ARRAY would need an index -- and the index
/// would need the lengths of two arrays the analyser cannot relate.  MEASURED:
/// the self-scan reported `TAINT-INDEX`, `TAINT-INDEX-RANGE` and `INDEX-OOB`
/// on the array version, and the map has no index to be out of bounds.  The
/// write-back through a local binding was measured too: `b.write_string(..)`
/// on a builder fetched with `get` DOES reach the map.
///
/// The events of the module's GLOBAL region belong to the package that
/// DECLARES them, so nothing is left out of the split.  An event whose file
/// is not in the module is written to NO file: it is not this module's
/// event, and putting it in the nearest package would be a lie.
async fn write_package_traces(
  ast : @app.ModuleAst,
  events : Array[@app.TraceEvent],
  out : String,
  stem : String,
) -> Array[String] {
  let names = @app.module_packages(ast)
  let map = @app.package_of_files(ast)
  // THE EVENTS ARE GROUPED FIRST, AND THE TEXT IS BUILT ONE PACKAGE AT A
  // TIME.
  //
  // The old shape made a builder per package and filled ALL of them before
  // it wrote a single file, so the memory was the size of EVERY package's
  // trace at once -- and then it copied each builder out of it, so the
  // memory was that plus a copy of the largest one.
  //
  // MEASURED on riantr/moonbit_openssh@0.2.4: the traces of that tree are
  // 964 MB in 103 files, and the largest one is 132 MB, so the old shape
  // held about a gigabyte before it wrote the first file -- and the wasm
  // module ran out of memory in the middle of the copy.  The symptom was
  // `RuntimeError: unreachable`, with the report written and 14 of the 103
  // traces written.
  //
  // The new shape keeps the EVENTS of each package together -- the events
  // are already in memory, and a reference to one costs a pointer -- and
  // builds the text of one package at a time.  The memory is then the size
  // of the LARGEST package's trace, not the size of all of them.
  let groups : Map[String, Array[@app.TraceEvent]] = Map([])
  for n in names {
    groups[n] = []
  }
  for e in events {
    match map.get(e.file) {
      Some(p) =>
        match groups.get(p) {
          Some(g) => g.push(e)
          None => ()
        }
      None => ()
    }
  }
  let written : Array[String] = []
  // The names are walked BY VALUE, with no index at all.  MEASURED: the
  // self-scan reported `TAINT-INDEX` on `names[i]` while the loop was
  // bounded by `names.length()` -- the analyser could not tell that the
  // list is not empty, and an index into a list that might be empty is a
  // read it will not discharge.
  for n in names {
    let path = @app.path_join(
      out,
      stem + "_" + package_stem(n) + "_trace.jsonl",
    )
    match groups.get(n) {
      Some(g) => {
        let b = StringBuilder()
        for ev in g {
          b.write_string(event_json(ev))
        }
        let _ = write_text(path, b.to_string()) catch { _ => false }
      }
      None => ()
    }
    written.push(path)
  }
  written
}

///|
/// The findings of the report, each ONCE.
///
/// A finding that appears in two of the report's tables appears ONCE here.
/// The key is the finding's identity -- its family, its place, its function
/// and its message -- and not its position, so a reader can count the
/// findings without counting a table twice.
///
/// THE RULE LIVES IN THE APP PACKAGE (`@app.unique_findings_exact`), because
/// the report's scope table counts with it too, and two copies of one rule
/// are two rules the day one of them is edited.

///|
/// The COUNTEREXAMPLE RUN BUDGET: how many executions the minimisation may
/// spend before it stops and says so.  The minimisation re-runs a function
/// once per candidate it tries, so the cost is a function of the module, and
/// a bound that is not stated would be a bound the reader cannot see.
const COUNTEREXAMPLE_RUN_BUDGET = 4000

///|
/// The report, rendered from the analysis.
///
/// The arguments are the same for every render of one run, so they are
/// gathered here rather than written twice: the report is rendered twice
/// when the counterexample minimisation is on -- once to learn which
/// findings the report shows, and once with the counterexamples in it.
fn render_report(
  input : @app.ReportInput,
  per_function : Bool,
  globals : Array[@app.GlobalRow],
  allocs : Array[@app.AllocSite],
  growth : Array[@app.Finding],
  stability : @app.StabilityResult?,
  issues : Array[@app.ParseIssue],
  ffi : @app.FfiModel,
  conc : @app.ConcModel,
  ipc : @app.IpcModel,
  findings_out : Array[@app.Finding],
  counterexamples : @app.MinimizeResult?,
  packages : Array[@app.PackageRun],
  include_tests : Bool,
  test_out : Array[@app.Finding],
  analyzer_version : String,
  command_line : String,
  run_max_steps : Int32,
  run_max_depth : Int32,
  run_max_package_steps : Int32,
  tree_digest : String,
  module_manifests : Int32,
  ffi_cross : Int32,
  unsupported_functions : Int32,
  walk_truncated : Bool,
) -> String {
  @app.render_report(
    input,
    per_function~,
    globals~,
    allocs~,
    growth~,
    stability~,
    issues~,
    ffi=Some(ffi),
    conc=Some(conc),
    ipc=Some(ipc),
    findings_out~,
    counterexamples~,
    packages~,
    include_tests~,
    test_out~,
    analyzer_version~,
    command_line~,
    run_max_steps~,
    run_max_depth~,
    run_max_package_steps~,
    tree_digest~,
    module_manifests~,
    ffi_cross~,
    unsupported_functions~,
    walk_truncated~,
  )
}

///|
/// Every counterexample, one JSON object per line.
///
/// This is the machine-readable half of the report's §5.12: the report says
/// what a reader needs to see, and this says what a program needs to read.
/// The `indices` are the positions the values took in the analyser's own
/// candidate lists, so a reader can check the value against the candidate
/// it came from without parsing a rendered value.
fn counterexamples_jsonl(res : @app.MinimizeResult) -> String {
  let out = StringBuilder()
  for cx in res.counterexamples {
    out.write_string("{\"rule\":\"")
    out.write_string(cx.kind.code())
    out.write_string("\",\"file\":\"")
    out.write_string(@app.json_escape(cx.file))
    out.write_string("\",\"line\":")
    out.write_string(cx.line.to_string())
    out.write_string(",\"fn\":\"")
    out.write_string(@app.json_escape(cx.fn_name))
    out.write_string("\",\"entry\":\"")
    out.write_string(@app.json_escape(cx.entry))
    out.write_string("\",\"params\":[")
    let mut i = 0
    while i < cx.params.length() {
      if i > 0 {
        out.write_string(",")
      }
      out.write_string("\"")
      out.write_string(@app.json_escape(cx.params[i]))
      out.write_string("\"")
      i = i + 1
    }
    out.write_string("],\"types\":[")
    let mut t = 0
    while t < cx.types.length() {
      if t > 0 {
        out.write_string(",")
      }
      out.write_string("\"")
      out.write_string(@app.json_escape(cx.types[t]))
      out.write_string("\"")
      t = t + 1
    }
    out.write_string("],\"candidates\":[")
    let mut c = 0
    while c < cx.candidates.length() {
      if c > 0 {
        out.write_string(",")
      }
      out.write_string("[")
      let mut d = 0
      while d < cx.candidates[c].length() {
        if d > 0 {
          out.write_string(",")
        }
        out.write_string("\"")
        out.write_string(@app.json_escape(cx.candidates[c][d]))
        out.write_string("\"")
        d = d + 1
      }
      out.write_string("]")
      c = c + 1
    }
    out.write_string("],\"args\":[")
    let mut j = 0
    while j < cx.args.length() {
      if j > 0 {
        out.write_string(",")
      }
      out.write_string("\"")
      out.write_string(@app.json_escape(cx.args[j]))
      out.write_string("\"")
      j = j + 1
    }
    out.write_string("],\"unknown_args\":[")
    let mut u = 0
    let mut first_u = true
    while u < cx.args.length() {
      if cx.args[u].contains("?") {
        if !first_u {
          out.write_string(",")
        }
        out.write_string("\"")
        if u < cx.params.length() {
          out.write_string(@app.json_escape(cx.params[u]))
        } else {
          out.write_string("arg" + u.to_string())
        }
        out.write_string("\"")
        first_u = false
      }
      u = u + 1
    }
    out.write_string("],\"indices\":[")
    let mut k = 0
    while k < cx.indices.length() {
      if k > 0 {
        out.write_string(",")
      }
      out.write_string(cx.indices[k].to_string())
      k = k + 1
    }
    out.write_string("],\"tried\":")
    out.write_string(cx.tried.to_string())
    out.write_string("}\n")
  }
  out.to_string()
}

///|
/// Every finding the report shows, one JSON object per line.
///
/// The report's findings tables are bounded, so the Markdown alone no longer
/// holds every finding. This is where the rest of them are, and it is
/// LOSSLESS: the set is exactly the set the report rendered, because the
/// report filled the list.
fn findings_jsonl(fs : Array[@app.Finding], ast : @app.ModuleAst) -> String {
  let out = StringBuilder()
  // THE CLUSTER KEY (round 14 S6): the same grouping the report's section 0
  // table prints, computed once over the reported set.  Each row gets the
  // cluster's id and total size, so a consumer can join the sidecar to the
  // table and group by the tool's own key instead of re-normalising the
  // message text.
  let clusters = @app.finding_clusters(fs)
  for f in fs {
    let rule = f.kind.code()
    let reason = f.reason_code()
    let cmsg = f.cluster_message()
    let cev = f.cluster_evidence()
    let mut cid = ""
    let mut csize = 0
    for c in clusters {
      if c.rule == rule &&
        c.reason == reason &&
        c.message == cmsg &&
        c.evidence == cev {
        cid = c.id
        csize = c.total
      }
    }
    out.write_string("{\"rule\":\"")
    out.write_string(rule)
    out.write_string("\",\"severity\":\"")
    // The POLICY's severity, not the family's: an undecided claim carries the
    // severity the policy gives it, and the report's table reads the same
    // value, so the two cannot disagree.
    out.write_string(f.severity())
    out.write_string("\",\"verdict\":\"")
    out.write_string(f.verdict.code())
    // The REASON CODE: the condition, in a stable vocabulary, independent of
    // the sentence wording (S7 of the openssl QA round).
    out.write_string("\",\"reason\":\"")
    out.write_string(@app.json_escape(reason))
    out.write_string("\",\"fn\":\"")
    out.write_string(@app.json_escape(f.fn_name))
    out.write_string("\",\"file\":\"")
    out.write_string(@app.json_escape(f.file))
    // The SCOPE: whether this finding is about the analysed module's own code
    // or about a vendored dependency's.  A consumer that wants to know what
    // is wrong with THIS module filters on it; the rule is `scope.mbt`'s,
    // and the report's tables carry the same word.
    out.write_string("\",\"scope\":\"")
    out.write_string(@app.scope_of(f.file))
    out.write_string("\",\"line\":")
    out.write_string(f.line.to_string())
    out.write_string(",\"message\":\"")
    out.write_string(@app.json_escape(f.message))
    out.write_string("\",\"method\":\"")
    out.write_string(@app.json_escape(f.mode))
    // THE ENTRY SOURCE (round 12 S1): where the claim entered -- a public
    // entry, a test entry, or a private helper entered on its own with
    // synthesized parameters.  A dynamic finding carries the tag its entry
    // run recorded; any other claim (and a finding produced by a direct
    // unit-test run) is classified from the declaration of the function it
    // names.
    let recorded = f.entry_source_tag()
    let entry_tag = if recorded != "" {
      recorded
    } else if f.mode.has_prefix("dynamic") {
      "executed"
    } else {
      @app.entry_source_of(ast, f.file, f.fn_name)
    }
    out.write_string("\",\"entry\":\"")
    out.write_string(entry_tag)
    // THE PRECONDITION (round 15; tesseract and moonbit_openssl QA): a
    // private helper entered on its own with synthesized parameters is a
    // may-claim about a function whose callers were never modelled.  The
    // label says so in one sentence, so a reader does not have to infer it
    // from the entry tag.
    out.write_string("\",\"precondition\":\"")
    out.write_string(
      if entry_tag == "standalone_synthesized" {
        "no precondition stated here; the callers are not modelled"
      } else if entry_tag == "public_entry" {
        "public entry: callers are not modelled"
      } else {
        ""
      },
    )
    out.write_string("\",\"confidence\":")
    out.write_string(@app.format_double(f.confidence))
    out.write_string(",\"evidence\":\"")
    out.write_string(@app.json_escape(f.evidence))
    // THE MODELLED RANGE (round 15): the interval or observed value the
    // evidence names, or "" when the family carries no interval.
    out.write_string("\",\"range\":\"")
    out.write_string(@app.json_escape(f.range_text()))
    // THE ASSUMPTION, THE WITNESS AND THE MODEL STATE (S6 of the openssl QA
    // round): what the claim rests on, whether a concrete execution showed
    // it, and which engine produced it.
    out.write_string("\",\"assumption\":\"")
    out.write_string(@app.json_escape(f.assumption()))
    out.write_string("\",\"witnessed\":\"")
    out.write_string(f.witnessed())
    // ONE MODALITY WORD PER ROW (round 15): "witnessed" / "proven" / "may".
    out.write_string("\",\"modality\":\"")
    out.write_string(f.modality())
    out.write_string("\",\"model_state\":\"")
    out.write_string(@app.json_escape(f.model_state()))
    out.write_string("\",\"cluster_message\":\"")
    out.write_string(@app.json_escape(cmsg))
    out.write_string("\",\"cluster_evidence\":\"")
    out.write_string(@app.json_escape(cev))
    out.write_string("\",\"cluster_id\":\"")
    out.write_string(cid)
    out.write_string("\",\"cluster_size\":")
    out.write_string(csize.to_string())
    out.write_string("}\n")
  }
  out.to_string()
}

///|
/// Count one family over the findings the report shows: test-scope findings
/// are excluded unless `--include-tests` was given (round 12 S5), so the
/// summary's counters and the sidecar cannot disagree.
fn count_kind_scoped(
  fs : Array[@app.Finding],
  kind : @app.FindingKind,
  include_tests : Bool,
) -> Int32 {
  let mut n = 0
  for f in fs {
    if f.kind == kind && (include_tests || @app.scope_of(f.file) != "test") {
      n = n + 1
    }
  }
  n
}

///|
/// A COUNTED BREAKDOWN, AS A JSON OBJECT.
///
/// The keys are SORTED, so the same measurement always produces the same
/// bytes -- an artefact that changes when the measurement did not is an
/// artefact nobody can diff.
fn json_counts(m : Map[String, Int32]) -> String {
  let out = StringBuilder()
  out.write_string("{")
  let keys = @app.sort_strings(m.keys().to_array())
  for i in 0..<keys.length() {
    if i > 0 {
      out.write_string(",")
    }
    let k = keys[i]
    out.write_string(
      "\n    \"" +
      @app.json_escape(k) +
      "\": " +
      m.get_or_default(k, 0).to_string(),
    )
  }
  if keys.length() > 0 {
    out.write_string("\n  ")
  }
  out.write_string("}")
  out.to_string()
}

///|
/// A COUNTED BREAKDOWN, AS A JSON OBJECT, NESTED AT A GIVEN DEPTH.
///
/// The same rule as `json_counts` -- the keys are SORTED, so the same
/// measurement always produces the same bytes -- with the indentation the
/// depth asks for.
fn json_counts_at(m : Map[String, Int32], indent : String) -> String {
  let out = StringBuilder()
  out.write_string("{\n")
  let keys = @app.sort_strings(m.keys().to_array())
  for i in 0..<keys.length() {
    if i > 0 {
      out.write_string(",\n")
    }
    let k = keys[i]
    out.write_string(
      indent +
      "  \"" +
      @app.json_escape(k) +
      "\": " +
      m.get_or_default(k, 0).to_string(),
    )
  }
  if keys.length() > 0 {
    out.write_string("\n")
  }
  out.write_string(indent)
  out.write_string("}")
  out.to_string()
}

///|
/// THE MATCH INVENTORY, AS A JSON OBJECT.
///
/// The arms of a `match` are still invisible to the analysis.  This says what
/// they look like -- how many, what patterns, what bodies -- so that the work
/// which has to MODEL them can be sized by a number the analyser measured,
/// instead of by a guess about how big the problem is.
fn json_inventory(inv : @app.MatchInventory) -> String {
  let out = StringBuilder()
  out.write_string("{\n")
  out.write_string("    \"statements\": " + inv.statements.to_string() + ",\n")
  out.write_string(
    "    \"expressions\": " + inv.expressions.to_string() + ",\n",
  )
  out.write_string("    \"arms\": " + inv.arms.to_string() + ",\n")
  out.write_string("    \"guards\": " + inv.guards.to_string() + ",\n")
  out.write_string(
    "    \"alternatives\": " + inv.alternatives.to_string() + ",\n",
  )
  out.write_string("    \"bindings\": " + inv.bindings.to_string() + ",\n")
  out.write_string(
    "    \"shapes\": " + json_counts_at(inv.shapes, "    ") + ",\n",
  )
  out.write_string(
    "    \"bodies\": " + json_counts_at(inv.bodies, "    ") + "\n",
  )
  out.write_string("  }")
  out.to_string()
}

///|
/// THE L3 VERDICT IN ONE WORD.  `not_run` when the layer did not run;
/// `skipped_no_contracts` when it ran and no function carries a contract --
/// the case where the three `vcs_*` zeroes are the whole console story and
/// read like "nothing failed"; `failed` / `unknown` / `proved` over the VCs
/// otherwise; `no_verification_conditions` when contracts exist but produced
/// none.
fn l3_status_of(proof : @app.ProofResult?) -> String {
  match proof {
    None => "not_run"
    Some(p) => {
      let (pv, pfl, punk) = @app.proof_counts(p.vcs)
      if pfl > 0 {
        "failed"
      } else if punk > 0 {
        "unknown"
      } else if p.functions_with_contract == 0 {
        "skipped_no_contracts"
      } else if pv > 0 {
        "proved"
      } else {
        "no_verification_conditions"
      }
    }
  }
}

///|
fn family_counts_json(fs : Array[@app.Finding]) -> String {
  let total : Map[String, Int32] = Map([])
  let certain : Map[String, Int32] = Map([])
  let project : Map[String, Int32] = Map([])
  let test_m : Map[String, Int32] = Map([])
  let dependency : Map[String, Int32] = Map([])
  for f in fs {
    let k = f.kind.code()
    total[k] = total.get_or_default(k, 0) + 1
    if f.verdict == @app.VerdictCertain {
      certain[k] = certain.get_or_default(k, 0) + 1
    }
    // THE SCOPE SPLIT (round 14 S5): each family carries the same
    // project/test/dependency split the report's family table prints, from
    // the same `scope_of` rule, so a reader does not add the Markdown rows up
    // to recover it.
    let sc = @app.scope_of(f.file)
    if sc == "dependency" {
      dependency[k] = dependency.get_or_default(k, 0) + 1
    } else if sc == "test" {
      test_m[k] = test_m.get_or_default(k, 0) + 1
    } else {
      project[k] = project.get_or_default(k, 0) + 1
    }
  }
  let out = StringBuilder()
  out.write_string("{")
  let keys = @app.sort_strings(total.keys().to_array())
  for i in 0..<keys.length() {
    if i > 0 {
      out.write_string(",")
    }
    let k = keys[i]
    let t = total.get_or_default(k, 0)
    let c = certain.get_or_default(k, 0)
    out.write_string(
      "\"" +
      @app.json_escape(k) +
      "\":{\"total\":" +
      t.to_string() +
      ",\"certain\":" +
      c.to_string() +
      ",\"unknown\":" +
      (t - c).to_string() +
      ",\"project\":" +
      project.get_or_default(k, 0).to_string() +
      ",\"test\":" +
      test_m.get_or_default(k, 0).to_string() +
      ",\"dependency\":" +
      dependency.get_or_default(k, 0).to_string() +
      "}",
    )
  }
  out.write_string("}")
  out.to_string()
}

///|
/// The per-family counts and confidence split, one console line per family:
/// `family\tCODE\ttotal=N\tcertain=C\tunknown=U`.
fn family_confidence_lines(fs : Array[@app.Finding]) -> Array[String] {
  let total : Map[String, Int32] = Map([])
  let certain : Map[String, Int32] = Map([])
  for f in fs {
    let k = f.kind.code()
    total[k] = total.get_or_default(k, 0) + 1
    if f.verdict == @app.VerdictCertain {
      certain[k] = certain.get_or_default(k, 0) + 1
    }
  }
  let lines : Array[String] = []
  for k in @app.sort_strings(total.keys().to_array()) {
    let t = total.get_or_default(k, 0)
    let c = certain.get_or_default(k, 0)
    lines.push(
      "family\t" +
      k +
      "\ttotal=" +
      t.to_string() +
      "\tcertain=" +
      c.to_string() +
      "\tunknown=" +
      (t - c).to_string(),
    )
  }
  lines
}

///|
/// A suggested precondition skeleton for one finding family. It is a HINT
/// for the developer to replace the angle-bracket placeholders, never a fact
/// the analyser proved.
fn contract_tip(code : String) -> String {
  if code == "DIVISION-BY-ZERO" {
    "requires <divisor> != 0"
  } else if code == "INDEX-OOB" ||
    code == "TAINT-INDEX" ||
    code == "TAINT-INDEX-RANGE" {
    "requires 0 <= <index> && <index> < <array>.length()"
  } else if code == "INTEGER-OVERFLOW" || code == "INVALID-CAST" {
    "requires <value> lies within the arithmetic range of its type"
  } else if code == "TAINT-ALLOC" || code == "RANGE-VIOLATION" {
    "requires <size> >= 0"
  } else if code == "INFINITE-LOOP" {
    "requires <bound> decreases on every iteration"
  } else {
    "requires <precondition the callers satisfy>"
  }
}

///|
/// The `--contracts-template` output: one block per high-risk function that
/// has no contract, with the finding evidence that put it on the list and a
/// `//@ requires` / `//@ ensures` skeleton that parses. Ranked by error
/// finding count (ties broken by file|function name), capped at `limit`.
fn contracts_template_text(
  ast : @app.ModuleAst,
  findings : Array[@app.Finding],
  limit : Int32,
) -> String {
  let risk : Map[String, Int32] = Map([])
  let files : Map[String, String] = Map([])
  let names : Map[String, String] = Map([])
  let at_lines : Map[String, Int32] = Map([])
  let samples : Map[String, Array[String]] = Map([])
  let tips : Map[String, Array[String]] = Map([])
  let has_contract : Map[String, Bool] = Map([])
  for fd in ast.all_funcs() {
    if fd.contract.has_spec() {
      has_contract[fd.file + "|" + fd.name] = true
    }
  }
  for f in findings {
    if f.severity() != "error" {
      continue
    }
    let key = f.file + "|" + f.fn_name
    if has_contract.get_or_default(key, false) {
      continue
    }
    risk[key] = risk.get_or_default(key, 0) + 1
    files[key] = f.file
    names[key] = f.fn_name
    if !at_lines.contains(key) {
      at_lines[key] = f.line
    }
    let sample = match samples.get(key) {
      Some(a) => a
      None => {
        let a : Array[String] = []
        samples[key] = a
        a
      }
    }
    if sample.length() < 3 {
      sample.push(
        f.kind.code() +
        " at " +
        f.file +
        ":" +
        f.line.to_string() +
        ": " +
        f.message,
      )
    }
    let tip = match tips.get(key) {
      Some(a) => a
      None => {
        let a : Array[String] = []
        tips[key] = a
        a
      }
    }
    let t = contract_tip(f.kind.code())
    if !tip.contains(t) {
      tip.push(t)
    }
  }
  let out = StringBuilder()
  out.write_string(
    "# Contract templates generated by LunaFlow (--contracts-template)\n",
  )
  out.write_string(
    "# Each block is a function with error findings and no `//@` contract.\n",
  )
  out.write_string(
    "# Replace the placeholder `true` with a real precondition/postcondition,\n",
  )
  out.write_string(
    "# then paste the //@ lines immediately above the function in its source file.\n\n",
  )
  let keys = @app.sort_strings(risk.keys().to_array())
  let chosen : Array[String] = []
  let used : Map[String, Bool] = Map([])
  while chosen.length() < limit && chosen.length() < keys.length() {
    let mut best = ""
    let mut best_n = -1
    for k in keys {
      if used.get_or_default(k, false) {
        continue
      }
      let n = risk.get_or_default(k, 0)
      if n > best_n {
        best_n = n
        best = k
      }
    }
    if best == "" {
      break
    }
    used[best] = true
    chosen.push(best)
  }
  for key in chosen {
    out.write_string(
      "# " +
      files.get_or_default(key, "") +
      ":" +
      at_lines.get_or_default(key, 0).to_string() +
      " " +
      names.get_or_default(key, "") +
      " - " +
      risk.get_or_default(key, 0).to_string() +
      " error finding(s)\n",
    )
    match samples.get(key) {
      Some(a) =>
        for s in a {
          out.write_string("#   - " + s + "\n")
        }
      None => ()
    }
    match tips.get(key) {
      Some(a) =>
        for t in a {
          out.write_string("# Suggested: " + t + "\n")
        }
      None => ()
    }
    out.write_string("//@ requires true\n//@ ensures true\n\n")
  }
  out.to_string()
}

///|
fn summary_json(
  input : @app.ReportInput,
  report_path : String,
  findings_path : String,
  findings : Array[@app.Finding],
  counterexamples : @app.MinimizeResult?,
  unsupported_functions : Int32,
  include_tests : Bool,
  test_excluded : Int32,
  analyzer_version : String,
  command_line : String,
  run_max_steps : Int32,
  run_max_depth : Int32,
  package_budget : Int32,
  packages : Array[@app.PackageRun],
  tree_digest : String,
  module_manifests : Int32,
  ffi_cross : Int32,
  coverage_ok : Bool,
  fail_on : String,
  fail_on_n : Int32,
) -> String {
  let out = StringBuilder()
  out.write_string("{\n")
  out.write_string("  \"module\": \"" + @app.json_escape(input.coord) + "\",\n")
  out.write_string(
    "  \"version\": \"" + @app.json_escape(input.version) + "\",\n",
  )
  // THE ANALYZER'S OWN IDENTITY (round 14 S1): `version` above is the
  // scanned tree's; these three say which LunaFlow produced the artefact and
  // with which argv.  The tool version also ends every output file name.
  out.write_string("  \"analyzer\": \"LunaFlow\",\n")
  out.write_string(
    "  \"analyzer_version\": \"" + @app.json_escape(analyzer_version) + "\",\n",
  )
  out.write_string(
    "  \"command\": \"" + @app.json_escape(command_line) + "\",\n",
  )
  // THE TREE DIGEST (round 15; tesseract QA): `analyzer_version` pins the
  // tool, `version` pins the target module's manifest version, and this pins
  // the exact source tree that was read.
  out.write_string(
    "  \"tree_digest\": \"" + @app.json_escape(tree_digest) + "\",\n",
  )
  out.write_string("  \"report\": \"" + @app.json_escape(report_path) + "\",\n")
  out.write_string(
    "  \"findings_jsonl\": \"" + @app.json_escape(findings_path) + "\",\n",
  )
  out.write_string("  \"files\": " + input.files.to_string() + ",\n")
  out.write_string("  \"functions\": " + input.funcs.to_string() + ",\n")
  out.write_string("  \"statements\": " + input.stmts.to_string() + ",\n")
  out.write_string(
    "  \"unsupported_statements\": " + input.unsupported.to_string() + ",\n",
  )
  // THE GAP, BY SHAPE.
  //
  // The total above says how many things the parser could not model; this
  // says which ones, so a reader can see where the next improvement should go
  // without having to guess -- and a guess that gets published as a fact is
  // how a corpus ends up described by a number no tool measured.  The shapes
  // ADD UP to the total.
  //
  // The EXPRESSION breakdown sits beside it, because the two count different
  // events: the arms of a `match` EXPRESSION are an expression the analyser
  // could not model, inside a statement it DID model, so the statement count
  // never sees them.  Publishing only the statement side would leave the
  // largest region of the blind spot unmeasured.
  out.write_string(
    "  \"unsupported_kinds\": " + input.unsupported_kinds.to_string() + ",\n",
  )
  out.write_string(
    "  \"unsupported_shapes\": " + json_counts(input.unsupported_shapes) + ",\n",
  )
  out.write_string(
    "  \"unsupported_expressions\": " +
    input.unsupported_expressions.to_string() +
    ",\n",
  )
  out.write_string(
    "  \"unsupported_expression_shapes\": " +
    json_counts(input.unsupported_expression_shapes) +
    ",\n",
  )
  // THE COVERAGE BOUNDARY, BESIDE THE COUNTS IT BOUNDS.
  out.write_string(
    "  \"cfg_functions\": " + input.cfgs.length().to_string() + ",\n",
  )
  out.write_string(
    "  \"cfg_universe\": " + input.cfg_universe.to_string() + ",\n",
  )
  out.write_string(
    "  \"unsupported_functions\": " + unsupported_functions.to_string() + ",\n",
  )
  // WHAT THE MATCHES LOOK LIKE.
  //
  // The arms of a `match` are refused whole by the parser, so the statement
  // count never sees them -- and one arm can hold a whole function body.
  // This is the size of the work that has to be done before the analyser can
  // see them: the arms, their patterns, their guards, their bindings.
  out.write_string(
    "  \"match_inventory\": " + json_inventory(input.inventory) + ",\n",
  )
  out.write_string(
    "  \"trace_events\": " + input.run.events.length().to_string() + ",\n",
  )
  out.write_string("  \"steps\": " + input.run.steps.to_string() + ",\n")
  // THE PER-FUNCTION STEP BUDGET IN FORCE (round 14 S4): it used to appear
  // only inside the BUDGET-EXCEEDED message text.
  out.write_string("  \"max_steps\": " + run_max_steps.to_string() + ",\n")
  // THE OTHER TWO BUDGETS (round 15; tesseract QA: "you run three budgets
  // ... the headline prints only the third"): the recursion depth cap and
  // the per-package step cap, named beside the per-function one.
  out.write_string("  \"max_depth\": " + run_max_depth.to_string() + ",\n")
  out.write_string(
    "  \"package_step_budget\": " + package_budget.to_string() + ",\n",
  )
  out.write_string("  \"elapsed_ms\": " + input.elapsed_ms.to_string() + ",\n")
  // THE INFINITE-LOOP COUNTER COUNTS THE RULE, NOT ONE OF ITS PRODUCERS.
  //
  // The rule is produced by THREE layers -- the CFG (static), the abstract
  // layer (L2, may-analysis) and the interpreter (dynamic) -- and this
  // counter used to count the CFG's findings alone.  So on one run the
  // summary said `infinite_loop: 0` while the report's family table
  // (section 10.1) said 2, and a reader could not tell which of the two was
  // right.  MEASURED on `riantr/moonbit_markdown@0.1.5` (2026-11-28): both
  // findings were the abstract layer's, so the summary's 0 was the wrong
  // number.
  //
  // The count is over the DEDUPLICATED finding set -- the same set the
  // sidecar holds and the same set the family table counts -- so the two
  // cannot disagree.  `dead_code` and `unreachable` stay the CFG's own
  // counts, because the CFG is the only layer that produces those two rules.
  let mut infinite_n = 0
  for f in findings {
    if f.kind == @app.FInfinite {
      infinite_n = infinite_n + 1
    }
  }
  out.write_string(
    "  \"dead_code\": " +
    count_kind_scoped(input.cfg_findings, @app.FDead, include_tests).to_string() +
    ",\n",
  )
  out.write_string(
    "  \"unreachable\": " +
    count_kind_scoped(input.cfg_findings, @app.FUnreachable, include_tests).to_string() +
    ",\n",
  )
  out.write_string("  \"infinite_loop\": " + infinite_n.to_string() + ",\n")
  out.write_string(
    "  \"taint_sinks\": " + input.taint.sinks.length().to_string() + ",\n",
  )
  out.write_string(
    "  \"range_vars\": " + input.run.ranges.stats.length().to_string() + ",\n",
  )
  let abs_count = match input.abstract_result {
    Some(a) => a.findings.length()
    None => 0
  }
  let (proved, failed, unknown) = match input.proof {
    Some(p) => @app.proof_counts(p.vcs)
    None => (0, 0, 0)
  }
  out.write_string("  \"level\": " + input.level.to_string() + ",\n")
  out.write_string("  \"abstract_findings\": " + abs_count.to_string() + ",\n")
  out.write_string("  \"vcs_proved\": " + proved.to_string() + ",\n")
  out.write_string("  \"vcs_failed\": " + failed.to_string() + ",\n")
  out.write_string("  \"vcs_unknown\": " + unknown.to_string() + ",\n")
  // THE CONTRACTS AND THE L3 VERDICT.
  //
  // `vcs_proved = 0 / vcs_failed = 0 / vcs_unknown = 0` is what an L3 run
  // prints on a project with NO contracts -- and read alone it looks like
  // "nothing failed".  `contracts` says how many functions carry one, and
  // `l3_status` says in one word whether the layer ran, was skipped for want
  // of contracts, or produced a result.  MEASURED on `moonbit_causalnex`
  // (2026-12-15): L3 produced 0 / 0 / 0 and the report said "Functions with a
  // contract: 0" -- the three zeroes were the whole console story.
  let contracts = match input.proof {
    Some(p) => p.functions_with_contract
    None => 0
  }
  let l3_status = l3_status_of(input.proof)
  out.write_string("  \"contracts_found\": " + contracts.to_string() + ",\n")
  out.write_string("  \"vcs_status\": \"" + l3_status + "\",\n")
  out.write_string("  \"slices\": " + input.slices.length().to_string() + ",\n")
  // The SCOPE SPLIT of the finding set: the analysed module's own code
  // against a vendored dependency's.  The total is the same number the
  // sidecar holds, because it is counted with the same rule.
  let mut project_n = 0
  let mut test_n = 0
  let mut dependency_n = 0
  // The SEVERITY DISTRIBUTION, on the same deduplicated set, through the
  // same `Finding::severity` the tables and the sidecar use -- so a CI reader
  // gets the headline verdict without parsing the Markdown.
  let mut err_n = 0
  let mut warn_n = 0
  let mut info_n = 0
  let mut certain_n = 0
  // THE CLAIM MODALITY AND THE PROVENANCE-ONLY WARNINGS (round 15): one
  // word per row ("witnessed" / "proven" / "may"), and how many rows are
  // provenance-only warnings rather than errors.
  let mut mod_witnessed = 0
  let mut mod_proven = 0
  let mut mod_may = 0
  let mut provenance_n = 0
  // AN ANALYSIS-STATE ROW (round 16): BUDGET-EXCEEDED and the reserved
  // UNSUPPORTED family describe the analysis, not the program.  They stay in
  // `findings` (the sidecar holds every row), and `findings_actionable`
  // subtracts them so a defect count never includes a coverage limit.
  let mut unsupported_n = 0
  for f in findings {
    let sc = @app.scope_of(f.file)
    if sc == "dependency" {
      dependency_n = dependency_n + 1
    } else if sc == "test" {
      test_n = test_n + 1
    } else {
      project_n = project_n + 1
    }
    let sev = f.severity()
    if sev == "error" {
      err_n = err_n + 1
    } else if sev == "warning" {
      warn_n = warn_n + 1
    } else {
      info_n = info_n + 1
    }
    if f.verdict == @app.VerdictCertain {
      certain_n = certain_n + 1
    }
    match f.modality() {
      "witnessed" => mod_witnessed = mod_witnessed + 1
      "proven" => mod_proven = mod_proven + 1
      _ => mod_may = mod_may + 1
    }
    if @app.provenance_only_reason(f.reason_code()) {
      provenance_n = provenance_n + 1
    }
    if f.kind == @app.FUnsupported {
      unsupported_n = unsupported_n + 1
    }
  }
  out.write_string("  \"findings\": " + findings.length().to_string() + ",\n")
  out.write_string("  \"findings_project\": " + project_n.to_string() + ",\n")
  out.write_string("  \"findings_test\": " + test_n.to_string() + ",\n")
  out.write_string(
    "  \"findings_dependency\": " + dependency_n.to_string() + ",\n",
  )
  // ROUND 12 S5: test-scope findings are listed separately by default.  The
  // summary's findings set is the production findings only; this is how many
  // test-scope findings were excluded, and whether they were included.
  out.write_string(
    "  \"findings_test_excluded\": " + test_excluded.to_string() + ",\n",
  )
  out.write_string(
    "  \"include_tests\": " +
    (if include_tests { "true" } else { "false" }) +
    ",\n",
  )
  out.write_string("  \"findings_error\": " + err_n.to_string() + ",\n")
  out.write_string("  \"findings_warning\": " + warn_n.to_string() + ",\n")
  out.write_string("  \"findings_info\": " + info_n.to_string() + ",\n")
  out.write_string("  \"findings_certain\": " + certain_n.to_string() + ",\n")
  out.write_string(
    "  \"findings_unknown\": " +
    (findings.length() - certain_n).to_string() +
    ",\n",
  )
  // THE LAYERS AND THE PER-FAMILY CONFIDENCE SPLIT. L2 abstract claims
  // (`method` begins with "L2"), dynamic execution claims (`method` begins
  // with "dynamic"), and the budget reports sit beside the total so a
  // reader can see how much of it is observed and how much is a may-claim.
  let mut dynamic_n = 0
  let mut budget_n = 0
  let budget_fns : Array[String] = []
  // BY CAP (round 15): every BUDGET-EXCEEDED row is attributed to the cap
  // whose reason code it carries, and the package cap is the count of
  // packages that stopped by budget.
  let mut budget_fn_steps = 0
  let mut budget_depth = 0
  let mut budget_abstract = 0
  let mut budget_other = 0
  for f in findings {
    if f.mode.has_prefix("dynamic") {
      dynamic_n = dynamic_n + 1
    }
    if f.kind == @app.FBudget {
      budget_n = budget_n + 1
      if !budget_fns.contains(f.fn_name) {
        budget_fns.push(f.fn_name)
      }
      let code = f.reason_code()
      if code == "BUDGET-EXCEEDED.function-steps" {
        budget_fn_steps = budget_fn_steps + 1
      } else if code == "BUDGET-EXCEEDED.depth" {
        budget_depth = budget_depth + 1
      } else if code == "BUDGET-EXCEEDED.abstract-steps" {
        budget_abstract = budget_abstract + 1
      } else {
        budget_other = budget_other + 1
      }
    }
  }
  let mut packages_exhausted = 0
  for p in packages {
    if p.stopped_by_budget {
      packages_exhausted = packages_exhausted + 1
    }
  }
  out.write_string("  \"findings_dynamic\": " + dynamic_n.to_string() + ",\n")
  out.write_string(
    "  \"findings_abstract\": " +
    (findings.length() - dynamic_n).to_string() +
    ",\n",
  )
  out.write_string("  \"findings_budget\": " + budget_n.to_string() + ",\n")
  // BUDGET-EXCEEDED is a COVERAGE number: how many functions the step budget
  // left undecided (S8 of the openssl QA round).
  out.write_string(
    "  \"budget_functions\": " + budget_fns.length().to_string() + ",\n",
  )
  // THE ANALYSIS-STATE ROWS (round 16; LunaPack QA: "analysis state is not a
  // defect"): `findings` holds every sidecar row, including the ones that
  // describe the analysis itself.  `findings_unsupported` is the reserved
  // UNSUPPORTED family; `findings_analysis_state` is BUDGET-EXCEEDED plus
  // UNSUPPORTED; `findings_actionable` subtracts both, so a defect count
  // never includes a coverage limit (round 14 subtracted only the budget).
  out.write_string(
    "  \"findings_unsupported\": " + unsupported_n.to_string() + ",\n",
  )
  out.write_string(
    "  \"findings_analysis_state\": " +
    (budget_n + unsupported_n).to_string() +
    ",\n",
  )
  out.write_string(
    "  \"findings_actionable\": " +
    (findings.length() - budget_n - unsupported_n).to_string() +
    ",\n",
  )
  // MODULE BOUNDARIES AND THE COVERAGE VERDICT (round 16): the walk saw
  // `module_manifests` `moon.mod` files; `ffi_cross_module_pairs` same-symbol
  // FFI pairs span two modules and were NOT compared; `coverage_complete` is
  // the single boolean the `coverage` gate mode reads.
  out.write_string(
    "  \"module_manifests\": " + module_manifests.to_string() + ",\n",
  )
  out.write_string(
    "  \"ffi_cross_module_pairs\": " + ffi_cross.to_string() + ",\n",
  )
  out.write_string(
    "  \"coverage_complete\": " +
    (if coverage_ok { "true" } else { "false" }) +
    ",\n",
  )
  // THE GATE POLICY (round 16): `fail_on` echoes the mode, `fail_on_violations`
  // is the number of rows (plus the coverage point) that made the process
  // exit 1, and `exit_code` is that exit code.
  out.write_string("  \"fail_on\": \"" + @app.json_escape(fail_on) + "\",\n")
  out.write_string("  \"fail_on_violations\": " + fail_on_n.to_string() + ",\n")
  out.write_string(
    "  \"exit_code\": " +
    (if fail_on_n > 0 { 1 } else { 0 }).to_string() +
    ",\n",
  )
  // THE PRE-DEDUPLICATION OBSERVATION COUNT (round 15; tesseract QA: "269
  // observations and 126 distinct findings both appear in one report. ...
  // One number per quantity, labelled."): it is the sum of the per-package
  // `findings` counts, so it is only emitted when the scan ran per package
  // and recorded them; absent rather than a misleading zero otherwise.
  if packages.length() > 0 {
    let mut obs = 0
    for p in packages {
      obs = obs + p.findings
    }
    out.write_string("  \"observations\": " + obs.to_string() + ",\n")
  }
  // PROVENANCE-ONLY WARNINGS (round 15): the rows whose own message says no
  // consequence was witnessed (TAINT-INDEX.unwitnessed,
  // TAINT-ALLOC.unwitnessed.*); counted apart from the errors so a reader
  // does not confuse "a tainted value reaches a sink" with "a defect".
  out.write_string(
    "  \"findings_provenance\": " + provenance_n.to_string() + ",\n",
  )
  let mods : Map[String, Int32] = Map([])
  mods["witnessed"] = mod_witnessed
  mods["proven"] = mod_proven
  mods["may"] = mod_may
  out.write_string("  \"modalities\": " + json_counts(mods) + ",\n")
  // WHICH BUDGET RAN OUT (round 15): every BUDGET-EXCEEDED row attributed to
  // its cap -- function_steps (max_steps), depth (max_depth), abstract_steps,
  // steps, and the number of packages whose own step budget stopped them.
  let caps : Map[String, Int32] = Map([])
  caps["function_steps"] = budget_fn_steps
  caps["depth"] = budget_depth
  caps["abstract_steps"] = budget_abstract
  caps["steps"] = budget_other
  caps["package"] = packages_exhausted
  out.write_string("  \"budget_by_cap\": " + json_counts(caps) + ",\n")
  out.write_string("  \"families\": " + family_counts_json(findings) + ",\n")
  // THE CLUSTER COUNTS (round 14 S6): the number of rows in the report's
  // section 0 table, and how many of those clusters touch each scope.  A
  // cluster is (rule, reason, cluster_message, cluster_evidence), the same
  // key the sidecar carries on every row.
  let clusters = @app.finding_clusters(findings)
  let mut clusters_project = 0
  let mut clusters_test = 0
  let mut clusters_dependency = 0
  for c in clusters {
    if c.project > 0 {
      clusters_project = clusters_project + 1
    }
    if c.tests > 0 {
      clusters_test = clusters_test + 1
    }
    if c.dependency > 0 {
      clusters_dependency = clusters_dependency + 1
    }
  }
  out.write_string("  \"clusters\": " + clusters.length().to_string() + ",\n")
  out.write_string(
    "  \"clusters_project\": " + clusters_project.to_string() + ",\n",
  )
  out.write_string("  \"clusters_test\": " + clusters_test.to_string() + ",\n")
  out.write_string(
    "  \"clusters_dependency\": " + clusters_dependency.to_string() + ",\n",
  )
  // THE COUNTEREXAMPLES, AS COUNTS.
  //
  // The partition §5.12 states in prose, as machine-readable fields: the
  // findings a single input reproduced (`reproduced`), the ones no input in
  // the candidate set reproduced (`unreproduced`), the ones the minimiser
  // did NOT attempt because the claim is undecided or budget-exhausted
  // (`not_minimised`), the ones that are not claims about an input
  // (`not_input`), and the ones left out by the limit (`skipped`).  `null`
  // when `--counterexamples` was not passed.
  match counterexamples {
    Some(res) => {
      out.write_string("  \"counterexamples\": {\n")
      out.write_string(
        "    \"requested\": " + res.requested.to_string() + ",\n",
      )
      out.write_string(
        "    \"reproduced\": " + res.minimised.to_string() + ",\n",
      )
      out.write_string(
        "    \"unreproduced\": " + res.without.to_string() + ",\n",
      )
      out.write_string(
        "    \"not_minimised\": " +
        (res.requested - res.minimised - res.without - res.skipped).to_string() +
        ",\n",
      )
      out.write_string(
        "    \"not_input\": " + res.not_input.to_string() + ",\n",
      )
      out.write_string("    \"budget\": " + res.budget.to_string() + ",\n")
      out.write_string("    \"skipped\": " + res.skipped.to_string() + ",\n")
      out.write_string("    \"tried\": " + res.tried.to_string() + "\n")
      out.write_string("  }\n")
    }
    None => out.write_string("  \"counterexamples\": null\n")
  }
  out.write_string("}\n")
  out.to_string()
}

///|
/// The version of the QA TOOL itself, stamped into every output file name.
///
/// MEASURED on the moonbit_causalnex QA round (2026-12-18): the output stem
/// carried only `<module>_<version>` -- the TARGET's -- so a result file could
/// not say which QA tool and version produced it, and two versions of this
/// tool run over the same tree wrote the same names.  The tag adds the tool's
/// own name and version; `scripts/qa/root_package.mjs` pins this constant to
/// `moon.mod`'s `version`, so a release cannot forget to bump it.
fn tool_version() -> String {
  "0.1.55"
}

///|
/// The tag every output file stem ends with: `lunaflow-<tool version>`.
fn tool_tag() -> String {
  "lunaflow-" + tool_version()
}

///|
fn coord_file_stem(coord : String) -> String {
  let base = coord.replace_all(old="/", new="_").to_string()
  if base == "" {
    "module"
  } else {
    base
  }
}

///|
async fn analyze(opts : Opts) -> Unit {
  // NO TARGET AT ALL MEANS THE CURRENT DIRECTORY. The peer analyzer defaults
  // the same way, so `moonx riantr/LunaFlow@latest` and
  // `moonx riantr/moonbit_static_analysis@latest` do the same thing.
  let default_target = opts.coord == "" && opts.dir == ""
  let dir = if default_target { "." } else { opts.dir }
  // THE PROFILE IS VALIDATED BEFORE THE SCAN RUNS, and the two rules are
  // different on purpose:
  //
  //   * a code that names NO family is a WARNING, and the scan still runs. A
  //     family added in a later release must not make an older analyzer's
  //     profile unusable, and a typo must be loud rather than fatal.
  //   * a code that is BOTH included and excluded is an ERROR, and the scan
  //     does not run at all. The two rules contradict each other, so there is
  //     no reading of the profile that satisfies both, and which one won
  //     would be decided by the order of two `if`s inside the scanner.
  let (profile_warnings, profile_error) = @app.validate_profile(
    opts.family_include,
    opts.family_exclude,
  )
  for w in profile_warnings {
    println("WARNING\t" + w)
  }
  if profile_error != "" {
    println("ERROR\t" + profile_error)
    return
  }
  let t0 = @async.now()
  let mut coord = opts.coord
  let mut version = ""
  let mut root = dir
  let mut pinning = ""
  if root != "" {
    let manifest_text = read_text(@app.path_join(root, "moon.mod"))
    match manifest_text {
      Some(t) => {
        let m = @app.parse_manifest(t)
        if coord == "" {
          coord = if m.name == "" { "local/module" } else { m.name }
        }
        version = m.version
        pinning = if default_target {
          "the current directory, by default; no registry resolution performed"
        } else {
          "explicit local directory; no registry resolution performed"
        }
      }
      None => {
        if coord == "" {
          coord = "local/module"
        }
        version = "0.0.0"
        pinning = if default_target {
          "the current directory, by default, and it has no moon.mod"
        } else {
          "explicit local directory without moon.mod"
        }
      }
    }
  } else {
    match @app.parse_coord(coord) {
      None => {
        println("ERROR\tcoordinate must be <author>/<module>[@version]")
        return
      }
      Some(c) => {
        let fetched = @app.fetch_module(c, ".") catch {
          _ => {
            println(
              "ERROR\tmoon fetch failed; run `moon fetch " +
              coord +
              "` and retry with --dir .repos/<author>/<module>/<version>",
            )
            return
          }
        }
        if !fetched.ok {
          println("ERROR\tcould not resolve " + coord)
          if !opts.quiet {
            println(fetched.note)
          }
          return
        }
        root = fetched.root
        version = fetched.version
        pinning = if c.version == "" || c.version == "latest" {
          "`@latest` resolved through `moon fetch` (local registry index, newest non-yanked version) and pinned to `" +
          version +
          "` for ingestion, execution and reporting"
        } else {
          "explicit version `" + version + "`; no resolution step"
        }
      }
    }
  }
  let (ast, stats) = @app.load_module(
    root,
    coord,
    version,
    2000,
    excludes=opts.excludes,
  ) catch {
    _ => {
      println("ERROR\tfailed to read module sources at " + root)
      return
    }
  }
  let version2 = if version == "" { "0.0.0" } else { version }
  // THE TREE DIGEST (round 15; tesseract QA): a fingerprint of the parsed
  // source tree, printed beside the analyzer version so a diff between two
  // reports can say whether the code or the tool changed.
  let digest = @app.tree_digest(ast)
  if opts.list_functions {
    println("FUNCTION\tFILE\tSTATEMENTS")
    for fd in ast.all_funcs_including_tests() {
      println(fd.name + "\t" + fd.file + "\t" + fd.body.length().to_string())
    }
    return
  }
  let funcs = ast.all_funcs()
  let cfgs : Array[@app.Cfg] = []
  let cfg_findings : Array[@app.Finding] = []
  // `--max-cfg-functions 0` (or negative) means ALL functions.
  let cfg_cap = if opts.max_cfg_functions <= 0 {
    funcs.length()
  } else {
    opts.max_cfg_functions
  }
  let mut i = 0
  while i < funcs.length() && i < cfg_cap {
    let c = @app.build_cfg(funcs[i])
    cfgs.push(c)
    for f in @app.cfg_findings(c) {
      cfg_findings.push(f)
    }
    i = i + 1
  }
  let run_opts : @app.RunOptions = {
    trials: opts.trials,
    max_steps: 2000,
    max_depth: 6,
    max_functions: opts.max_functions,
    entry_filter: opts.function_name,
  }
  // The per-package mode scans the module package by package, each package
  // with its own step budget, and says what each package cost.  The
  // breakdown is EMPTY in the module-wide mode: there was no per-package
  // run, so there is no per-package result to report.
  let (run, packages) = @app.run_module_packages(
    ast,
    run_opts,
    per_function=opts.per_function,
    max_total_steps=opts.max_total_steps,
    per_package=opts.per_package,
  )
  // The GLOBAL REGION and the allocation classes are computed from the AST,
  // so they are a property of the module and not of the run.
  let global_rows = @app.global_rows(
    ast,
    @app.global_values_from_events(run.events),
  )
  let allocs = @app.analyze_allocations(ast)
  // The GROWTH check: a module-level collection that only ever grows. It is
  // computed from the AST, so it is a property of the module and not of the
  // run.
  let growth = @app.analyze_growth(ast)
  // The FOREIGN ADDRESS SPACE: the C boundary, computed from the AST, so it
  // is a property of the module and not of the run.
  let ffi_model = @app.analyze_ffi(ast)
  // THE SAME-SYMBOL FFI PAIRS THAT SPAN TWO MODULES (round 16): the signature
  // check compares within one module only, so this is how many pairs the
  // module boundary kept OUT of the comparison.
  let ffi_cross = @app.ffi_cross_module_pairs(ast)
  // The CONCURRENCY model: the tasks, the shared cells and the waits, also
  // computed from the AST, so it is a property of the module and not of the
  // run.
  let conc_model = @app.analyze_conc(ast)
  // The IPC AND BUFFER model: the reads that can come back short, the views
  // that go stale and the buffers two sides write. Also computed from the
  // AST, so it is a property of the module and not of the run.
  let ipc_model = @app.analyze_ipc(ast)
  // The parse issues, so the report can LIST them and not only count them.
  let parse_issues : Array[@app.ParseIssue] = []
  for f in ast.files {
    for i in f.issues {
      parse_issues.push(i)
    }
  }
  // How many FUNCTIONS hold a statement or expression the parser refused
  // (round 16: computed here rather than after the report, because the
  // report's coverage block and the summary carry the same number).
  let unsupported_funcs = @app.functions_with_unsupported(ast)
  // The LAYOUT STABILITY self-check: the same analysis, re-sampled. It costs
  // one extra run per sample size, which is why it is opt-in. It is computed
  // after the abstract layer, because the abstract findings are part of the
  // comparison.
  let mut stability : @app.StabilityResult? = None
  if opts.slice != "" {
    match opts.slice.find("@") {
      Some(i) => {
        let target = opts.slice[i + 1:].to_owned()
        let extra = @app.run_function_by_name(ast, target, run_opts)
        for e in extra.events {
          run.events.push(e)
        }
        for f in extra.findings {
          run.findings.push(f)
        }
        run.ranges.merge_from(extra.ranges)
      }
      None => ()
    }
  }
  // THE FAMILY PROFILE IS APPLIED TO THE FINDINGS THEMSELVES, and it is
  // applied at ONE point: after every finding has been collected (the slice
  // pass adds its own) and before the taint graph is built, so the graph's
  // sinks and the report's counts describe the SAME set of findings the
  // reader can see.
  let kept_run_findings = @app.filter_findings(
    run.findings,
    opts.family_include,
    opts.family_exclude,
  )
  run.findings.clear()
  for f in kept_run_findings {
    run.findings.push(f)
  }
  let kept_cfg_findings = @app.filter_findings(
    cfg_findings,
    opts.family_include,
    opts.family_exclude,
  )
  cfg_findings.clear()
  for f in kept_cfg_findings {
    cfg_findings.push(f)
  }
  let taint = @app.build_taint(run.events, run.findings)
  let level = @app.parse_int(opts.level, 1)
  // The ABSTRACT LAYER'S SCOPE IS THE WHOLE MODULE, and it is NOT the
  // interpreter's entry-point cap. It used to be `--max-functions` -- 150 by
  // default -- so on a 957-function module the abstract layer analysed 16 % of
  // the code and the report's L2 section said "_No findings._" without saying
  // that the other 84 % had never been looked at. The two caps bound
  // different things: the interpreter's cap bounds the TRACE, which is what
  // the A12 size budget is about, and the abstract layer's own step budget
  // bounds the abstract analysis.
  //
  // The universe is every function the module's AST holds that has a body --
  // and `ast.all_funcs()` EXCLUDES THE `test` BLOCKS, because the filter is
  // on the FUNCTION (`fn.is_test`), not on the FILE. A plain helper that
  // happens to live in a `_test.mbt` file is not a test block and stays in the
  // universe: the scanner reads every `.mbt` file it finds (it excludes build
  // and vendored trees, not `_test.mbt`), so a module's test files' HELPERS
  // are analysed while its `test "..." { }` blocks are not.
  //
  // That is deliberate: the layer's claim is "exhaustive over the input
  // abstraction", and the input abstraction is the module as it was scanned.
  // It is worth knowing for a module whose tests are most of its code
  // (doubleML: 129 of its 220 `.mbt` files are test files) -- and the finding
  // split is what says how much of the output is about test code rather than
  // production code.
  let mut abs_universe = 0
  for f in ast.all_funcs() {
    if f.body.length() > 0 {
      abs_universe = abs_universe + 1
    }
  }
  // The FLOW pass's universe: the functions the CFG pass was given. It is
  // the count of the functions that are not test blocks -- NOT the scanner's
  // count, which includes them. The coverage line divides by this, so the
  // number it reports is about the functions the pass could have covered.
  let cfg_universe = ast.all_funcs().length()
  let abs_result : @app.AbsResult? = if opts.funnel || level >= 2 {
    Some(@app.run_abstract(ast, abs_universe, 200000))
  } else {
    None
  }
  match abs_result {
    Some(a) => {
      let kept_abs = @app.filter_findings(
        a.findings,
        opts.family_include,
        opts.family_exclude,
      )
      a.findings.clear()
      for f in kept_abs {
        a.findings.push(f)
      }
    }
    None => ()
  }
  // The stability self-check needs the abstract findings, so it runs here.
  if opts.stability {
    let constant : Array[@app.Finding] = []
    match abs_result {
      Some(a) =>
        for f in a.findings {
          constant.push(f)
        }
      None => ()
    }
    stability = Some(
      stability_check(
        ast,
        run_opts,
        opts.per_function,
        opts.per_package,
        opts.max_total_steps,
        opts.family_include,
        opts.family_exclude,
        constant,
        run.findings,
      ),
    )
  }
  let critical = @app.critical_functions(run.findings)
  match abs_result {
    Some(a) =>
      for f in a.findings {
        if f.fn_name != "" && !critical.contains(f.fn_name) {
          critical.push(f.fn_name)
        }
      }
    None => ()
  }
  let proof_result : @app.ProofResult? = if opts.funnel || level >= 3 {
    for extra in @app.funcs_with_contracts(ast) {
      if !critical.contains(extra) {
        critical.push(extra)
      }
    }
    Some(@app.check_contracts(ast, critical))
  } else {
    None
  }
  let funnel_result : @app.FunnelResult? = if opts.funnel {
    match abs_result {
      Some(a) => {
        let pr = match proof_result {
          Some(p) => p
          None => @app.ProofResult::new()
        }
        Some(@app.build_funnel(run.findings, a, pr, critical))
      }
      None => None
    }
  } else {
    None
  }
  let slices : Array[@app.SliceResult] = []
  if opts.slice != "" {
    let graph = @app.build_dep_graph(run.events)
    let direction = if opts.direction == "forward" {
      @app.SliceForward
    } else {
      @app.SliceBackward
    }
    let s = @app.slice_graph(
      graph,
      ast,
      opts.slice,
      direction,
      opts.max_slice * 4,
    )
    slices.push(s)
  }
  let coverage : @app.Coverage? = if opts.coverage_path != "" {
    match read_text(opts.coverage_path) {
      Some(text) => Some(@app.parse_cobertura(text, opts.coverage_path))
      None => None
    }
  } else {
    None
  }
  let r_opts : @app.ReportOptions = {
    max_cfg: opts.max_cfg,
    max_taint_nodes: opts.max_taint,
    max_slice_nodes: opts.max_slice,
    max_path_events: 24,
    max_findings: opts.max_findings,
  }
  let elapsed = (@async.now() - t0).to_int()
  // ONE FINDING, ONCE.
  //
  // The report's tables, the summary's counts and the sidecar have to
  // describe the SAME set of findings. They did not: the sidecar
  // deduplicated by the finding's identity (its family, its place, its
  // function and its message) and the report's tables did not, so a family
  // could say 16 in the summary, show 16 rows and hold 7 in the sidecar.
  //
  // The duplicates are real: the CFG reports a dead statement once per NODE
  // it made for it, and the interpreter reports an index sink once per
  // TRIAL it observed it in. Both are one statement and one site.
  //
  // The dedup happens HERE, after the family profile and after the funnel,
  // the taint graph and the stability check have had the raw list -- so
  // those keep seeing what they saw before, and only the report, the
  // counts and the sidecar change.
  let uniq_run = @app.unique_findings_exact(run.findings)
  run.findings.clear()
  for f in uniq_run {
    run.findings.push(f)
  }
  let uniq_cfg = @app.unique_findings_exact(cfg_findings)
  cfg_findings.clear()
  for f in uniq_cfg {
    cfg_findings.push(f)
  }
  // The THREE MODELS carry their own findings, and their tables are findings
  // tables too -- so the same dedup applies to them.
  let uniq_ffi = @app.unique_findings_exact(ffi_model.findings)
  ffi_model.findings.clear()
  for f in uniq_ffi {
    ffi_model.findings.push(f)
  }
  let uniq_conc = @app.unique_findings_exact(conc_model.findings)
  conc_model.findings.clear()
  for f in uniq_conc {
    conc_model.findings.push(f)
  }
  let uniq_ipc = @app.unique_findings_exact(ipc_model.findings)
  ipc_model.findings.clear()
  for f in uniq_ipc {
    ipc_model.findings.push(f)
  }
  let input : @app.ReportInput = {
    coord,
    version: version2,
    pinning,
    root,
    target: ast.manifest_target,
    deps: ast.manifest_deps,
    files: stats.files,
    funcs: stats.funcs,
    stmts: stats.stmts,
    unsupported: stats.unsupported,
    unsupported_shapes: stats.unsupported_shapes,
    unsupported_kinds: stats.unsupported_kinds,
    unsupported_expressions: stats.unsupported_expressions,
    unsupported_expression_shapes: stats.unsupported_expression_shapes,
    inventory: stats.inventory,
    issues: stats.issues,
    cfgs,
    cfg_findings,
    run,
    taint,
    slices,
    coverage,
    opts: r_opts,
    elapsed_ms: elapsed,
    level,
    funnel: funnel_result,
    abstract_result: abs_result,
    proof: proof_result,
    abs_universe,
    cfg_universe,
  }
  ensure_dir(opts.out)
  let stem = @app.safe_stem(
    coord_file_stem(coord) + "_" + version2 + "_" + tool_tag(),
  )
  let report_path = @app.path_join(opts.out, stem + ".md")
  let trace_path = @app.path_join(opts.out, stem + "_trace.jsonl")
  let summary_path = @app.path_join(opts.out, stem + "_summary.json")
  let findings_path = @app.path_join(opts.out, stem + "_findings.jsonl")
  // A RERUN ON THE DEFAULT DIRECTORY OVERWRITES IT; say so instead of doing
  // it silently (S10 of the openssl QA round).  `--out` is the way to keep a
  // run separate.
  if opts.out == "_build/qa/lunaflow" &&
    (path_exists(report_path) catch { _ => false }) {
    println(
      "NOTE\tdefault output directory `" +
      opts.out +
      "` already holds a report; this run overwrites it. Pass --out <dir> to keep this run separate.",
    )
  }
  let counterexamples_path = @app.path_join(
    opts.out,
    stem + "_counterexamples.jsonl",
  )
  // The report's findings tables are BOUNDED, so the report alone no longer
  // holds every finding. The sidecar does, and the report is what decides
  // what a finding is -- the sink is filled by the report itself, so the
  // sidecar cannot drift from the tables it complements.
  //
  // THE COUNTEREXAMPLES.  The minimisation's targets are the findings the
  // REPORT shows -- a counterexample is only useful for a claim the reader
  // can see -- so the report is rendered once to learn them, and once more
  // with the counterexamples in it.  The second render is the one that is
  // written; the first is how the minimisation learns its targets.  The
  // render is string building, and the minimisation is what costs.
  let shown : Array[@app.Finding] = []
  let shown_tests : Array[@app.Finding] = []
  let truncated = stats.skipped_files.contains("file limit reached")
  let mut minimize_result : @app.MinimizeResult? = None
  if opts.counterexamples {
    let _ = render_report(
      input,
      opts.per_function,
      global_rows,
      allocs,
      growth,
      stability,
      parse_issues,
      ffi_model,
      conc_model,
      ipc_model,
      shown,
      None,
      packages,
      opts.include_tests,
      shown_tests,
      tool_version(),
      opts.command_line,
      run_opts.max_steps,
      run_opts.max_depth,
      input.run.max_total_steps,
      digest,
      stats.module_manifests,
      ffi_cross,
      unsupported_funcs,
      truncated,
    )
    minimize_result = Some(
      @app.minimize_counterexamples(
        ast,
        run_opts,
        shown,
        opts.counterexample_limit,
        COUNTEREXAMPLE_RUN_BUDGET,
      ),
    )
  }
  let rendered : Array[@app.Finding] = []
  let rendered_tests : Array[@app.Finding] = []
  let md = render_report(
    input,
    opts.per_function,
    global_rows,
    allocs,
    growth,
    stability,
    parse_issues,
    ffi_model,
    conc_model,
    ipc_model,
    rendered,
    minimize_result,
    packages,
    opts.include_tests,
    rendered_tests,
    tool_version(),
    opts.command_line,
    run_opts.max_steps,
    run_opts.max_depth,
    input.run.max_total_steps,
    digest,
    stats.module_manifests,
    ffi_cross,
    unsupported_funcs,
    truncated,
  )
  let _ = write_text(report_path, md) catch { _ => false }
  // The TRACE.  In the module-wide mode it is ONE file; in the per-package
  // mode it is ONE FILE PER PACKAGE, and the split is what makes a large
  // trace publishable: the registry reads files, and a file has a size.
  let trace_paths : Array[String] = []
  if opts.per_package {
    for p in write_package_traces(ast, input.run.events, opts.out, stem) {
      trace_paths.push(p)
    }
  } else {
    let _ = write_text(trace_path, traces_jsonl(input.run.events)) catch {
      _ => false
    }
    trace_paths.push(trace_path)
  }
  let uniq = @app.unique_findings_exact(rendered)
  let test_excluded = @app.unique_findings_exact(rendered_tests).length()
  // THE COVERAGE VERDICT AND THE GATE POLICY (round 16; LunaPack QA):
  // `coverage_ok` is false when any of the four coverage conditions fail --
  // see `@app.coverage_complete` -- and `fail_on_n` is how many rows (plus
  // the coverage point) the requested policy counts.  `none` (the default)
  // always reads 0, so the exit code every existing caller sees is 0.
  let mut budget_findings = 0
  for f in uniq {
    if f.kind == @app.FBudget {
      budget_findings = budget_findings + 1
    }
  }
  let coverage_ok = @app.coverage_complete(
    cfgs.length(),
    cfg_universe,
    unsupported_funcs,
    budget_findings,
    truncated,
  )
  let fail_on_n = @app.fail_on_count(uniq, opts.fail_on, coverage_ok)
  if opts.contracts_template {
    let tpl_path = @app.path_join(opts.out, stem + "_contracts_template.txt")
    let _ = write_text(tpl_path, contracts_template_text(ast, uniq, 20)) catch {
      _ => false
    }
    println("CONTRACTS_TEMPLATE\t" + tpl_path)
  }
  let _ = write_text(
    summary_path,
    summary_json(
      input,
      report_path,
      findings_path,
      uniq,
      minimize_result,
      unsupported_funcs,
      opts.include_tests,
      test_excluded,
      tool_version(),
      opts.command_line,
      run_opts.max_steps,
      run_opts.max_depth,
      input.run.max_total_steps,
      packages,
      digest,
      stats.module_manifests,
      ffi_cross,
      coverage_ok,
      opts.fail_on,
      fail_on_n,
    ),
  ) catch {
    _ => false
  }
  let _ = write_text(findings_path, findings_jsonl(uniq, ast)) catch {
    _ => false
  }
  match minimize_result {
    Some(res) => {
      let _ = write_text(counterexamples_path, counterexamples_jsonl(res)) catch {
        _ => false
      }
    }
    None => ()
  }
  if opts.metrics {
    for
      line in metrics_lines(
        input,
        ast,
        packages,
        uniq,
        run_opts.max_steps,
        run_opts.max_depth,
      ) {
      println(line)
    }
  }
  if opts.quiet {
    println("REPORT\t" + report_path)
    // THE GATE POLICY STILL APPLIES UNDER --quiet: every artefact is already
    // written above, so the exit code is the only thing left to say.
    if fail_on_n > 0 {
      @env.exit(1)
    }
    return
  }
  println("module\t" + coord + "@" + version2)
  println("root\t" + root)
  println("files\t" + stats.files.to_string())
  println("functions\t" + stats.funcs.to_string())
  println("statements\t" + stats.stmts.to_string())
  println("unsupported\t" + stats.unsupported.to_string())
  // THE COVERAGE BOUNDARY, ON THE CONSOLE SUMMARY. A count that reads 600 of
  // 1427 is not a silent sample; the reader sees the denominator, the
  // unsupported statements / expressions, and how many functions they touch.
  println(
    "cfg_functions\t" +
    input.cfgs.length().to_string() +
    "/" +
    cfg_universe.to_string(),
  )
  println("unsupported_statements\t" + stats.unsupported.to_string())
  println(
    "unsupported_expressions\t" + stats.unsupported_expressions.to_string(),
  )
  println("unsupported_functions\t" + unsupported_funcs.to_string())
  // MODULE BOUNDARIES (round 16): how many `moon.mod` manifests the walk saw,
  // and how many same-symbol FFI pairs span two modules and were not compared.
  println("module_manifests\t" + stats.module_manifests.to_string())
  println("ffi_cross_module_pairs\t" + ffi_cross.to_string())
  println("trace_events\t" + input.run.events.length().to_string())
  println("steps\t" + input.run.steps.to_string())
  println(
    "dead_code\t" +
    count_kind_scoped(cfg_findings, @app.FDead, opts.include_tests).to_string(),
  )
  println(
    "unreachable\t" +
    count_kind_scoped(cfg_findings, @app.FUnreachable, opts.include_tests).to_string(),
  )
  // The same count the summary carries: the RULE, over the deduplicated
  // finding set, so the two printed numbers cannot disagree.
  let mut infinite_n = 0
  for f in uniq {
    if f.kind == @app.FInfinite {
      infinite_n = infinite_n + 1
    }
  }
  println("infinite_loop\t" + infinite_n.to_string())
  // THE FINDINGS, AND HOW LOUD THEY ARE.  The deduplicated finding set --
  // the same set the sidecar and the summary carry -- with the policy's
  // severity distribution, so the console headline does not stop at the
  // rule counters and leave the reader to parse the Markdown.
  let mut err_n = 0
  let mut warn_n = 0
  let mut info_n = 0
  let mut certain_n = 0
  let mut analysis_n = 0
  for f in uniq {
    let sev = f.severity()
    if sev == "error" {
      err_n = err_n + 1
    } else if sev == "warning" {
      warn_n = warn_n + 1
    } else {
      info_n = info_n + 1
    }
    if f.verdict == @app.VerdictCertain {
      certain_n = certain_n + 1
    }
    if @app.analysis_state_kind(f.kind) {
      analysis_n = analysis_n + 1
    }
  }
  println("findings\t" + uniq.length().to_string())
  println("findings_test_excluded\t" + test_excluded.to_string())
  println(
    "include_tests\t" + (if opts.include_tests { "true" } else { "false" }),
  )
  println("findings_error\t" + err_n.to_string())
  println("findings_warning\t" + warn_n.to_string())
  println("findings_info\t" + info_n.to_string())
  println("findings_certain\t" + certain_n.to_string())
  println("findings_unknown\t" + (uniq.length() - certain_n).to_string())
  // ANALYSIS STATE IS NOT A DEFECT (round 16): the rows that describe the
  // analysis (BUDGET-EXCEEDED, UNSUPPORTED) are counted apart, and the gate
  // verdict the process will exit with is printed beside them.
  println("findings_analysis_state\t" + analysis_n.to_string())
  println("findings_actionable\t" + (uniq.length() - analysis_n).to_string())
  println("coverage_complete\t" + (if coverage_ok { "true" } else { "false" }))
  println("fail_on\t" + opts.fail_on)
  println("fail_on_violations\t" + fail_on_n.to_string())
  for line in family_confidence_lines(uniq) {
    println(line)
  }
  match minimize_result {
    Some(res) => {
      println("counterexamples_requested\t" + res.requested.to_string())
      println("counterexamples_reproduced\t" + res.minimised.to_string())
      println("counterexamples_unreproduced\t" + res.without.to_string())
      println(
        "counterexamples_not_minimised\t" +
        (res.requested - res.minimised - res.without - res.skipped).to_string(),
      )
      println("counterexamples_not_input\t" + res.not_input.to_string())
      println("counterexamples_budget\t" + res.budget.to_string())
      println("counterexamples_skipped\t" + res.skipped.to_string())
    }
    None => ()
  }
  println("taint_sinks\t" + input.taint.sinks.length().to_string())
  println("level\t" + level.to_string())
  match input.abstract_result {
    Some(a) => println("abstract_findings\t" + a.findings.length().to_string())
    None => ()
  }
  match input.proof {
    Some(p) => {
      let (proved, failed, unknown) = @app.proof_counts(p.vcs)
      println("vcs_proved\t" + proved.to_string())
      println("vcs_failed\t" + failed.to_string())
      println("vcs_unknown\t" + unknown.to_string())
    }
    None => ()
  }
  // Printed ALWAYS: an L3 run with no contracts prints three zeroes above,
  // and `contracts 0` + `l3_status skipped_no_contracts` is what says those
  // zeroes mean "nothing was checked", not "nothing failed".
  let contracts_n = match input.proof {
    Some(p) => p.functions_with_contract
    None => 0
  }
  println("contracts_found\t" + contracts_n.to_string())
  println("vcs_status\t" + l3_status_of(input.proof))
  println("elapsed_ms\t" + elapsed.to_string())
  println("REPORT\t" + report_path)
  for p in trace_paths {
    println("TRACE\t" + p)
  }
  println("FINDINGS\t" + findings_path)
  println("SUMMARY\t" + summary_path)
  // THE GATE EXIT CODE (round 16): 1 when the requested policy is violated,
  // 0 otherwise.  Default `none` never reaches here, so existing callers are
  // unchanged.
  if fail_on_n > 0 {
    @env.exit(1)
  }
}

///|
/// The ADEQUACY block: how much of the target was actually understood.
///
/// The shape is the peer's: TAB-separated `METRICS` lines, one per lens, and
/// every line carries its own coverage — a number without its coverage is
/// half a number.
fn metrics_lines(
  input : @app.ReportInput,
  ast : @app.ModuleAst,
  packages : Array[@app.PackageRun],
  uniq : Array[@app.Finding],
  run_max_steps : Int32,
  run_max_depth : Int32,
) -> Array[String] {
  let out : Array[String] = []
  // READ: how many files were read, and how many of them were understood.
  let mut partial = 0
  for f in ast.files {
    if f.issues.length() > 0 {
      partial = partial + 1
    }
  }
  let read = ast.files.length()
  let parsed = read - partial
  out.push(
    "METRICS\tread\tfiles=" +
    read.to_string() +
    "\tparsed=" +
    parsed.to_string() +
    "\tpartial=" +
    partial.to_string() +
    "\tunderstood=" +
    @app.pct(parsed, read),
  )
  // STATEMENTS: the frontend's coverage, which is the number the report's
  // ingestion table is built on.
  out.push(
    "METRICS\tstmts\tstatements=" +
    (input.stmts + input.unsupported).to_string() +
    "\tunderstood=" +
    input.stmts.to_string() +
    "\tunsupported=" +
    input.unsupported.to_string() +
    "\tunderstood-share=" +
    @app.pct(input.stmts, input.stmts + input.unsupported),
  )
  // FUNCTIONS: how many were extracted, and how many the interpreter
  // actually entered. The difference is the BOUND that stopped the scan --
  // and the bound is a WORK budget, not a count, so the line says which one
  // it was: a reader who sees "entered" below "functions" has to be able to
  // tell a budget from a count from a filter.
  let entered = input.run.functions_run
  let skipped = input.run.functions_skipped.length()
  out.push(
    "METRICS\tfuncs\tfunctions=" +
    input.funcs.to_string() +
    "\tentered=" +
    entered.to_string() +
    "\tskipped=" +
    skipped.to_string() +
    "\tentered-share=" +
    @app.pct(entered, input.funcs) +
    "\tstep-budget=" +
    input.run.max_total_steps.to_string() +
    "\tmax-steps=" +
    run_max_steps.to_string() +
    "\tmax-depth=" +
    run_max_depth.to_string() +
    "\tsteps=" +
    input.run.steps.to_string() +
    "\tstopped-by=" +
    (if input.run.stopped_by_budget {
      "budget"
    } else if input.run.stopped_by_count {
      "count"
    } else {
      "none"
    }),
  )
  // BUDGET ATTRIBUTION (round 15): the three caps in force and the rows each
  // one produced.  The `funcs` line above prints only the package budget and
  // `stopped-by=none`; on moonbit_openssl 52 of 126 rows came from the
  // per-function 2,000-step and depth-6 caps, which that line never named.
  let mut b_fn = 0
  let mut b_depth = 0
  let mut b_abs = 0
  let mut b_other = 0
  for f in uniq {
    if f.kind == @app.FBudget {
      let code = f.reason_code()
      if code == "BUDGET-EXCEEDED.function-steps" {
        b_fn = b_fn + 1
      } else if code == "BUDGET-EXCEEDED.depth" {
        b_depth = b_depth + 1
      } else if code == "BUDGET-EXCEEDED.abstract-steps" {
        b_abs = b_abs + 1
      } else {
        b_other = b_other + 1
      }
    }
  }
  let mut pkgs_exhausted = 0
  for p in packages {
    if p.stopped_by_budget {
      pkgs_exhausted = pkgs_exhausted + 1
    }
  }
  out.push(
    "METRICS\tbudget\tmax-steps=" +
    run_max_steps.to_string() +
    "\tfunction-steps-exhausted=" +
    b_fn.to_string() +
    "\tmax-depth=" +
    run_max_depth.to_string() +
    "\tdepth-exhausted=" +
    b_depth.to_string() +
    "\tabstract-steps-exhausted=" +
    b_abs.to_string() +
    "\tsteps-exhausted=" +
    b_other.to_string() +
    "\tpackage-budget=" +
    input.run.max_total_steps.to_string() +
    "\tpackages-exhausted=" +
    pkgs_exhausted.to_string(),
  )
  // PACKAGES: the per-package breakdown, and the budget each package had.
  // The line is only there in the per-package mode, because a number about
  // packages in a mode that does not scan per package would be a number
  // about nothing.  The count is labelled `observations` (round 15): it is
  // the pre-de-duplication observation count, NOT the distinct finding set
  // the `findings` line below carries.
  let mut pkg_findings_total = 0
  if packages.length() > 0 {
    let mut spent = 0
    let mut pkg_steps = 0
    let mut pkg_events = 0
    let mut pkg_findings = 0
    for p in packages {
      if p.stopped_by_budget {
        spent = spent + 1
      }
      pkg_steps = pkg_steps + p.steps
      pkg_events = pkg_events + p.events
      pkg_findings = pkg_findings + p.findings
    }
    pkg_findings_total = pkg_findings
    out.push(
      "METRICS\tpackages\tpackages=" +
      packages.length().to_string() +
      "\tbudget-spent=" +
      spent.to_string() +
      "\tper-package-budget=" +
      input.run.max_total_steps.to_string() +
      "\tsteps=" +
      pkg_steps.to_string() +
      "\tevents=" +
      pkg_events.to_string() +
      "\tobservations=" +
      pkg_findings.to_string(),
    )
  }
  // FINDINGS: the total, split by severity, over the SAME deduplicated set
  // the report, the sidecar and the summary carry (round 15: `uniq`, through
  // the policy's `Finding::severity`, not the family's, and deduplicated --
  // this line used to count 126 where the summary said 124).
  let mut errors = 0
  let mut warnings = 0
  let mut infos = 0
  for f in uniq {
    match f.severity() {
      "error" => errors = errors + 1
      "warning" => warnings = warnings + 1
      _ => infos = infos + 1
    }
  }
  out.push(
    "METRICS\tfindings\ttotal=" +
    uniq.length().to_string() +
    "\tsidecar-rows=" +
    uniq.length().to_string() +
    "\terror=" +
    errors.to_string() +
    "\twarning=" +
    warnings.to_string() +
    "\tinfo=" +
    infos.to_string() +
    "\tobservations=" +
    (if packages.length() > 0 { pkg_findings_total } else { 0 }).to_string(),
  )
  out
}

///|
/// The command line, normalized per backend.
///
/// On Node, `env.args()` is `process.argv`: the node executable AND the
/// script path come before the user's arguments, so the command lands at
/// index 2 instead of index 1.
#cfg(target="js")
fn cli_args(args : Array[String]) -> Array[String] {
  // Keep argv[0] (the program name) and drop argv[1] (the script path), so
  // the command lands at index 1 like it does on every other backend.
  let out : Array[String] = []
  if args.length() > 0 {
    out.push(args[0])
  }
  let mut i = 2
  while i < args.length() {
    out.push(args[i])
    i = i + 1
  }
  out
}

///|
#cfg(not(target="js"))
fn cli_args(args : Array[String]) -> Array[String] {
  args
}

///|
/// Run the CLI with `args`.
///
/// The entry point is a FUNCTION and not the special `main`, because the
/// module has two executables -- the root package, which is what `moonx`
/// resolves, and `src/cli`, which is the published CLI coordinate. Both call
/// this one function, so there is ONE implementation of the CLI and two ways
/// to reach it.
pub async fn run(raw_args : Array[String]) -> Unit {
  let args = cli_args(raw_args)
  match parse_args(args) {
    // A BAD ARGUMENT IS ALREADY REPORTED. The parser prints the ERROR line
    // itself, so the usage text is not repeated on top of it.
    None => ()
    Some((cmd, opts)) =>
      if cmd == "help" {
        println(usage())
      } else if opts.explain_all {
        // A CONTRACT REQUEST IS NOT A SCAN. It answers before the profile is
        // validated and before any file is read, so `--explain` cannot be
        // broken by the tree it is run in.
        println(@app.explain_roster())
      } else if opts.explain_code != "" {
        println(@app.explain_family(opts.explain_code))
      } else {
        analyze(opts)
      }
  }
}

///|
#cfg(any(target="native", target="wasm"))
async fn ensure_dir(path : String) -> Unit {
  // NO `allow_exist` LABEL, and that is deliberate.
  //
  // MEASURED (2026-11-17): the registry's newest core -- 0.10.21, the one the
  // CI runner's toolchain bundles -- RENAMED that label:
  //
  //   core 0.10.20:  allow_exist~    : Bool = false
  //   core 0.10.21:  allow_existing~ : Bool = false
  //
  // so a call that passes `allow_exist=true` compiles against the old core
  // and is REJECTED by the new one ("This function has no parameter with
  // label allow_exist"). A module that has to build against every toolchain
  // a user may have cannot pass a label that was renamed under it.
  //
  // The label is also REDUNDANT here: the error it suppresses is AlreadyExists,
  // and this function swallows every error anyway. Without the label, an
  // existing directory raises AlreadyExists, the catch below ignores it, and
  // the directory is there exactly as before.
  @fs.mkdir(path, recursive=true) catch {
    _ => ()
  }
}

///|
#cfg(any(target="native", target="wasm"))
async fn path_exists(path : String) -> Bool {
  @fs.exists(path) catch {
    _ => false
  }
}

///|
#cfg(not(any(target="native", target="wasm")))
async fn path_exists(_path : String) -> Bool {
  false
}

///|
#cfg(not(any(target="native", target="wasm")))
fn ensure_dir(path : String) -> Unit {

}

///|
#cfg(not(any(target="native", target="wasm")))
async fn write_text(path : String, text : String) -> Bool {
  false
}

///|
#cfg(not(any(target="native", target="wasm")))
async fn read_text(path : String) -> String? {
  None
}
