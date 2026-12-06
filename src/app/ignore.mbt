///|
/// The DIRECTORY NAMES a project's `.gitignore` says are not its source.
///
/// The analyser walks a tree and reads every `.mbt` file it finds.  The
/// built-in skip list covers the names everybody uses -- `_build`, `target`,
/// `.mooncakes` -- but a project may keep its scratch tree under a name of
/// its own, and then the analyser reads that tree as if it were the module's
/// source.
///
/// MEASURED on the `D:/src/qoder/Projects` corpus (2026-12-12): the project
/// `moonbit_PumaScan` keeps `.tmp/` in its `.gitignore`, and that tree held
/// 434 of the 1297 files the analyser read across the 40 projects -- 33.5%
/// of the corpus -- together with 1590 of the 2897 claims, 54.9% of them.
/// The tree also held the analyser's own earlier output (`cli.json`,
/// `final.sarif`) and two copies of one third-party module, so the claims
/// about "one C symbol declared with two signatures" were claims about two
/// COPIES of a module and not about a module.
///
/// A project's own `.gitignore` is its own statement of what is not source,
/// so the walk reads it.  Only the entries that are CERTAIN are used, and the
/// rule is the one git gives a bare name: "a file or directory of this name,
/// at any depth".  A path-shaped entry (`driver/obj/`), a glob (`*.pdb`) and
/// a negation (`!keep.mbt`) are not used: the first two are not bare names,
/// and the third says the opposite of what the walk would do.
///
/// The trailing slash is not significant here, because only DIRECTORIES are
/// skipped with it: git reads `target` and `target/` alike for a directory,
/// and the walk never skips a file by name.
fn gitignore_dirs(text : String) -> Array[String] {
  let out : Array[String] = []
  for raw in text.split("\n") {
    let line = raw.trim().to_owned()
    if line.length() == 0 || line.has_prefix("#") || line.has_prefix("!") {
      continue
    }
    let slashes = count_char(line, '/')
    if slashes > 1 {
      // A PATH, not a bare name: `driver/obj/` is anchored to the directory
      // the `.gitignore` sits in, and the walk skips by NAME.
      continue
    }
    if slashes == 1 && !line.has_suffix("/") {
      // A slash in the middle: `driver/obj` is a path as well.
      continue
    }
    let name = line.replace_all(old="/", new="")
    if name.length() == 0 {
      continue
    }
    if name.contains("*") ||
      name.contains("?") ||
      name.contains("[") ||
      name.contains("]") {
      // A GLOB: it can match more than one name, and the walk skips by name.
      continue
    }
    if !out.contains(name) {
      out.push(name)
    }
  }
  out
}

///|
/// How many times `c` occurs in `s`.
fn count_char(s : String, c : Char) -> Int32 {
  let mut n = 0
  let mut i = 0
  while i < s.length() {
    if s.get_char(i) == Some(c) {
      n = n + 1
    }
    i = i + 1
  }
  n
}
