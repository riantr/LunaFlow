///|
pub struct Manifest {
  mut name : String
  mut version : String
  deps : Array[String]
  mut target : String
}

///|
pub fn Manifest::empty() -> Manifest {
  { name: "", version: "0.0.0", deps: [], target: "", }
}

///|
pub struct Coord {
  author : String
  name : String
  version : String
}

///|
pub fn parse_coord(s : String) -> Coord? {
  let at = s.find("@")
  let body = match at {
    Some(i) => s[:i].to_owned()
    None => s
  }
  let version = match at {
    Some(i) => s[i + 1:].to_owned()
    None => "latest"
  }
  let slash = body.find("/")
  match slash {
    Some(i) =>
      Some({
        author: body[:i].to_owned(),
        name: body[i + 1:].to_owned(),
        version,
      })
    None => None
  }
}

///|
pub fn Coord::to_string(self : Coord) -> String {
  if self.version == "" {
    self.author + "/" + self.name
  } else {
    self.author + "/" + self.name + "@" + self.version
  }
}

///|
/// The leading integer of a version segment, or 0 when the segment has none.
///
/// A TOOLCHAIN module's version carries a build hash: "0.1.20261126+3c0520448".
/// The third segment is the number 20261126 and the hash that follows it is
/// not part of the number.
///
/// MEASURED 2026-11-28: `parse_int` returned its fallback for the WHOLE
/// segment as soon as it met the "+", so every toolchain version degraded to
/// [0, 1, 0], compared equal to every other toolchain version, and `@latest`
/// pinned the OLDEST version the fetch had written -- 24 days older than the
/// one the registry had just resolved.
fn leading_int(s : String) -> Int32 {
  let t = s.trim()
  let mut i = 0
  let mut value = 0
  while i < t.length() {
    let c = t.get_char(i).unwrap_or(' ')
    if !is_digit(c) {
      break
    }
    value = value * 10 + (c.to_int() - 48)
    i = i + 1
  }
  value
}

///|
pub fn version_parts(v : String) -> Array[Int32] {
  let parts : Array[Int32] = []
  for part in v.split(".") {
    parts.push(leading_int(part.to_owned()))
  }
  while parts.length() < 3 {
    parts.push(0)
  }
  parts
}

///|
/// The byte-wise order of two strings.
///
/// `String` has no `Compare` in the toolchain's core, so the order is spelled
/// out here instead of borrowed from one.
fn compare_strings(a : String, b : String) -> Int32 {
  let n = if a.length() < b.length() { a.length() } else { b.length() }
  let mut i = 0
  while i < n {
    let x = a.get_char(i).unwrap_or(' ').to_int()
    let y = b.get_char(i).unwrap_or(' ').to_int()
    if x < y {
      return -1
    } else if x > y {
      return 1
    }
    i = i + 1
  }
  if a.length() < b.length() {
    -1
  } else if a.length() > b.length() {
    1
  } else {
    0
  }
}

///|
pub fn compare_versions(a : String, b : String) -> Int32 {
  let pa = version_parts(a)
  let pb = version_parts(b)
  // EVERY segment, not just the first three: a version that says more than
  // the other one says more, and stopping at three made "1.0.0.1" and
  // "1.0.0.2" the same version.
  let n = if pa.length() > pb.length() { pa.length() } else { pb.length() }
  let mut i = 0
  while i < n {
    let x = if i < pa.length() { pa[i] } else { 0 }
    let y = if i < pb.length() { pb[i] } else { 0 }
    if x < y {
      return -1
    } else if x > y {
      return 1
    }
    i = i + 1
  }
  // The numbers can tie while the versions are still different -- two builds
  // of the same day -- and a comparison that ties is not an ORDER. The
  // tie-break is the byte-wise order of the two strings. It claims nothing
  // about which build was published first; it only makes the answer the same
  // every time, instead of "whichever directory the list handed over first".
  compare_strings(a, b)
}

///|
pub fn parse_manifest(text : String) -> Manifest {
  let m = Manifest::empty()
  let mut in_import = false
  let mut version = "0.0.0"
  let mut name = ""
  let mut target = ""
  for raw in split_lines(text) {
    let line = raw.trim().to_owned()
    if line.has_prefix("import") {
      in_import = true
      continue
    }
    if in_import {
      if line.has_prefix("}") {
        in_import = false
        continue
      }
      let q1 = line.find("\"")
      match q1 {
        Some(i) => {
          let rest = line[i + 1:].to_owned()
          match rest.find("\"") {
            Some(j) => m.deps.push(rest[:j].to_owned())
            None => ()
          }
        }
        None => ()
      }
      continue
    }
    if line.has_prefix("version") && version == "0.0.0" {
      version = quoted_value(line).unwrap_or("0.0.0")
    } else if line.has_prefix("name") && name == "" {
      name = quoted_value(line).unwrap_or("")
    } else if line.has_prefix("preferred_target") && target == "" {
      target = quoted_value(line).unwrap_or("")
    }
  }
  m.version = version
  m.name = name
  m.target = target
  m
}

///|
fn quoted_value(line : String) -> String? {
  let i = line.find("\"")
  match i {
    Some(a) => {
      let rest = line[a + 1:].to_owned()
      match rest.find("\"") {
        Some(b) => Some(rest[:b].to_owned())
        None => None
      }
    }
    None => None
  }
}

///|

///|
/// The version to pin, given the directories the fetch wrote.
///
/// THE DIRECTORY LIST IS THE AUTHORITY. The directories under
/// `.repos/<author>/<module>/` are the versions that were actually fetched,
/// and the newest of them is the one `@latest` resolved to. Nothing is
/// scanned out of the fetch log: the fetch runs QUIET, so there is no log to
/// scan, and a log that is parsed is a log that can be wrong.
///
/// The list is the authority and not a path that merely EXISTS, because
/// `base + "/."` resolves to `base` itself. A version-shaped token of "."
/// passes such a test while naming no version at all. MEASURED: a self
/// analysis once pinned itself to the BASE directory that way, and the report
/// claimed the resolved version was ".".
pub fn pin_version(versions : Array[String]) -> String {
  let mut best = ""
  for v in versions {
    if best == "" || compare_versions(v, best) > 0 {
      best = v
    }
  }
  best
}

///|
pub struct FetchResult {
  root : String
  version : String
  ok : Bool
  note : String
}

///|
#cfg(any(target="native", target="wasm"))
pub async fn fetch_module(coord : Coord, cwd : String) -> FetchResult {
  let spec = coord.author + "/" + coord.name
  let pinned = coord.version != "" && coord.version != "latest"
  let request = if pinned { spec + "@" + coord.version } else { spec }
  // THE FETCH'S OUTPUT IS NOT CAPTURED, and that is a decision rather than
  // a limitation.
  //
  // The redirection API of `moonbitlang/core/async/process` changed shape
  // between the core versions the toolchain ships. MEASURED, core 0.10.19 ->
  // 0.10.20:
  //
  //   read_from_process()  -> &ProcessOutput
  //                        -> (ReadFromProcess, SharedProcessOutput) raise
  //   run's stdout~        : &ProcessOutput = @stdio.stdout
  //                        : ProcessOutput = Inherit
  //
  // So a call that captures the output compiles against ONE core version and
  // not the other, and the toolchain -- not this module -- decides which core
  // is in play. The call below uses only the part of the API that is the same
  // in both.
  //
  // The version comes from the FILESYSTEM, which is the authority anyway: the
  // directories the fetch wrote are the thing that is actually analysed, and
  // nothing has to be parsed out of free-form log text to find them.
  //
  // The fetch runs QUIET, so it prints nothing on success, and it inherits the
  // parent's streams, so its error message -- the useful part -- reaches the
  // user directly.
  let result = @process.run(
    "moon",
    ["fetch", request, "--no-update", "--quiet"],
    inherit_env=true,
    cwd~,
    no_console_window=true,
  )
  let code = result.exit_code
  let base = path_join(
    path_join(path_join(cwd, ".repos"), coord.author),
    coord.name,
  )
  let versions = @fs.readdir(base, sort=true) catch { _ => [] }
  let mut version = if pinned { coord.version } else { "" }
  if version == "" {
    version = pin_version(versions)
  }
  let root = if version == "" { base } else { path_join(base, version) }
  let ok = code == 0 && version != "" && @fs.exists(root)
  let note = if ok {
    "fetched " + request + " -> " + root
  } else {
    "`moon fetch " +
    request +
    "` exited with code " +
    code.to_string() +
    "; no version directory under " +
    base
  }
  { root, version, ok, note, }
}

///|
pub struct ScanStats {
  mut files : Int32
  mut funcs : Int32
  mut stmts : Int32
  mut unsupported : Int32
  /// The unsupported count, broken down by shape.  The shapes add up to
  /// `unsupported`, and they are what tells a reader WHICH improvement is
  /// worth making.
  unsupported_shapes : Map[String, Int32]
  /// The number of STATEMENTS the parser refused, beside the number of
  /// things it could not model.  The two differ, and the difference is the
  /// size of the gap that is not about statements at all.
  mut unsupported_kinds : Int32
  /// The expressions the analyser replaced with "unknown", and the label it
  /// gave each one.  These sit BESIDE the statement counts, not inside them:
  /// the arms of a `match` expression are invisible to the statement count
  /// entirely.
  mut unsupported_expressions : Int32
  unsupported_expression_shapes : Map[String, Int32]
  /// WHAT THE MATCHES LOOK LIKE, over every file of the module.
  inventory : MatchInventory
  mut issues : Int32
  /// THE MODULE MANIFESTS the walk saw: one per `moon.mod` file.  0 means the
  /// tree carries no manifest (a staging directory of flat `.mbt` files), so
  /// module boundaries are unknown and every file is one module.  1 is a
  /// single module; 5 is a root module with four nested modules.
  mut module_manifests : Int32
  skipped_files : Array[String]
}

///|
pub fn ScanStats::new() -> ScanStats {
  {
    files: 0,
    funcs: 0,
    stmts: 0,
    unsupported: 0,
    unsupported_shapes: Map([]),
    unsupported_kinds: 0,
    unsupported_expressions: 0,
    unsupported_expression_shapes: Map([]),
    inventory: MatchInventory::new(),
    issues: 0,
    module_manifests: 0,
    skipped_files: [],
  }
}

///|
/// The number of `moon.mod` manifests the walk saw.  A method for the same
/// reason `add_file` is: the mutation lives in a declaration compiled on
/// every backend, so a backend without a filesystem does not report the
/// `mut` as unused.
pub fn ScanStats::set_module_manifests(
  self : ScanStats,
  manifests : Int32,
) -> Unit {
  self.module_manifests = manifests
}

///|
/// The counters are accumulated here rather than in the caller, so that the
/// MUTATION lives in a declaration compiled on EVERY backend. Left in the
/// caller, the `mut` fields would only ever be written on the native and wasm
/// paths, and the other backends would report the `mut` as unused.
pub fn ScanStats::add_file(self : ScanStats, sf : SourceFile) -> Unit {
  self.files = self.files + 1
  self.funcs = self.funcs + sf.funcs.length()
  self.stmts = self.stmts + sf.parsed_stmts
  self.unsupported = self.unsupported + sf.unsupported_stmts
  self.unsupported_kinds = self.unsupported_kinds + sf.unsupported_kinds
  self.unsupported_expressions = self.unsupported_expressions +
    sf.unsupported_expressions
  for k in sf.unsupported_shapes.keys().to_array() {
    let n = sf.unsupported_shapes.get_or_default(k, 0)
    self.unsupported_shapes[k] = self.unsupported_shapes.get_or_default(k, 0) +
      n
  }
  for k in sf.unsupported_expression_shapes.keys().to_array() {
    let n = sf.unsupported_expression_shapes.get_or_default(k, 0)
    self.unsupported_expression_shapes[k] = self.unsupported_expression_shapes.get_or_default(
        k, 0,
      ) +
      n
  }
  self.inventory.merge(sf.inventory)
  self.issues = self.issues + sf.issues.length()
}

///|
pub fn ScanStats::parse_rate(self : ScanStats) -> Double {
  let total = self.stmts + self.unsupported
  if total == 0 {
    1.0
  } else {
    self.stmts.to_double() / total.to_double()
  }
}

///|
/// The walker's state, and it belongs to the walker: a backend with no
/// filesystem has no walker, and a type nothing uses is a type the compiler
/// reports. MEASURED: `moon check --target js` reported `Unused type
/// 'WalkState'` when the walker was cfg'd out of that target alone.
///
/// It is `priv` because it is not part of any published signature, and the
/// compiler says so: `consider marking it as 'priv'`.
///
#cfg(any(target="native", target="wasm"))
priv struct WalkState {
  /// The files the walk found, each with the PACKAGE it belongs to: the
  /// directory that holds the `moon.pkg` the file is part of. The module's
  /// ROOT package is "".
  files : Array[(String, String)]
  /// The TARGET SCOPE of the packages: the module-relative path of a file
  /// the package's `moon.pkg` scopes, and the targets it is built for.
  /// A file that is not in here is built for every target.
  file_targets : Map[String, Array[String]]
  /// The MODULE ROOT of each file: the relative directory that holds the
  /// nearest enclosing `moon.mod`.  "" is the analysed root.
  file_modules : Map[String, String]
  /// How many `moon.mod` manifests the walk saw.
  mut manifests : Int32
  mut truncated : Bool
}

///|
#cfg(any(target="native", target="wasm"))
async fn walk_dir(
  dir : String,
  rel : String,
  st : WalkState,
  limit : Int32,
  depth : Int32,
  excludes : Array[String],
  pkg : String,
  module_root : String,
) -> Unit {
  if st.files.length() >= limit || depth > 24 {
    st.truncated = true
    return
  }
  // THE HIDDEN ENTRIES ARE ASKED FOR, AND THE SKIP LIST BELOW DECIDES.
  //
  // `include_hidden=false` sounds like it means "skip the dot-directories",
  // and on Unix it does.  On Windows it does NOT: MoonBit defines "hidden" as
  // "on Unix: file name starts with `.`, on Windows: has the hidden attribute"
  // (the toolchain's own `dir.mbt`, the `include_hidden` docstring), and a
  // directory named `.ref` on Windows has no hidden attribute.  So the SAME
  // walk read `.ref/` on Windows and never read it on Linux, and the analyser
  // analysed a different tree on the two platforms.
  //
  // MEASURED, on the tree this repository publishes: the walk's own vendored
  // fixture is `.ref/dep/dep.mbt`, and the CI -- which runs on Linux -- found
  // **0** findings on the dependency side of it while the local gate, on
  // Windows, found **3**.  The project's own side was **21** on both.  The CI
  // was RED on the last two releases for exactly this reason, and the local
  // gate could not see it, because the local gate is on the platform where
  // the walk happened to do what the tool documents.
  //
  // The rule the analyser means to apply is the SKIP LIST BELOW: `_build`,
  // `.git`, `.mooncakes`, `.repos`, `target`, `node_modules`, and whatever
  // the project's own `.gitignore` names.  That list already names the two
  // dot-directories that must not be read, which is why it exists at all --
  // and `.ref` is deliberately NOT in it, because a copy of somebody else's
  // code under `.ref` is a file the analyser is MEANT to read and label
  // "dependency" (`scope.mbt`).  Asking for the hidden entries and applying
  // that list makes the walk the same walk on every platform.
  //
  // MEASURED, so that the change is known to be output-neutral here: this
  // tree has no dot-directory with a `.mbt` file in it that the skip list
  // does not already exclude -- `.repos` (14,134 files), `.mooncakes` (362)
  // and `_build` are all named in the list -- and the WorkBuddy corpus has
  // none either but `.mooncakes`.  So this changes what the analyser reads on
  // Linux, and changes nothing it reads here.
  let entries = @fs.readdir(dir, include_hidden=true, sort=true) catch {
    _ => return
  }
  // THE PACKAGE OF THIS DIRECTORY.  A MoonBit package is the directory that
  // holds its `moon.pkg`, so a directory that holds one IS a package, and the
  // files of its subdirectories belong to it until one of them holds its own.
  // The module's root package is "".
  let own = @fs.kind(path_join(dir, "moon.pkg")) catch { _ => @fs.Unknown }
  let here = if own == @fs.Regular {
    if rel == "" {
      ""
    } else {
      rel
    }
  } else {
    pkg
  }
  // THE MODULE OF THIS DIRECTORY.  A MoonBit module is the directory that
  // holds its `moon.mod`, so a directory that holds one STARTS a module and
  // every file below it belongs to that module until a nested `moon.mod`
  // starts another.  Two modules are two link units: a C symbol declared in
  // both is not a conflict, and comparing across the boundary reported six
  // certain conflicts on the LunaPack tree that are not conflicts at all
  // (round 16; LunaPack QA).  A tree with NO manifest (a staging directory
  // of `.mbt` files) has no boundaries the walk can see: `manifests` stays
  // 0 and every file is one module, which the summary says out loud.
  let own_mod = @fs.kind(path_join(dir, "moon.mod")) catch { _ => @fs.Unknown }
  let here_module = if own_mod == @fs.Regular {
    st.manifests = st.manifests + 1
    rel
  } else {
    module_root
  }
  // THE PACKAGE'S OWN TARGET SCOPE.  A `moon.pkg` may scope a file to the
  // targets it is built for, and a file that is not part of a build cannot
  // be a defect of it.  The analyzer used to read the module's `moon.mod`
  // and never the package's `moon.pkg`, so every foreign declaration in a
  // file scoped to another target was reported against the module's own
  // target.  MEASURED on `riantr/moonbit_markdown@0.1.5` (2026-11-28):
  // seventeen such claims, all of them false.  See `pkgscope.mbt`.
  if own == @fs.Regular {
    let pkg_text = @fs.read_text(path_join(dir, "moon.pkg")) catch { _ => "" }
    if pkg_text != "" {
      let scope = parse_pkg_targets(pkg_text)
      // The loop names ONE variable on purpose.  A tuple pattern in a `for`
      // header is a construct the PEER analyser does not model, so writing it
      // here would move `src/app/scan.mbt` into the peer's parse-gap ledger
      // and take this file OUT of the peer's verdict on the source that
      // ships.  The peer is a cross-check, so it is worth keeping this file
      // inside the subset it can read.
      for name in scope.keys().to_array() {
        let scoped = if rel == "" { name } else { rel + "/" + name }
        match scope.get(name) {
          Some(targets) => st.file_targets[scoped] = targets
          None => ()
        }
      }
    }
  }
  for name in entries {
    if st.files.length() >= limit {
      st.truncated = true
      return
    }
    // Vendored and build trees are not the analysed module. `.repos` holds
    // fetched registry modules and `.mooncakes` holds the vendored
    // dependencies of this one: a `--dir .` scan of a workspace that has them
    // would otherwise ingest a third party's source (measured: 362 of the 384
    // files in LunaFlow's own self-scan came from `moonbitlang/async`).
    //
    // The built-in list cannot catch everything: a project may keep a copy of
    // somebody else's code under an ordinary name, and `excludes` is the
    // caller's way to name those. The peer's rule is the same one.
    if name == "_build" ||
      name == ".git" ||
      name == ".mooncakes" ||
      name == ".repos" ||
      name == "target" ||
      name == "node_modules" ||
      excludes.contains(name) {
      continue
    }
    let full = path_join(dir, name)
    let rel_path = if rel == "" { name } else { rel + "/" + name }
    let kind = @fs.kind(full) catch { _ => @fs.Unknown }
    if kind == @fs.Directory {
      walk_dir(
        full,
        rel_path,
        st,
        limit,
        depth + 1,
        excludes,
        here,
        here_module,
      )
    } else if kind == @fs.Regular && name.has_suffix(".mbt") {
      st.files.push((rel_path, here))
      st.file_modules[rel_path] = here_module
    }
  }
}

///|
/// Read a module's sources from a tree.
///
/// `excludes` names DIRECTORY ENTRIES to skip. It is an optional argument, so
/// the published signature of this function is unchanged for a caller that
/// does not use it.
#cfg(any(target="native", target="wasm"))
pub async fn load_module(
  root : String,
  coord : String,
  version : String,
  file_limit : Int32,
  excludes~ : Array[String] = [],
) -> (ModuleAst, ScanStats) {
  let st : WalkState = {
    files: [],
    file_targets: Map([]),
    file_modules: Map([]),
    manifests: 0,
    truncated: false,
  }
  // THE PROJECT'S OWN `.gitignore`.  A directory the project says it does not
  // track is not its source, and the built-in skip list cannot know the name
  // a project chose for its scratch tree.  MEASURED on the `D:/src/qoder`
  // corpus (2026-12-12): 33.5% of the files the analyser read and 54.9% of
  // the claims it made came out of one such directory.  See `ignore.mbt`.
  let ignore_text = @fs.read_text(path_join(root, ".gitignore")) catch {
    _ => ""
  }
  let ignored_dirs = gitignore_dirs(ignore_text)
  let skip : Array[String] = []
  for e in excludes {
    skip.push(e)
  }
  for d in ignored_dirs {
    if !skip.contains(d) {
      skip.push(d)
    }
  }
  walk_dir(root, "", st, file_limit, 0, skip, "", "")
  let files : Array[SourceFile] = []
  let stats = ScanStats::new()
  // WHAT WAS SKIPPED, AND WHY: the walk's decisions are part of the result.
  for d in ignored_dirs {
    stats.skipped_files.push("gitignore: " + d)
  }
  // The TUPLE is unpacked inside the loop, not in the loop's pattern.  The
  // peer analyser -- the one this project checks itself against -- does not
  // model a tuple pattern in a `for` header, so writing it there made the
  // peer stop reading this file at this line: the loader is the file that
  // walks the tree, and a file the peer cannot read is a file the peer's
  // "no actionable finding in this project's own source" claim does not
  // cover.  The same numbers come out either way; this only keeps the claim
  // whole.
  for entry in st.files {
    let rel = entry.0
    let pkg = entry.1
    let full = path_join(root, rel)
    let text = @fs.read_text(full) catch { _ => continue }
    let sf = parse_file(rel, text)
    sf.set_package_path(pkg)
    // THE FILE'S OWN MODULE, when the tree carried a manifest above it.
    match st.file_modules.get(rel) {
      Some(m) => sf.set_module_root(m)
      None => ()
    }
    // THE FILE'S OWN TARGET SCOPE, when the package's `moon.pkg` named it.
    match st.file_targets.get(rel) {
      Some(targets) => sf.set_build_targets(targets)
      None => ()
    }
    stats.add_file(sf)
    files.push(sf)
  }
  if st.truncated {
    stats.skipped_files.push("file limit reached")
  }
  stats.set_module_manifests(st.manifests)
  let manifest_path = path_join(root, "moon.mod")
  let manifest = if @fs.exists(manifest_path) {
    let d = @fs.read_text(manifest_path) catch {
      _ =>
        return (
          {
            coord,
            version,
            root,
            files,
            manifest_deps: [],
            manifest_target: "",
          },
          stats,
        )
    }
    parse_manifest(d)
  } else {
    Manifest::empty()
  }
  (
    {
      coord,
      version,
      root,
      files,
      manifest_deps: manifest.deps,
      manifest_target: manifest.target,
    },
    stats,
  )
}

///|
#cfg(not(any(target="native", target="wasm")))
pub async fn fetch_module(coord : Coord, cwd : String) -> FetchResult {
  // The parameters are here so the signature is the SAME on every backend. This
  // one has no filesystem and no process, so it has nothing to use them for,
  // and the compiler said so: `Unused variable 'coord'`, `Unused variable
  // 'cwd'`. MEASURED: `moon check --target js` reported both.
  let _ = coord
  let _ = cwd
  let result : FetchResult = {
    root: "",
    version: "",
    ok: false,
    note: "this backend has no filesystem or process access",
  }
  result
}

///|
/// There is NO stub for `walk_dir` on a backend without a filesystem, and
/// there must not be one.
///
/// There used to be, and it took FIVE parameters while the live one above
/// takes SIX. Nothing called it on any backend -- the compiler said so
/// (`Unused function 'walk_dir'`) -- and an analyser that does not evaluate
/// `#cfg` sees both definitions and reads the two calls above as "too many
/// arguments to 'walk_dir'". MEASURED: `moonx
/// riantr/moonbit_static_analysis@latest .` reported 2 ArgTypeMismatch
/// findings on this file for exactly that reason.
///
/// The stub is not missed: on a backend with no filesystem, `load_module`
/// below returns an empty module and never walks a directory.
///

///|
#cfg(not(any(target="native", target="wasm")))
pub async fn load_module(
  root : String,
  coord : String,
  version : String,
  file_limit : Int32,
  excludes~ : Array[String] = [],
) -> (ModuleAst, ScanStats) {
  // `file_limit` and `excludes` are here for the same reason as above: the
  // signature is the same on every backend. MEASURED: `moon check --target js`
  // reported both as unused values.
  let _ = file_limit
  let _ = excludes
  let ast : ModuleAst = {
    coord,
    version,
    root,
    files: [],
    manifest_deps: [],
    manifest_target: "",
  }
  let stats = ScanStats::new()
  (ast, stats)
}
