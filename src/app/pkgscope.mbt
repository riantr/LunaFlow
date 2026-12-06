///|
/// THE TARGET SCOPE OF A PACKAGE.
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
/// A file that is scoped to targets other than the one being built is NOT
/// part of that build, so a declaration in it cannot be a defect OF THAT
/// BUILD.
///
/// MEASURED on `riantr/moonbit_markdown@0.1.5` (2026-11-28).  The package
/// `src/mdcli` scopes `io_js.mbt` to `js` and `io_wasm_gc.mbt` to
/// `wasm-gc`, while the module's `moon.mod` publishes `native`.  The
/// analyzer read the module's `moon.mod` and never read the package's
/// `moon.pkg`, so it reported all seventeen foreign declarations in those
/// two files as defects of the native build.  MEASURED the same way, the
/// module checks on all four targets, and a NEGATIVE CONTROL -- the file
/// `io_js.mbt` broken on purpose -- still checks on `native` and fails on
/// `js`, which is the proof that the native build does not compile it.
///
/// WHAT IS READ, AND WHAT IS REFUSED.  The map is read with the lexer the
/// analyzer already has, and the shape that is read is exactly ONE:
/// `targets` `:` `{`, then entries of `"file"` `:` `[` `"target"` ... `]`.
/// Anything else -- a different spelling, a value that is not a string, an
/// entry that is not a list -- means the scope is NOT KNOWN, and an unknown
/// scope is not a scope: the analyzer then says nothing about which targets
/// the file is built for, and the declarations are read exactly as they were
/// before it could read `moon.pkg`.  Guessing a scope would invent a build.
///
/// AND THE FILE'S OWN NAME, which is a scope of its own.  A file named
/// `x.js.mbt` is built for `js` and for nothing else, one named `x.wasm.mbt`
/// for `wasm`, and one named `x.native.mbt` for `native` -- MEASURED against
/// the toolchain, with a control file whose name says nothing.  So a file
/// has to satisfy BOTH its package's scope and its own name, and the
/// analyzer reads the name as well.

///|
/// The files a package's `moon.pkg` scopes, and the targets each is built
/// for.
///
/// The key is the file's name as the PACKAGE writes it -- relative to the
/// package's own directory -- and the value is the list of targets.  A file
/// the package does not scope is not in this map at all: it is built for
/// every target, which is the toolchain's default and the only reading the
/// analyzer may assume.
///
/// The function is `pub` because it is compiled on EVERY backend, and the
/// backends that have no filesystem still have to be able to name it: a
/// private function nothing calls on that backend is what the compiler
/// reports as unused.
pub fn parse_pkg_targets(src : String) -> Map[String, Array[String]] {
  let out : Map[String, Array[String]] = Map([])
  let toks = lex(src)
  let n = toks.length()
  let mut i = 0
  while i < n {
    if toks[i].kind == TIdent && toks[i].text == "targets" {
      let j = pkg_skip_newlines(toks, i + 1)
      if j < n && toks[j].is_text(":") {
        let k = pkg_skip_newlines(toks, j + 1)
        if k < n && toks[k].is_text("{") {
          return pkg_targets_map(toks, k + 1)
        }
      }
      // The word `targets` was there and the map was not: the shape is not
      // the one this reader knows, so the scope is NOT known.
      return out
    }
    i = i + 1
  }
  out
}

///|
/// The index of the first token at or after `i` that is not a NEWLINE.
///
/// A newline is whitespace, so the shape of the map does not depend on where
/// the author put the line breaks.
fn pkg_skip_newlines(toks : Array[Tok], i : Int32) -> Int32 {
  let mut j = i
  while j < toks.length() && toks[j].kind == TNewline {
    j = j + 1
  }
  j
}

///|
/// The map that starts just after the `{`.
///
/// Every step of it is checked: a shape this reader does not recognise ends
/// the reading, and what has been read so far is KEPT.  A scope that is
/// partly readable is still a scope for the entries it names -- the file the
/// entry names is scoped whether or not the entry after it was understood.
fn pkg_targets_map(
  toks : Array[Tok],
  from : Int32,
) -> Map[String, Array[String]] {
  let out : Map[String, Array[String]] = Map([])
  let n = toks.length()
  let mut i = from
  while i < n {
    let j = pkg_skip_newlines(toks, i)
    if j >= n || toks[j].is_text("}") {
      return out
    }
    if toks[j].kind != TString {
      return out
    }
    let file = toks[j].text
    let c = pkg_skip_newlines(toks, j + 1)
    if c >= n || !toks[c].is_text(":") {
      return out
    }
    let d = pkg_skip_newlines(toks, c + 1)
    if d >= n || !toks[d].is_text("[") {
      return out
    }
    let e = pkg_skip_newlines(toks, d + 1)
    let targets : Array[String] = []
    let mut k = e
    let mut closed = false
    while k < n {
      let m = pkg_skip_newlines(toks, k)
      if m >= n {
        break
      }
      if toks[m].is_text("]") {
        closed = true
        k = m + 1
        break
      }
      if toks[m].is_text(",") {
        // The comma BETWEEN two targets of the same entry.
        k = m + 1
        continue
      }
      if toks[m].kind != TString {
        return out
      }
      targets.push(toks[m].text)
      k = m + 1
    }
    if !closed {
      return out
    }
    out[file] = targets
    // The comma that separates this entry from the next one.  It is
    // optional, so the next entry may start right away.
    let p = pkg_skip_newlines(toks, k)
    i = if p < n && toks[p].is_text(",") { p + 1 } else { k }
  }
  out
}

///|
/// Is this file part of the build for this target?
///
/// THE PACKAGE DECIDES, AND THE NAME IS THE FALLBACK.
///
/// The scope is the PACKAGE's, so the caller has already resolved the file's
/// name to the one the package wrote.  A file the package does not scope is
/// in every build, and a target the package did not name is not a build the
/// file is in.
///
/// AND THE FILE'S OWN NAME, which names a backend of its own -- but only
/// for the files the package does not scope.  MEASURED against the
/// toolchain (2026-11-28), one package per cell, with a control file whose
/// name says nothing:
///
///   name            built for
///   x.js.mbt        js only
///   x.wasm.mbt      wasm only
///   x.native.mbt    native only
///   x.wasm_gc.mbt   every target
///   io_js.mbt       every target
///
/// So the suffix is a DOT and the backend is one of the three the convention
/// knows: `io_js.mbt` names nothing, and `x.wasm_gc.mbt` names nothing
/// either.  MEASURED on `moonbitlang/async@0.22.11`: two claims about
/// `src/internal/event_loop/timer.js.mbt`, and both were false, because the
/// toolchain does not compile a `.js.mbt` file for native.
///
/// **AND THE PACKAGE WINS WHEN THE TWO DISAGREE.** MEASURED, both ways:
///
///   `targets: { "x.js.mbt": [ "native" ] }`  ->  the file IS built for
///   native, so the name does not exclude it (an `extern "js"` in it gives
///   E4156 on native);
///   `targets: { "x.native.mbt": [ "js" ] }`  ->  the file IS built for js,
///   so the name does not exclude it either (an `extern "C"` in it gives
///   E4156 on js).
///
/// So the two are not intersected: the package's entry, when it names the
/// file, is the whole of the scope, and the name is consulted only for the
/// files the package leaves alone.  Intersecting them would hide a true
/// claim in both of those cells.
pub fn file_built_for_target(
  scope : Map[String, Array[String]],
  file : String,
  target : String,
) -> Bool {
  match scope.get(file) {
    // The package names the file: the package's list is the scope.
    Some(targets) => targets.contains(target)
    None => {
      // The package does not name it: the file's own name decides, and a
      // name that says nothing is in every build.
      let named = file_name_targets(file)
      if named.length() == 0 {
        true
      } else {
        named.contains(target)
      }
    }
  }
}

///|
/// The targets a file's NAME says it is for, or an empty list when the name
/// says nothing.
///
/// The name of a file is the last part of its path, and the convention is
/// about the part before the `.mbt`: `x.js.mbt` says `js`, `x.wasm.mbt` says
/// `wasm`, `x.native.mbt` says `native`.  Every other name says nothing --
/// MEASURED, with the control `io_js.mbt` and `x.wasm_gc.mbt`.
pub fn file_name_targets(file : String) -> Array[String] {
  let name = basename(file)
  if !name.ends_with(".mbt") {
    return []
  }
  let stem = name[0:name.length() - 4]
  if stem.ends_with(".js") {
    ["js"]
  } else if stem.ends_with(".wasm") {
    ["wasm"]
  } else if stem.ends_with(".native") {
    ["native"]
  } else {
    []
  }
}
