///|
/// THE SOURCE TREE DIGEST: a fixed-length fingerprint of the tree the
/// analyser read (round 15; tesseract QA: "print (version, tree digest) on
/// every report ... so tool drift is never mistaken for code drift").
///
/// The digest is a 60-bit polynomial rolling hash -- two 30-bit primes, one
/// with base 131 and one with base 137 -- over the module-relative path and
/// the parsed lines of every file the run read, in sorted path order.
///
/// It is computed from the ANALYSED lines, so neither the root directory
/// nor a CRLF/LF difference between two checkouts changes it; editing a
/// line, renaming a file or adding one does.  It is NOT a cryptographic
/// hash: it pins a tree against accidental drift, not against a forged one.
pub fn tree_digest(ast : ModuleAst) -> String {
  let p1 : Int64 = 1000000007L
  let p2 : Int64 = 1000000009L
  let b1 : Int64 = 131L
  let b2 : Int64 = 137L
  let idx : Map[String, Int32] = Map([])
  let paths : Array[String] = []
  let mut i = 0
  while i < ast.files.length() {
    let path = ast.files[i].path
    if !idx.contains(path) {
      idx[path] = i
      paths.push(path)
    }
    i = i + 1
  }
  let sorted = sort_strings(paths)
  let mut h1 : Int64 = 7L
  let mut h2 : Int64 = 11L
  for path in sorted {
    match idx.get(path) {
      Some(j) => {
        let f = ast.files[j]
        // The path, then a separator, then each line and a separator.  The
        // separator (a multiply with no addend) keeps two different
        // (path, line) splits from hashing to the same stream.
        h1 = digest_fold(h1, path, b1, p1)
        h2 = digest_fold(h2, path, b2, p2)
        h1 = h1 * b1 % p1
        h2 = h2 * b2 % p2
        for line in f.lines {
          h1 = digest_fold(h1, line, b1, p1)
          h2 = digest_fold(h2, line, b2, p2)
          h1 = h1 * b1 % p1
          h2 = h2 * b2 % p2
        }
      }
      None => ()
    }
  }
  digest_hex8(h1) + digest_hex8(h2)
}

///|
fn digest_fold(h : Int64, s : String, base : Int64, m : Int64) -> Int64 {
  let mut v = h
  for c in s {
    v = (v * base + (c.to_int() + 1).to_int64()) % m
  }
  v
}

///|
fn digest_hex8(n : Int64) -> String {
  let digits = "0123456789abcdef"
  let out = StringBuilder()
  let buf : Array[Char] = []
  let mut v = n
  let mut k = 0
  while k < 8 {
    let d = (v % 16).to_int()
    buf.push(digits.get_char(d).unwrap_or('0'))
    v = v / 16
    k = k + 1
  }
  let mut i = buf.length() - 1
  while i >= 0 {
    out.write_char(buf[i])
    i = i - 1
  }
  out.to_string()
}
