///|
/// THE SCOPE OF A FILE: the analysed module's own code, or somebody else's.
///
/// A module's tree can hold a copy of somebody else's code. The toolchain
/// writes a module's vendored dependencies into `.mooncakes`, `moon fetch`
/// writes the modules it fetched into `.repos`, and a project may keep its
/// own checked-in copy of a dependency: `riantr/moonbit_openssl` keeps
/// `moonbitlang/core` under `.ref/core`, and that directory carries its OWN
/// `moon.mod` -- it is another module, not a package of this one.
///
/// MEASURED on `riantr/moonbit_openssl`: 1,548 of the tree's 1,646 `.mbt`
/// files are under `.ref`, and the QA round counted 2,041 of the tree's
/// 2,754 findings in there. A report that does not say WHICH side a finding
/// is on cannot answer the question the reader actually has: what is wrong
/// with MY code.
///
/// THE RULE IS THE FIRST SEGMENT OF THE PATH -- the directory the file sits
/// in, at the top of the tree. A file deeper down is still the module's own:
/// `md/digest.mbt` is the project's, and so is `md/vendor/digest.mbt`.
///
/// THE NAMES ARE A LIST, AND A LIST IS A CLAIM. Each name is one the
/// toolchain itself uses, or one the ecosystem uses for the same thing, and
/// the scanner already skips two of them by name when it walks a tree
/// (`scan.mbt`). A project that vendors under a name of its own can drop the
/// directory from the analysis entirely with `--exclude <name>`.

///|
/// The directory names that hold somebody else's code.
fn vendored_dirs() -> Array[String] {
  [
    ".ref", ".mooncakes", ".repos", "vendor", "vendored", "third_party", "thirdparty",
    "deps", "_deps",
  ]
}

///|
/// Is this file somebody else's code rather than the analysed module's own?
pub fn is_dependency_file(file : String) -> Bool {
  let mut first = ""
  let n = file.length()
  let mut i = 0
  while i < n {
    let c = file.get_char(i).unwrap_or(' ')
    if c == '/' {
      break
    }
    first = first + c.to_string()
    i = i + 1
  }
  vendored_dirs().contains(first)
}

///|
/// The scope of a file: "project", "test" or "dependency".
///
/// "project" is the analysed module's own production code. "test" is the
/// module's own test files (`*_test.mbt` / `*_wbtest.mbt`): a test's
/// assertions are not a signal about the production code's runtime inputs,
/// so tests are a SEPARATE scope and do not inflate the project total (S8 of
/// the openssl QA round). "dependency" is a vendored copy of somebody
/// else's -- see the note on this file for the rule and for the measurement
/// that made it worth stating.
pub fn scope_of(file : String) -> String {
  if is_dependency_file(file) {
    "dependency"
  } else if is_test_helper_file(file) {
    "test"
  } else {
    "project"
  }
}

///|
/// Is this a TEST file -- `*_test.mbt` or `*_wbtest.mbt`?
///
/// The toolchain's own convention names a test file by its suffix, and the
/// analyser follows the same convention for the same reason the project does:
/// a test's assertions are not a signal about the production code's runtime
/// inputs.  `require`/`assert_true`/`abort`/`panic`/`fail` are the assertion
/// vocabulary, and in a test file an assertion that MAY fail is what a test
/// SAYS on purpose -- it is not a defect in the module.
///
/// MEASURED on `moonbit_causalnex` (2026-12-15): every one of the 23 L2
/// RANGE-VIOLATION findings and all 4 L2 UNSUPPORTED findings sat in a
/// `*_test.mbt` assertion helper (`assert_close`, `assert_err_contains`,
/// `assert_weighted_edges`): 27 claims that are the tests speaking, not the
/// library.  A file named `*_test.mbt` or `*_wbtest.mbt` is the same
/// convention this repository's own `src/app/*_test.mbt` uses.
pub fn is_test_helper_file(file : String) -> Bool {
  let f = file.replace_all(old="\\", new="/").to_string()
  f.has_suffix("_test.mbt") || f.has_suffix("_wbtest.mbt")
}

///|
/// Whether the function can be called from outside its package.
///
/// The AST does not carry the `pub` flag, so it is read from the source line
/// the function starts on. A declaration line that begins with `pub` is
/// exported; a line that begins with `fn` / `async fn` / `priv fn` is
/// private. Any other shape -- or a missing source line -- is treated as
/// exported, because narrowing the parameters of a function that outside
/// callers can reach would be unsound.
pub fn func_is_exported(ast : ModuleAst, f : Func) -> Bool {
  for sf in ast.files {
    if sf.path == f.file {
      let idx = f.start_line.to_int() - 1
      if idx >= 0 && idx < sf.lines.length() {
        let s = sf.lines[idx].trim()
        if s.has_prefix("pub") {
          return true
        }
        if s.has_prefix("fn ") ||
          s.has_prefix("fn(") ||
          s.has_prefix("fn[") ||
          s.has_prefix("async fn ") ||
          s.has_prefix("priv fn ") {
          return false
        }
        return true
      }
    }
  }
  true
}

///|
/// WHERE A FINDING'S ENTRY CAME FROM (round 12 S1): one of
/// `public_entry`, `test_entry` or `standalone_synthesized`.
///
/// `public_entry` is a `pub` function the module exports; `test_entry` is
/// any function in a `*_test.mbt` / `*_wbtest.mbt` file; everything else is a
/// private helper the analyser can only enter by synthesizing its parameters
/// on its own -- a `standalone_synthesized` entry whose inputs no public
/// caller has to accept.
pub fn entry_source_of_func(ast : ModuleAst, f : Func) -> String {
  if is_test_helper_file(f.file) {
    "test_entry"
  } else if func_is_exported(ast, f) {
    "public_entry"
  } else {
    "standalone_synthesized"
  }
}

///|
/// The entry source for a finding, by the function it sits in.  A finding
/// that carries its own entry source (an execution finding, which knows
/// which entry ran it) keeps that tag; every other claim is classified by
/// the declaration of the function it names.
pub fn entry_source_of(
  ast : ModuleAst,
  file : String,
  fn_name : String,
) -> String {
  for f in ast.all_funcs_including_tests() {
    if f.file == file && f.name == fn_name {
      return entry_source_of_func(ast, f)
    }
  }
  if is_test_helper_file(file) {
    "test_entry"
  } else {
    "standalone_synthesized"
  }
}
