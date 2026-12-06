///|
/// THE THIRD PRODUCER OF THE INFINITE-LOOP RULE, AND THE ONE THAT DID NOT
/// REFUSE.
///
/// The rule is produced by THREE layers: the CFG (`cfg.mbt`), the
/// interpreter (`interp.mbt`) and the abstract layer (`abs.mbt`).  The CFG and
/// the interpreter both refuse to call a loop infinite when its body holds a
/// construct the parser does not model -- a `break` inside a `match` arm is
/// invisible to them, so the loop may end -- and `peer_findings_test.mbt`
/// pins that for the CFG.  The abstract layer did NOT apply the guard, so it
/// called the same loop infinite: one rule, two verdicts, on the same code.
///
/// MEASURED on `riantr/moonbit_markdown@0.1.5` (2026-11-28): two claims
/// from this layer, and both were false.  `md/html.mbt` breaks out of the
/// loop from a `match` arm, and `md/refs.mbt` sets the loop's own flag to
/// false from one -- so the loop's exit was in a part of the body the
/// analyser could not see, and the claim it made was the opposite of the
/// truth.
///
/// The tests below are a PAIR, and the pair is the point: the first says the
/// unmodelled shape is NOT claimed, the second says the modelled shape still
/// IS.  A guard that was too coarse -- one that refused every loop -- would
/// pass the first and fail the second.

///|
fn loop_ast(src : String) -> @app.ModuleAst {
  {
    coord: "loop/local",
    version: "0.0.0",
    root: ".",
    files: [@app.parse_file("a.mbt", src)],
    manifest_deps: [],
    manifest_target: "",
  }
}

///|
/// The INFINITE-LOOP claims the abstract layer made.
fn loop_infinite(src : String) -> Int32 {
  let mut n = 0
  let l2 = @app.run_abstract(loop_ast(src), 100, 100000)
  for f in l2.findings {
    if f.kind == @app.FInfinite {
      n = n + 1
    }
  }
  n
}

///|
test "the abstract layer does not call a loop with an unmodelled body infinite" {
  let src =
    #|fn f(items : Array[Int]) -> Int {
    #|  let mut total = 0
    #|  while true {
    #|    match items.length() {
    #|      0 => break
    #|      _ => {
    #|        total = total + 1
    #|        break
    #|      }
    #|    }
    #|  }
    #|  total
    #|}
  // The `break` is inside a `match` arm, and the parser does not model
  // `match`. The loop may end, so it is not proven infinite.
  inspect(loop_infinite(src), content="0")
}

///|
test "the abstract layer does not call a loop whose exit is in an unmodelled arm infinite" {
  let src =
    #|fn f(text : String) -> Int {
    #|  let mut reading = true
    #|  let mut n = 0
    #|  while reading {
    #|    match text.length() {
    #|      0 => reading = false
    #|      _ => {
    #|        n = n + 1
    #|        reading = false
    #|      }
    #|    }
    #|  }
    #|  n
    #|}
  // The shape of `md/refs.mbt`: the flag that ends the loop is set from
  // inside a `match` arm, so the abstract state never sees the loop end and
  // the condition looks true for the whole input set.  It may end, so the
  // claim is not supported.
  inspect(loop_infinite(src), content="0")
}

///|
test "the abstract layer still calls a fully modelled infinite loop infinite" {
  let src =
    #|fn f() -> Int {
    #|  let mut n = 0
    #|  while true {
    #|    n = n + 1
    #|  }
    #|  n
    #|}
  // Nothing here is unmodelled, so the loop really never ends.  Refusing to
  // guess must not cost the real finding.
  inspect(loop_infinite(src), content="1")
}
