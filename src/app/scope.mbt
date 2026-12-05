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
/// The scope of a file: "project" or "dependency".
///
/// "project" is the analysed module's own code. "dependency" is a vendored
/// copy of somebody else's -- see the note on this file for the rule and for
/// the measurement that made it worth stating.
pub fn scope_of(file : String) -> String {
  if is_dependency_file(file) {
    "dependency"
  } else {
    "project"
  }
}
