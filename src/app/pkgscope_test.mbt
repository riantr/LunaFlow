///|
/// THE TARGET SCOPE OF A PACKAGE, AND THE CLAIMS IT SILENCES.
///
/// A `moon.pkg` may scope a file to the TARGETS it is built for:
///
///     options(
///       "allow-experimental-packages": true,
///       targets: {
///         "io_js.mbt": [ "js" ],
///         "io_native.mbt": [ "native", "wasm" ],
///       },
///     )
///
/// A file that is scoped to targets other than the one being built is not
/// part of that build, so a declaration in it cannot be a defect of that
/// build.
///
/// MEASURED on `riantr/moonbit_markdown@0.1.5` (2026-11-28).  The package
/// `src/mdcli` scopes `io_js.mbt` to `js` and `io_wasm_gc.mbt` to
/// `wasm-gc`, while the module's `moon.mod` publishes `native`.  The
/// analyzer read the module's `moon.mod` and never the package's
/// `moon.pkg`, so it reported all seventeen foreign declarations in those
/// two files as defects of the native build.  MEASURED the same way, the
/// module checks on all four targets, and a NEGATIVE CONTROL -- the file
/// `io_js.mbt` broken on purpose -- still checks on `native` and fails on
/// `js`, which is the proof that the native build does not compile it.
///
/// AND THE FIVE KINDS OF FOREIGN DECLARATION, which the analyzer used to
/// call by three names.  MEASURED against the toolchain, one package per
/// cell, and every cell measured:
///
///   extern "C"    native only
///   extern "js"   js only
///   "%builtin"    every target
///   inline wasm   wasm and wasm-gc only
///   module import every target but native
///
/// The analyzer reported `extern "C"` on wasm only, called an `extern "js"`
/// a module import in the message, and called a `%builtin` a module import
/// too -- which invented thirteen false claims on
/// `moonbitlang/async@0.22.11` (2026-11-28).

///|
/// A module whose only file carries a target scope.
fn scope_ast(
  src : String,
  file : String,
  target : String,
  targets : Array[String],
) -> @app.ModuleAst {
  let sf = @app.parse_file(file, src)
  sf.set_build_targets(targets)
  {
    coord: "scope/local",
    version: "0.0.0",
    root: ".",
    files: [sf],
    manifest_deps: [],
    manifest_target: target,
  }
}

///|
/// The target-mismatch claims the analyzer made.
fn scope_mismatches(
  src : String,
  file : String,
  target : String,
  targets : Array[String],
) -> Int32 {
  let mut n = 0
  let m = @app.analyze_ffi(scope_ast(src, file, target, targets))
  for f in m.findings {
    if f.kind == @app.FFfiTargetMismatch {
      n = n + 1
    }
  }
  n
}

///|
/// The message of the first target-mismatch claim, or "".
fn scope_message(
  src : String,
  file : String,
  target : String,
  targets : Array[String],
) -> String {
  let m = @app.analyze_ffi(scope_ast(src, file, target, targets))
  for f in m.findings {
    if f.kind == @app.FFfiTargetMismatch {
      return f.message
    }
  }
  ""
}

///|
test "a package's target scope is read from its moon.pkg" {
  let src =
    #|options(
    #|  "allow-experimental-packages": true,
    #|  targets: {
    #|    "io_js.mbt": [ "js" ],
    #|    "io_native.mbt": [ "native", "wasm" ],
    #|  },
    #|)
  let scope = @app.parse_pkg_targets(src)
  inspect(scope.contains("io_js.mbt"), content="true")
  inspect(scope.contains("io_native.mbt"), content="true")
  inspect(scope.get("io_js.mbt").unwrap().length(), content="1")
  inspect(scope.get("io_js.mbt").unwrap()[0], content="js")
  inspect(scope.get("io_native.mbt").unwrap().length(), content="2")
  inspect(scope.get("io_native.mbt").unwrap()[1], content="wasm")
}

///|
test "a scope that is not the shape this reader knows is not read" {
  let src =
    #|options(
    #|  targets: {
    #|    "io_js.mbt": "js",
    #|  },
    #|)
  // The entry's value is not a list of targets, so the scope is NOT known.
  // An unknown scope is not a scope: the analyzer says nothing about which
  // targets the file is built for.
  let scope = @app.parse_pkg_targets(src)
  inspect(scope.contains("io_js.mbt"), content="false")
}

///|
test "a moon.pkg with no targets block has no scope" {
  let src =
    #|import {
    #|  "riantr/moonbit_markdown/src/md",
    #|}
  let scope = @app.parse_pkg_targets(src)
  inspect(scope.contains("io_js.mbt"), content="false")
}

///|
test "a file scoped to another target is not a defect of this build" {
  let src =
    #|extern "js" fn js_exists(path : String) -> Bool = "js_exists"
  // The shape of `src/mdcli/io_js.mbt`: the file is scoped to `js`, and the
  // module publishes `native`, so the native build does not compile it.
  inspect(
    scope_mismatches(src, "src/mdcli/io_js.mbt", "native", ["js"]),
    content="0",
  )
}

///|
test "a file the package does not scope is still checked" {
  let src =
    #|extern "js" fn js_exists(path : String) -> Bool = "js_exists"
  // The same file, with no scope: it is built for every target, so the
  // claim stands.  A scope that silenced every file would pass the test
  // above and fail this one.
  inspect(
    scope_mismatches(src, "src/mdcli/io_js.mbt", "native", []),
    content="1",
  )
}

///|
test "a JS extern is named as a JS extern and not as a module import" {
  let src =
    #|extern "js" fn js_exists(path : String) -> Bool = "js_exists"
  let msg = scope_message(src, "src/mdcli/io_js.mbt", "native", [])
  inspect(msg.contains("is a JS extern"), content="true")
  inspect(msg.contains("module import"), content="false")
}

///|
test "a C extern is a mismatch on every target but native" {
  let src =
    #|extern "C" fn read_reg(name : Int32) -> UInt32 = "read_reg"
  // MEASURED: `extern "C"` gives E4156 on js, wasm and wasm-gc.  The
  // analyzer used to report it on wasm alone.
  inspect(scope_mismatches(src, "c.mbt", "native", []), content="0")
  inspect(scope_mismatches(src, "c.mbt", "js", []), content="1")
  inspect(scope_mismatches(src, "c.mbt", "wasm", []), content="1")
  inspect(scope_mismatches(src, "c.mbt", "wasm-gc", []), content="1")
}

///|
test "a JS extern is a mismatch on every target but js" {
  let src =
    #|extern "js" fn js_exists(path : String) -> Bool = "js_exists"
  // MEASURED: `extern "js"` gives E4156 on native, wasm and wasm-gc.  The
  // analyzer used to report it on native alone, and under the name of a
  // module import.
  inspect(scope_mismatches(src, "js.mbt", "js", []), content="0")
  inspect(scope_mismatches(src, "js.mbt", "native", []), content="1")
  inspect(scope_mismatches(src, "js.mbt", "wasm", []), content="1")
  inspect(scope_mismatches(src, "js.mbt", "wasm-gc", []), content="1")
}

///|
test "a module import is a mismatch on native" {
  let src =
    #|fn from_module() -> Int = "moonbitlang/async" "fs/dir_entry_length"
  inspect(scope_mismatches(src, "m.mbt", "native", []), content="1")
  let msg = scope_message(src, "m.mbt", "native", [])
  inspect(msg.contains("is a module import"), content="true")
}

///|
test "a module import is a mismatch on native alone" {
  let src =
    #|fn from_module() -> Int = "moonbitlang/async" "fs/dir_entry_length"
  // MEASURED: a module import gives E4156 on native and is accepted on js,
  // wasm and wasm-gc.  The analyzer used to claim it on native alone and
  // said nothing about the others, because the probe package that carried
  // the measurement did not solve on them.
  inspect(scope_mismatches(src, "m.mbt", "native", []), content="1")
  inspect(scope_mismatches(src, "m.mbt", "js", []), content="0")
  inspect(scope_mismatches(src, "m.mbt", "wasm", []), content="0")
  inspect(scope_mismatches(src, "m.mbt", "wasm-gc", []), content="0")
}

///|
test "a builtin is not a mismatch on any target" {
  let src =
    #|fn CreateMode::to_int(self : Int) -> Int = "%identity"
  // MEASURED: `= "%identity"` is accepted on native, js, wasm and wasm-gc.
  // The analyzer used to call a builtin a module import and to report it
  // against the native build, which INVENTED a claim: thirteen of them on
  // `moonbitlang/async@0.22.11`, every one of them false.
  inspect(scope_mismatches(src, "b.mbt", "native", []), content="0")
  inspect(scope_mismatches(src, "b.mbt", "js", []), content="0")
  inspect(scope_mismatches(src, "b.mbt", "wasm", []), content="0")
  inspect(scope_mismatches(src, "b.mbt", "wasm-gc", []), content="0")
  inspect(scope_message(src, "b.mbt", "native", []), content="")
}

///|
test "an inline wasm body is a mismatch on native and on js" {
  let src =
    #|fn f(x : Int) -> Int = "(func (param $x i32) (result i32) local.get $x)"
  // MEASURED: an inline wasm body gives E4156 on native and on js, and is
  // built for wasm and wasm-gc.  The analyzer used to call it a module
  // import and to report it on native alone, which MISSED the js cell.
  inspect(scope_mismatches(src, "w.mbt", "native", []), content="1")
  inspect(scope_mismatches(src, "w.mbt", "js", []), content="1")
  inspect(scope_mismatches(src, "w.mbt", "wasm", []), content="0")
  inspect(scope_mismatches(src, "w.mbt", "wasm-gc", []), content="0")
  let msg = scope_message(src, "w.mbt", "native", [])
  inspect(msg.contains("inline wasm body"), content="true")
  inspect(msg.contains("module import"), content="false")
}

///|
test "a file named .js.mbt is not part of the native build" {
  let src =
    #|extern "C" fn read_reg(name : Int32) -> UInt32 = "read_reg"
  // MEASURED: a file named `x.js.mbt` is built for js and for nothing else.
  // The C extern is fine on native, so the claim on native would be FALSE;
  // and on js the same file is a real defect.  The analyzer used to read
  // only the package's scope, so it invented the native claim.
  inspect(scope_mismatches(src, "src/x.js.mbt", "native", []), content="0")
  inspect(scope_mismatches(src, "src/x.js.mbt", "js", []), content="1")
}

///|
test "a file named .wasm.mbt is not part of the native build" {
  let src =
    #|extern "C" fn read_reg(name : Int32) -> UInt32 = "read_reg"
  // MEASURED: a file named `x.wasm.mbt` is built for wasm and for nothing
  // else.
  inspect(scope_mismatches(src, "src/x.wasm.mbt", "native", []), content="0")
  inspect(scope_mismatches(src, "src/x.wasm.mbt", "wasm", []), content="1")
}

///|
test "a file named .native.mbt is not part of the js build" {
  let src =
    #|extern "js" fn js_exists(path : String) -> Bool = "js_exists"
  // MEASURED: a file named `x.native.mbt` is built for native and for
  // nothing else.
  inspect(scope_mismatches(src, "src/x.native.mbt", "native", []), content="1")
  inspect(scope_mismatches(src, "src/x.native.mbt", "js", []), content="0")
}

///|
test "a file whose name says nothing is built for every target" {
  let src =
    #|extern "js" fn js_exists(path : String) -> Bool = "js_exists"
  // MEASURED: `io_js.mbt` names nothing -- the convention is a DOT, not an
  // underscore -- and `x.wasm_gc.mbt` names nothing either.  So the claim
  // stands, exactly as it did before the name was read.
  inspect(
    scope_mismatches(src, "src/mdcli/io_js.mbt", "native", []),
    content="1",
  )
  inspect(scope_mismatches(src, "src/x.wasm_gc.mbt", "native", []), content="1")
}

///|
test "the package's scope wins over the file's name" {
  let src =
    #|extern "js" fn js_exists(path : String) -> Bool = "js_exists"
  // MEASURED: `targets: { "x.js.mbt": [ "native" ] }` makes the file part of
  // the NATIVE build even though its name says js -- an `extern "js"` in it
  // gives E4156 on native.  So the package's entry is the whole of the scope
  // and the name is consulted only for the files the package leaves alone.
  // Intersecting the two would have hidden this true claim.
  inspect(
    scope_mismatches(src, "src/x.js.mbt", "native", ["native"]),
    content="1",
  )
  inspect(scope_mismatches(src, "src/x.js.mbt", "js", ["native"]), content="0")
}

///|
test "the package's scope wins over the file's name the other way too" {
  let src =
    #|extern "C" fn read_reg(name : Int32) -> UInt32 = "read_reg"
  // MEASURED: `targets: { "x.native.mbt": [ "js" ] }` makes the file part of
  // the JS build even though its name says native -- an `extern "C"` in it
  // gives E4156 on js.
  inspect(scope_mismatches(src, "src/x.native.mbt", "js", ["js"]), content="1")
  inspect(
    scope_mismatches(src, "src/x.native.mbt", "native", ["js"]),
    content="0",
  )
}
