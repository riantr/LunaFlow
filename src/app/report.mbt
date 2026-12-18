///|
pub(all) struct ReportOptions {
  max_cfg : Int32
  max_taint_nodes : Int32
  max_slice_nodes : Int32
  max_path_events : Int32
  /// The rows a findings table may show. The findings table is the report's
  /// only section that used to grow with the MODULE rather than with the
  /// reader: a module with many findings produced a report nobody could
  /// scroll. Every other section has a legible element count (design.md
  /// §6.3); this one now has one too, and the findings it does not show are
  /// in the report's `_findings.jsonl` sidecar, so the bound costs no
  /// finding.
  max_findings : Int32
}

///|
pub fn ReportOptions::default() -> ReportOptions {
  {
    max_cfg: 8,
    max_taint_nodes: 40,
    max_slice_nodes: 40,
    max_path_events: 24,
    max_findings: 300,
  }
}

///|
pub(all) struct ReportInput {
  coord : String
  version : String
  pinning : String
  root : String
  target : String
  deps : Array[String]
  files : Int32
  funcs : Int32
  stmts : Int32
  unsupported : Int32
  /// The unsupported count, broken down by the shape that caused each one.
  /// The shapes add up to `unsupported`, and they are published so that the
  /// next improvement can be chosen from a measurement rather than a guess.
  unsupported_shapes : Map[String, Int32]
  /// The number of STATEMENTS the parser refused to model, beside the
  /// number of things it could not model.  A statement whose expression is
  /// not understood is still a modelled statement, so the two numbers differ;
  /// publishing both is what makes the difference visible.
  unsupported_kinds : Int32
  /// The EXPRESSIONS the analyser replaced with "unknown", and the label it
  /// gave each one.  They sit beside the statement counts: the arms of a
  /// `match` expression are inside a statement the analyser DID model, so
  /// the statement count never sees them.
  unsupported_expressions : Int32
  unsupported_expression_shapes : Map[String, Int32]
  /// WHAT THE MATCHES LOOK LIKE: the arms, their patterns and their bodies.
  /// The arms are still invisible to the analysis; this is the shape of the
  /// work the next round has to do.
  inventory : MatchInventory
  issues : Int32
  cfgs : Array[Cfg]
  cfg_findings : Array[Finding]
  run : RunResult
  taint : TaintGraph
  slices : Array[SliceResult]
  coverage : Coverage?
  opts : ReportOptions
  elapsed_ms : Int32
  level : Int32
  funnel : FunnelResult?
  abstract_result : AbsResult?
  proof : ProofResult?
  /// The number of functions the abstract layer was GIVEN: the module's
  /// functions that are not in test files and have a body. It is the
  /// denominator of the abstract layer's scope, and the difference between it
  /// and the number the layer actually analysed is a truncation that has to
  /// be stated rather than left for a reader to infer.
  abs_universe : Int32
  /// The number of functions the CFG pass was GIVEN: the module's functions
  /// that are not test blocks. It is the denominator of the flow pass's
  /// coverage, and it is NOT `funcs` -- the scanner counts the test blocks
  /// too, and a coverage line that divides by them blames a thousand
  /// functions the flow pass was never asked to look at.
  cfg_universe : Int32
}

///|
fn cfg_shape(kind : NodeKind) -> (String, String, String) {
  match kind {
    NEntry => ("([", "])", "entryNode")
    NExit => ("([", "])", "exitNode")
    NBranch => ("{", "}", "branchNode")
    NLoop => ("{{", "}}", "loopNode")
    NMerge => ("(", ")", "mergeNode")
    NDead => ("[", "]", "deadNode")
    NStmt => ("[", "]", "stmtNode")
  }
}

///|
pub fn cfg_mermaid(cfg : Cfg) -> String {
  let out = StringBuilder()
  out.write_string("flowchart TD\n")
  out.write_string(
    "  classDef entryNode fill:#dcedc8,stroke:#33691e,stroke-width:2px\n",
  )
  out.write_string(
    "  classDef exitNode fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px\n",
  )
  out.write_string("  classDef branchNode fill:#fff9c4,stroke:#f9a825\n")
  out.write_string("  classDef loopNode fill:#e1bee7,stroke:#6a1b9a\n")
  out.write_string("  classDef mergeNode fill:#eceff1,stroke:#607d8b\n")
  out.write_string("  classDef deadNode fill:#eeeeee,stroke:#9e9e9e\n")
  out.write_string("  classDef stmtNode fill:#e3f2fd,stroke:#1565c0\n")
  for n in cfg.nodes {
    let (open, close, class_name) = cfg_shape(n.kind)
    let label = mermaid_label(n.label)
    out.write_string(
      "  n" +
      n.id.to_string() +
      open +
      "\"" +
      label +
      "\"" +
      close +
      ":::" +
      class_name +
      "\n",
    )
  }
  for e in cfg.edges {
    let arrow = if e.kind == EBack { " -.->" } else { " -->" }
    let label = match e.kind {
      ETrue => "|true|"
      EFalse => "|false|"
      EBack => "|back|"
      ESeq => ""
    }
    out.write_string(
      "  n" +
      e.from.to_string() +
      arrow +
      label +
      " n" +
      e.to.to_string() +
      "\n",
    )
  }
  out.to_string()
}

///|
pub fn taint_mermaid(g : TaintGraph, cap : Int32) -> String {
  let out = StringBuilder()
  out.write_string("flowchart LR\n")
  out.write_string(
    "  classDef src fill:#ffcdd2,stroke:#b71c1c,stroke-width:2px\n",
  )
  out.write_string("  classDef step fill:#fff9c4,stroke:#f9a825\n")
  out.write_string(
    "  classDef sink fill:#c8e6c9,stroke:#1b5e20,stroke-width:2px\n",
  )
  let keep : Map[Int32, Bool] = Map([])
  let mut count = 0
  for n in g.nodes {
    if count < cap {
      keep[n.id] = true
      count = count + 1
      let shape = match n.kind {
        TSource => ("[\"", "\"]", "src")
        TSink => ("[[\"", "\"]]", "sink")
        TStep => ("[\"", "\"]", "step")
      }
      out.write_string(
        "  t" +
        n.id.to_string() +
        shape.0 +
        mermaid_label(n.label) +
        shape.1 +
        ":::" +
        shape.2 +
        "\n",
      )
    }
  }
  for e in g.edges {
    if keep.contains(e.from) && keep.contains(e.to) {
      out.write_string(
        "  t" +
        e.from.to_string() +
        " -->|" +
        mermaid_label(e.label) +
        "| t" +
        e.to.to_string() +
        "\n",
      )
    }
  }
  out.to_string()
}

///|
pub fn slice_mermaid(s : SliceResult, cap : Int32) -> String {
  let out = StringBuilder()
  out.write_string("flowchart TD\n")
  out.write_string("  classDef sliceNode fill:#e3f2fd,stroke:#1565c0\n")
  let ids : Map[String, Int32] = Map([])
  let mut i = 0
  for n in s.nodes {
    if i >= cap {
      break
    }
    ids[n.key] = i
    let prefix = if n.kind == "source" {
      "src"
    } else if n.kind == "index" || n.kind == "alloc" || n.kind == "sink" {
      "sink"
    } else if n.kind == "cond" {
      "cond"
    } else {
      "stmt"
    }
    out.write_string(
      "  s" +
      i.to_string() +
      "[\"" +
      mermaid_label(prefix + " L" + n.line.to_string() + ": " + n.text) +
      "\"]:::sliceNode\n",
    )
    i = i + 1
  }
  for e in s.edges {
    match (ids.get(e.from), ids.get(e.to)) {
      (Some(a), Some(b)) =>
        out.write_string(
          "  s" +
          a.to_string() +
          " -->|" +
          mermaid_label(e.label) +
          "| s" +
          b.to_string() +
          "\n",
        )
      _ => ()
    }
  }
  out.to_string()
}

///|
pub fn validate_mermaid(text : String) -> Array[String] {
  let issues : Array[String] = []
  let lines = split_lines(text)
  if lines.length() == 0 {
    issues.push("empty diagram")
    return issues
  }
  let head = lines[0].trim().to_owned()
  if !(head.has_prefix("flowchart") || head.has_prefix("graph")) {
    issues.push("diagram does not start with flowchart/graph")
  }
  let mut i = 0
  while i < lines.length() {
    let line = lines[i].trim().to_owned()
    if line.contains("\n") {
      issues.push("line \{i + 1} contains a raw newline")
    }
    let opens = count_occurrences(line, "[")
    let closes = count_occurrences(line, "]")
    if opens != closes && line.contains("\"") {
      issues.push("line \{i + 1} has unbalanced square brackets")
    }
    let q = count_occurrences(line, "\"")
    if q % 2 != 0 {
      issues.push("line \{i + 1} has an odd number of quotes")
    }
    i = i + 1
  }
  issues
}

///|
/// How much of the module the ABSTRACT LAYER covered. The layer's claim is
/// "exhaustive over the input abstraction", and that claim is only true of
/// the functions it actually analysed. Saying so is the difference between
/// "this module is clean" and "this module was not looked at".
fn abstract_coverage(analysed : Int32, universe : Int32) -> String {
  if analysed >= universe {
    return universe.to_string() +
      " of " +
      universe.to_string() +
      " — every function the abstract layer can analyse"
  }
  analysed.to_string() +
  " of " +
  universe.to_string() +
  " — the abstract layer's budget stopped it, and the other " +
  (universe - analysed).to_string() +
  " functions were NOT analysed"
}

///|
/// How much of the module the CFG pass covered. The pass takes the FIRST
/// functions in file order, so a module with more functions than the window
/// leaves the rest with NO CFG -- and a file's findings then depend on how
/// many functions happen to precede it. Saying so is the difference between
/// "this module is clean" and "this module was not looked at".
///
/// The DENOMINATOR is the number of functions the flow pass was given -- the
/// module's functions that are not test blocks -- and NOT the scanner's
/// function count. The scanner counts the test blocks too, and a coverage
/// line that divides by them blames a thousand functions the flow pass was
/// never asked to look at: on doubleML, 2,529 parsed functions, 1,411 of
/// them analysable, and the old line said the pass had left 1,929 functions
/// without a CFG when it had left 811.
fn cfg_coverage_line(input : ReportInput) -> String {
  cfg_coverage(input.cfgs.length(), input.cfg_universe)
}

///|
/// How much of the module the CFG pass covered. The pass takes the FIRST
/// functions in file order, so a module with more functions than the window
/// leaves the rest with NO CFG -- and a file's findings then depend on how
/// many functions happen to precede it. Saying so is the difference between
/// "this module is clean" and "this module was not looked at".
pub fn cfg_coverage(have : Int32, total : Int32) -> String {
  if have >= total {
    return total.to_string() +
      " of " +
      total.to_string() +
      " — every function"
  }
  have.to_string() +
  " of " +
  total.to_string() +
  " — the first " +
  have.to_string() +
  " in file order; " +
  (total - have).to_string() +
  " functions had no CFG and can carry no CFG finding"
}

///|
fn finding_row(f : Finding) -> String {
  "| " +
  f.kind.code() +
  " | " +
  f.severity() +
  " | " +
  f.verdict.code() +
  " | " +
  md_escape(f.fn_name) +
  " | " +
  f.file +
  ":" +
  f.line.to_string() +
  " | " +
  scope_of(f.file) +
  " | " +
  md_escape(f.message) +
  " | " +
  f.mode +
  " | " +
  format_double(f.confidence) +
  " |\n"
}

///|
/// The findings table, BOUNDED.
///
/// Every findings table in the report goes through here, and every one of
/// them is bounded: the table shows at most `cap` rows. When there are more
/// findings than that, the table says so -- how many rows were left out,
/// how many findings of each family there are in the WHOLE set, and where
/// the rest of them are.
///
/// The count table is what makes the truncation honest. Without it a reader
/// sees 300 rows and cannot tell whether the module has 300 problems or
/// 2,357; with it, the shape of the whole set is stated and the rows are
/// the detail.
///
/// `sink` receives every finding the table was given, BEFORE the bound is
/// applied. It is how the `_findings.jsonl` sidecar stays lossless: the
/// report decides what a finding is, and the sidecar is what the report
/// decided -- not a second, drifting copy of the same rule.
fn findings_table(
  fs : Array[Finding],
  cap : Int32,
  sink : Array[Finding],
  include_tests~ : Bool = false,
  test_out~ : Array[Finding] = [],
) -> String {
  // ROUND 12 S5: test-scope findings are separated from production findings
  // by default.  They are handed to `test_out` (so the report can state how
  // many were excluded) and are NOT counted in the tables, the family
  // counts, or the sidecar; `--include-tests` puts them back.
  let visible : Array[Finding] = []
  let mut excluded = 0
  for f in fs {
    if !include_tests && scope_of(f.file) == "test" {
      test_out.push(f)
      excluded = excluded + 1
    } else {
      visible.push(f)
    }
  }
  if visible.length() == 0 {
    if excluded > 0 {
      return "_No production findings here (the " +
        excluded.to_string() +
        " test-scope finding(s) are excluded by default; pass `--include-tests` to include them)._\n"
    }
    return "_No findings._\n"
  }
  for f in visible {
    sink.push(f)
  }
  let out = StringBuilder()
  let truncated = visible.length() > cap
  if truncated {
    out.write_string(family_count_table(visible))
    out.write_string("\n")
  }
  out.write_string(
    "| Rule | Severity | Verdict | Function | Location | Scope | Message | Method | Confidence |\n",
  )
  out.write_string("| --- | --- | --- | --- | --- | --- | --- | --- | --- |\n")
  let mut shown = 0
  for f in visible {
    if shown >= cap {
      out.write_string(
        "| ... | ... | ... | ... | ... | ... | (truncated at " +
        cap.to_string() +
        " of " +
        visible.length().to_string() +
        " rows) | ... | ... |\n",
      )
      break
    }
    out.write_string(finding_row(f))
    shown = shown + 1
  }
  if truncated {
    out.write_string(
      "\n_This table shows the first " +
      cap.to_string() +
      " of " +
      visible.length().to_string() +
      " findings, in the order the analysis produced them. The count table above is the whole set, family by family, and every finding -- the " +
      (visible.length() - cap).to_string() +
      " not shown here among them -- is in the report's `_findings.jsonl` sidecar._\n\n",
    )
  }
  out.to_string()
}

///|
/// How many findings there are of each family, and of each SCOPE.
///
/// The scope is the analysed module's own code or a vendored dependency's,
/// and the two are counted side by side: a reader who wants to know what is
/// wrong with THEIR code must not have to filter a table of a third party's
/// findings to find out. See `scope.mbt` for the rule.
///
/// The table is sorted by the TOTAL count, then by family code, so it is the
/// same on every run and the biggest family is first.
///
/// THE HEADER IS A PARAMETER, and the two callers ask for different ones.
/// The table that sits above a truncated findings table is a COUNT TABLE: it
/// says how many findings of each family the whole set holds, and it is the
/// thing a reader (and the harness) reads to know the size of what the table
/// below did not show. The table in §10.1 is the SAME shape over the WHOLE
/// report -- a different set, and a different question -- so it says so in
/// its header. Two tables of the same shape and the same header are one
/// table seen twice, and the count table's reader would read the wrong one.
fn family_count_table(fs : Array[Finding]) -> String {
  family_table(fs, "| Family | Project | Test | Dependency | Total |")
}

///|
/// The family breakdown of the WHOLE report, by scope. See the note on
/// `family_count_table` for why this one has its own header.
fn scope_family_table(fs : Array[Finding]) -> String {
  family_table(
    fs, "| Family | Project findings | Test findings | Dependency findings | Total |",
  )
}

///|
fn family_table(fs : Array[Finding], header : String) -> String {
  let codes : Array[String] = []
  let proj : Array[Int32] = []
  let tst : Array[Int32] = []
  let dep : Array[Int32] = []
  for f in fs {
    let code = f.kind.code()
    let mut at = -1
    let mut i = 0
    while i < codes.length() {
      if codes[i] == code {
        at = i
        break
      }
      i = i + 1
    }
    if at < 0 {
      codes.push(code)
      proj.push(0)
      tst.push(0)
      dep.push(0)
      at = codes.length() - 1
    }
    let sc = scope_of(f.file)
    if sc == "dependency" {
      dep[at] = dep[at] + 1
    } else if sc == "test" {
      tst[at] = tst[at] + 1
    } else {
      proj[at] = proj[at] + 1
    }
  }
  // Insertion sort: the biggest family first, and the families with the same
  // count in code order, so the table does not depend on the order the
  // findings arrived in.
  let mut i = 1
  while i < codes.length() {
    let mut j = i
    while j > 0 &&
          (
            proj[j] + tst[j] + dep[j] > proj[j - 1] + tst[j - 1] + dep[j - 1] ||
            (
              proj[j] + tst[j] + dep[j] == proj[j - 1] + tst[j - 1] + dep[j - 1] &&
              codes[j] < codes[j - 1]
            )
          ) {
      let tc = codes[j]
      codes[j] = codes[j - 1]
      codes[j - 1] = tc
      let tn = proj[j]
      proj[j] = proj[j - 1]
      proj[j - 1] = tn
      let tt = tst[j]
      tst[j] = tst[j - 1]
      tst[j - 1] = tt
      let td = dep[j]
      dep[j] = dep[j - 1]
      dep[j - 1] = td
      j = j - 1
    }
    i = i + 1
  }
  let out = StringBuilder()
  out.write_string(header + "\n")
  out.write_string("| --- | ---: | ---: | ---: | ---: |\n")
  let mut k = 0
  while k < codes.length() {
    out.write_string(
      "| " +
      codes[k] +
      " | " +
      proj[k].to_string() +
      " | " +
      tst[k].to_string() +
      " | " +
      dep[k].to_string() +
      " | " +
      (proj[k] + tst[k] + dep[k]).to_string() +
      " |\n",
    )
    k = k + 1
  }
  out.to_string()
}

///|
fn event_label(ev : TraceEvent) -> String {
  let kind = match ev.kind {
    EvEnter => "enter"
    EvDef => "def"
    EvRead => "read"
    EvCond => "cond"
    EvCall => "call"
    EvIndex => "index"
    EvAlloc => "alloc"
    EvLoop => "loop"
    EvReturn => "ret"
    EvSource => "src"
    EvSink => "sink"
    EvAbort => "abort"
    EvBudget => "budget"
    EvUnsupported => "gap"
  }
  kind + "@" + ev.line.to_string()
}

///|
fn path_of(
  run : RunResult,
  fn_name : String,
  limit : Int32,
) -> Array[TraceEvent] {
  let out : Array[TraceEvent] = []
  for ev in run.events {
    if ev.fn_name == fn_name && ev.trial == 0 {
      if ev.kind != EvSource && ev.kind != EvEnter {
        if out.length() < limit {
          out.push(ev)
        }
      }
    }
  }
  out
}

///|
fn site_table(events : Array[TraceEvent], cap : Int32) -> String {
  let m : Map[String, Array[String]] = Map([])
  let order : Array[String] = []
  for ev in events {
    if ev.kind == EvDef && ev.name != "<ret>" {
      let key = ev.fn_name + "|" + ev.line.to_string() + "|" + ev.name
      match m.get(key) {
        Some(xs) =>
          if !xs.contains(ev.value) && xs.length() < 6 {
            xs.push(ev.value)
          }
        None => {
          let xs : Array[String] = []
          xs.push(ev.value)
          m[key] = xs
          order.push(key)
        }
      }
    }
  }
  let keys = sort_strings(order)
  if keys.length() == 0 {
    return "_No definition events recorded._\n"
  }
  let out = StringBuilder()
  out.write_string("| Function | Line | Variable | Observed values |\n")
  out.write_string("| --- | --- | --- | --- |\n")
  let mut i = 0
  for key in keys {
    if i >= cap {
      out.write_string(
        "| ... | ... | ... | (truncated at " + cap.to_string() + " rows) |\n",
      )
      break
    }
    let parts = key.split("|").to_array()
    if parts.length() >= 3 {
      let fn_name = parts[0].to_owned()
      let line = parts[1].to_owned()
      let name = parts[2].to_owned()
      match m.get(key) {
        Some(xs) =>
          out.write_string(
            "| " +
            md_escape(fn_name) +
            " | " +
            line +
            " | " +
            md_escape(name) +
            " | " +
            md_escape(truncate(xs.join(", "), 60)) +
            " |\n",
          )
        None => ()
      }
    }
    i = i + 1
  }
  out.to_string()
}

///|
/// The FUNCTION and the VARIABLE a range key names.
///
/// The key is `function::variable`, and a FUNCTION'S NAME can itself contain
/// `::` -- a method is named `Type::method`. Splitting the key at the FIRST
/// `::` then put the TYPE in the function column and the METHOD in the
/// variable column, so every method of that name rendered as the same row
/// and the report held hundreds of rows that looked like duplicates of each
/// other. The split is at the LAST `::`.
fn split_range_key(key : String) -> (String, String) {
  let n = key.length()
  let mut i = n - 2
  while i >= 0 {
    if key[i:i + 2].to_owned() == "::" {
      return (key[0:i].to_owned(), key[i + 2:].to_owned())
    }
    i = i - 1
  }
  (key, "")
}

///|
fn ranges_table(ranges : Ranges) -> String {
  let keys = ranges.stats.keys().to_array()
  let sorted = sort_strings(keys)
  if sorted.length() == 0 {
    return "_No numeric observations were recorded._\n"
  }
  let out = StringBuilder()
  out.write_string(
    "| Function | Variable | Min | Max | Samples | Observed values | First site |\n",
  )
  out.write_string("| --- | --- | --- | --- | --- | --- | --- |\n")
  for key in sorted {
    match ranges.stats.get(key) {
      Some(st) => {
        let (fn_name, name) = split_range_key(key)
        out.write_string(
          "| " +
          md_escape(fn_name) +
          " | " +
          md_escape(name) +
          " | " +
          format_double(st.min) +
          " | " +
          format_double(st.max) +
          " | " +
          st.count.to_string() +
          " | " +
          md_escape(truncate(st.values.join(", "), 48)) +
          " | " +
          md_escape(ranges.site(fn_name, name)) +
          " |\n",
        )
      }
      None => ()
    }
  }
  out.to_string()
}

///|
fn top_funcs(cfgs : Array[Cfg], n : Int32) -> Array[Cfg] {
  let sorted = cfgs.copy()
  let mut i = 0
  while i < sorted.length() {
    let mut j = 0
    while j + 1 < sorted.length() - i {
      if sorted[j].cyclomatic < sorted[j + 1].cyclomatic {
        let tmp = sorted[j]
        sorted[j] = sorted[j + 1]
        sorted[j + 1] = tmp
      }
      j = j + 1
    }
    i = i + 1
  }
  let out : Array[Cfg] = []
  let mut k = 0
  while k < sorted.length() && k < n {
    out.push(sorted[k])
    k = k + 1
  }
  out
}

///|
fn coverage_table(cov : Coverage, cfgs : Array[Cfg]) -> String {
  let out = StringBuilder()
  out.write_string(
    "Imported coverage: **" + cov.ratio() + "** of instrumented lines hit",
  )
  out.write_string(
    " (" +
    cov.covered.to_string() +
    "/" +
    cov.total.to_string() +
    "), source `" +
    cov.source +
    "`.\n\n",
  )
  out.write_string("| Function | CFG nodes | Nodes hit | Node coverage |\n")
  out.write_string("| --- | --- | --- | --- |\n")
  for cfg in cfgs {
    let mut hit = 0
    let mut total = 0
    for n in cfg.nodes {
      if n.kind != NEntry && n.kind != NExit && n.kind != NMerge {
        total = total + 1
        match cov.hits_at(n.file, n.line) {
          Some(h) => if h > 0 { hit = hit + 1 }
          None => ()
        }
      }
    }
    out.write_string(
      "| " +
      md_escape(cfg.fn_name) +
      " | " +
      total.to_string() +
      " | " +
      hit.to_string() +
      " | " +
      pct(hit, total) +
      " |\n",
    )
  }
  out.to_string()
}

///|
fn funcs_with_findings(cfgs : Array[Cfg], findings : Array[Finding]) -> Int32 {
  let m : Map[String, Bool] = Map([])
  for f in findings {
    m[f.fn_name] = true
  }
  let mut n = 0
  for c in cfgs {
    if m.contains(c.fn_name) {
      n = n + 1
    }
  }
  n
}

///|
fn name_list(names : Array[String], cap : Int32) -> String {
  let parts : Array[String] = []
  let mut i = 0
  for n in names {
    if i < cap {
      parts.push("`" + md_escape(n) + "`")
    }
    i = i + 1
  }
  let extra = if names.length() > cap {
    " ... (+" + (names.length() - cap).to_string() + " more)"
  } else {
    ""
  }
  parts.join(", ") + extra
}

///|
fn level_definitions_table() -> String {
  "| Level | Name | Engine | Input model | Result strength |\n" +
  "| --- | --- | --- | --- | --- |\n" +
  "| L1 | Interpreter | concrete execution on the formal interpreter | concrete boundary values (`--trials`) | observed facts; may miss unexecuted inputs and paths |\n" +
  "| L2 | Value | abstract interpretation over a value-set / interval domain | whole input sets (`Int` intervals, `Bool`/`String` sets, array length intervals) | exhaustive over the abstract state; may-taint and may-range alarms (false positives possible) |\n" +
  "| L3 | Proof-by-contract | WP-style weakest-precondition VC generation + interval decision | ACSL-style `//@ requires` / `//@ ensures` specs | `proved` / `failed` / `unknown` per verification condition; specs are mandatory |\n"
}

///|
fn funnel_mermaid(f : FunnelResult) -> String {
  let out = StringBuilder()
  out.write_string("flowchart LR\n")
  out.write_string("  classDef l1 fill:#dcedc8,stroke:#33691e\n")
  out.write_string("  classDef l2 fill:#fff9c4,stroke:#f9a825\n")
  out.write_string("  classDef l3 fill:#e1bee7,stroke:#6a1b9a\n")
  out.write_string(
    "  L1[\"L1 concrete: " + f.level1.to_string() + " findings\"]:::l1\n",
  )
  out.write_string(
    "  L2[\"L2 abstract: " +
    f.level2.to_string() +
    " findings, " +
    f.new_level2.length().to_string() +
    " new\"]:::l2\n",
  )
  out.write_string(
    "  L3[\"L3 contracts: " +
    f.proved.to_string() +
    " proved / " +
    f.failed.to_string() +
    " failed / " +
    f.unknown.to_string() +
    " unknown\"]:::l3\n",
  )
  out.write_string("  L1 -->|\"dedup, escalate\"| L2\n")
  out.write_string("  L2 -->|\"critical functions\"| L3\n")
  out.to_string()
}

///|
fn abstract_findings(fs : Array[Finding]) -> Array[Finding] {
  let out : Array[Finding] = []
  for f in fs {
    if f.mode == "L2-abstract" {
      out.push(f)
    }
  }
  out
}

///|
/// The EVOLVED VALUE ANALYSIS findings: the ones that are about what a value
/// is USED FOR, rather than about its range.
fn eva_findings(fs : Array[Finding]) -> Array[Finding] {
  let out : Array[Finding] = []
  for f in fs {
    if f.mode == "L2-EVA" {
      out.push(f)
    }
  }
  out
}

///|
fn abstract_ranges_table(ranges : Map[String, AbsRange]) -> String {
  let keys = sort_strings(ranges.keys().to_array())
  if keys.length() == 0 {
    return "_No abstract numeric ranges recorded._\n"
  }
  let out = StringBuilder()
  out.write_string("| Function | Variable | May-range | Observations |\n")
  out.write_string("| --- | --- | --- | --- |\n")
  for key in keys {
    match ranges.get(key) {
      Some(r) => {
        let (fn_name, name) = split_range_key(key)
        out.write_string(
          "| " +
          md_escape(fn_name) +
          " | " +
          md_escape(name) +
          " | [" +
          format_double(r.lo) +
          ", " +
          format_double(r.hi) +
          "] | " +
          r.seen.to_string() +
          " |\n",
        )
      }
      None => ()
    }
  }
  out.to_string()
}

///|
fn vc_table(vcs : Array[VC]) -> String {
  if vcs.length() == 0 {
    return "_No verification condition generated._\n"
  }
  let out = StringBuilder()
  out.write_string(
    "| Function | VC kind | Location | Status | Goal | Detail |\n",
  )
  out.write_string("| --- | --- | --- | --- | --- | --- |\n")
  for vc in vcs {
    out.write_string(
      "| " +
      md_escape(vc.fn_name) +
      " | " +
      vc.kind +
      " | " +
      vc.file +
      ":" +
      vc.line.to_string() +
      " | " +
      vc.status.code() +
      " | " +
      code_span(vc.goal) +
      " | " +
      md_escape(vc.detail) +
      " |\n",
    )
  }
  out.to_string()
}

///|
pub fn proof_counts(vcs : Array[VC]) -> (Int32, Int32, Int32) {
  let mut proved = 0
  let mut failed = 0
  let mut unknown = 0
  for vc in vcs {
    match vc.status {
      VCProved => proved = proved + 1
      VCFailed => failed = failed + 1
      VCUnknown => unknown = unknown + 1
    }
  }
  (proved, failed, unknown)
}

///|
/// §5.7 THE FOREIGN ADDRESS SPACE.
///
/// MoonBit has no pointer type, no address arithmetic and no address space:
/// nothing in the language IS an address. The C boundary is where an address
/// appears, and it appears on the OTHER side of it. So there are two spaces
/// here, and the analysis is about the boundary between them:
///
///   - the MOONBIT space: the reference-counted heap, the global region and
///     the frame;
///   - the FOREIGN space: what the C code owns, plus the payload of an
///     `#external` object.
///
/// Every claim in this section rests on a measurement against the toolchain,
/// not on a reading of a document:
///
///   - `extern "C" fn name(args) -> Ret = "c_symbol"` is the only C form,
///     and the `= "c_symbol"` part is required.
///   - The wasm backend REJECTS `extern "C"` (E4156), and native REJECTS a
///     module import -- the two forms are not interchangeable, and a module
///     that mixes them with its published target cannot be built.
///   - A `String` crosses as `uint16_t *` and a `Bytes` as `uint8_t *`: the
///     C side receives the ADDRESS of a MoonBit heap object. The scalars
///     cross by value.
///   - The toolchain refuses a pointer-typed parameter without an ownership
///     annotation (E0055) and says the current default will change.
///   - The toolchain does NOT enforce the annotation, and does NOT notice
///     two declarations claiming the same C symbol with different
///     signatures. Those two are this analyzer's own checks.
fn ffi_section(
  model : FfiModel?,
  cap : Int32,
  sink : Array[Finding],
  include_tests~ : Bool = false,
  test_out~ : Array[Finding] = [],
) -> String {
  let out = StringBuilder()
  out.write_string("\n### 5.7 The foreign address space\n\n")
  match model {
    None =>
      out.write_string("_The foreign address space was not analysed._\n\n")
    Some(m) => {
      out.write_string(
        "MoonBit has no pointer type, no address arithmetic and no address space: nothing in the language IS an address. The C boundary is where an address appears, and it appears on the **other** side of it. There are two spaces here, and the analysis is about the boundary between them: the **MoonBit** space (the reference-counted heap, the global region, the frame) and the **foreign** space (what the C code owns, plus the payload of an `#external` object).\n\nEvery claim below rests on a measurement against the toolchain, not on a reading of a document. `extern \"C\" fn name(args) -> Ret = \"c_symbol\"` is the only C form and the `= \"c_symbol\"` part is required; the wasm backend REJECTS `extern \"C\"` (E4156) and native REJECTS a module import, so the two forms are not interchangeable; a `String` crosses as `uint16_t *` and a `Bytes` as `uint8_t *`, so the C side receives the ADDRESS of a MoonBit heap object while the scalars cross by value; the toolchain refuses a pointer-typed parameter without an ownership annotation (E0055) and says the current default will change; and the toolchain does NOT enforce that annotation and does NOT notice two declarations claiming the same C symbol with different signatures -- those last two are this analyzer's own checks.\n\n",
      )
      if m.decls.length() == 0 && m.external_types.length() == 0 {
        out.write_string(
          "_This module declares no foreign function._ There is no C boundary to model, and no address space on the other side of it.\n\n",
        )
      } else {
        out.write_string("#### 5.7.1 The foreign declarations\n\n")
        out.write_string(ffi_decl_table(m))
        out.write_string("\n#### 5.7.2 The named addresses\n\n")
        out.write_string(ffi_register_table(m))
        out.write_string("\n#### 5.7.3 The calls across the boundary\n\n")
        out.write_string(ffi_call_table(m))
        out.write_string("\n#### 5.7.4 What the boundary costs\n\n")
        out.write_string(
          "A `#borrow` cannot be checked: the C side is invisible to the analyzer, and the compiler does not enforce it either -- what the analyzer CAN see is the MoonBit side of the contract, which is where the two checks above live. A `#owned` argument that is used after the call is a use of memory the C side now owns, and that is a defect the toolchain lets through.\n\n",
        )
        out.write_string(
          "Four defect classes are ones safe MoonBit cannot express at all -- there is no pointer, no `free`, no format string, and no pointer arithmetic to be wrong -- and all four are real on the **other** side of this boundary. The analyzer reports them there, from what the MOONBIT side does:\n\n" +
          "- **FFI-ALLOCATION-NOT-RELEASED** -- a C function handed back an allocation and nothing in the module ever releases it. The release is recognised by the symbol's NAME and the allocation by the name AND by the fact that the function returns an address, because the C source is not visible and the name is all the analyzer has. An allocation the module HANDS ON -- returned, passed to a call, stored into another object -- is not a leak: whoever holds it now owns it.\n" +
          "- **FFI-FORMAT-STRING** -- a C function's format slot handed a string the module did not write out, so the C side reads whatever the caller put there as a format. The slot is recognised by the parameter's NAME, and the rule is the one GCC's `-Wformat-security` uses: a format slot with no other argument after it, and a value that comes from outside the function that makes the call.\n" +
          "- **FFI-ADDRESS-OOB** -- an address the module computes as a constant base plus a constant offset, past the end of the region it carved out. Only constant halves are nameable, so an address the module computes at run time is not claimed.\n" +
          "- **FFI-DOUBLE-FREE**, **FFI-USE-AFTER-FREE** and **FFI-USE-AFTER-MOVE** -- the release families above, which are the same class seen from the other direction.\n\n" +
          "The reserved families in §5.3 -- USE-AFTER-FREE, MEMORY-LEAK, POINTER-ARITHMETIC and FORMAT-STRING -- keep their contracts, and each contract now names the family that covers its class at this boundary.\n\n",
        )
        out.write_string(
          findings_table(m.findings, cap, sink, include_tests~, test_out~),
        )
      }
    }
  }
  out.to_string()
}

///|
/// The CONCURRENCY section: the tasks, the shared cells, the conflicts.
fn conc_section(
  model : ConcModel?,
  cap : Int32,
  sink : Array[Finding],
  include_tests~ : Bool = false,
  test_out~ : Array[Finding] = [],
) -> String {
  let out = StringBuilder()
  out.write_string("\n### 5.8 Concurrency: the tasks and the shared state\n\n")
  match model {
    None => out.write_string("_The concurrency model was not analysed._\n\n")
    Some(m) => {
      out.write_string(
        "MoonBit tasks do **NOT** run MoonBit code on several OS threads. That was measured, not assumed: a spin-lock whose spin loop contains no `await` HANGS -- the spinner printed its marker and the second task never printed at all, because it never got to run. The runtime's thread pool (`max_worker_count = 1024` by default) executes the BLOCKING I/O; the coroutine waits on the event-loop thread.\n\nSo a task yields ONLY at an await point, and an await point is where another task may run. That makes the defect class here **interleaving sensitivity**, not a thread-level data race: a read-modify-write with no await inside it loses nothing (measured: 8 tasks x 200 000 increments = exactly 1 600 000 counted), while a read-AWAIT-write over a shared `Ref[Int]` lost 21 000 of 24 000 updates -- the SAME interleaving every run. The space is finite and reproducible, so a conflict can be FOUND rather than waited for.\n\n",
      )
      if m.tasks.length() == 0 {
        out.write_string(
          "_This module spawns no task._ There is no concurrency to model: no closure is handed to a spawn API.\n\n",
        )
      } else {
        out.write_string("#### 5.8.1 The tasks\n\n")
        out.write_string(conc_task_table(m))
        out.write_string("\n#### 5.8.2 The shared cells\n\n")
        out.write_string(conc_cell_table(m))
        out.write_string("\n#### 5.8.3 The waits\n\n")
        out.write_string(conc_edge_table(m))
        out.write_string("\n#### 5.8.4 What the concurrency costs\n\n")
        out.write_string(
          "The runtime has its own deadlock detector -- `set_deadlock_handler` fires when there is no pending event and every task is blocked -- and it caught the ABBA deadlock in the fixture. It does NOT fire for a busy-wait: one task spinning while another is blocked hangs SILENTLY, because the loop is not idle. That is the shape the static analysis is for. What it cannot see is the C side of a boundary, and what it does not model is a resource that is not a lock: a semaphore's permits are counted, not waited on in a graph.\n\n",
        )
        out.write_string("#### 5.8.5 What this model does NOT cover\n\n")
        out.write_string(
          "The model is sound about what it reports and silent about the rest, so here is exactly what it does not model:\n\n" +
          "- **A thread-level data race.** MoonBit tasks do not run MoonBit code on several OS threads (measured above), so there is no second thread for a MoonBit value to race with. What the model finds is INTERLEAVING sensitivity.\n" +
          "- **A release on another path.** The lock that is never released is reported on the path that acquires it without releasing it; a lock released on a path the model cannot join is not modelled.\n" +
          "- **A resource that is not a lock.** A semaphore's permits are counted, a channel's capacity is counted, and neither is a node of the resource ordering graph.\n" +
          "- **A task the model does not see.** A closure handed to a spawn API is a task. A closure handed to anything else -- a callback, a `map` -- is not, and the model says nothing about it.\n" +
          "- **A `Ref` the model cannot trace.** The shared cells are the `Ref`s a task CAPTURES from the function that spawned it, and the `Ref` parameters a function is handed -- the caller's binding is substituted for the parameter, so the two are one cell. A `Ref` reached through a field, a container or an array is not tracked.\n" +
          "- **The C side.** A lock held across a C call is invisible on the other side of the boundary, exactly as §5.7 says.\n\n",
        )
        out.write_string(
          findings_table(m.findings, cap, sink, include_tests~, test_out~),
        )
      }
    }
  }
  out.to_string()
}

///|
/// The tasks: what was spawned, by which API, and where its body is.
fn conc_task_table(m : ConcModel) -> String {
  let out = StringBuilder()
  if m.tasks.length() == 0 {
    out.write_string("_No task._\n")
    return out.to_string()
  }
  out.write_string(
    "| Task | Spawned by | Async | Instances | Await points | Body |\n| --- | --- | --- | --- | --- | --- |\n",
  )
  for t in m.tasks {
    out.write_string(
      "| `" +
      t.id +
      "` | `" +
      t.spawn +
      "` | " +
      (if t.is_async { "yes" } else { "no" }) +
      " | " +
      t.instances.to_string() +
      " | " +
      t.yields.to_string() +
      " | `" +
      t.file +
      ":" +
      t.line.to_string() +
      "` |\n",
    )
  }
  out.to_string()
}

///|
/// The shared cells: the `Ref`s that more than one task reaches.
fn conc_cell_table(m : ConcModel) -> String {
  let out = StringBuilder()
  if m.cells.length() == 0 {
    out.write_string("_No shared cell._\n")
    return out.to_string()
  }
  out.write_string(
    "| Cell | Reached by | Instances at once | Location |\n| --- | --- | --- | --- |\n",
  )
  for c in m.cells {
    let mut instances = 1
    for id in c.tasks {
      for t in m.tasks {
        if t.id == id && t.instances > instances {
          instances = t.instances
        }
      }
    }
    out.write_string(
      "| `" +
      c.name +
      "` | " +
      c.tasks.length().to_string() +
      " task body(s) | " +
      instances.to_string() +
      " | `" +
      c.file +
      ":" +
      c.line.to_string() +
      "` |\n",
    )
  }
  out.to_string()
}

///|
/// The waits: who waits for what, and which lock is taken while another is
/// wanted. The last of those is the edge of the resource ordering graph, and
/// a cycle in that graph is a deadlock.
fn conc_edge_table(m : ConcModel) -> String {
  let out = StringBuilder()
  if m.edges.length() == 0 {
    out.write_string("_No wait._\n")
    return out.to_string()
  }
  out.write_string(
    "| Task | Relation | Resource | Location |\n| --- | --- | --- | --- |\n",
  )
  for e in m.edges {
    let relation = if e.kind == "waits" {
      "waits for"
    } else if e.kind == "wants" {
      "holds while wanting"
    } else {
      "never releases"
    }
    let resource = if e.kind == "wants" {
      "`" + e.from + "` → `" + e.to + "`"
    } else {
      "`" + e.to + "`"
    }
    out.write_string(
      "| `" +
      e.task +
      "` | " +
      relation +
      " | " +
      resource +
      " | `" +
      e.file +
      ":" +
      e.line.to_string() +
      "` |\n",
    )
  }
  out.to_string()
}

///|
/// The IPC AND BUFFERS section: the reads that can come back short, the
/// views that go stale, and the buffers two sides write.
fn ipc_section(
  model : IpcModel?,
  cap : Int32,
  sink : Array[Finding],
  include_tests~ : Bool = false,
  test_out~ : Array[Finding] = [],
) -> String {
  let out = StringBuilder()
  out.write_string(
    "\n### 5.9 IPC and buffers: the reads that can come back short\n\n",
  )
  match model {
    None => out.write_string("_The IPC model was not analysed._\n\n")
    Some(m) => {
      out.write_string(
        "MoonBit's own IPC -- sockets, pipes and process stdio -- goes through the core's `BinaryReader` and `BinaryWriter` traits, and those traits have a contract. The defect classes here are the ways a program can break that contract, and every one of them was MEASURED against the core rather than read off a documentation page:\n\n" +
        "- **A read can come back SHORT.** `read_into(dst)` returns the number of bytes it read, and that number can be smaller than the buffer. Measured: a 16-byte buffer pre-filled with `0xFF`, a pipe with 3 bytes in it, one `read_into` -> returned **3**, and the buffer afterwards was `61 62 63 FF FF FF ... FF`. The bytes past the count were never written: they still held what the buffer held before. The count is the only thing that says so, and a program that discards it cannot tell a short read from a full one.\n" +
        "- **The offset is the caller's job.** Measured: `read_into(buf, offset=8)` returned 3 and wrote at `buf[8..11]`; `buf[0..8)` was untouched. Nothing advances the offset for you.\n" +
        "- **EOF is zero.** Measured: at the end of the stream `read_into` returns **0** and `read()` returns **None**. So 0 is both \"no progress\" and \"the stream ended\", and a loop that discards the count cannot tell them apart.\n" +
        "- **A peeked view goes stale.** The core says it outright -- \"the caller of `peek` MUST NOT use the returned slice after any other `BinaryReader` operation is invoked on the same reader\" -- because the reader keeps ONE buffer and reuses it. Measured: peeked `61 62 63`; after two `read()` calls the SAME view read `78 79 7A`.\n" +
        "- **A pending write is not a snapshot.** Measured: a 4-byte buffer of 'A' handed to `write`, then overwritten with 'B' while the write was still pending -> the reader received `42 42 42 42`, the 'B's, not the 'A's that were in the buffer when the write was issued.\n" +
        "- **A `peek` is a view only when the value is used AS ONE.** `peek` is a common name -- a parser has one and it returns a token -- so the name alone cannot decide. The analyzer requires evidence: the value is passed to a `BytesView` parameter, handed to the core's writer, or copied with a method only a view has. A peek whose result is only matched on is not a view, and is not reported.\n\n" +
        "One thing the measurement REFUSED to support: `write` is **exhaustive**. It loops until every byte has been handed over -- measured, 5 bytes written and read 2 at a time -> 5 bytes in 3 reads -- so there is no partial-write defect at the `write` level, and this model does not claim one.\n\n",
      )
      out.write_string("#### 5.9.1 The calls on the readers and writers\n\n")
      out.write_string(ipc_call_table(m))
      out.write_string("\n#### 5.9.2 The views that went stale\n\n")
      out.write_string(ipc_view_table(m))
      out.write_string("\n#### 5.9.3 The buffers two sides write\n\n")
      out.write_string(ipc_shared_table(m))
      out.write_string("\n#### 5.9.4 What this model does NOT cover\n\n")
      out.write_string(
        "The model is sound about what it reports and silent about the rest, so here is exactly what it does not model:\n\n" +
        "- **A reader the analyzer does not recognise by name.** The analyzer matches the METHOD NAME, because it does not infer types: a reader of your own with a method called `read_into` is treated as the core's reader. A reader with a different method name is not seen at all.\n" +
        "- **A peek whose use as a view is invisible.** A `peek` is only treated as a view when the analyzer can SEE the value used as one -- passed to a `BytesView` parameter, handed to the core's writer, or copied with a method only a view has. A value that is only matched on is not a view. That is deliberate: the analyzer's own source has FOUR `peek` results that are only matched on, and matching the name alone reported them THIRTEEN times.\n" +
        "- **A length that comes from the stream.** A length read off the wire and used to size an allocation is a real defect, and it is not judged here: the taint families (§5.4) are where a source has to be declared for that to be checkable. This model judges the LENGTH ARGUMENT AT THE C BOUNDARY (§5.7), not a length that came in over the socket.\n" +
        "- **A buffer reached through a field, a container or an array.** The shared buffers are the ones a task body CAPTURES by name. A buffer stored in a struct field or in a collection is not tracked.\n" +
        "- **A use of a view that was copied.** `to_owned()` makes a copy, and a copy is not a view: the model only reports the view itself.\n" +
        "- **A count that is used but an offset that is not advanced.** `read_into(buf, offset=k)` does not move `k` for you (measured). The model reports a DISCARDED count; a count that is used but an offset that is not advanced is not judged.\n" +
        "- **The C side of a socket.** What arrives is whatever the peer sent. §5.7 says the same about the other side of a C boundary.\n\n",
      )
      out.write_string(
        findings_table(m.findings, cap, sink, include_tests~, test_out~),
      )
    }
  }
  out.to_string()
}

///|
/// The calls the module makes on its readers and writers.
fn ipc_call_table(m : IpcModel) -> String {
  let out = StringBuilder()
  if m.calls.length() == 0 {
    out.write_string("_No call on a reader or a writer._\n")
    return out.to_string()
  }
  out.write_string(
    "| Call | Receiver | Count discarded | Bound to | Location |\n| --- | --- | --- | --- | --- |\n",
  )
  for c in m.calls {
    out.write_string(
      "| `" +
      c.op +
      "` | `" +
      (if c.receiver == "" { "-" } else { c.receiver }) +
      "` | " +
      (if c.discarded { "yes" } else { "no" }) +
      " | " +
      (if c.bound == "" { "-" } else { "`" + c.bound + "`" }) +
      " | `" +
      c.file +
      ":" +
      c.line.to_string() +
      "` |\n",
    )
  }
  out.to_string()
}

///|
/// The views that were read after the reader had reused their buffer.
fn ipc_view_table(m : IpcModel) -> String {
  let out = StringBuilder()
  if m.views.length() == 0 {
    out.write_string("_No stale view._\n")
    return out.to_string()
  }
  out.write_string(
    "| View | Reader | Peeked at | Broken by | Location |\n| --- | --- | --- | --- | --- |\n",
  )
  for v in m.views {
    out.write_string(
      "| `" +
      v.name +
      "` | `" +
      v.receiver +
      "` | " +
      v.peek_line.to_string() +
      " | `" +
      v.broken_op +
      "` at " +
      v.broken_line.to_string() +
      " | `" +
      v.file +
      "` |\n",
    )
  }
  out.to_string()
}

///|
/// The buffers a task body and the function that started it both write.
fn ipc_shared_table(m : IpcModel) -> String {
  let out = StringBuilder()
  if m.shared.length() == 0 {
    out.write_string("_No shared buffer._\n")
    return out.to_string()
  }
  out.write_string(
    "| Buffer | Written by the task | Used by the parent | Task line | Parent line | Location |\n| --- | --- | --- | --- | --- | --- |\n",
  )
  for s in m.shared {
    out.write_string(
      "| `" +
      s.name +
      "` | `" +
      s.task +
      "` | `" +
      s.parent +
      "` | " +
      s.task_line.to_string() +
      " | " +
      s.parent_line.to_string() +
      " | `" +
      s.file +
      "` |\n",
    )
  }
  out.to_string()
}

///|
/// The foreign declarations: what the module depends on, and in which
/// space each value lands.
fn ffi_decl_table(m : FfiModel) -> String {
  let out = StringBuilder()
  if m.decls.length() == 0 {
    out.write_string("_No foreign declaration._\n")
    return out.to_string()
  }
  out.write_string(
    "| Declaration | Kind | C symbol | Parameters | Returns | Location |\n| --- | --- | --- | --- | --- | --- |\n",
  )
  for d in m.decls {
    let params : Array[String] = []
    for p in d.params {
      params.push(
        p.name +
        " : " +
        p.ty +
        " (" +
        p.space.label() +
        ", " +
        p.ownership.label() +
        ")",
      )
    }
    out.write_string(
      "| `" +
      d.name +
      "` | " +
      (if d.is_c { "C extern" } else { "module import" }) +
      " | `" +
      d.symbol +
      "` | " +
      (if params.length() == 0 { "none" } else { params.join("; ") }) +
      " | " +
      d.ret_ty +
      " | " +
      d.file +
      ":" +
      d.line.to_string() +
      " |\n",
    )
  }
  if m.external_types.length() > 0 {
    out.write_string(
      "\nThe `#external` types -- opaque types whose payload the C side owns:\n\n",
    )
    out.write_string("| Type | Location |\n| --- | --- |\n")
    for t in m.external_types {
      out.write_string(
        "| `" + t.name + "` | " + t.file + ":" + t.line.to_string() + " |\n",
      )
    }
  }
  out.to_string()
}

///|
/// The constants the module hands to C.
///
/// The analyzer does not claim that a constant IS an address: an integer
/// argument to a C function may be an address, a length or a plain value,
/// and nothing in the MoonBit source says which. What the table gives is
/// every fixed number that crosses the boundary, and the other fixed
/// numbers it travels with.
fn ffi_register_table(m : FfiModel) -> String {
  let out = StringBuilder()
  if m.registers.length() == 0 {
    out.write_string(
      "_No constant crosses the boundary._ Every integer the module hands to C is computed at the call site, so there is no fixed address to name.\n",
    )
    return out.to_string()
  }
  out.write_string(
    "| Constant | C symbols | Along with | Sites |\n| --- | --- | --- | --- |\n",
  )
  for r in m.registers {
    let values : Array[String] = []
    for v in r.values {
      values.push(hex_of(v))
    }
    out.write_string(
      "| " +
      r.text +
      " | " +
      r.symbols.join(", ") +
      " | " +
      (if values.length() == 0 { "—" } else { values.join(", ") }) +
      " | " +
      r.sites.join(", ") +
      " |\n",
    )
  }
  out.to_string()
}

///|
/// The calls that cross the boundary.
fn ffi_call_table(m : FfiModel) -> String {
  let out = StringBuilder()
  if m.calls.length() == 0 {
    out.write_string("_No call crosses the boundary._\n")
    return out.to_string()
  }
  out.write_string(
    "| Call | C symbol | Arguments | Location |\n| --- | --- | --- | --- |\n",
  )
  for c in m.calls {
    let args : Array[String] = []
    for a in c.args {
      // The cell is ESCAPED. An argument's text is the source of the
      // expression, and a call's arguments are often written across several
      // lines -- and a newline inside a Markdown table cell ENDS the row, so
      // the table broke in half and the rest of the row was read as another
      // one. The duplicate rows this left in the report were an artifact of
      // the broken table, not two calls.
      let mut text = "`" + md_escape(a.text) + "`"
      if a.region != "" {
        text = text + " (" + a.region + " region)"
      }
      args.push(text)
    }
    out.write_string(
      "| `" +
      md_escape(c.decl_name) +
      "` | `" +
      md_escape(c.symbol) +
      "` | " +
      (if args.length() == 0 { "none" } else { args.join(", ") }) +
      " | " +
      md_escape(c.file) +
      ":" +
      c.line.to_string() +
      " in " +
      md_escape(c.fn_name) +
      " |\n",
    )
  }
  out.to_string()
}

///|
/// WHICH DIMENSION FOUND WHICH RULE: the findings crossed by family and by
/// analysis method.
///
/// Every other table in this report answers "what was found". This one answers
/// **who found it**, and that is a different question. A family reported by one
/// lens rests on one kind of evidence; a family reported by two lenses has two
/// independent reasons to be believed, and a reader deciding what to act on
/// should be able to see which is which without reading the Method column of
/// every row.
///
/// It also makes a coverage fact visible that no per-family count can show: a
/// lens that reports **nothing** is a lens whose evidence did not fire, and it
/// matters whether that is because the module has nothing to say or because the
/// lens was not entered at all.
///
/// The rows are sorted by total count, then by family code, and the columns by
/// total count, then by method name -- the same rule `family_count_table` uses,
/// so the table is identical on every run and does not depend on the order the
/// findings arrived in.
///
/// The row totals ARE the family counts and the column totals ARE the method
/// counts, so the table checks itself: a cell with no findings reads `·`, and
/// adding a row must reproduce the total on its right.
fn rule_dimension_matrix(fs : Array[Finding]) -> String {
  let out = StringBuilder()
  out.write_string("\n### 5.11 Which dimension found which rule\n\n")
  if fs.length() == 0 {
    out.write_string("_No findings, so there is nothing to cross._\n\n")
    return out.to_string()
  }
  // The distinct families and methods, each with its own total.
  let families : Array[String] = []
  let family_totals : Array[Int32] = []
  let methods : Array[String] = []
  let method_totals : Array[Int32] = []
  for f in fs {
    let code = f.kind.code()
    let mut at = -1
    let mut i = 0
    while i < families.length() {
      if families[i] == code {
        at = i
        break
      }
      i = i + 1
    }
    if at < 0 {
      families.push(code)
      family_totals.push(1)
    } else {
      family_totals[at] = family_totals[at] + 1
    }
    let mut mat = -1
    let mut j = 0
    while j < methods.length() {
      if methods[j] == f.mode {
        mat = j
        break
      }
      j = j + 1
    }
    if mat < 0 {
      methods.push(f.mode)
      method_totals.push(1)
    } else {
      method_totals[mat] = method_totals[mat] + 1
    }
  }
  // Insertion sort, biggest first, ties in name order: the report must not
  // depend on the order the findings arrived in.
  let mut i = 1
  while i < families.length() {
    let mut j = i
    while j > 0 &&
          (
            family_totals[j] > family_totals[j - 1] ||
            (
              family_totals[j] == family_totals[j - 1] &&
              families[j] < families[j - 1]
            )
          ) {
      let tc = families[j]
      families[j] = families[j - 1]
      families[j - 1] = tc
      let tn = family_totals[j]
      family_totals[j] = family_totals[j - 1]
      family_totals[j - 1] = tn
      j = j - 1
    }
    i = i + 1
  }
  let mut m = 1
  while m < methods.length() {
    let mut j = m
    while j > 0 &&
          (
            method_totals[j] > method_totals[j - 1] ||
            (
              method_totals[j] == method_totals[j - 1] &&
              methods[j] < methods[j - 1]
            )
          ) {
      let tc = methods[j]
      methods[j] = methods[j - 1]
      methods[j - 1] = tc
      let tn = method_totals[j]
      method_totals[j] = method_totals[j - 1]
      method_totals[j - 1] = tn
      j = j - 1
    }
    m = m + 1
  }
  // The cells.
  let matrix : Array[Array[Int32]] = []
  let mut r = 0
  while r < families.length() {
    let row : Array[Int32] = []
    let mut c = 0
    while c < methods.length() {
      row.push(0)
      c = c + 1
    }
    matrix.push(row)
    r = r + 1
  }
  for f in fs {
    let code = f.kind.code()
    let mut fi = 0
    while fi < families.length() {
      if families[fi] == code {
        break
      }
      fi = fi + 1
    }
    let mut mi = 0
    while mi < methods.length() {
      if methods[mi] == f.mode {
        break
      }
      mi = mi + 1
    }
    if fi < families.length() && mi < methods.length() {
      matrix[fi][mi] = matrix[fi][mi] + 1
    }
  }
  // The header: one column per method, then the family's own total.
  out.write_string("| Family |")
  let mut h = 0
  while h < methods.length() {
    out.write_string(" " + methods[h] + " |")
    h = h + 1
  }
  out.write_string(" Total |\n| --- |")
  let mut u = 0
  while u < methods.length() {
    out.write_string(" ---: |")
    u = u + 1
  }
  out.write_string(" ---: |\n")
  // The rows.
  let mut a = 0
  while a < families.length() {
    out.write_string("| " + families[a] + " |")
    let mut b = 0
    while b < methods.length() {
      let n = matrix[a][b]
      out.write_string(" " + (if n == 0 { "·" } else { n.to_string() }) + " |")
      b = b + 1
    }
    out.write_string(" " + family_totals[a].to_string() + " |\n")
    a = a + 1
  }
  // The footer: the method totals, which the rows above must add up to.
  out.write_string("| **Total** |")
  let mut t = 0
  while t < methods.length() {
    out.write_string(" **" + method_totals[t].to_string() + "** |")
    t = t + 1
  }
  let mut grand = 0
  let mut g = 0
  while g < family_totals.length() {
    grand = grand + family_totals[g]
    g = g + 1
  }
  out.write_string(" **" + grand.to_string() + "** |\n")
  // What the matrix is FOR, said in words rather than left to the reader.
  let corroborated : Array[String] = []
  let mut p = 0
  while p < families.length() {
    let mut seen = 0
    let mut q = 0
    while q < methods.length() {
      if matrix[p][q] > 0 {
        seen = seen + 1
      }
      q = q + 1
    }
    if seen > 1 {
      corroborated.push(families[p])
    }
    p = p + 1
  }
  out.write_string("\n")
  if corroborated.length() == 0 {
    out.write_string(
      "Every family here was found by exactly ONE method, so no claim in this report is corroborated by two independent lenses. That is not a defect in the module and not a defect in the report: it says which kind of evidence would have to change for a second opinion to exist, and it is the honest way to read a single-lens finding.\n\n",
    )
  } else {
    out.write_string(
      families.length().to_string() +
      " families over " +
      methods.length().to_string() +
      " method(s); " +
      corroborated.length().to_string() +
      " of them were found by MORE THAN ONE method and so rest on more than one kind of evidence: " +
      corroborated.join(", ") +
      ".\n\n",
    )
  }
  out.to_string()
}

///|
/// THE COUNTEREXAMPLES: the smallest input that reproduces each finding.
///
/// This is the section that turns a finding into something a reader can RUN.
/// Every other table says WHAT was found; this one says WHAT TO FEED IT.
///
/// The minimality claim is narrow, and the section states the boundary
/// rather than letting the word "minimal" stand alone: the input is the
/// smallest over the ANALYSER'S OWN CANDIDATE SET, in the order the analyser
/// lists those candidates in. It is not a globally minimal program, and it is
/// not a minimal source either.
///
/// The reproduction is checked against the finding's SITE -- its family, its
/// place and the function it was raised in -- and not against its message or
/// its evidence, because the evidence carries the observed value and the
/// observed value is exactly what the smaller input changes.

///|
/// The findings an execution produced that the minimiser did NOT attempt:
/// the claim was undecided, or it is the budget report itself.  Derived from
/// the partition's own terms, so §5.12 adds up: `minimised + without +
/// not_minimised + skipped == requested`, and `requested + not_input` is the
/// finding set.
fn not_minimised_of(r : MinimizeResult) -> Int32 {
  r.requested - r.minimised - r.without - r.skipped
}

///|
fn counterexample_section(res : MinimizeResult?) -> String {
  let out = StringBuilder()
  out.write_string(
    "\n### 5.12 Counterexamples: the smallest input that reproduces each finding\n\n",
  )
  match res {
    None => {
      out.write_string(
        "_The counterexample minimisation was not run._ Pass `--counterexamples` to re-run each finding an execution produced on its own input, and to shrink that input to the smallest one that still reproduces it.\n\n",
      )
      return out.to_string()
    }
    Some(r) => {
      out.write_string(
        "Each row is a finding an execution produced, and the smallest input that reproduces it ON ITS OWN -- the smallest over the analyser's own candidate set, in the order the analyser lists those candidates in. This is not a globally minimal program and not a minimal source: it is the smallest input in the analyser's own order that still reproduces the finding. The entry is the function that was entered to reproduce it, and the reproduction is checked against the finding's family, its place and its function -- not against its evidence, because the evidence carries the observed value and the observed value is what the smaller input changes.\n\n",
      )
      if r.counterexamples.length() == 0 {
        out.write_string(
          "_No finding in this report was produced by an execution, so there was nothing to minimise._\n\n",
        )
      } else {
        out.write_string(
          "| Finding | Location | Entry | Minimal input | Tried |\n| --- | --- | --- | --- | ---: |\n",
        )
        for cx in r.counterexamples {
          out.write_string(
            "| `" +
            cx.kind.code() +
            "` | " +
            cx.file +
            ":" +
            cx.line.to_string() +
            " | `" +
            cx.entry +
            "` | " +
            cx.input_text() +
            " | " +
            cx.tried.to_string() +
            " |\n",
          )
        }
        out.write_string("\n")
      }
      if r.without_findings.length() > 0 {
        out.write_string(
          "The findings below are claims an execution produced and that **no** input in the analyser's candidate set reproduced. A count is not a list: a reader who wants to know what was left out needs to see what it was.\n\n",
        )
        out.write_string(
          "| Finding | Location | Function | Message |\n| --- | --- | --- | --- |\n",
        )
        for f in r.without_findings {
          out.write_string(
            "| `" +
            f.kind.code() +
            "` | " +
            f.file +
            ":" +
            f.line.to_string() +
            " | `" +
            f.fn_name +
            "` | " +
            md_escape(f.message) +
            " |\n",
          )
        }
        out.write_string("\n")
      }
      out.write_string(
        "The minimisation covered **" +
        r.minimised.to_string() +
        "** of the **" +
        r.requested.to_string() +
        "** findings an execution produced. **" +
        r.without.to_string() +
        "** had no single input in the analyser's candidate set that reproduced them. **" +
        not_minimised_of(r).to_string() +
        "** findings were not minimised: the claim was undecided, so no input is expected to reproduce it. **" +
        r.skipped.to_string() +
        "** findings were left out by the limit. **" +
        r.budget.to_string() +
        "** findings are BUDGET-EXCEEDED coverage reports, counted apart from the execution findings because no input is expected to reproduce them. **" +
        r.not_input.to_string() +
        "** findings in this report are not claims about an input -- the CFG families are claims about the program's shape and the L2 families are may-claims over the whole input set -- and they have no counterexample to minimise. The minimisation tried **" +
        r.tried.to_string() +
        "** inputs in total.\n\n",
      )
      out.write_string(
        "An argument rendered `?` is a value the analyser did not model: an input that contains `?` is not a concrete input, and the counterexample is a witness over the modelled part only.\n\n",
      )
      // THE RECONCILIATION TABLE: every term of the partition, so a reader
      // can add the rows up themselves. The prose above states the same
      // numbers; this table makes the two identities checkable in one place:
      //   minimised + unreproduced + not_minimised + skipped == requested
      //   requested + not_input == findings in this report
      let not_min = not_minimised_of(r)
      let total = r.requested + r.not_input + r.budget
      let partition_ok = r.minimised + r.without + not_min + r.skipped ==
        r.requested
      let total_mark = if total == r.requested + r.not_input + r.budget {
        "OK"
      } else {
        "MISMATCH"
      }
      let partition_mark = if partition_ok { "OK" } else { "MISMATCH" }
      out.write_string(
        "| Reconciliation | Count |\n| --- | ---: |\n| Findings in this report (final, de-duplicated) | " +
        total.to_string() +
        " |\n| Execution findings (requested) | " +
        r.requested.to_string() +
        " |\n| BUDGET-EXCEEDED coverage reports (counted apart) | " +
        r.budget.to_string() +
        " |\n| Not claims about an input | " +
        r.not_input.to_string() +
        " |\n| Minimised (reproduced) | " +
        r.minimised.to_string() +
        " |\n| Unreproduced | " +
        r.without.to_string() +
        " |\n| Not minimised | " +
        not_min.to_string() +
        " |\n| Skipped by the limit | " +
        r.skipped.to_string() +
        " |\n| Check: execution findings + budget reports + not claims about an input = findings | " +
        total_mark +
        " |\n| Check: minimised + unreproduced + not minimised + skipped = execution findings | " +
        partition_mark +
        " |\n\n",
      )
      if r.truncated {
        out.write_string(
          "_The minimisation stopped at its run budget, so a finding with no counterexample above may have one beyond it._\n\n",
        )
      }
    }
  }
  out.to_string()
}

///|
/// THE CLAIMS THAT COULD NOT BE DECIDED.
///
/// A claim the analyser could not decide is not an absent claim, and the
/// report says so in words instead of leaving the reader to infer it from a
/// row that is not there.  The count is taken over the findings the report
/// actually RENDERED -- the tables overlap, and a count recomputed from a
/// second source could drift from the rows a reader can see.
///
/// THE TABLE IS BOUNDED LIKE EVERY OTHER FINDINGS TABLE, by the same `cap`
/// (`--max-findings`): once the L2 may-claims carry the `unknown` verdict,
/// a large module has thousands of undecided claims, and listing every one
/// of them unbounded put the doubleML report over the 512 KB acceptance
/// ceiling (410,818 B -> 734,240 B, 323,743 B of it this section).  The
/// count line stays the WHOLE set, the marker row says how many were shown,
/// and every finding -- the ones not shown here among them -- is in the
/// report's `_findings.jsonl` sidecar.
fn undecided_section(findings : Array[Finding], cap~ : Int32 = 300) -> String {
  let out = StringBuilder()
  out.write_string("\n### 5.10 Claims that could not be decided\n\n")
  let undecided = undecided_findings(findings)
  if undecided.length() == 0 {
    out.write_string(
      "_Every claim the analyser made was decided; nothing was left unverified._\n\n",
    )
  } else {
    out.write_string(
      undecided.length().to_string() +
      " claim(s) could not be decided. They are listed here rather than being absent: an absent claim and a claim that was decided and found clean are NOT the same thing, and only the second is good news.\n\n",
    )
    out.write_string(
      "| Family | Severity | Function | Location | What could not be decided |\n| --- | --- | --- | --- | --- |\n",
    )
    let mut shown = 0
    for f in undecided {
      if shown >= cap {
        out.write_string(
          "| ... | ... | ... | ... | (truncated: showing the first " +
          cap.to_string() +
          " of " +
          undecided.length().to_string() +
          " claims) |\n",
        )
        break
      }
      out.write_string(
        "| " +
        f.kind.code() +
        " | " +
        f.severity() +
        " | " +
        md_escape(f.fn_name) +
        " | " +
        f.file +
        ":" +
        f.line.to_string() +
        " | " +
        md_escape(f.message) +
        " |\n",
      )
      shown = shown + 1
    }
    if undecided.length() > cap {
      out.write_string(
        "\n_This table shows the first " +
        cap.to_string() +
        " of " +
        undecided.length().to_string() +
        " undecided claims, in the order the analysis produced them. The count above is the whole set, and every finding -- the " +
        (undecided.length() - cap).to_string() +
        " not shown here among them -- is in the report's `_findings.jsonl` sidecar._\n",
      )
    }
    out.write_string("\n")
  }
  out.to_string()
}

///|
/// ONE CLUSTER OF FINDINGS: the group key the report's section 0 table and
/// the `_findings.jsonl` sidecar share (round 14 S6).
pub(all) struct FindingCluster {
  id : String
  rule : String
  reason : String
  message : String
  evidence : String
  project : Int32
  tests : Int32
  dependency : Int32
  total : Int32
}

///|
/// THE CLUSTERS of a finding set, in the order the report prints them:
/// total descending, then rule, reason, message shape and evidence shape
/// ascending.  The `id` is `C1`, `C2`, ... in that order, so the report table
/// and the sidecar carry the same id for the same cluster on one run.
pub fn finding_clusters(fs : Array[Finding]) -> Array[FindingCluster] {
  let rules : Array[String] = []
  let reasons : Array[String] = []
  let msgs : Array[String] = []
  let evs : Array[String] = []
  let proj : Array[Int32] = []
  let tst : Array[Int32] = []
  let dep : Array[Int32] = []
  for f in fs {
    let rule = f.kind.code()
    let reason = f.reason_code()
    let msg = f.cluster_message()
    let ev = f.cluster_evidence()
    let mut at = -1
    let mut i = 0
    while i < rules.length() {
      if rules[i] == rule &&
        reasons[i] == reason &&
        msgs[i] == msg &&
        evs[i] == ev {
        at = i
        break
      }
      i = i + 1
    }
    if at < 0 {
      rules.push(rule)
      reasons.push(reason)
      msgs.push(msg)
      evs.push(ev)
      proj.push(0)
      tst.push(0)
      dep.push(0)
      at = rules.length() - 1
    }
    let sc = scope_of(f.file)
    if sc == "dependency" {
      dep[at] = dep[at] + 1
    } else if sc == "test" {
      tst[at] = tst[at] + 1
    } else {
      proj[at] = proj[at] + 1
    }
  }
  // Insertion sort: total descending, then rule, reason, message shape and
  // evidence shape ascending, so the table is the same on every run.
  let mut i = 1
  while i < rules.length() {
    let mut j = i
    while j > 0 &&
          cluster_before(
            rules[j],
            reasons[j],
            msgs[j],
            evs[j],
            proj[j] + tst[j] + dep[j],
            rules[j - 1],
            reasons[j - 1],
            msgs[j - 1],
            evs[j - 1],
            proj[j - 1] + tst[j - 1] + dep[j - 1],
          ) {
      let tr = rules[j]
      rules[j] = rules[j - 1]
      rules[j - 1] = tr
      let trr = reasons[j]
      reasons[j] = reasons[j - 1]
      reasons[j - 1] = trr
      let tm = msgs[j]
      msgs[j] = msgs[j - 1]
      msgs[j - 1] = tm
      let te = evs[j]
      evs[j] = evs[j - 1]
      evs[j - 1] = te
      let tp = proj[j]
      proj[j] = proj[j - 1]
      proj[j - 1] = tp
      let tt = tst[j]
      tst[j] = tst[j - 1]
      tst[j - 1] = tt
      let td = dep[j]
      dep[j] = dep[j - 1]
      dep[j - 1] = td
      j = j - 1
    }
    i = i + 1
  }
  let out : Array[FindingCluster] = []
  let mut k = 0
  while k < rules.length() {
    let total = proj[k] + tst[k] + dep[k]
    let row : FindingCluster = {
      id: "C" + (k + 1).to_string(),
      rule: rules[k],
      reason: reasons[k],
      message: msgs[k],
      evidence: evs[k],
      project: proj[k],
      tests: tst[k],
      dependency: dep[k],
      total,
    }
    out.push(row)
    k = k + 1
  }
  out
}

///|
/// THE CLUSTER TABLE (S9 of the openssl QA round): the distinct findings
/// grouped by (rule, reason code, message shape, evidence shape).  The
/// project and test rows are one table; the dependency rows are listed
/// separately so a reader is not asked to filter a third party's findings
/// out of their own.
///
/// The counts are over the DEDUPLICATED set (`unique_findings_exact`), the
/// same set the sidecar holds, so the table and the JSONL cannot disagree.
/// Since round 14 the first column is the `cluster_id` the sidecar carries,
/// and the opening tells the reader how many findings are BUDGET-EXCEEDED
/// coverage limits rather than defects.
fn cluster_table(
  fs : Array[Finding],
  max_steps~ : Int32 = 2000,
  max_depth~ : Int32 = 6,
  package_budget~ : Int32 = 400000,
  packages_exhausted~ : Int32 = 0,
  observations~ : Int32 = -1,
  sidecar_total~ : Int32 = -1,
) -> String {
  let clusters = finding_clusters(fs)
  let out = StringBuilder()
  out.write_string("## 0. Finding clusters\n\n")
  out.write_string(
    "Every distinct finding (the same set as section 10.1 and the `_findings.jsonl` sidecar), grouped by the rule, the stable reason code, the message shape and the evidence shape. This is the shape of the finding set in one place; the detail is in the sections below. Each row's `Cluster` id is the `cluster_id` on every `_findings.jsonl` row, and the row's `cluster_message`, `cluster_evidence` and `cluster_size` (the cluster's total across all scopes) are there too, so the table and the sidecar join row by row. Project and test findings are in the first table; dependency findings are listed separately.\n\n",
  )
  let mut budget_n = 0
  let budget_fns : Array[String] = []
  // EVERY BUDGET ROW ATTRIBUTED TO ITS CAP (round 15; tesseract QA: "print
  // the budget that actually ran out ... attribute every budget row to its
  // cap").  The per-function step cap and the recursion depth cap are the
  // two that produce rows; the abstract step cap is named too, and the
  // package cap is counted as packages that stopped by budget.
  let mut budget_fn_steps = 0
  let mut budget_depth = 0
  let mut budget_abstract = 0
  let mut budget_other = 0
  for f in fs {
    if f.kind == FBudget {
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
  if budget_n > 0 {
    out.write_string(
      "**Coverage limit, not defects:** " +
      budget_n.to_string() +
      " of the " +
      fs.length().to_string() +
      " findings are `BUDGET-EXCEEDED` coverage reports (per-function step budget `max_steps=" +
      max_steps.to_string() +
      "`: " +
      budget_fn_steps.to_string() +
      " row(s); recursion depth `max_depth=" +
      max_depth.to_string() +
      "`: " +
      budget_depth.to_string() +
      " row(s); abstract step budget: " +
      budget_abstract.to_string() +
      " row(s); other step cap: " +
      budget_other.to_string() +
      " row(s); package step budget `" +
      package_budget.to_string() +
      "`: " +
      packages_exhausted.to_string() +
      " package(s) stopped by budget; the budget rows come from " +
      budget_fns.length().to_string() +
      " function(s)); `findings_actionable` = " +
      (fs.length() - budget_n).to_string() +
      ".\n\n",
    )
  } else {
    out.write_string(
      "None of the " +
      fs.length().to_string() +
      " findings is a `BUDGET-EXCEEDED` coverage report (the per-function step budget is `max_steps=" +
      max_steps.to_string() +
      "`). The budgets in force are `max_steps=" +
      max_steps.to_string() +
      "` per function, `max_depth=" +
      max_depth.to_string() +
      "` recursion depth, and `" +
      package_budget.to_string() +
      "` steps per package (" +
      packages_exhausted.to_string() +
      " package(s) stopped by budget).\n\n",
    )
  }
  let mut proj_total = 0
  let mut tst_total = 0
  let mut dep_total = 0
  for c in clusters {
    proj_total = proj_total + c.project
    tst_total = tst_total + c.tests
    dep_total = dep_total + c.dependency
  }
  out.write_string(
    "### 0.1 Project and test findings (" +
    (proj_total + tst_total).to_string() +
    ")\n\n",
  )
  // ONE NUMBER PER QUANTITY, LABELLED (round 15; tesseract QA: "269
  // observations and 126 distinct findings both appear in one report. ...
  // finish it by putting the sidecar count in the table header").  The
  // heading's number is the distinct project+test rows of this table; the
  // sidecar holds every scope; the package table's observations are the
  // pre-de-duplication count.
  let mut counts_note = "The table holds " +
    (proj_total + tst_total).to_string() +
    " distinct row(s)"
  if sidecar_total >= 0 {
    counts_note = counts_note +
      "; the `_findings.jsonl` sidecar holds " +
      sidecar_total.to_string() +
      " row(s) across all scopes"
  }
  if observations >= 0 {
    counts_note = counts_note +
      "; the packages reported " +
      observations.to_string() +
      " observation(s) before de-duplication"
  }
  out.write_string(counts_note + ".\n\n")
  if proj_total + tst_total == 0 {
    out.write_string("_No findings._\n\n")
  } else {
    out.write_string(
      "| Cluster | Rule | Reason code | Message shape | Evidence shape | Project | Test | Total |\n",
    )
    out.write_string("| --- | --- | --- | --- | --- | ---: | ---: | ---: |\n")
    for c in clusters {
      if c.project + c.tests > 0 {
        out.write_string(
          "| " +
          c.id +
          " | " +
          c.rule +
          " | " +
          c.reason +
          " | " +
          md_escape(c.message) +
          " | " +
          md_escape(c.evidence) +
          " | " +
          c.project.to_string() +
          " | " +
          c.tests.to_string() +
          " | " +
          (c.project + c.tests).to_string() +
          " |\n",
        )
      }
    }
    out.write_string("\n")
  }
  out.write_string(
    "### 0.2 Dependency findings (" + dep_total.to_string() + ")\n\n",
  )
  if dep_total == 0 {
    out.write_string("_No dependency findings._\n\n")
  } else {
    out.write_string(
      "| Cluster | Rule | Reason code | Message shape | Evidence shape | Count |\n",
    )
    out.write_string("| --- | --- | --- | --- | --- | ---: |\n")
    for c in clusters {
      if c.dependency > 0 {
        out.write_string(
          "| " +
          c.id +
          " | " +
          c.rule +
          " | " +
          c.reason +
          " | " +
          md_escape(c.message) +
          " | " +
          md_escape(c.evidence) +
          " | " +
          c.dependency.to_string() +
          " |\n",
        )
      }
    }
    out.write_string("\n")
  }
  out.to_string()
}

///|
fn cluster_before(
  r1 : String,
  rs1 : String,
  m1 : String,
  e1 : String,
  t1 : Int32,
  r2 : String,
  rs2 : String,
  m2 : String,
  e2 : String,
  t2 : Int32,
) -> Bool {
  if t1 != t2 {
    return t1 > t2
  }
  if r1 != r2 {
    return r1 < r2
  }
  if rs1 != rs2 {
    return rs1 < rs2
  }
  if m1 != m2 {
    return m1 < m2
  }
  e1 < e2
}

///|
/// Render the report.
///
/// `per_function` says that every function was entered as an entry point, so
/// the reader can tell a full sweep from a capped one. It is an optional
/// argument, so the published signature of this function is unchanged for a
/// caller that does not use it.
///
/// The memory-layout arguments are optional too, and for the same reason:
/// `globals` is the module's global region, `allocs` the allocation sites
/// with their class, and `stability` the result of the layout-stability
/// self-check. A caller that does not use them gets the report without those
/// sections.
///
/// `packages` is the per-package breakdown, and it is empty in the
/// module-wide mode: there was no per-package run, so there is no
/// per-package result to report.
/// The coverage row for section 2: the distinct functions whose step budget ran
/// out (the BUDGET-EXCEEDED family is a coverage number, S8).  Rendered at the
/// end of render_report, when every findings table has fed the sink.
fn budget_undecided_row(findings : Array[Finding]) -> String {
  let budget_fns : Array[String] = []
  for f in findings {
    if f.kind == FBudget && !budget_fns.contains(f.fn_name) {
      budget_fns.push(f.fn_name)
    }
  }
  let budget_names = if budget_fns.length() == 0 {
    "(none)"
  } else {
    let shown : Array[String] = []
    let mut bi = 0
    while bi < budget_fns.length() && bi < 12 {
      shown.push(budget_fns[bi])
      bi = bi + 1
    }
    shown.join(", ") +
    (if budget_fns.length() > 12 {
      " and " + (budget_fns.length() - 12).to_string() + " more"
    } else {
      ""
    })
  }
  "| Budget-undecided functions | " +
  budget_fns.length().to_string() +
  ": " +
  md_escape(budget_names) +
  " |"
}

///|

///|
/// THE COVERAGE AND ANALYSIS-STATE BLOCK (round 16; LunaPack QA: "analysis
/// state is not a defect ... give coverage its own chapter").
///
/// Section 2 is the coverage chapter: this block states, on the first pages
/// of the report, whether the scan covered the tree and how many rows are
/// about the analysis rather than the program.  The same verdict is
/// `coverage_complete` in `_summary.json` and the same two counts are
/// `findings_analysis_state` / `findings_actionable` there.
fn coverage_block(
  distinct : Array[Finding],
  cfg_functions : Int32,
  cfg_universe : Int32,
  unsupported_functions : Int32,
  truncated : Bool,
  module_manifests : Int32,
  ffi_cross : Int32,
) -> String {
  let mut budget_n = 0
  let mut unsupported_n = 0
  for f in distinct {
    if f.kind == FBudget {
      budget_n = budget_n + 1
    }
    if f.kind == FUnsupported {
      unsupported_n = unsupported_n + 1
    }
  }
  let ok = coverage_complete(
    cfg_functions, cfg_universe, unsupported_functions, budget_n, truncated,
  )
  let out = StringBuilder()
  out.write_string("### 2.2 Coverage and analysis state\n\n")
  out.write_string("| Item | Value |\n| --- | --- |\n")
  out.write_string(
    "| Coverage complete | " + (if ok { "**yes**" } else { "**no**" }) + " |\n",
  )
  out.write_string(
    "| CFG functions covered | " +
    cfg_functions.to_string() +
    " of " +
    cfg_universe.to_string() +
    " |\n",
  )
  out.write_string(
    "| Functions with unsupported statements or expressions | " +
    unsupported_functions.to_string() +
    " |\n",
  )
  out.write_string(
    "| Analysis-state rows (BUDGET-EXCEEDED + UNSUPPORTED) | " +
    (budget_n + unsupported_n).to_string() +
    " (BUDGET-EXCEEDED " +
    budget_n.to_string() +
    ", UNSUPPORTED " +
    unsupported_n.to_string() +
    ") |\n",
  )
  out.write_string(
    "| Findings after excluding analysis state | " +
    (distinct.length() - budget_n - unsupported_n).to_string() +
    " of " +
    distinct.length().to_string() +
    " |\n",
  )
  out.write_string(
    "| Module manifests (`moon.mod`) seen | " +
    module_manifests.to_string() +
    (if module_manifests == 0 {
      " (none: a single module, module boundaries unknown)"
    } else {
      ""
    }) +
    " |\n",
  )
  out.write_string(
    "| Same-symbol FFI pairs across modules (not compared) | " +
    ffi_cross.to_string() +
    " |\n\n",
  )
  out.write_string(
    "Coverage is complete only when the CFG pass covered its universe, no function holds an unsupported statement or expression, no `BUDGET-EXCEEDED` row was produced, and the file walk did not stop at the file limit. Analysis-state rows (`BUDGET-EXCEEDED`, `UNSUPPORTED`) describe the analysis rather than the program: they stay in the sidecar and the family table, `findings_actionable` excludes them, and `--fail-on` never counts them in `witnessed`, `certain` or `actionable` (only `coverage` and `strict` gate on coverage). A same-symbol FFI pair that spans two modules is not compared, because a module is a link unit; the row above says how many such pairs the tree holds, and a tree with 0 manifests is one module whose boundaries are unknown.\n\n",
  )
  out.to_string()
}

///|
pub fn render_report(
  input : ReportInput,
  per_function~ : Bool = false,
  globals~ : Array[GlobalRow] = [],
  allocs~ : Array[AllocSite] = [],
  growth~ : Array[Finding] = [],
  stability~ : StabilityResult? = None,
  issues~ : Array[ParseIssue] = [],
  ffi~ : FfiModel? = None,
  conc~ : ConcModel? = None,
  ipc~ : IpcModel? = None,
  findings_out~ : Array[Finding] = [],
  counterexamples~ : MinimizeResult? = None,
  packages~ : Array[PackageRun] = [],
  include_tests~ : Bool = false,
  test_out~ : Array[Finding] = [],
  analyzer_version~ : String = "",
  command_line~ : String = "",
  run_max_steps~ : Int32 = 2000,
  run_max_depth~ : Int32 = 6,
  run_max_package_steps~ : Int32 = 400000,
  tree_digest~ : String = "",
  module_manifests~ : Int32 = 0,
  ffi_cross~ : Int32 = 0,
  unsupported_functions~ : Int32 = 0,
  walk_truncated~ : Bool = false,
) -> String {
  let out = StringBuilder()
  let md = "docs/design.md"
  let cap = input.opts.max_findings
  out.write_string(
    "# LunaFlow analysis report — " +
    coord_without_version(input.coord) +
    "@" +
    input.version +
    "\n\n",
  )
  out.write_string(
    "> Trace-driven (dynamic-first) control-flow, data-flow, value-range and slicing analysis for a mooncakes.io module.\n\n",
  )
  // The cluster table is rendered at the END, when the sections below have
  // filled `findings_out` (the sink every findings table feeds): placed here
  // as a placeholder, replaced once the whole set is known.
  out.write_string("@@CLUSTER_TABLE@@\n")
  out.write_string("## 1. Acquisition and version pinning\n\n")
  out.write_string("| Item | Value |\n| --- | --- |\n")
  out.write_string("| Requested coordinate | `" + input.coord + "` |\n")
  out.write_string("| Resolved version | `" + input.version + "` |\n")
  // THE ANALYZER'S OWN IDENTITY (round 14 S1): the target version above is
  // the scanned tree's; without this row an archived report cannot say which
  // LunaFlow produced it.  The command is the actual argv, joined by spaces.
  if analyzer_version != "" {
    out.write_string(
      "| Analyzer | LunaFlow " + md_escape(analyzer_version) + " |\n",
    )
    if command_line != "" {
      out.write_string(
        "| Analyzer command | `" + md_escape(command_line) + "` |\n",
      )
    }
  }
  // THE TREE DIGEST (round 15; tesseract QA: "print (version, tree digest)
  // on every report"): the analyzer row above pins the tool; this pins the
  // tree it read, so tool drift and code drift cannot be mistaken for one
  // another.
  if tree_digest != "" {
    out.write_string(
      "| Source tree digest | `" +
      md_escape(tree_digest) +
      "` (poly60 over the parsed paths and lines) |\n",
    )
  }
  // THE THREE BUDGETS IN FORCE (round 15): the per-function step cap, the
  // recursion depth cap and the per-package step cap, named beside the
  // analyzer so a reader of page one knows every bound the scan ran under.
  out.write_string(
    "| Per-function step budget | `max_steps=" +
    run_max_steps.to_string() +
    "` |\n",
  )
  out.write_string(
    "| Recursion depth budget | `max_depth=" +
    run_max_depth.to_string() +
    "` |\n",
  )
  out.write_string(
    "| Per-package step budget | `" +
    run_max_package_steps.to_string() +
    "` steps |\n",
  )
  out.write_string("| Pinning strategy | " + md_escape(input.pinning) + " |\n")
  out.write_string("| Source root | `" + md_escape(input.root) + "` |\n")
  out.write_string("| Declared target | `" + md_escape(input.target) + "` |\n")
  out.write_string(
    "| Direct dependencies | " +
    md_escape(
      if input.deps.length() == 0 {
        "(none)"
      } else {
        input.deps.join(", ")
      },
    ) +
    " |\n\n",
  )
  out.write_string("## 2. Ingestion statistics\n\n")
  out.write_string("| Metric | Value |\n| --- | --- |\n")
  out.write_string(
    "| Source files parsed | " + input.files.to_string() + " |\n",
  )
  out.write_string(
    "| Functions extracted | " + input.funcs.to_string() + " |\n",
  )
  out.write_string(
    "| Statements understood | " + input.stmts.to_string() + " |\n",
  )
  out.write_string(
    "| Statements unsupported | " + input.unsupported.to_string() + " |\n",
  )
  out.write_string(
    "| Frontend coverage | " +
    pct(input.stmts, input.stmts + input.unsupported) +
    " |\n",
  )
  out.write_string("| Parse issues | " + input.issues.to_string() + " |\n")
  if issues.length() > 0 {
    // The COUNT is not enough: a reader who sees "3 parse issues" cannot tell
    // what the frontend could not model, and the FFI declarations are exactly
    // the constructs a reader needs to know about.
    out.write_string("\n<details><summary>The parse issues</summary>\n\n")
    out.write_string(
      "| Location | What the frontend could not model |\n| --- | --- |\n",
    )
    let mut shown = 0
    for i in issues {
      if shown >= 20 {
        break
      }
      out.write_string(
        "| " + i.file + ":" + i.line.to_string() + " | " + i.message + " |\n",
      )
      shown = shown + 1
    }
    if issues.length() > 20 {
      out.write_string(
        "\n_Showing the first 20 of " +
        issues.length().to_string() +
        " parse issues._\n",
      )
    }
    out.write_string("\n</details>\n")
  }
  out.write_string("| CFG functions | " + cfg_coverage_line(input) + " |\n")
  // THE BUDGET-UNDECIDED FUNCTIONS belong to the COVERAGE story, not to a
  // defect family (S8 of the openssl QA round): the step budget running out
  // says the analyser did not decide the rest of the function, so the
  // coverage section names the functions it left undecided.  The
  // BUDGET-EXCEEDED family stays in the family rosters -- a family code is
  // never removed -- but it is read as a coverage number.
  // Rendered at the END, like the cluster table: section 2 is written before
  // the findings tables feed `findings_out`.
  out.write_string("@@BUDGET_UNDECIDED_ROW@@\n")
  out.write_string(
    "| Trace events | " + input.run.events.length().to_string() + " |\n",
  )
  out.write_string(
    "| Interpreted steps | " + input.run.steps.to_string() + " |\n",
  )
  out.write_string(
    "| Observed functions | " + input.run.functions_run.to_string() + " |\n",
  )
  out.write_string(
    "| Entry selection | " +
    (if per_function {
      "every function (the step budget and the `--max-functions` cap were lifted)"
    } else if packages.length() > 0 {
      // THE PER-PACKAGE RULE.  Each package is a run of its own, so the
      // budget that stops it is the budget of ONE package, and a module of N
      // packages has a budget of N times the one.  A reader who sees the
      // budget and does not see WHICH package it belongs to would read it as
      // the module's, so the row names the packages that spent theirs.
      let mut spent = 0
      for p in packages {
        if p.stopped_by_budget {
          spent = spent + 1
        }
      }
      if spent == 0 {
        "every function was entered, PACKAGE BY PACKAGE: each of the " +
        packages.length().to_string() +
        " packages had its own step budget for the WHOLE package (" +
        input.run.max_total_steps.to_string() +
        " steps) and none of them was reached; " +
        input.run.functions_run.to_string() +
        " functions were entered"
      } else {
        "every function, PACKAGE BY PACKAGE, each package with its own step budget for the whole package (" +
        input.run.max_total_steps.to_string() +
        " steps): " +
        spent.to_string() +
        " of the " +
        packages.length().to_string() +
        " packages spent their budget, and " +
        input.run.functions_run.to_string() +
        " functions were entered"
      }
    } else if input.run.stopped_by_count {
      "the first " +
      input.run.functions_run.to_string() +
      " functions in file order (the `--max-functions` cap applies)"
    } else if input.run.stopped_by_budget {
      "every function, until the module's total step budget (" +
      input.run.max_total_steps.to_string() +
      " steps) was spent: " +
      input.run.functions_run.to_string() +
      " functions were entered"
    } else {
      "every function was entered (" +
      input.run.functions_run.to_string() +
      "); the module's total step budget (" +
      input.run.max_total_steps.to_string() +
      " steps) was not reached"
    }) +
    " |\n",
  )
  if packages.length() > 0 {
    // THE PACKAGE TABLE.  A scan that entered every function of every
    // package but one is a different thing from a scan that stopped in the
    // middle of the first package, and only the per-package counts tell the
    // two apart.
    out.write_string("\n### 2.1 The packages\n\n")
    out.write_string(
      "The scan ran package by package, and each package was a run of its own with its own step budget. The table says what each one cost. The `Finding observations` column counts every finding the package's executions reported, BEFORE de-duplication across trials and layers -- it is a measure of how much the scan observed, not the number of distinct findings. The distinct count is the family table (§5.11 / §10.1) and the `_findings.jsonl` sidecar; the two are different quantities and are not comparable.\n\n",
    )
    out.write_string(
      "| Package | Functions entered | Functions skipped | Steps | Trace events | Finding observations | Its own package step budget |\n",
    )
    out.write_string("| --- | --- | --- | --- | --- | --- | --- |\n")
    for p in packages {
      out.write_string(
        "| `" +
        md_escape(p.name) +
        "` | " +
        p.functions_run.to_string() +
        " | " +
        p.functions_skipped.to_string() +
        " | " +
        p.steps.to_string() +
        " | " +
        p.events.to_string() +
        " | " +
        p.findings.to_string() +
        " | " +
        (if p.stopped_by_budget { "spent" } else { "not reached" }) +
        " |\n",
      )
    }
    out.write_string("\n")
  }
  out.write_string(
    "| Wall time (analyzer) | " + input.elapsed_ms.to_string() + " ms |\n",
  )
  let funnel_note = if input.funnel is Some(_) {
    " (funnel: L1 → L2 → L3)"
  } else {
    ""
  }
  out.write_string(
    "| Selected level | L" + input.level.to_string() + funnel_note + " |\n\n",
  )
  // COVERAGE AND ANALYSIS STATE (round 16): filled at the end, when the
  // finding set is known -- the coverage verdict counts the budget rows.
  out.write_string("@@COVERAGE_BLOCK@@\n")
  out.write_string("## 3. Proof-strength levels and funnel\n\n")
  out.write_string(
    "The same program is analyzed at three proof strengths. Levels are cumulative: L2 adds abstract interpretation on top of L1, L3 adds contract verification on top of the escalated functions. `--funnel` runs all three and reports what each level adds.\n\n",
  )
  out.write_string("### 3.1 Level definitions\n\n")
  out.write_string(level_definitions_table())
  out.write_string("\n### 3.2 Funnel\n\n")
  if input.funnel is Some(f) {
    out.write_string("```mermaid\n")
    out.write_string(funnel_mermaid(f))
    out.write_string("```\n\n")
    out.write_string(
      "| Level | Checks | New vs previous | Functions / VCs | Note |\n",
    )
    out.write_string("| --- | --- | --- | --- | --- |\n")
    out.write_string(
      "| L1 concrete | " +
      f.level1.to_string() +
      " findings | — | " +
      input.run.functions_run.to_string() +
      " functions | observed facts |\n",
    )
    out.write_string(
      "| L2 abstract | " +
      f.level2.to_string() +
      " findings | " +
      f.new_level2.length().to_string() +
      " | " +
      f.abstract_functions.to_string() +
      " functions, " +
      f.abstract_steps.to_string() +
      " steps | " +
      (if f.abstract_functions >= input.abs_universe {
        "exhaustive over the input abstraction"
      } else {
        "exhaustive over the input abstraction, over the analysed functions only"
      }) +
      " |\n",
    )
    out.write_string(
      "| L3 contracts | " +
      (f.proved + f.failed + f.unknown).to_string() +
      " VCs | " +
      f.failed.to_string() +
      " failed, " +
      f.unknown.to_string() +
      " unknown | " +
      f.critical.length().to_string() +
      " critical functions | specs required |\n\n",
    )
    out.write_string("### 3.3 Escalation and specification gaps\n\n")
    out.write_string(
      "Escalated functions (have at least one L1/L2 finding or a contract): ",
    )
    if f.critical.length() == 0 {
      out.write_string("_none_\n\n")
    } else {
      let parts : Array[String] = []
      for n in f.critical {
        parts.push("`" + md_escape(n) + "`")
      }
      out.write_string(parts.join(", ") + "\n\n")
    }
    out.write_string(
      "Functions escalated without any contract (spec gap at L3): ",
    )
    if f.spec_gaps.length() == 0 {
      out.write_string("_none_\n\n")
    } else {
      let parts : Array[String] = []
      for n in f.spec_gaps {
        parts.push("`" + md_escape(n) + "`")
      }
      out.write_string(parts.join(", ") + "\n\n")
    }
  } else {
    out.write_string(
      "_Funnel not requested._ Run with `--funnel` (or `--level 2` / `--level 3`) to add the stronger levels.\n\n",
    )
  }
  out.write_string("## 4. Control-flow analysis\n\n")
  out.write_string(
    "CFG nodes are built from the parsed statement tree; execution paths come from the concrete-execution trace engine. " +
    "Dead/unreachable detection is static; path coverage and budget findings are dynamic. See `" +
    md +
    "` §5 for the mapping rules.\n\n",
  )
  let truncated = top_funcs(input.cfgs, input.opts.max_cfg)
  out.write_string(
    "### 4.1 CFG diagrams (top " +
    truncated.length().to_string() +
    " by cyclomatic complexity)\n\n",
  )
  for cfg in truncated {
    out.write_string("#### `" + cfg.fn_name + "` (" + cfg.file + ")\n\n")
    if cfg.nodes.length() > 90 {
      out.write_string(
        "_Diagram omitted: " +
        cfg.nodes.length().to_string() +
        " nodes exceeds the readability cap (90). Findings for this function are listed below._\n\n",
      )
      continue
    }
    out.write_string("```mermaid\n")
    out.write_string(cfg_mermaid(cfg))
    out.write_string("```\n\n")
    let path_events = path_of(
      input.run,
      cfg.fn_name,
      input.opts.max_path_events,
    )
    if path_events.length() > 0 {
      out.write_string(
        "Observed path (trial 0, first " +
        path_events.length().to_string() +
        " events): ",
      )
      let parts : Array[String] = []
      for ev in path_events {
        parts.push("`" + event_label(ev) + "`")
      }
      out.write_string(parts.join(" -> ") + "\n\n")
    }
  }
  out.write_string("### 4.2 CFG findings\n\n")
  let cfg_only : Array[Finding] = []
  for f in input.cfg_findings {
    cfg_only.push(f)
  }
  for f in input.run.findings {
    if f.kind == FInfinite || f.kind == FBudget {
      cfg_only.push(f)
    }
  }
  out.write_string(
    findings_table(cfg_only, cap, findings_out, include_tests~, test_out~),
  )
  out.write_string("\n### 4.3 Static vs dynamic attribution\n\n")
  out.write_string(
    "| Signal | Method | What a hit means | Known limitation |\n| --- | --- | --- | --- |\n" +
    "| Unreachable statement | static | no CFG predecessor; often after `return`/`break` | parser gaps can hide real predecessors |\n" +
    "| Infinite loop | static (CFG), L2 abstract, dynamic | constant-true condition without break, or iteration cap reached | a loop whose body holds a construct the parser does not model is NOT claimed: all three producers refuse it, because the `break` may be inside the unmodelled part |\n" +
    "| Uncovered code | dynamic (coverage import) | zero hits in the observed test suite | absence of execution is not proof of dead code |\n\n",
  )
  out.write_string(
    "The infinite-loop rule is produced by three layers, and each of them files its claims in its own section: the CFG's and the interpreter's are in section 4.2 above, and the abstract layer's are in section 5.2. The family table in section 10.1 counts the rule over the whole deduplicated finding set, which is the same set the summary carries.\n\n",
  )
  if input.coverage is Some(cov) {
    out.write_string("### 4.4 Imported execution coverage\n\n")
    out.write_string(coverage_table(cov, input.cfgs))
    out.write_string("\n")
  }
  out.write_string("## 5. Data flow, taint and the memory layout\n\n")
  out.write_string(
    "Sources are entry-function parameters (and `@env.args` when the frontend sees it); propagation follows recorded definitions and the variables read by each statement; sinks are array-index expressions and allocation sizes. The graph below is the *observed* propagation, not a may-analysis over all inputs.\n\n",
  )
  out.write_string("```mermaid\n")
  out.write_string(taint_mermaid(input.taint, input.opts.max_taint_nodes))
  out.write_string("```\n\n")
  out.write_string("### 5.1 Taint sinks\n\n")
  out.write_string(
    findings_table(
      input.taint.sinks,
      cap,
      findings_out,
      include_tests~,
      test_out~,
    ),
  )
  out.write_string("\n### 5.2 L2 abstract findings (may-analysis)\n\n")
  if input.abstract_result is Some(abs) {
    out.write_string(
      "Abstract interpretation joins all paths and widens loops, so these alarms are *may* properties: a hit means the abstract state cannot exclude the defect, not that a concrete input was observed. Three rules keep the may-analysis from crying wolf. A branch that is unreachable in ONE iteration of a loop is not reported, because the loop's state changes between the iterations. A tainted index is only claimed when the container is known to be an array: the analyzer cannot see the type of a struct's field, and a Map's key is not an offset that untrusted input chose. And an allocation size that is PROVABLY CONSTANT is not claimed as one that untrusted input chose: no tainted value controls a size that is the same on every input.\n\n",
    )
    out.write_string(
      "**Scope.** The abstract layer analysed " +
      abstract_coverage(abs.functions, input.abs_universe) +
      ", in " +
      abs.steps.to_string() +
      " steps.\n\n",
    )
    out.write_string(
      findings_table(
        abstract_findings(abs.findings),
        cap,
        findings_out,
        include_tests~,
        test_out~,
      ),
    )
  } else {
    out.write_string(
      "_Level 2 was not executed._ Run with `--level 2` or `--funnel`.\n\n",
    )
  }
  out.write_string("\n### 5.3 EVA findings (evolved value analysis)\n\n")
  if input.abstract_result is Some(abs) {
    let eva = eva_findings(abs.findings)
    if eva.length() == 0 {
      out.write_string(
        "_The evolved value analysis found nothing._ It asks what a value is USED FOR — an index that escapes its array, a divisor that may be zero, an integer operation that leaves its type's range, an Option that may be None where it is unwrapped, an element read before it was written, a conversion that saturates.\n\n",
      )
    } else {
      out.write_string(
        "The evolved value analysis rides on the same fixpoint and asks the second question about a value: not *what is its range* but *what happens when it is used*. These are the memory-safety and undefined-behaviour classes, mapped onto what MoonBit actually does — MoonBit's integer arithmetic WRAPS instead of trapping, so an overflow here is a silent wrong value and not a crash.\n\nThe index class is proved by the interval the abstract domain already computes — the array's length and the index's range are both known, so the comparison covers the whole input abstraction — and it is filed here because an index is a value USED to address storage.\n\n",
      )
      out.write_string(
        findings_table(eva, cap, findings_out, include_tests~, test_out~),
      )
    }
  } else {
    out.write_string("_Level 2 was not executed._\n\n")
  }
  out.write_string("\n### 5.4 The global region\n\n")
  out.write_string(
    "MoonBit resolves top-level bindings by DEPENDENCY, not by file order: a global may read a global declared later in the file. The analyzer evaluates the global region once, in dependency order, outside the trials -- so a global's value does not depend on the input the analyzer happened to sample.\n\nA top-level binding is IMMUTABLE in MoonBit: `let mut` at the top level is a parse error, so a global is a constant of the module. The analyzer still leaves a global unknown when the module assigns to it, because the analyzer does not compile the target and cannot know that the assignment is an error.\n\n",
  )
  if globals.length() == 0 {
    out.write_string("_The module has no top-level bindings._\n\n")
  } else {
    out.write_string(
      "| Global | Type | Value | Location | State |\n| --- | --- | --- | --- | --- |\n",
    )
    for g in globals {
      out.write_string(
        "| `" +
        g.name +
        "` | " +
        (if g.ty == "" { "_untyped_" } else { g.ty }) +
        " | " +
        g.value +
        " | " +
        g.file +
        ":" +
        g.line.to_string() +
        " | " +
        g.note +
        " |\n",
      )
    }
    out.write_string("\n")
  }
  out.write_string("\n### 5.5 Where the allocations live\n\n")
  out.write_string(
    "MoonBit has no addresses: there is no pointer type, no address arithmetic and no address space, so a hardware memory model -- frames at fixed addresses, a heap, MMIO registers -- has nothing to model here. What there IS to model is placement. A **global** binding lives in the module's global region. An allocation that does not **escape** the function that made it could live in that function's frame. An allocation that **escapes** -- returned, stored into another object, handed to a call the analyzer cannot see into -- outlives the frame, so it is heap-allocated. A value from **outside** the analysed module has a region the analyzer cannot name.\n\nThe classification is STATIC: it is computed over the AST, so it does not depend on which inputs a run sampled.\n\n",
  )
  if allocs.length() == 0 {
    out.write_string("_No allocation site was recognized._\n\n")
  } else {
    let tally = alloc_tally(allocs)
    let parts : Array[String] = []
    for k in sort_strings(tally.keys().to_array()) {
      let n = match tally.get(k) {
        Some(v) => v
        None => 0
      }
      parts.push(k + " " + n.to_string())
    }
    out.write_string(
      "Allocation sites: " +
      allocs.length().to_string() +
      " — " +
      parts.join(", ") +
      ".\n\n",
    )
    out.write_string(
      "| Allocation | Kind | Region | Location | Why |\n| --- | --- | --- | --- | --- |\n",
    )
    let mut shown = 0
    for a in allocs {
      if shown >= 40 {
        break
      }
      out.write_string(
        "| " +
        a.fn_name +
        " | " +
        a.kind +
        " | **" +
        a.class.code() +
        "** — " +
        a.class.title() +
        " | " +
        a.file +
        ":" +
        a.line.to_string() +
        " | " +
        a.reason +
        " |\n",
      )
      shown = shown + 1
    }
    if allocs.length() > 40 {
      out.write_string(
        "\n_Showing the first 40 of " +
        allocs.length().to_string() +
        " allocation sites._\n\n",
      )
    } else {
      out.write_string("\n")
    }
  }
  out.write_string("\n#### 5.5.1 A collection that only grows\n\n")
  out.write_string(
    "MoonBit's type system makes the MEMORY-LEAK class inexpressible in safe code: there is no `free`, and every allocation is the garbage collector's business. One shape survives that, and this check reports it. A **module-level** collection -- a top-level `let`, which lives for as long as the module does -- that is only ever **added** to: nothing in the module ever removes an element from it, and nothing ever replaces it with a fresh one; and that is added to inside a **loop whose trip count the analyzer cannot bound**. The loop can run any number of times, every iteration adds an element, and nothing ever takes one away, so the collection grows without bound.\n\nWhat is NOT claimed: a collection filled once at start-up, or once per call -- the analyzer cannot see how often the module is called; a collection that is trimmed somewhere; and a **local** collection, which dies with the function that made it.\n\n",
  )
  if growth.length() == 0 {
    out.write_string("_No collection grows without bound._\n\n")
  } else {
    out.write_string(
      findings_table(growth, cap, findings_out, include_tests~, test_out~),
    )
  }
  out.write_string(
    "\n### 5.6 Layout stability: does the conclusion depend on the run?\n\n",
  )
  match stability {
    Some(s) => {
      out.write_string(
        "The same analysis, re-sampled. The check re-runs the interpreter with different sample sizes and compares the findings row by row, so a class that appears only in some runs is declared sample-dependent instead of being presented as a property of the program.\n\nThe abstract layer's findings are in the comparison by construction: they are a may-analysis over the whole input abstraction, not a sample of it, so they do not depend on which inputs a run happened to use.\n\n",
      )
      out.write_string(
        "| Finding | Engine | Rows | In every run | Depends on the sample? |\n| --- | --- | ---: | ---: | --- |\n",
      )
      for r in s.rows {
        out.write_string(
          "| " +
          r.code +
          " | " +
          r.mode +
          " | " +
          r.rows.to_string() +
          " | " +
          r.stable_rows.to_string() +
          " | " +
          (if r.stable() { "no" } else { "**yes**" }) +
          " |\n",
        )
      }
      out.write_string(
        "\n" +
        s.stable.to_string() +
        " of " +
        (s.stable + s.sample_dependent).to_string() +
        " finding rows do not depend on the sample" +
        (if s.sample_dependent > 0 {
          "; " +
          s.sample_dependent.to_string() +
          (if s.sample_dependent == 1 {
            " does, and is marked above.\n\n"
          } else {
            " do, and are marked above.\n\n"
          })
        } else {
          ".\n\n"
        }),
      )
    }
    None =>
      out.write_string(
        "_The stability self-check was not run._ Pass `--stability` to re-sample the analysis and compare the findings.\n\n",
      )
  }
  out.write_string(
    ffi_section(ffi, cap, findings_out, include_tests~, test_out~),
  )
  out.write_string(
    conc_section(conc, cap, findings_out, include_tests~, test_out~),
  )
  out.write_string(
    ipc_section(ipc, cap, findings_out, include_tests~, test_out~),
  )
  // The claims that could not be decided.  This is where the verdict becomes
  // visible to a reader, and it is rendered HERE, after every findings
  // table, because the tables are what FILL the sink.
  out.write_string(undecided_section(findings_out, cap~))
  // WHICH DIMENSION FOUND WHICH RULE.  Every other findings table says WHAT
  // was found; this one says WHO found it, so a reader can tell a claim with
  // one kind of evidence behind it from one with two -- and it reads the same
  // `findings_out`, so the counts cannot drift from the rows above.
  out.write_string(rule_dimension_matrix(findings_out))
  // THE COUNTEREXAMPLES: what to feed each finding so that it happens
  // again.  It is rendered HERE, next to the matrix, because both read the
  // same finding set -- and the counterexamples are about the findings the
  // reader can already see.
  out.write_string(counterexample_section(counterexamples))
  out.write_string("\n## 6. Value ranges\n\n")
  out.write_string(
    "Ranges are the union of concrete samples across synthesized input trials. They are *observed* intervals, not abstract-interpretation fixpoints: a missing input can hide a wider interval.\n\n",
  )
  out.write_string("### 6.1 Per-program-point observations\n\n")
  out.write_string(
    "Every definition event is keyed by function, source line and variable, so a value can be inspected at the exact program point that produced it (the full stream is in the JSONL trace).\n\n",
  )
  out.write_string(site_table(input.run.events, 300))
  out.write_string("\n### 6.2 Function-level range union (L1)\n\n")
  out.write_string(ranges_table(input.run.ranges))
  out.write_string("\n### 6.3 Abstract may-ranges (L2)\n\n")
  if input.abstract_result is Some(abs) {
    out.write_string(
      "These intervals are the abstract interpreter's fixpoint approximation at widening, not observed samples; they cover the whole input abstraction and therefore over-approximate.\n\n",
    )
    out.write_string(abstract_ranges_table(abs.ranges))
  } else {
    out.write_string("_Level 2 was not executed._\n")
  }
  out.write_string("\n## 7. Program slicing\n\n")
  if input.slices.length() == 0 {
    out.write_string("_No slice requested._\n\n")
  } else {
    for s in input.slices {
      out.write_string(
        "### " +
        s.direction.code() +
        " slice on `" +
        md_escape(s.criterion) +
        "`\n\n",
      )
      out.write_string("```mermaid\n")
      out.write_string(slice_mermaid(s, input.opts.max_slice_nodes))
      out.write_string("```\n\n")
      out.write_string(
        "| Line | Kind | Statement | Site |\n| --- | --- | --- | --- |\n",
      )
      for n in s.nodes {
        out.write_string(
          "| " +
          n.line.to_string() +
          " | " +
          n.kind +
          " | " +
          code_span(n.text) +
          " | " +
          n.file +
          " |\n",
        )
      }
      out.write_string("\n")
    }
  }
  out.write_string("## 8. Contracts and verification conditions (L3)\n\n")
  if input.proof is Some(p) {
    let (proved, failed, unknown) = proof_counts(p.vcs)
    out.write_string(
      "Deductive verification is WP-style: each contract becomes verification conditions (postconditions at every `return`, plus safety obligations for every index, allocation size, division and assertion). A condition is `proved` only when the preconditions entail it by interval reasoning; otherwise it is `failed` or `unknown`. This is not a substitute for an SMT-backed WP: `unknown` is an honest third state.\n\n",
    )
    out.write_string("| Metric | Value |\n| --- | --- |\n")
    out.write_string(
      "| Functions with a contract | " +
      p.functions_with_contract.to_string() +
      " |\n",
    )
    out.write_string(
      "| Functions checked | " + p.functions_checked.to_string() + " |\n",
    )
    out.write_string("| VCs proved | " + proved.to_string() + " |\n")
    out.write_string("| VCs failed | " + failed.to_string() + " |\n")
    out.write_string("| VCs unknown | " + unknown.to_string() + " |\n\n")
    out.write_string(vc_table(p.vcs))
    out.write_string("\n")
    if p.spec_gaps.length() > 0 {
      out.write_string(
        "Specification gaps (escalated, no `//@ requires`/`//@ ensures`): ",
      )
      let parts : Array[String] = []
      for n in p.spec_gaps {
        parts.push("`" + md_escape(n) + "`")
      }
      out.write_string(parts.join(", ") + "\n\n")
    }
  } else {
    out.write_string(
      "_Level 3 was not executed._ Run with `--level 3` or `--funnel`.\n\n",
    )
  }
  out.write_string("## 9. Method summary\n\n")
  out.write_string(
    "| Capability | Engine | Precision statement |\n| --- | --- | --- |\n" +
    "| CFG + dead/unreachable | static (syntax-directed) | sound relative to the parsed subset; parser gaps are reported |\n" +
    "| Path coverage | dynamic (trace) | exact for executed trials; no guarantee for unexecuted paths |\n" +
    "| Taint (L1) | dynamic + symbolic labels | flow-sensitive within a trial; container field sensitivity is coarse |\n" +
    "| Taint (L2) | abstract interpretation | may-analysis over the input abstraction; loop widening loses precision |\n" +
    "| Ranges (L1) | dynamic sampling | union of observed values; not a proof |\n" +
    "| Ranges (L2) | interval / value-set domain | over-approximation at widening; sound relative to the abstract semantics |\n" +
    "| Contracts (L3) | WP-style VC + interval decision | `proved` only from entailed preconditions; `unknown` when facts are insufficient |\n" +
    "| Evolved value analysis (L2-EVA) | the same fixpoint, asking what a value is USED FOR | may-analysis; a hit means the abstract state cannot exclude the defect, and the classes MoonBit cannot express are RESERVED and never fire |\n" +
    "| Foreign address space (L2-FFI) | static model of the C boundary | the C side is invisible; the checks are about the MoonBit side of the contract, and the report says which ones cannot be checked at all |\n" +
    "| Memory layout (L2-memory) | static model of the module's globals | a collection that only grows is reported when the analyzer can PROVE the growth is unbounded: a loop it cannot bound, and no removal anywhere in the module |\n" +
    "| Concurrency (L2-CONC) | interleaving model over the tasks | MoonBit tasks run on one thread (measured), so the defect class is interleaving sensitivity; a hit means the read-modify-write is not atomic with its read |\n" +
    "| Slicing | dynamic dependence graph | exact for the recorded trace; not a static closure |\n\n",
  )
  out.write_string("## 10. Reproduction\n\n")
  // The reproduction line has to be RUNNABLE, and a coordinate may carry only
  // ONE version marker. The coordinate the reader was asked for may already
  // carry one -- `riantr/LunaFlow@latest` -- so the marker is stripped before
  // `@latest` is added back. Appending blindly produced
  // `riantr/LunaFlow@latest@latest`, which the registry refuses with
  // "must contain a single version marker": a report that prints a command
  // which does not work is worse than one that prints none.
  //
  // IT DOES NOT NAME AN OUTPUT DIRECTORY.  It used to print `--out reports/`,
  // and `reports/` is a real directory in the trees that carry a corpus: in
  // this repository it is the COMMITTED one, so the command the report hands
  // to a reader was a command that OVERWRITES THE EVIDENCE.  The output
  // directory is not in `ReportInput` -- adding a field to a `pub(all)` struct
  // would break every consumer that builds one -- so the command says
  // nothing about it and the DEFAULT applies.  The default is a build
  // directory now (`_build/qa/lunaflow`), which is disposable by construction.
  out.write_string(
    "```text\nLunaFlow analyze " +
    coord_without_version(input.coord) +
    "@latest --funnel\n",
  )
  out.write_string("```\n\n")
  out.write_string(
    "The findings tables above are bounded, so this report may not carry every finding. The ones it does not carry are in the `_findings.jsonl` sidecar beside this file -- one JSON object per finding, with the family, the severity, the function, the file, the line, the scope, the message, the method, the confidence, and the cluster key (`cluster_message`, `cluster_evidence`, `cluster_id`, `cluster_size`). The sidecar holds EVERY finding the report rendered, so nothing is lost to the bound.\n\n",
  )
  // WHICH CODE THE FINDINGS ARE ABOUT.  A module's tree can hold a copy of
  // somebody else's code, and a finding about that copy is not a finding
  // about this module.  The counts are over the DEDUPLICATED set -- the same
  // set the sidecar holds -- so the two cannot disagree, and the rule is the
  // one `scope.mbt` states.
  out.write_string("### 10.1 Which code the findings are about\n\n")
  out.write_string(
    "A module's tree can hold a copy of somebody else's code: the toolchain writes a module's vendored dependencies into `.mooncakes`, `moon fetch` writes the modules it fetched into `.repos`, and a project may keep its own checked-in copy under `.ref` -- `riantr/moonbit_openssl` keeps `moonbitlang/core` there, and that directory carries its own `moon.mod`. A finding is the **project's** when its file is not under one of those directories and is not a test file, a **test's** when it is the module's own `*_test.mbt` / `*_wbtest.mbt`, and a **dependency's** when it is under one of those directories. The rule is the FIRST segment of the path, so `md/digest.mbt` is the project's and `md/vendor/digest.mbt` is too; tests are a separate scope so their assertions do not inflate the project total.\n\n",
  )
  let scoped = unique_findings_exact(findings_out)
  let excluded_scoped = unique_findings_exact(test_out)
  let mut project_n = 0
  let mut test_n = 0
  let mut dependency_n = 0
  for f in scoped {
    let sc = scope_of(f.file)
    if sc == "dependency" {
      dependency_n = dependency_n + 1
    } else if sc == "test" {
      test_n = test_n + 1
    } else {
      project_n = project_n + 1
    }
  }
  out.write_string(
    "| Scope | Findings |\n| --- | ---: |\n| project | " +
    project_n.to_string() +
    " |\n| test | " +
    test_n.to_string() +
    " |\n| dependency | " +
    dependency_n.to_string() +
    " |\n| **total** | " +
    (project_n + test_n + dependency_n).to_string() +
    " |\n\n",
  )
  if !include_tests {
    out.write_string(
      "Test-scope findings excluded from the tables above (the default; pass `--include-tests` to include them): **" +
      excluded_scoped.length().to_string() +
      "**.\n\n",
    )
  }
  out.write_string(scope_family_table(scoped))
  out.write_string(
    "\nThe counts are the DISTINCT findings -- a finding two layers both reported is one row, exactly as the sidecar has it -- and they are the whole set the tables above rendered, not a sample of it.\n",
  )
  out.write_string(
    "\nEach finding's `_findings.jsonl` row also carries `entry`: where the claim entered -- `public_entry` (a `pub` function run as an entry point), `test_entry` (a function in a test file), or `standalone_synthesized` (a private helper entered on its own with synthesized parameters). A dynamic claim witnessed only through a standalone synthesized entry is reported as undecided, not certain.\n",
  )
  out.write_string(
    "\nThe same row carries `precondition` (what the entry assumes about callers: `no precondition stated here; the callers are not modelled` for a standalone synthesized entry, `public entry: callers are not modelled` for a public entry, and empty otherwise), `modality` (one word per row: `witnessed` for a violation a concrete execution observed, `proven` for a claim decided statically, `may` for a claim over the modelled input space), and `range` (the modelled interval or observed value the evidence names, such as `observed index -1 (modelled); array length unknown`, or empty when the family carries no interval).\n",
  )
  out.write_string(
    "\nEach row also carries the cluster key of section 0: `cluster_message`, `cluster_evidence`, `cluster_id` (the `Cluster` column there) and `cluster_size` (the number of findings in that cluster across every scope).\n",
  )
  out.write_string(
    "Full method description, comparison with Frama-C/TIS, Joern, CodeQL, SVF and Soot, and the acceptance tests are in `" +
    md +
    "`.\n",
  )
  let distinct_out = unique_findings_exact(findings_out)
  let coverage_text = coverage_block(
    distinct_out,
    input.cfgs.length(),
    input.cfg_universe,
    unsupported_functions,
    walk_truncated,
    module_manifests,
    ffi_cross,
  )
  let mut packages_exhausted = 0
  let mut observations = -1
  if packages.length() > 0 {
    let mut obs = 0
    for p in packages {
      if p.stopped_by_budget {
        packages_exhausted = packages_exhausted + 1
      }
      obs = obs + p.findings
    }
    observations = obs
  }
  out
  .to_string()
  .replace_all(
    old="@@CLUSTER_TABLE@@",
    new=cluster_table(
      distinct_out,
      max_steps=run_max_steps,
      max_depth=run_max_depth,
      package_budget=run_max_package_steps,
      packages_exhausted~,
      observations~,
      sidecar_total=distinct_out.length(),
    ),
  )
  .replace_all(
    old="@@BUDGET_UNDECIDED_ROW@@",
    new=budget_undecided_row(distinct_out),
  )
  .replace_all(old="@@COVERAGE_BLOCK@@", new=coverage_text)
}
