///|
/// THE SCOPE OF A FILE, AND THE RULE THAT DECIDES IT.
///
/// A module's tree can hold a copy of somebody else's code. `riantr/moonbit_openssl`
/// keeps `moonbitlang/core` under `.ref/core` -- a directory with its OWN
/// `moon.mod`, so it is another module, not a package of this one -- and
/// MEASURED on that tree, 1,548 of its 1,646 `.mbt` files are under `.ref`
/// and 2,041 of its 2,754 findings are there too.
///
/// A report that does not say WHICH side a finding is on cannot answer the
/// question the reader has: what is wrong with MY code. So every finding is
/// filed on one of two scopes, and these pins are the rule.
///
/// The pins are falsifiable: `scripts/qa/byte_literal_falsify.mjs` puts the
/// old rule back -- with `.ref` no longer a vendored name -- and requires
/// them to go red.

///|
test "a file under a vendored tree is a dependency's" {
  inspect(@app.scope_of(".ref/core/array/array.mbt"), content="dependency")
  inspect(@app.scope_of(".mooncakes/async/src/async.mbt"), content="dependency")
  inspect(
    @app.scope_of(".repos/moonbitlang/core/array.mbt"),
    content="dependency",
  )
  inspect(@app.scope_of("vendor/x.mbt"), content="dependency")
  inspect(@app.scope_of("third_party/x/y.mbt"), content="dependency")
}

///|
test "a file of the analysed module is the project's" {
  inspect(@app.scope_of("md/digest.mbt"), content="project")
  inspect(@app.scope_of("main.mbt"), content="project")
  inspect(@app.scope_of("src/app/report.mbt"), content="project")
}

///|
test "the rule is the FIRST segment of the path" {
  // A vendored name DEEP in the tree is a directory of this module, and its
  // files are this module's files: `md/vendor/digest.mbt` is the project's.
  inspect(@app.scope_of("md/vendor/digest.mbt"), content="project")
  inspect(@app.scope_of("md/.ref/digest.mbt"), content="project")
}

///|
test "a test file of the analysed module is the test scope" {
  // A test's assertions are not a signal about the production code's
  // runtime inputs, so tests are a scope of their own and do not inflate
  // the project total (S8 of the openssl QA round).
  inspect(@app.scope_of("src/x/foo_test.mbt"), content="test")
  inspect(@app.scope_of("src/x/foo_wbtest.mbt"), content="test")
  inspect(@app.scope_of("src/x/foo.mbt"), content="project")
  inspect(@app.scope_of("vendor/x_test.mbt"), content="dependency")
}

///|
test "the scope and the boolean agree" {
  inspect(@app.is_dependency_file(".ref/core/array/array.mbt"), content="true")
  inspect(@app.is_dependency_file("md/digest.mbt"), content="false")
}

///|
test "the exact dedup keeps two findings that are only at the same site" {
  // `unique_findings_exact` is the rule the sidecar and the report's scope
  // table are counted with. The message is part of the identity: two
  // families at one site with different messages are two different things.
  let a = @app.Finding::new(
    @app.FTaintIndex,
    "a.mbt",
    3,
    "f",
    "one",
    "dynamic",
    0.8,
    "",
  )
  let b = @app.Finding::new(
    @app.FTaintIndex,
    "a.mbt",
    3,
    "f",
    "two",
    "dynamic",
    0.8,
    "",
  )
  let same = @app.Finding::new(
    @app.FTaintIndex,
    "a.mbt",
    3,
    "f",
    "one",
    "dynamic",
    0.8,
    "",
  )
  let all = @app.unique_findings_exact([a, b, same])
  inspect(all.length(), content="2")
  inspect(all[0].message, content="one")
  inspect(all[1].message, content="two")
}
