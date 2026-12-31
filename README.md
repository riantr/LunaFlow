# LunaFlow

![LunaFlow](LunaFlow.png)

[![mooncakes](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fmooncakes.io%2Fapi%2Fv0%2Fmodules%2Friantr%2FLunaFlow&query=%24.version&label=mooncakes&prefix=v)](https://mooncakes.io/docs/riantr/LunaFlow)
[![release](https://img.shields.io/github/v/release/riantr/LunaFlow)](https://github.com/riantr/LunaFlow/releases)
[![license](https://img.shields.io/github/license/riantr/LunaFlow)](LICENSE)
[![tests](https://img.shields.io/badge/tests-453%2F453-brightgreen)](https://mooncakes.io/docs/riantr/LunaFlow)

Trace-driven, three-proof-strength control-flow, taint, value-range, slicing and
contract analysis for MoonBit modules published on
[mooncakes.io](https://mooncakes.io/). The output is one Markdown report with
embedded Mermaid diagrams — no server, no HTML, no images.

The analyzer never compiles the module it analyses. It parses the MoonBit
source it is pointed at, executes a model of it, and writes the evidence out:
every finding carries the method that produced it, a confidence, and a
`file:line`.

One analyzer · three evidence strengths · one Markdown report.

## Features

* A funnel, not a mode switch

  `--level 1|2|3` is cumulative and `--funnel` runs all three. L1 deduplicates
  its findings, L2 splits its results into *confirmed* and *new*, and L3 is
  applied only to functions with an L1/L2 finding plus every function that
  already carries a contract. Functions escalated without a contract are
  reported as **specification gaps** — the funnel's explicit to-do list. When a
  target has no annotations, L3 reports **0 VCs and the gaps**, not invented
  proofs.

* A control-flow graph you can argue with

  The CFG is built from the parsed statement tree: branch nodes with `true` and
  `false` edges, loop heads with back edges, merge points, and `dead` nodes for
  statements after an unconditional exit. Execution paths come from the trace
  and are rendered beside the diagram. Dead code and unreachable nodes are
  **static** findings; non-termination is a **static + dynamic** finding; path
  coverage is **dynamic** and exact only for the executed trials. Each finding
  carries its method and confidence.

* Taint with stated rules

  Sources are entry-function parameters (and `@env.args` when the frontend sees
  it). Propagation follows recorded definitions and the variables each
  statement read; array reads inherit container taint; `length()` splits by kind
  — a string's length keeps the string's own taint, and an array's length
  carries its size's taint in the abstract layer and none in the dynamic one,
  because a count of the elements says nothing about the values in them. Sinks
  are array indices and allocation sizes. The rules and their imprecision —
  field- and index-insensitive, no alias analysis, depth-6 calls, unsupported
  `match` arms — are printed in every report.

  The **abstract** layer's taint is **labelled** and **kill-exact**: it carries
  the *set* of parameters whose values may have reached the value, the set is
  killed at an assignment and re-bound with the right-hand side's sources, and
  a taint finding says which parameter was untrusted — *"tainted value from
  parameter `len` may reach an array index"*. **Neither layer has implicit
  flow**: a tainted loop condition does not taint the loop's counter, because
  the counter does not carry the bound's taint. What the counter does
  carry is a *bound* — and the layer states that relation where a relation
  between two numbers belongs, in its value domain, so the honest claim (the
  index may be out of bounds) survives. The measurement is in
  `docs/qa/IFDS_PHASE1.md` for the abstract layer, and the **dynamic** layer
  kept the rule until a report against a real module showed what it cost — on
  `riantr/moonbit_openssh@0.2.4` the repair removed **500** rows on the wasm
  artifact, **490** of them at sites where the abstract layer makes no
  tainted-index claim at all, and **10** where a stronger claim survives. That
  is `docs/qa/OPENSSH_REPORT.md`. **§9 of that report is the same corpus read
  again with the lexer repaired, and it says what the RELEASED tool missed**:
  **878** statements it could not read, **336** `TAINT-ALLOC` findings it
  never reported, **8** infinite loops that were not loops, and **98**
  findings filed on the wrong line — measured with the corpus held constant,
  and every one of the four repairs of the same commit accounted for.

* Values at every point

  L1 records every `def` event keyed by function, source line and variable, so
  report §6.1 is a per-program-point value table and the JSONL trace has the
  full stream. L2 adds may-ranges from the abstract fixpoint. The distinction
  is explicit: observed samples are not a proof, and the abstract interval is
  an over-approximation at widening.

* Slices over the trace

  The dynamic dependence graph is built from `def`/`cond`/`index`/`call`
  events. Backward slicing walks to sources, forward slicing walks to sinks and
  returns. Criteria are `<var>@<fn>`, `<fn>:<line>` or a bare `<var>`. A slice
  is exact for the recorded trace, not a static closure; `--function` ensures
  the target function is executed before slicing.

* Contracts that admit ignorance

  Specifications are MoonBit comments: `//@ requires`, `//@ ensures`,
  `//@ invariant`, `//@ assigns`. L3 generates WP-style verification
  conditions for index bounds, allocation sizes, division, assertions and
  postconditions at every return and tail expression. Each VC is `proved`,
  `failed` or `unknown`; `unknown` is an honest third state, not a failure.
  This is a three-state interval prover, not an SMT-backed WP.

* Finding families that state their own limits

  Every finding kind has a **code** (`DEAD-CODE`, `TAINT-INDEX`, …) and a
  **contract**: the property it asserts, the assumption under which that is
  sound, and what it does *not* cover. `--explain-all` prints the roster,
  `--explain <code>` prints one contract, and `--families` / `--exclude-families`
  select by code. `--metrics` prints the ADEQUACY block — what was read, what was
  understood, what was entered, what was found — and every line in it carries
  its own coverage.

* A finding you can feed back in

  Every other table says **what** was found. `--counterexamples` says **what to
  feed the code** so that it happens again: for each finding an execution
  produced, the smallest input that reproduces it on its own — report §5.12.
  The input is minimal over the analyser's own candidate set, in the order the
  analyser lists those candidates in, so *"smallest"* is a statement about an
  order and not about the world, and the report says so in the same breath.
  The reproduction is checked against the finding's **site** — its family, its
  place, its function — and not against its evidence, because the evidence
  carries the observed value and the observed value is exactly what the
  smaller input changes. The L2 families are may-claims over the whole input
  set and the CFG families are claims about the program's shape: neither has
  an input to minimise, and the report counts them apart instead of
  pretending otherwise.

* An evolved value analysis, and the memory-safety classes it reaches

  The value analysis asks what a value's **range** is; the evolved value
  analysis asks what happens when the value is **used**. It finds the index
  that escapes its array, the divisor that may be zero, the integer operation
  that leaves its type's range, the `Option` that may be `None` where it is
  unwrapped, the element read before it was written, and the conversion that
  saturates silently. Each class was mapped onto what MoonBit actually does by
  running the real toolchain — and MoonBit's integer arithmetic **wraps
  instead of trapping**, so an overflow there is a silent wrong value rather
  than a crash. The classes MoonBit's type system makes impossible — use after
  free, pointer arithmetic, memory leaks, format strings — are in the roster as
  RESERVED families whose contracts say why they never fire.

* A memory layout model, in the terms the language actually has

  MoonBit has no addresses: no pointer type, no address space, no `size_of`, and
  the byte order is spelled out in the API rather than inherited from the
  machine. So the model is not a smaller hardware model — it is the **placement**
  question. The **global region** is evaluated once, in dependency order, because
  MoonBit resolves top-level bindings by dependency and not by file order. Every
  **allocation site** is classified as global, frame, heap or foreign by a static
  escape analysis, so the answer does not depend on which inputs a run sampled.
  And `--stability` re-samples the analysis and says, row by row, **which
  findings depend on the sample** — the abstract ones do not, and the observed
  ones do, and the report says so instead of letting a reader assume otherwise.

* A foreign address space, and the isolation between the two

  The C boundary is where an address appears, and it appears on the **other**
  side of it: MoonBit has no pointer type, so the foreign address space is not
  something the language has. The analyzer therefore models **two** spaces —
  the MoonBit one and the foreign one — and says, per parameter and per return
  value, which side it lands on: a **value** is copied, a **heap pointer** is
  the address of a MoonBit object, and an **`#external` type** is an address the
  C side owns. The set of pointer types is not guessed; it is the set the
  toolchain's own ownership diagnostic fires for, measured one type at a time.
  Six families then report what the boundary costs — a C symbol declared with
  two signatures, an object given away and then used, a calling convention that
  relies on a default the toolchain says will change, a declaration the
  published target cannot build, an address that cannot be named, and a
  constant that reaches two different C symbols. The first two are defects
  **the compiler does not catch**, and both were confirmed against the real
  toolchain.

* A concurrency model, and the class of defect that actually exists here

  MoonBit tasks do **not** run MoonBit code on several OS threads — measured,
  not assumed: a spin-lock whose spin loop contains no `await` **hangs**. So a
  task yields only at an await point, and the defect class is **interleaving
  sensitivity**, not a thread-level data race. The report says so in those
  words, and it says in §5.8.5 that a thread-level data race is **not**
  covered. The model finds the read-modify-write that an await point splits
  from its read, the read whose value is used after an await point while
  another task writes the cell, the circular lock order that deadlocks, and
  the lock that is never given back. A shared cell is a `Ref` a task
  **captures**, keyed by the function that binds it, and two tasks may
  interleave only if their owners may run at the same time — so the
  mutex-protected counter and the counter only one task touches are **not**
  reported.

* An IPC and buffer model, for the reads that can come back short

  MoonBit's own IPC goes through the core's `BinaryReader` and `BinaryWriter`
  traits, and those traits have a contract that the language does not enforce.
  Everything about it was **measured against the core**, not read off a
  documentation page: a `read_into` into a 16-byte sentinel buffer returned
  **3** and left the other 13 bytes at their old value, so a read can leave a
  **stale tail**; at the end of the stream the read returns **0** and `read()`
  returns `None`, so `0` is both "no progress" and "the stream ended"; a peeked
  **view** read `78 79 7A` after two reads had reused the reader's one buffer;
  and a **pending write is not a snapshot** — the reader received the bytes the
  buffer held when the write was *handed over*, not when it was issued. The
  model finds the read whose count is discarded, the loop that therefore cannot
  see the end of the stream, the view used after the reader ran again, and the
  buffer a task writes while the function that started it uses it too. One
  measurement **refused** to support a family: `write` is exhaustive — it loops
  until every byte is handed over — so there is no partial-write defect here,
  and none is claimed. The safe shapes are not reported: the read with its
  count kept, the view used *before* the next read, and the task with a buffer
  of its own.

* Markdown is the UI

  Reports use `flowchart TD` for CFGs and slices, `flowchart LR` for taint and
  the funnel. Labels are sanitized, node counts are capped (8 CFGs, 90 nodes per
  diagram, 40 taint/slice nodes), and every node and table row carries a
  `file:line`. The artifacts are diff-friendly and render on GitHub, GitLab and
  VS Code.

* Version pinning you can reproduce

  A bare coordinate or `@latest` is resolved once by `moon fetch`, then pinned:
  the report records the resolved version, the source root
  (`.repos/<author>/<module>/<version>`) and the declared target. The analyzer
  never compiles the target, so heavy modules are analyzable without their
  dependencies. The optional Cobertura bridge is the only path that needs a
  buildable target.

## What you get

The module is a library plus an executable, so "what you get" is a set of
**data structures and reports**, not a running service:

| You call | You get back | Shape |
|---|---|---|
| `LunaFlow analyze <coord>` | report, trace, findings, summary | `.md`, `_trace.jsonl`, `_findings.jsonl`, `_summary.json` |
| `LunaFlow analyze --funnel` | the same four artefacts plus L2 alarms and L3 VCs | report §3 / §5.2 / §6.3 / §8 |
| `LunaFlow analyze --level 2` | L1 baseline + abstract may-analysis | report §5.2, §6.3 |
| `LunaFlow analyze --level 3` | L1 + L2 + contract VCs | report §8 |
| `LunaFlow analyze --slice "<crit>"` | dynamic backward/forward slice | Mermaid graph + statement table |
| `LunaFlow analyze --coverage cov.xml` | compiled-suite coverage mapped onto CFG nodes | report §4.4 |
| `LunaFlow analyze --list-functions` | function, file, statement count | `FUNCTION<TAB>FILE<TAB>STATEMENTS` |
| `LunaFlow analyze --max-cfg-functions <n>` | how many functions the CFG pass covers (default 0 = every function; a positive `<n>` caps it) | the console and summary state `cfg_functions=<covered>/<universe>`, and report §2 states what was not covered |
| `LunaFlow analyze --max-findings <n>` | how many rows a findings table may show (default 300) | the rest are in `_findings.jsonl`, and the table states the family mix of the whole set |
| `LunaFlow analyze --families <codes>` | only the finding families named, by code | the same report, filtered |
| `LunaFlow analyze --exclude-families <codes>` | everything *except* the families named | the same report, filtered |
| `LunaFlow analyze --exclude <name>` | skip a directory name while walking (repeatable) | the same report |
| `LunaFlow analyze --metrics` | the ADEQUACY block: read, understood, entered, found | four `METRICS` lines |
| `LunaFlow analyze --per-function` | every function entered as an entry point, with the step budget and the `--max-functions` cap lifted | the same report, with no budget on the dynamic layer |
| `LunaFlow analyze --per-package` | **the default**: the module scanned package by package, each package with its own step budget | the same report, with a package table and one trace per package |
| `LunaFlow analyze --module-wide` | one step budget for the whole module, spent on the first packages in file order | the same report, with **one** trace file and no package table |
| `LunaFlow analyze --stability` | re-sample the analysis and report which findings depend on the sample | report §5.6 |
| `LunaFlow analyze --counterexamples` | re-run each finding an execution produced on its own input, and shrink that input to the smallest one that still reproduces it | report §5.12 |
| `LunaFlow analyze --level 2` + the EVA | the memory-safety and undefined-behaviour classes | report §5.3 |
| `LunaFlow --explain <code>` | one family's contract — property, assumption, exclusions | three clauses, no scan |
| `LunaFlow --explain-all` | the roster of every family and the property it asserts | one block, no scan |
| `@app.load_module(root, coord, version, limit)` | the parsed module and its ingestion statistics (it is `async`, so it is awaited) | `(ModuleAst, ScanStats)` |
| `@app.check_contracts(ast, ["f"])` | the verification conditions of a function | `ProofResult` |
| `@app.run_abstract(ast, max_functions, max_steps)` | the L2 findings of a module | `AbsResult` |

Every one of those is a **pure function or an explicit data value**. There is no
hidden global state and no network: the same inputs give the same bytes, which
is why `moon test` can assert on them and why the gate can check the
repository's own claims.

**Every artefact's file stem ends with the QA tool's own name and version**:
`<module>_<version>_lunaflow-<tool version>` (since 0.1.52, the tool version is
the module's `moon.mod` version — `0.1.56` here), e.g.
`riantr_causalnex_0.1.1_lunaflow-0.1.56.md`,
`..._lunaflow-0.1.56_summary.json`, `..._lunaflow-0.1.56_findings.jsonl`,
`..._lunaflow-0.1.56_counterexamples.jsonl`, `..._lunaflow-0.1.56_trace.jsonl`
(or one `..._lunaflow-0.1.56_<package>_trace.jsonl` per package). The target
module and its version stay at the front; the tag at the end says which tool
version produced the result, so two versions of the tool run over the same tree
do not write the same names. The committed `reports/` corpus predates the tag
and keeps its historical names.

The three artefacts are the point of the tool. The **report** is the human
artefact — ten sections, Mermaid diagrams, `file:line` on every claim. The
**trace** is the audit evidence: one JSON object per event, **80,181,891 bytes**
for a doubleML run (`--module-wide`, `--trials 4`), and the reason the numbers
above are checkable rather than asserted. The **summary** is the machine
artefact: counters a CI gate can read without parsing prose.

## Install

```sh
moon add riantr/LunaFlow@0.1.56
```

That is a **module** dependency, and it belongs in the consumer's `moon.mod`.
`moon add` writes it for you, so the file ends up holding:

```toml
import {
  "riantr/LunaFlow@0.1.56",
}
```

The library is the package `riantr/LunaFlow/src/app`, and the **package**
import belongs in the consumer's `moon.pkg`:

```moonbit nocheck
///|
import {
  "riantr/LunaFlow/src/app",
}
```

The two blocks look alike and are not the same thing. `moon.mod` names a
*module* and pins the version it resolved; `moon.pkg` names a *package* inside
a module and takes **no version at all**. A version in a `moon.pkg` import is
not a newer spelling — it is an import the toolchain cannot find:

```
Cannot find import 'riantr/LunaFlow/src/app@0.1.0' in my/app/src/thing@0.1.0
```

The `src/` in the package path is part of the package's name, not a prefix the
toolchain strips. A module's **library** packages live under `src/` and its
**executables** under `cmd/`; the registry lists them under exactly those
paths — so `riantr/LunaFlow/src/app` is a package and
`riantr/LunaFlow/app` is not found.

For the same reason there is no `@latest`: the version is parsed as semver, so
`latest`, `^0.1.0`, `>=0.1.0`, `0.1` and `v0.1.0` are all rejected. A bare
`moon add riantr/LunaFlow` resolves the newest release and pins the concrete
version it found — that is the "latest" this toolchain has.

The package can be given a shorter name, which is the closest thing here to
Python's `from x import y as z`:

```moonbit nocheck
///|
import {
  "riantr/LunaFlow/src/app" @lf,
}
```

so that the call is `@lf.load_module(...)`. The alias belongs to the
**package**, not to a file: every file in that package sees it, and an import
statement inside a `.mbt` file is rejected outright — *"Invalid import
declaration here. Move this declaration to `moon.pkg`."*

`src/cli` is the executable in the same module — the command line over the same
library. Registry entry:
[mooncakes.io/docs/riantr/LunaFlow@0.1.56](https://mooncakes.io/docs/riantr/LunaFlow@0.1.56).

From a checkout of the module directory, the same executable runs directly:

```sh
moon run src/cli -- analyze <author>/<module>[@<version>|@latest]
```

**`moonx` runs this module.** The registry runner executes a published package
without installing it, and the natural self-check is:

```sh
moonx riantr/LunaFlow@latest riantr/LunaFlow@latest
```

That is the **standard form**, and it is the peer's form too — the two
analyzers are invoked identically, so a command that works on one works on
the other:

```sh
moonx riantr/LunaFlow@latest riantr/LunaFlow@latest
moonx riantr/moonbit_static_analysis@latest riantr/moonbit_static_analysis@latest
```

The full flag list is in [CLI reference](#cli-reference).

That works, and it is what the root package is for: `moonx` resolves the ROOT
package of a module coordinate, so a module with no root executable fails with
*"Prebuilt wasm asset does not exist"*. This module has one — a thin forwarder
to `src/command` — and the registry publishes its **wasm** artifact, because
`moonx --target` accepts no other value.

The CLI also accepts a **bare target**, which is what `moonx` passes as the
program's first argument:

```sh
moonx riantr/LunaFlow@latest riantr/LunaFlow@latest   # the bare coordinate IS the target
moon run src/cli -- riantr/LunaFlow@latest              # the same thing, locally
moonx riantr/LunaFlow@latest .                         # a path IS the target too
moonx riantr/LunaFlow@latest                            # no target at all: the current directory
```

**The target slot follows the peer analyzer's rule**, so the two tools take the
same invocation:

| Target | What it is | What happens |
|---|---|---|
| `author/module[@version]` | a coordinate | it is fetched through `moon fetch` and analysed |
| `./path`, `/abs/path`, `C:\path` | a path | it is analysed where it stands |
| nothing | the default | the **current directory** is analysed |

A bare coordinate is an implicit `analyze`. A path is a path — but a path that
LOOKS like a coordinate (`fixtures/vuln_demo`) is a coordinate, and the registry
is asked for it. The peer analyzer resolves it the same way, and it is why a
local path needs the `./`.

### What the release was checked on

`moon 0.1.20261207` (454d7df, 2026-12-07), carrying `moonc v1.0.0-rc2+ca74ebe6d`
— the toolchain the numbers in [Verification](#verification) were measured on,
and the one the whole gate was run against for this release. The CI runner
installs whatever the CDN serves as `latest` on the day it runs, so this row is
a measurement of a moving target, and it is kept honest by re-running the whole
gate against the newest toolchain before every release.

**AND THE CORE-COMPATIBILITY CONTRACT IS MEASURED AGAINST WHATEVER CORES THE
MACHINE AND THE REGISTRY HAVE, NOT AGAINST A FIXED ONE.** MEASURED 2026-12-17:
the check compares **two** cores — the registry's newest
(`moonbitlang/core@0.1.20261207+ca74ebe6d`) and the one the machine has
installed (`moonc v1.0.0-rc2+ca74ebe6d`, the same build the toolchain above
carries) — and the older `moon 0.1.20261102` / `moonc v0.10.19+bee578715` is
**not among them any more**, because it is not on this machine and the
registry has moved past it. The contract is therefore about the cores a user
*may* have, not about a number this README carries: the **count** of cores is
the machine's and it moves, and the invariant is that every declaration this
module uses is identical in every core compared. The reason that is checked
rather than hoped for is under
[The core compatibility contract](#the-core-compatibility-contract).

The module is **native, wasm and js**. The analyzer reaches the filesystem and
spawns `moon fetch`, and the async runtime implements both on native and wasm
only — so the `fs` and `process` call sites sit behind `#cfg` guards with
stubs for the backends that have no filesystem, and the js build is a REAL
build rather than a skipped one. `supported_targets` is `+native+wasm+js`, and
`preferred_target` is `wasm` because the registry publishes ONE artifact per
version and `moonx --target` takes `wasm` as its one possible value.

The wasm backend really does work, and it is not a degraded build:

```sh
moon run . --target wasm -- analyze riantr/moonbit_static_analysis@latest --out reports
```

That fetches the target, analyses it and writes the report from the wasm
artifact — the same numbers as the native run.

**wasm-gc is not supported, and it is not a choice.** MEASURED, and the reason
is now precise. The upstream `moonbitlang/core/async/fs` and
`moonbitlang/core/async/process` ship `native` and `wasm` implementations
only, and their whole import block is guarded by
`#cfg(any(target="native", target="wasm"))` — on every other backend those
packages compile to nothing, and each call site becomes *"value not found in
package"*. On the pristine tree that was **11 errors** in `src/app/scan.mbt`
(`process.run`, `fs.readdir`, `fs.exists`, `fs.kind`, `fs.Unknown`,
`fs.Directory`, `fs.Regular`, `fs.read_text`) and, once those are gone,
**3 more** in `src/command/command.mbt` (`fs.write_text`, `fs.read_text`,
`fs.mkdir`).

Those guards are what took the library to wasm-gc in the first place. The module
now **declares** its supported set — `supported_targets = "+native+wasm+js"` in
`moon.mod` — so the toolchain refuses the backend before it compiles anything:

```text
Package 'riantr/LunaFlow/src/app' does not support target backend 'wasm-gc'.
Supported backends: [js, native, wasm]
```

The *executable* still cannot be built there either, and that blocker is upstream:
the core's wasm-gc async stub has no `run_async_main`, so

```
Error: [4021] Value run_async_main not found in package `moonbitlang/core/async`.
```

`async fn main` is the only way to reach the async runtime, and a plain
`fn main` may not call an async function — `Error: [4149]`, on every backend
alike. So wasm-gc stays out of the published set, and it is upstream's to fix.

### The host contract

The published wasm is not self-contained. It imports **100 host symbols**, and
the HOST has to provide every one of them when the module is instantiated:
`moonx` supplies them from the async runtime bundled with the *user's*
MoonBit toolchain.

| Import module | Symbols | Served by |
|---|---:|---|
| `moonbitlang/async` | 96 | the toolchain's bundled core |
| `moonbitlang/core` | 1 | the toolchain's bundled core |
| `wasi_snapshot_preview1` | 3 | the host runtime's WASI |

The ABI module name is still `"moonbitlang/async"` even though the package
path is now `moonbitlang/core/async`: a wasm import's module name comes from
the FFI declaration in the source, and the source still declares it that way.
What changed is the SET of symbols, and the set grew — so the floor is a
**toolchain**, not a pinned dependency, and a host that still carries the
standalone `moonbitlang/async` module cannot instantiate this artifact.

MEASURED against the toolchain this release was verified on:
`moonbitlang/core` 0.1.20261207+ca74ebe6d declares **276** host symbols in
**14** modules and covers **97 of 97** of the artifact's core-extern
imports; the **three** remaining imports are `wasi_snapshot_preview1`, which the
host runtime serves through WASI. The contract is measured from the artifact's
own import section by `scripts/qa/host_requirements.mjs` and recorded in
`docs/host_requirements.txt`.

**AND THE SET MOVES WITH THE TOOLCHAIN, WHICH IS WHY IT IS MEASURED AND NOT
WRITTEN DOWN.** The record was written on **2026-11-12**, against
`moon 0.1.20261102`; it named **108** imports, **95** of them
`moonbitlang/async`, and two thread-pool jobs the current core does not
declare — `thread_pool/make_fsync_job` and `thread_pool/make_open_stat_job` —
while the current core declares `thread_pool/make_openat_job` instead. The
artifact's own import section therefore reads **100** now (96 `moonbitlang/async`,
1 `moonbitlang/core`, 3 `wasi_snapshot_preview1`), and the check
prints the difference rather than the old number: the contract is read out of
the artifact every run, so a toolchain that changes the floor changes the
floor, and the record that is committed follows it.

### The core compatibility contract

The runtime comes from the toolchain, so the version of `moonbitlang/core`
this module builds against is **the user's toolchain**, not a pin here. That
is the point of the swap — and it is also a hazard, because the core's API is
allowed to change shape between toolchains, and this module has to build
against all of them.

MEASURED, the hard way: the first attempt at this release passed on
`moon 0.1.20261102` (core 0.10.19) and **failed on the CI runner**, which
installs the newest MoonBit — `moon 0.1.20261104`, core 0.10.20:

```text
Error: [4014]
  ╭─[ src/app/scan.mbt:284:12 ]
 284 │     stdout=@process.read_from_process(),
    │            ──────────────┬─────────────
    │                          ╰─────────────── Expr Type Mismatch
       has type : (ReadFromProcess, SharedProcessOutput)
       wanted   : ProcessOutput
```

The capture call was written against the older core. Between the two:

| Declaration | core 0.10.19 | core 0.10.20 |
|---|---|---|
| `read_from_process()` | `-> &ProcessOutput` | `-> (ReadFromProcess, SharedProcessOutput) raise` |
| `run`'s `stdout~` | `&ProcessOutput = @stdio.stdout` | `ProcessOutput = Inherit` |

So the fix is not a patch to one call — it is to **use only the part of the
API that is the same in both**, and to let the filesystem be the authority:

- the fetch runs `moon fetch --quiet`, so it prints nothing on success and its
  error reaches the user directly;
- the version comes from the directories the fetch wrote, not from parsing a
  log;
- the child inherits the parent's streams, so nothing has to be captured.

That is also a better design than the one it replaced. The version used to be
scanned out of the `moon fetch` log, and that scan was the source of two
separate defects — a garbage version on the Linux runner (a green run over an
empty tree) and a version of `"."` on Windows. With the log gone, that whole
class of bug is gone by construction.

**AND THE DIRECTORIES ARE ORDERED, NOT JUST LISTED — AND THE ORDER WAS WRONG.**
The analyser pins the **newest** of the directories the fetch wrote. A
toolchain module's version is a DATE with a build hash on the end —
`0.1.20261126+3c0520448` — and the comparison read the **whole** segment as a
number, so the hash made it unparseable, **every** toolchain version degraded
to `[0, 1, 0]`, compared **equal** to every other toolchain version, and the
first directory in the list won. The list is sorted, so the **oldest** won.
MEASURED 2026-11-28: `moonx riantr/LunaFlow@latest moonbitlang/core@latest`
analysed `0.1.20261102+97801ee1b` while the registry's latest was
`0.1.20261126+3c0520448` — **24 days** older, and **1,444** files against
**1,542**. The segment is now read as its **leading number** (`20261126`), every
segment is compared rather than the first three, and a tie is broken by the
byte order of the two strings, so the comparison is an **order** and not a
coincidence.

**AND THE CHECK IS A CHECK, NOT A COMMENT.** `scripts/qa/version_pin.mjs`
plants a **decoy** — a version directory one day older than the registry's
latest, in a scratch probe of its own, so the candidate list holds a **wrong
answer** and the check has something to reject. It asserts that the version the
analyser analysed is the registry's latest, that it is the newest of the
fetched versions under a **second implementation** of the rule written in
JavaScript, and that the tree it read is the module and not the decoy.
MEASURED: with the fix reverted the check goes **red** and names what it
analysed — the decoy, `files=1` — and with the fix it is green, `files=1,542`.
`scripts/qa/version_pin_falsify.mjs` proves the check can fail: a candidate
**newer** than the registry's latest turns it red, a registry version that
cannot be fetched takes it to **UNKNOWN** (exit 2) rather than to a pass, and
the ordinary run stays green.

**The contract is checked, not hoped for.**
`scripts/qa/core_compat.mjs` fetches the registry's newest `moonbitlang/core`,
finds every core on the machine, and compares the declarations this module
actually uses — the parameters it passes and the return type, because a
parameter it does not pass may change shape without breaking anything, while
a return type that changes always does. MEASURED: **15 declarations, identical in
every core compared** — the registry's newest (`moonbitlang/core@0.1.20261207+ca74ebe6d`
at the time of writing) plus every core on the machine. **The count of cores is the
machine's, and it moves**; the invariant is the 15 declarations, all of them
identical.

**And ONE MORE declaration, which is TEST-ONLY.** The property-based tests import
the toolchain's own `moonbitlang/core/quickcheck` — the package inside the
`moonbitlang/core` the toolchain bundles — and nothing else:

```moonbit
import {
  "moonbitlang/core/quickcheck" @coreqc
} for "test"
```

So the gate compares a **16th** declaration, `quickcheck.check`, and it is counted
separately because the two contracts are different:

| | what it is | what a core without it means |
|---|---|---|
| the **15** | dependencies of the published library | the library does not build there |
| the **1** | a dependency of this module's **tests** only | the library still builds there; only the tests do not |

The gate therefore reports a missing **test-only** declaration as a NOTE, not as a
break, and still reports a *renamed* one as a break — a core that declares
`check` with a different signature would break the tests, and that is real.
MEASURED: the `count` label the tests pass is compared, every core in the
contract declares it with the same signature, and a core with `count` renamed to
`cases` is reported as *"no parameter with label count"* — the gate catches the
rename that let 0.1.23 fail on the runner.

**And a fetch that unpacked nothing is not a compatibility break.** `moon fetch`
creates the destination directory before it unpacks, so an interrupted fetch leaves
an **empty** tree — and the next fetch says *"already exists"* and unpacks nothing.
The gate would then compare the module's declarations against an empty tree and
report that the newest core declares **none** of them, which is not what happened.
MEASURED: this happened on 2026-11-17, and the core was fine. The gate now checks
the fetched tree for **content**, clears an unusable one and fetches again, and
reports a fetch that cannot obtain the core as *"the core's compatibility is
UNKNOWN"*, never as an incompatible declaration.

**And a LABEL is part of the API, not just a type.** MEASURED, the hard way: the
release after that one failed on the CI runner at the very first check, with

```text
Error: [4085]
  ╭─[ src/command/command.mbt:1103:35 ]
 1103 │   @fs.mkdir(path, recursive=true, allow_exist=true) catch {
    │                                   ─────┬─────
    │                                        ╰─────── This function has no parameter with label allow_exist~.
```

The newest core — 0.10.21, the one the runner's toolchain bundles — **renamed** that
parameter: `allow_exist~` became `allow_existing~`. The *types* are unchanged, so a
comparison that looked at types alone saw nothing, and this gate reported *"12
declarations identical in every core"* on the very commit that could not compile.

Two things were wrong, and both are fixed:

- the **call** passed a label that one core no longer declares. It passes none now.
  The label was redundant anyway: the error it suppresses is AlreadyExists, and the
  call's `catch` swallows every error — so the behaviour is the same on every core,
  and a label that was renamed under this module is never passed again;
- the **gate** never compared a label at all. It collected a call's arguments with
  the opening parenthesis still attached, so the first argument looked like a nested
  call and *no* argument was ever recognised as a labelled one — `fs.mkdir` read as
  `path : StringView | -> Unit` for a call that passes `recursive=true,
  allow_exist=true`. And it took a parameter's whole head (`"recursive~ : Bool"`) as
  its name, so no label could ever match a declared parameter. Both are fixed, and a
  label the core does not declare is now **reported as a break**.

The gate prints the labels it compares, so the difference is visible instead of
inferred:

```text
  ok   fs.mkdir  path : StringView | recursive~ : Bool = false | -> Unit
```

**The release is CI-driven.** Pushing the release tag runs
`.github/workflows/publish.yml`, which re-runs this gate, checks that the
README names the released version, publishes to mooncakes with the
`MOONCAKES_RIANTR_TOKEN` secret, and creates the GitHub Release. Nothing is
published from a workstation.

**There is no dependency pin any more.** The async runtime comes from the
toolchain-bundled `moonbitlang/core` module, so `moon.mod` has no import
block at all — there is nothing that can drift from the registry, and nothing
that can disagree with the host that instantiates the artifact. The CI check
enforces the swap itself: a `moonbitlang/async` dependency coming back is an
error, not a warning.

The trade is a real one, and it is worth stating plainly.
`moonbitlang/core/async` is still marked **experimental** by the core team, so
every package that uses it says so in
`options("allow-experimental-packages": ...)`. And the minimum host toolchain
moved up with the swap, because the artifact now asks the host for more symbols
than the standalone module provided.

### What changed in 0.1.56

**THE WORKBUDDY QA: AN `is_empty()` GUARD NOW NARROWS THE ARRAY'S LENGTH, SO `if nodes.is_empty() { return [] }` FOLLOWED BY `nodes[0]` NO LONGER REPORTS `INDEX-OOB`. 0.1.56 IS THE RELEASE THAT ANSWERS A DIRECT QA SCAN OF TWO WORKBUDDY PROJECTS ON THE SAME TREES BEFORE AND AFTER; EACH PROJECT LOSES EXACTLY THE ONE GUARDED ROW AND NOTHING ELSE MOVES.**

**THE SCAN WAS RUN ON TWO PROJECTS UNDER `D:/src/WorkBuddy`** -- `moonbit_Semgrep` (12 `.mbt` files, 93 functions, 923 statements, 1 `moon.mod`, tree digest `1025faa326d88684`) and `moonbit_Checkmarx` (19 `.mbt` files, 200 functions, 1,731 statements, 1 `moon.mod`, tree digest `19599e9b25f6fa0c`) -- with the released **0.1.55** binary as the before side and this tree as the after side.

**S1 -- AN EMPTINESS TEST IS A LENGTH COMPARISON.** `moonbit-semgrep/taint.mbt:82-85` reads `if nodes.is_empty() { return [] }` then `let root = nodes[0]`, and `cli.mbt:66-69` reads `if args.is_empty() { return Help }` then `match args[0]`. 0.1.55 reported `INDEX-OOB.may-out-of-bounds` on both with evidence `index [0,0] vs length [0,2147483647]`: the fall-through branch kept the whole length interval because `is_empty()` was never read as a length fact. `refine_into` in `src/app/abs.mbt` now reads `EMethod(recv, "is_empty", [])` on a named array receiver as `length == 0` (true branch) / `length != 0` (false branch) through `refine_array_length`; the negated form comes through `EUn(UnNot)`, the conjunct through `OpAnd`, and the `while` header through `refine_cond`.

**S2 -- THE `OpEq` CASE OF `refine_array_length` INTERSECTS INSTEAD OF OVERWRITING.** The first version of the repair widened a literal array's known length `[2, 2]` to `[0, 0]` under a contradictory `is_empty()` guard, inventing a definite `INDEX-OOB` (0.95) inside an unreachable branch. Intersecting yields bottom there. `src/app/qa_round17_wbtest.mbt` adds nine tests: four safe shapes (early return, `!is_empty()` branch, `&&` short-circuit, `while !is_empty()`) and five controls (unguarded index, index inside the `is_empty()` branch at confidence 0.95, the `length() == 0` spelling, a non-empty literal under `is_empty()`, an empty literal under `is_empty()`). `moon test src/app` reads **629 -> 638 passed, 0 failed** on native, wasm and js.

**MEASURED, BEFORE AND AFTER.** Command per side: `analyze --dir <project> --out <dir> --funnel --metrics`; before = released **0.1.55** binary, after = this tree. **`moonbit_Semgrep`**: findings **24 -> 23** (project 24 -> 23), error **18 -> 17**, warning 6, certain 0, unknown **24 -> 23**, abstract findings **18 -> 17**, actionable **24 -> 23**, clusters 8 -> 8 (a size-2 `INDEX-OOB` cluster shrinks to the singleton `ast.mbt:317`; cluster ids are renumbered), `INDEX-OOB` **7 -> 6**, `TAINT-INDEX` 12, `INTEGER-OVERFLOW` 5, events 30,182, steps 6,826, tree digest `1025faa326d88684` unchanged; the sidecar loses exactly one content row (`INDEX-OOB.may-out-of-bounds`, `moonbit-semgrep/taint.mbt:85`, fn `scan_taint`, entry `standalone_synthesized`, evidence `index [0,0] vs length [0,2147483647]`, confidence 0.6) and adds none, and the six `moonbit-semgrep/ast.mbt` parameter rows stay. **`moonbit_Checkmarx`**: findings **46 -> 45** (test excluded 3), error **36 -> 35**, warning 10, certain 2, unknown **44 -> 43**, budget 6, analysis state 6, abstract findings **34 -> 33**, actionable **40 -> 39**, clusters **8 -> 7** (the removed row was a singleton cluster), `INDEX-OOB` **12 -> 11**, `TAINT-INDEX` 17, `BUDGET-EXCEEDED` 6, `INTEGER-OVERFLOW` 11, events 138,754, steps 19,365, tree digest `19599e9b25f6fa0c` unchanged; the sidecar loses exactly one content row (`INDEX-OOB.may-out-of-bounds`, `cli.mbt:69`, fn `parse_args`, entry `public_entry`, evidence `index [0,0] vs length [0,2147483647]`, confidence 0.6) and adds none, and the `flow.mbt` (7 rows) and `interproc.mbt` (4 rows) rows stay. The pinned corpora are under `docs/qa/round17/` with `probes/verify.cjs` (**233 checks**); `docs/qa/STATUS_2026-12-13.md` section 28 has the full tables.

**WHAT 0.1.56 DOES NOT CHANGE, NAMED AS LIMITS (`docs/design.md` section 11, gap 25).** Only a plain `is_empty()` call on a named array variable is read as a length fact: `self.items.is_empty()`, `f().is_empty()` and user-defined emptiness helpers are not narrowed. The condition's boolean value is still `ATop` in `abs_eval`, so branch reachability (`UNREACHABLE`) is not inferred from it.

**THE BOOKKEEPING.** `moon test src/app` reads **638 passed, 0 failed** on native, wasm and js (**629 -> 638**; the new `qa_round17_wbtest.mbt` holds nine tests). The self-scan row reads **102 files, 1,791 functions, 15,895 statements, 1,153,750 events, 291,227 steps, 167 L2 findings, 358 findings (project 358, test excluded 31), 3 dead, 1 unreachable, 3 infinite-loop, 29 taint sinks, 683 range_vars, 1,153 of 1,153 cfg functions, VCs 2 / 1 / 3, observations 3,201, clusters 102**; its six runs read **2,640 ms to 3,248 ms** (2,640 / 2,733 / 2,725 / 2,645 / 3,248 / 2,814 ms) with identical counts on every one of them. The register reads **296 claims**, 151 rows, `selfscan_register.mjs` PASS (311 passed). `root_package.mjs` reads **152 passed, 0 failed** (unchanged: this round adds no CLI contract). `ecosystem_regression.mjs` PASS (3 comparisons, 0 differences; baseline unchanged). The local gate is **81 passed, 0 failed, 0 unknown**.

### What changed in 0.1.55

**THE LUNACPACK QA: THE FFI SIGNATURE CHECK HONOURS MODULE BOUNDARIES, `--fail-on <mode>` IS THE GATE POLICY, AND THE REPORT, SUMMARY AND CONSOLE PRINT COVERAGE AND ANALYSIS STATE APART FROM DEFECTS. 0.1.55 IS THE RELEASE THAT ANSWERS THE LUNACPACK NOTE ON THE SAME TREE BEFORE AND AFTER; THE ONLY FINDING COUNT THAT MOVED IS THE SIX CROSS-MODULE FFI CONFLICTS, AND THEY MOVED BECAUSE THEY WERE NEVER CONFLICTS.**

**THE NOTE CAME FROM A QA RUN WRITTEN AGAINST 0.1.50 AND 0.1.28** -- LunaPack (`D:/src/MiniMax/Projects/LunaPack`, git HEAD `04335f4` plus 11 modified files, 74 `.mbt` files, five `moon.mod` manifests) and the flattened staging directory its verify script copies into (the same 74 files with no `moon.mod` / `moon.pkg`) -- and is answered with the released **0.1.54** binary as the before side and this tree as the after side.

**S1 -- THE FFI SIGNATURE CHECK COMPARES ONLY WITHIN ONE MODULE.** The walk records the module boundary it is under (`moon.mod` sets it; descendants inherit it), `SourceFile` carries `module_root`, and `ffi_check_signature_conflicts` compares two declarations only when their files are in the same module. `summary.json` and the console carry `module_manifests` (how many `moon.mod` manifests the walk saw) and `ffi_cross_module_pairs` (same-symbol pairs across two modules that were NOT compared). MEASURED on the checkout: **5** manifests, **7** cross-module pairs (`CreateProcessW`, `WriteFile`, `GetModuleFileNameW`, `GetCurrentProcessId`, `WaitForSingleObject`, `CloseHandle` x 2), findings **353 -> 347**, certain **10 -> 4**, error **227 -> 221**, clusters **40 -> 34**; the 6 `FFI-SIGNATURE-CONFLICT` rows are gone and every other family count, the events (1,997,678) and the steps (233,973) are identical. On the staging directory (no manifest) `module_manifests` 0, `ffi_cross_module_pairs` 0, the 6 conflicts stay, `FFI-SIGNATURE-CONFLICT` 6 on both sides, and the findings sidecar is byte-identical before and after; the report says module boundaries are unknown.

**S2 -- `--fail-on <mode>` IS THE GATE POLICY; THE DEFAULT `none` KEEPS EXIT 0.** The modes: `none`, `witnessed`, `certain`, `actionable`, `coverage`, `strict`. `witnessed` counts rows whose `modality` is `witnessed`; `certain` and `strict` count a decided defect (`verdict == certain` and not analysis state); `actionable` counts every row that is not analysis state; `coverage` adds one point when `coverage_complete` is false and `strict` is `certain` + `coverage`. Analysis-state rows (`BUDGET-EXCEEDED`, `UNSUPPORTED`) are never counted in a defect mode. An unknown mode prints `ERROR\t--fail-on needs one of: none, witnessed, certain, actionable, coverage, strict` and exits **2** (a gate that silently passes is the failure mode the option exists to prevent); a violated policy exits **1**, also under `--quiet` (the artefacts are written first). `summary.json` carries `fail_on`, `fail_on_violations` and `exit_code`. MEASURED on the checkout: `fail_on none`, violations **0**, exit 0; by the sidecar `certain` would count **4**, `witnessed` **1**, `actionable` **291**.

**S3 -- COVERAGE IS A CHAPTER, AND ANALYSIS STATE IS COUNTED APART FROM DEFECTS.** The report gains `### 2.2 Coverage and analysis state` (coverage complete yes/no; CFG functions covered; functions with unsupported statements or expressions; analysis-state rows and their split; findings after excluding analysis state; module manifests seen; same-symbol FFI pairs across modules). `summary.json` gains `findings_unsupported`, `findings_analysis_state`, `findings_actionable` (now findings minus budget minus unsupported), `coverage_complete`, `module_manifests`, `ffi_cross_module_pairs`, `fail_on`, `fail_on_violations`, `exit_code`; the console and `--metrics` print `module_manifests`, `ffi_cross_module_pairs`, `findings_analysis_state`, `findings_actionable`, `coverage_complete`, `fail_on`, `fail_on_violations`. `coverage_complete` is true only when the CFG covers its universe, no function has an unsupported statement or expression, there are no `BUDGET-EXCEEDED` rows and the walk was not truncated. MEASURED on the checkout: `findings_analysis_state` **56** (BUDGET 56 + UNSUPPORTED 0), `findings_actionable` **291**, `coverage_complete` **false** (193 unsupported functions); the self-scan reads analysis state **139** (BUDGET 139 + UNSUPPORTED 0), actionable **219**, coverage complete **false**.

**S4 -- `#borrow(a, b, c)` READS THE WHOLE LIST, PINNED BY A REGRESSION TEST.** `src/app/qa_round16_wbtest.mbt` adds nine tests: the three-name `#borrow(in_buf, out_buf, scratch)` reports 0 unannotated ownership rows beside a two-name control that still reports the third parameter; a same-module conflict, a cross-module conflict and a cross-module same-signature pair; the coverage and fail-on helpers.

**THE PUBLISHED INTERFACE CHANGES, AND THESE NOTES DECLARE IT.** `src/app` gains five public functions -- `ffi_cross_module_pairs`, `analysis_state_kind`, `coverage_complete`, `valid_fail_on_mode`, `fail_on_count` -- and `ScanStats` gains `module_manifests` with a setter; `SourceFile` gains `module_root` with a getter and a setter; `render_report` gains four optional labelled parameters (`module_manifests~`, `ffi_cross~`, `unsupported_functions~`, `walk_truncated~`), so existing callers keep working. `scripts/qa/release_interface.mjs` finds **0** breaks a consumer can see.

**WHAT 0.1.55 DOES NOT IMPLEMENT, NAMED AS LIMITS (`docs/design.md` section 11, gaps 19-24).** Per-function trap capture that continues the scan after a process-level abort (the partial report and the coverage verdict are in place; the scan is not resumed); severity downgrade for a may-claim with no witness (severity stays fail-closed, `--fail-on` is the control); BigInt/UInt32 precision and loop-guard bounds for loop counters; TAINT-ALLOC amplification factor; statement id / cross-layer dedup (exact de-duplication is already there); and `moon.pkg` module boundaries with per-module aggregation (`moon.mod` is read; cross-module pairs are counted, not compared).

**MEASURED, BEFORE AND AFTER, ON THE CHECKOUT.** Command per side: `analyze --dir <tree> --out <dir> --funnel --metrics --max-functions 5000 --max-cfg-functions 5000`; before = released **0.1.54** binary, after = this tree. **LunaPack checkout**: files 74, functions 1,250, statements 10,465, unsupported functions 193, cfg 965 of 965, manifests 5, cross-module pairs 7, events **1,997,678**, steps **233,973**, findings **353 -> 347** (project 353 -> 347, test excluded 54), certain **10 -> 4**, unknown 343, error **227 -> 221**, warning 124, info 2, budget 56, analysis state **56**, actionable **297 -> 291**, provenance 51, observations 13,707, clusters **40 -> 34**, tree digest `30238c9821a611fe`, coverage complete false, elapsed 3,880 -> 2,939 ms (the machine). **Staging directory**: files 74, functions 1,250, statements 10,465, findings 353 on both sides, all families unchanged (`FFI-SIGNATURE-CONFLICT` 6 on both), manifests **0**, cross-module pairs **0**, sidecar byte-identical (sha256 `4eba483d...`), coverage complete false. The before and after sidecars, summaries, reports and metrics files are pinned under `docs/qa/round16/` with `probes/verify.cjs` (**121 checks**); `docs/qa/STATUS_2026-12-13.md` section 27 has the full tables.

**THE ECOSYSTEM BASELINE WAS REWRITTEN FOR THE NEW COUNTERS.** `docs/qa/ecosystem/baseline.json` was re-measured: `moonbitlang/x@0.5.9` **307** findings (error 215, warning 84, info 8, budget 22, analysis state 22, actionable 285, manifests 1, cross-module pairs 0, observations 7,538, clusters 53); `moonbitlang/async@0.22.11` **165** (actionable 165, manifests 2, clusters 71); `moonbitlang/lexer@0.4.5` **3** (manifests 1, clusters 3). The finding totals, family counts and sidecar hashes are unchanged; the new counters are `findings_analysis_state`, `findings_unsupported`, `findings_actionable`, `module_manifests`, `ffi_cross_module_pairs`, `fail_on_violations` and `exit_code`. `ecosystem_regression.mjs` PASS (3 comparisons, 0 differences), `ecosystem_regression_falsify.mjs` PASS (16 assertions).

**THE BOOKKEEPING.** `moon test src/app` reads **629 passed, 0 failed** on native, wasm and js (**620 -> 629**; the new `qa_round16_wbtest.mbt` holds nine tests). The self-scan row reads **101 files, 1,780 functions, 15,861 statements, 1,153,462 events, 291,180 steps, 167 L2 findings, 358 findings (project 358, test excluded 31), 3 dead, 1 unreachable, 3 infinite-loop, 29 taint sinks, 683 range_vars, 1,151 of 1,151 cfg functions, VCs 2 / 1 / 3, observations 3,201, clusters 102**; its six runs read **2,673 ms to 2,979 ms** (2,941 / 2,887 / 2,742 / 2,803 / 2,979 / 2,673 ms) with identical counts on every one of them. The register reads **296 claims**, 151 rows, `selfscan_register.mjs` PASS (311 passed). `root_package.mjs` reads **152 passed, 0 failed** (was **147**: the 5 new contract checks — the summary's coverage, module and gate-policy fields, the report's coverage and analysis-state chapter, `--fail-on certain` exiting 1, `--fail-on coverage` exiting 1 on an incomplete scan, and an unknown mode exiting 2 with an `ERROR` line). The local gate is **81 passed, 0 failed, 0 unknown**.

### What changed in 0.1.54

**THE TESSERACT AND MOONBIT_OPENSSL QA: EVERY ROW NAMES ONE CLAIM MODALITY (`witnessed` / `proven` / `may`), A PROVENANCE-ONLY CLAIM IS GRADED `warning` BESIDE ITS MESSAGE, EVERY BUDGET ROW IS ATTRIBUTED TO THE CAP THAT RAN OUT, A MAY-CLAIM CARRIES ITS RANGE, THE EVENTS NUMBER IS ONE NUMBER, THE PRECONDITION CAVEAT IS A FIELD, AND EVERY RUN CARRIES A SOURCE TREE DIGEST. 0.1.54 IS THE RELEASE THAT ANSWERS BOTH NOTES ON THE SAME TREE BEFORE AND AFTER; NO FINDING WAS ADDED OR REMOVED ON EITHER TREE.**

**THE NOTES CAME FROM TWO QA RUNS WRITTEN AGAINST 0.1.50** -- tesseract (`riantr/tesseract@0.1.22`, git HEAD `ca2ce35cdfe6012fa77ed2bfb055905b1ba6474e`, 80 files) and moonbit_openssl (`moon.mod` version 0.1.0, 1,591 files including the 1,548-file `moonbitlang/core` copy under `.ref/`) -- and each is answered with the released **0.1.53** binary as the before side and this tree as the after side. Readers of the 0.1.50 openssl note should know that its 603 findings and 0.1.53's 2,813 are not comparable: 0.1.51 made the CFG full (600 -> 7,546 of 7,546) and retired `TAINT-INDEX-RANGE`; the like-for-like comparison is 0.1.53 -> 0.1.54.

**WHAT CHANGED IN WHAT A CLAIM SAYS (the findings are the same; the reading is not):**

**S1 -- ONE MODALITY WORD PER ROW, THE SAME WORD ACROSS FAMILIES.** `_findings.jsonl` carries `modality` and `summary.json` carries `modalities` (a count per word). The word is a function of the verdict and the method only: `unknown` -> `may`; `certain` from the dynamic layer -> `witnessed`; `certain` otherwise -> `proven`. Severity stays a separate axis and never implies the modality. MEASURED: tesseract may **121**, proven **3**, witnessed **0**; openssl may **2,711**, proven **79**, witnessed **23** (certain 102 = 79 + 23); self-scan may **328**, proven **23**, witnessed **7**.

**S2 -- A PROVENANCE-ONLY REASON IS A `warning`, NOT AN `error`.** `Finding::severity()` keeps the fail-closed `error` for `may-parameter` / `may-source` / `TAINT-ABORT`, and grades only the provenance-only reasons (`TAINT-INDEX.unwitnessed`, `TAINT-ALLOC.unwitnessed*`) `warning`; the rule is the public `provenance_only_reason(code)` in `src/app/policy.mbt`, and `summary.json` reports `findings_provenance` beside `findings`. MEASURED: tesseract error **69 -> 56**, warning **52 -> 65**, info 3 (the **13** provenance rows, all `TAINT-INDEX.unwitnessed`: 12 standalone + 1 public); openssl error **2,569 -> 2,206**, warning **226 -> 589**, info 18 (the **363** provenance rows: 263 `TAINT-INDEX.unwitnessed` + 100 `TAINT-ALLOC.unwitnessed*`); self-scan the **20** provenance rows move the same way (error **179**, warning **175**, info 4). No finding total moved: tesseract **124**, openssl **2,813**, self-scan **358**.

**S3 -- THE BUDGET THAT RAN OUT IS NAMED, AND EVERY BUDGET ROW IS ATTRIBUTED TO ITS CAP.** `summary.json` carries `max_depth` (**6**) and `package_step_budget` (**400000**) beside `max_steps` (**2000**), and `budget_by_cap` with `function_steps`, `depth`, `abstract_steps`, `steps`, `package`. The report's section 0 coverage-limit sentence attributes each `BUDGET-EXCEEDED` row to its cap (per-function step budget `max_steps=2000`: 44 row(s); recursion depth `max_depth=6`: 8 row(s); abstract step budget: 0; other step cap: 0; package step budget `400000`: 0 package(s) stopped by budget; the budget rows come from 48 function(s)); the `METRICS budget` line carries the same numbers, and the report's section 1 table names all three budgets. MEASURED: tesseract **52 = 44 function_steps + 8 depth** over 48 functions (0.1.53 printed only `max_steps=2000` and 48 functions, which read as if that cap alone had stopped all 52); openssl **118 = 88 + 30** over 109 functions; self-scan **139 = 96 + 43** over 108 functions. `BUDGET-EXCEEDED` stays a finding family and `findings_actionable` still excludes it (tesseract 72, openssl 2,695, self-scan 219); a coverage chapter and loop-bound budget scaling are NOT done (see below).

**S4 -- ONE NUMBER PER QUANTITY, LABELLED, AND ONE PRINT OF THE EVENTS.** Global-initializer trace events were attributed to the empty file, so `METRICS packages events` was eight short of the summary on tesseract (851,571 vs 851,579) and eleven short on openssl (2,806,319 vs 2,806,330); `eval_globals` now records the global's own file. Both lines now print **851,579** (tesseract), **2,806,330** (openssl) and **1,118,212** (self-scan). The pre-deduplication count is named `observations` everywhere (`METRICS packages observations=`, `METRICS findings total=... sidecar-rows=... observations=`, `summary.json` `observations` when the scan ran per package), and the report's section 0.1 header states the distinct rows, the sidecar rows across all scopes and the observations: tesseract **124** distinct / **124** sidecar / **269** observations; openssl **569** distinct project+test rows / **2,813** sidecar / **23,351** observations; self-scan **358** / **358** / **3,199**. `METRICS findings` now uses the same de-duplicated set and policy severity as the summary.

**S5 -- A MAY-CLAIM CARRIES ITS RANGE.** `_findings.jsonl` carries `range` on every row that has one (empty otherwise): the observed index or modelled interval and the modelled array length for `INDEX-OOB`, `INTEGER-OVERFLOW`, `DIVISION-BY-ZERO`, `RANGE-VIOLATION` and `TAINT-INDEX`, e.g. `index [0,1000000] vs length [12,12]`, `observed index 0 (modelled); array length unknown` (openssl `get_u16`), `observed index -1 (modelled); array length 0 as modelled` (tesseract). MEASURED: tesseract **58** ranged rows (INDEX-OOB 14, INTEGER-OVERFLOW 31, TAINT-INDEX 13); openssl **1,743** (INDEX-OOB 560, INTEGER-OVERFLOW 830, TAINT-INDEX 276, RANGE-VIOLATION 57, DIVISION-BY-ZERO 20); self-scan **161**. `assumption` stays the "why this may happen" field, and the report's section 10.1 names the new sidecar fields. The openssl public-reader `TAINT-INDEX.unwitnessed` rows (`get_u16` / `get_u24`) stay, now as warnings with a range; they are not folded into the parameter-array warning.

**S6 -- THE PRECONDITION CAVEAT IS A FIELD.** `_findings.jsonl` carries `precondition`: "no precondition stated here; the callers are not modelled" for `standalone_synthesized`, "public entry: callers are not modelled" for `public_entry`, empty otherwise. MEASURED: tesseract 92 standalone / 32 public; openssl 1,867 standalone / 453 public / 493 test; self-scan 249 standalone / 108 public / 1 test. Caller-constraint propagation for private helpers is NOT implemented (see below); this label names the caveat without moving the row out of the counts.

**S7 -- EVERY RUN CARRIES ITS SOURCE TREE DIGEST.** `summary.json` carries `tree_digest` and the report's section 1 carries a "Source tree digest" row: 16 hex characters, a 60-bit polynomial digest (`poly60`) over the sorted relative paths and parsed lines of every file read, independent of CRLF/LF and of the root path, and not cryptographic (the toolchain has no sha package). MEASURED: tesseract `2b4751bf2c751271`, openssl `1582517736a61db7`, self-scan `1f474d1b1266e8b5`. A `--baseline` structural diff is NOT implemented; the digest is the pin such a diff would compare.

**THE PUBLISHED INTERFACE CHANGES, AND THESE NOTES DECLARE IT.** `src/app` gains four public functions -- `provenance_only_reason`, `tree_digest`, `Finding::modality` and `Finding::range_text` -- and `render_report` gains three optional labelled parameters (`run_max_depth~ Int32 = 6`, `run_max_package_steps~ Int32 = 400000`, `tree_digest~ String = ""`), so existing callers keep working. `scripts/qa/release_interface.mjs` finds **0** breaks a consumer can see.

**WHAT 0.1.54 DOES NOT IMPLEMENT, NAMED AS LIMITS (`docs/design.md` section 11, gaps 14-18).** The guard-shape falsifier matrix (a planted case per family proved at scan time); a `--baseline` structural diff between two runs; interprocedural caller-constraint propagation for private helpers (openssl's 13 private-helper rows, the M2 remainder -- the `precondition` label records the caveat, the analysis is unchanged); scaling the per-function budget by loop bounds or moving `BUDGET-EXCEEDED` into a coverage chapter; and re-filing every `standalone_synthesized` may-claim at `warning` (only the provenance-only reasons are downgraded -- `may-parameter` / `may-source` keep fail-closed `error`, and the tesseract side effect of the rule is that a standalone dynamic `TAINT-INDEX` whose reason is `TAINT-INDEX.unwitnessed` is a warning too).

**MEASURED, BEFORE AND AFTER, ON BOTH TREES.** Command per side: `analyze --dir <tree> --out <dir> --funnel --metrics`; before = released **0.1.53** binary, after = this tree. **tesseract**: files 80, functions 1,440, statements 10,682, unsupported 78, events **851,579**, steps **146,808**, abstract findings 61, findings **124** (project 124, test excluded 2), families INDEX-OOB 14 / NONE-DEREF 1 / TAINT-INDEX 23 / UNREACHABLE 3 / BUDGET-EXCEEDED 52 / INTEGER-OVERFLOW 31 (all unchanged), certain 3 / unknown 121, dynamic 65 / abstract 59, budget 52 in 48 functions, actionable 72, clusters 26, tree digest `2b4751bf2c751271`; error / warning / info **69 / 52 / 3 -> 56 / 65 / 3**; elapsed 1,447 -> 2,205 ms (the machine). **moonbit_openssl**: files 1,591, functions 16,230, statements 86,695, events **2,806,330**, steps **322,453**, abstract findings 2,261, findings **2,813** (project 569, dependency 2,244, test excluded 21), every family count unchanged (INDEX-OOB 560, TAINT-INDEX 738, INTEGER-OVERFLOW 830, TAINT-ALLOC 390, BUDGET-EXCEEDED 118, RANGE-VIOLATION 57, TAINT-ABORT 12, FFI-UNANNOTATED-OWNERSHIP 42, UNREACHABLE 17, DIVISION-BY-ZERO 20, FFI-SIGNATURE-CONFLICT 12, INVALID-CAST 7, FFI-TARGET-MISMATCH 5, NONE-DEREF 2, DEAD-CODE 1, INFINITE-LOOP 1, UNBOUNDED-GROWTH 1), certain 102 / unknown 2,711, dynamic 504 / abstract 2,309, budget 118 in 109 functions, actionable 2,695, clusters 283, tree digest `1582517736a61db7`; error / warning / info **2,569 / 226 / 18 -> 2,206 / 589 / 18**; elapsed 58,798 -> 28,821 ms (the machine). The before and after sidecars, summaries, reports and metrics files are pinned under `docs/qa/round15/` with `probes/verify.cjs` (**133 checks**); `docs/qa/STATUS_2026-12-13.md` section 26 has the full tables.

**THE ECOSYSTEM BASELINE WAS REWRITTEN FOR THE NEW SEVERITY AND FIELDS.** `docs/qa/ecosystem/baseline.json` was re-measured: `moonbitlang/x@0.5.9` **307** findings (error 267 -> 215, warning 32 -> 84, info 8, `findings_provenance` 52, `observations` 7,538, `max_depth` 6, `package_step_budget` 400000, clusters 53); `moonbitlang/async@0.22.11` **165** (error 110 -> 84, warning 54 -> 80, info 1, provenance 26, observations 624, clusters 71); `moonbitlang/lexer@0.4.5` **3** (error 2 -> 1, warning 0 -> 1, info 1, provenance 1, clusters 3). `ecosystem_regression.mjs` PASS (3 comparisons, 0 differences), `ecosystem_regression_falsify.mjs` **16** assertions, 0 failures.

**THE BOOKKEEPING.** `moon test src/app` reads **620 passed, 0 failed** on native, wasm and js (**614 -> 620**; the new `qa_round15_wbtest.mbt` holds six tests, and `verdict_wbtest.mbt` was updated deliberately for the severity policy: the safety case keeps its `error` with a `may-parameter` reason and a new case pins the provenance-only `warning`). `root_package.mjs` reads **147 passed, 0 failed** (was **137**: the 10 new contract checks -- `max_depth` / `package_step_budget` / `budget_by_cap`, the tree digest and the three budget rows in section 1, the section 0.1 caption, the sidecar `modality` / `precondition` / `range` fields, provenance `warning`, the modality and budget sums, the metrics-to-summary agreement, the `METRICS budget` line and the per-cap attribution sentence). The self-scan row reads **100 files, 1,758 functions, 15,674 statements, 1,118,212 events, 287,119 steps, 167 L2 findings, 358 findings (project 358, test excluded 29), 3 dead, 1 unreachable, 3 infinite-loop, 29 taint sinks, 675 range_vars, 1,138 of 1,138 cfg functions, VCs 2 / 1 / 3, observations 3,199, clusters 102**; its six runs read **3,081 ms to 10,131 ms** (3,112 / 3,081 / 3,582 / 3,748 / 3,752 / 10,131 ms) with identical counts on every one of them (the last is a cold outlier: 3.1-3.8 s for the first five). The register reads **296 claims**, 151 rows, `selfscan_register.mjs` PASS (311 passed). The local gate is **81 passed, 0 failed, 0 unknown**.

### What changed in 0.1.53

**THE DOWHY QA: SIX ARTEFACT AND ACCOUNTING SUGGESTIONS FROM THE AGENT THAT READ THE ANALYSER OVER `moonbit_doWhy` (2026-12-18), EACH ACTED ON, TESTED AND MEASURED BEFORE AND AFTER ON THE SAME TREE -- AND TWO KINDS OF CHANGE, LISTED APART. 0.1.53 IS THE RELEASE THAT NAMES THE ANALYZER AND ITS COMMAND IN EVERY ARTEFACT, SPLITS THE ABORT-SINK TAINT INTO ITS OWN `TAINT-ABORT` FAMILY, FIXES THE PARAMETER-ARRAY CLUSTER WORDING, AND WRITES THE CLUSTER KEY, THE STEP BUDGET, THE ACTIONABLE COUNT AND THE FAMILY SCOPE SPLIT INTO THE MACHINE-READABLE OUTPUT.**

**THE SUGGESTIONS CAME FROM A 0.1.50 SCAN OF `riantr/moonbit_dowhy@0.0.124`** (the tree is 0.0.125 `c095e3b`; the source was unchanged between them), and are answered on 0.0.125 with the 0.1.52 binary as the before side (`197a3cd`).

**WHAT CHANGED IN COVERAGE AND IN WHAT THE ARTEFACT CAN BE JOINED TO (the analyser reports the same findings, and says more about them):**

**S1 -- THE ARTEFACT NAMES THE ANALYSER AND ITS COMMAND.** `summary.json` now carries `analyzer` (`"LunaFlow"`), `analyzer_version` (the compiled `tool_version()`, `"0.1.53"` here) and `command` (the argv the run was given), and the report's section 1 table carries an `Analyzer` row and an `Analyzer command` row. An archived artefact can now say which LunaFlow built it without reading the file name. `analyzer_sha256` (a build digest, the third part of the suggestion) is NOT recorded and that optional module is deliberately skipped: a binary cannot hash its own portable bytes across the native, wasm and js targets, and a digest of one target would misname a run of another; the file name carries the tool tag and the summary carries the compiled version and the argv.

**S2 -- THE PARAMETER-ARRAY CLUSTER WORDING NO LONGER SAYS "ASSUMED IN BOUNDS".** The 0.1.51 rule that retires an observed in-range index is unchanged; what remained of the old wording was `cluster_evidence()`, the section 0 cluster key: it printed "parameter array (length as modelled, index assumed in bounds)" -- a contradiction beside "length 0 as modelled". It now prints the observed index when there is one: `... (length as modelled, observed index negative)`, `... (length as modelled, observed index past the modelled length)`, or plain `... (length as modelled)`. MEASURED on doWhy: the report said "assumed in bounds" **2 -> 0** times; the **41** findings stay, in **3** rows (30 negative + 10 plain + 1 past the modelled length) where there were **2** rows (31 + 10); the sidecar carries the new `cluster_evidence` on every row.

**S3 -- `TAINT-ABORT` IS ITS OWN FAMILY; `UNSUPPORTED` STAYS AS THE RESERVED GENERIC ONE.** A tainted value that may reach an abort/panic sink used to be filed `UNSUPPORTED` (0.1.50 moved 111 such rows there), a family whose code means "the analyser could not parse this". It is now `TAINT-ABORT` (title `TaintedAbort`, property "a tainted value may reach abort/panic"), with reason codes `TAINT-ABORT.may-parameter` / `.may-source` / `.unwitnessed` / `.witnessed`; `FUnsupported` stays in the roster, its contract text now says RESERVED since 0.1.53. MEASURED on doWhy: `UNSUPPORTED` **111 -> 0**, `TAINT-ABORT` **0 -> 111** (89 functions, 41 files, all `TAINT-ABORT.may-parameter`). This row is a COUNT-ACCOUNTING change -- see below for the severity shift it carries.

**S4 -- `findings_actionable` AND THE STEP BUDGET ARE IN THE SUMMARY, AND THE REPORT SAYS SO ON PAGE ONE.** `summary.json` carries `max_steps` (the per-function budget in force, **2000**) and `findings_actionable` (`findings - findings_budget`), and the section 0 cluster table opens with "**Coverage limit, not defects:** N of the M findings are `BUDGET-EXCEEDED` coverage reports (the per-function step budget `max_steps=2000` ran out in K function(s)); `findings_actionable` = A." (or, when none ran out, "None of the M findings is a `BUDGET-EXCEEDED` coverage report ... `max_steps=2000`"). MEASURED on doWhy: `findings_budget` **184**, `budget_functions` **181**, `findings_actionable` **1109** = 1,293 - 184.

**S5 -- `families` CARRIES THE PROJECT / TEST / DEPENDENCY SPLIT.** Every entry of `families` in `summary.json` now carries `project`, `test` and `dependency` beside `total` / `certain` / `unknown`, from the same scope rule as the report's family table, so a caller does not add the Markdown rows up to recover it. On doWhy every row is `project = total`, `test = 0`, `dependency = 0` (the default excludes the 177 test-scope findings).

**S6 -- THE CLUSTER KEY IS IN THE SIDECAR, AND THE SUMMARY COUNTS THE CLUSTERS.** Every `_findings.jsonl` row now carries `cluster_message`, `cluster_evidence`, `cluster_id` (`C1`..`C172`) and `cluster_size` (the cluster's total across all scopes, equal to the rows sharing the key); the report's section 0 table has a `Cluster` column whose id is that `cluster_id`; and `summary.json` carries `clusters` (**172**) with `clusters_project` (**172**), `clusters_test` (**0**) and `clusters_dependency` (**0**) (a cluster is counted in a scope when it has at least one finding there). The grouping is computed once in the public `@app.finding_clusters`, which the report, the summary and the sidecar all read. MEASURED on doWhy: sidecar rows carrying the cluster key **0 -> 1,293**; distinct `cluster_id` **172**, equal to the section 0 rows; every `cluster_size` equals the rows sharing its key.

**WHAT CHANGED IN COUNT ACCOUNTING (the same findings, counted or graded differently; these are NOT coverage gains):**

**A1 -- THE 111 ABORT-SINK ROWS MOVED FROM `UNSUPPORTED` TO `TAINT-ABORT`, AND THEIR SEVERITY MOVED FROM `warning` TO `error`.** A may-reach-abort claim fails closed: `findings_error` **995 -> 1,106** (+111) and `findings_warning` **296 -> 185** (-111) on doWhy; `findings` stays **1,293** and `info` stays **2**. Nothing became a finding or stopped being one.

**A2 -- THE SECTION 0 CLUSTER TABLE GREW BY ONE ROW, 171 -> 172, BECAUSE OF THE S2 SPLIT.** `UNSUPPORTED` **3 -> `TAINT-ABORT` 3** rows is a rename; `TAINT-INDEX` **153 -> 154** is the 31-finding "assumed in bounds" row splitting into 30 negative + 1 past the modelled length, with the other "assumed in bounds" row becoming the plain 10-finding parameter-array row.

**THE PUBLISHED INTERFACE CHANGES, AND THESE NOTES DECLARE IT.** `FindingKind` gains one variant -- `FTaintAbort` -- so a consumer that matches `FindingKind` exhaustively has to name it; `scripts/qa/release_interface.mjs` finds **1** break a consumer can see, `FindingKind`, and it is named here. `src/app` gains the public struct `FindingCluster` and the public function `finding_clusters` (new declarations, not breaks); `render_report` gains three optional labelled parameters (`analyzer_version~ String = ""`, `command_line~ String = ""`, `run_max_steps~ Int32 = 2000`), so existing callers keep working; `ReportInput` is unchanged.

**MODELLING SUGGESTIONS THAT 0.1.53 DOES NOT IMPLEMENT, NAMED AS LIMITS.** The advice also asked for deeper abstract modelling: loop-push length tracking (`src/gcm/independence_test.mbt` fixture helper), Option equality guards (`distribution_change.mbt:295` `unwrap()` under `original_parents_are_none != new_parents_are_none` -- the `NONE-DEREF` claim is `NONE-DEREF.unknown`), the `k >= 1` constructor domain, a mutable assignment inside a `match` arm, and optional-array length differences. These are limits of the abstract interpreter (`EvaState.none` tracks a name, not a value; match arms are not refined), not report wording, and changing them is not a 0.1.53 change; `docs/design.md` section 11 lists them. What WAS already done before 0.1.53: the parameter-array message (0.1.51) and the Int32 product overflow claim (`INTEGER-OVERFLOW` unknown -- 0.1.52).

**MEASURED, BEFORE AND AFTER, ON `riantr/moonbit_dowhy@0.0.125`.** Before: the released 0.1.52 binary (`197a3cd` tree); after: this tree. Command: `analyze --dir ... --funnel --metrics`. Findings **1,293 -> 1,293** (project 1,293, test excluded 177, dependency 0); error / warning / info **995 / 296 / 2 -> 1,106 / 185 / 2**; certain / unknown **3 / 1,290 -> 3 / 1,290**; dynamic **299** and abstract **1,116** (both unchanged); `BUDGET-EXCEEDED` **184** in **181** functions; `trace_events` **3,412,723**, `steps` **577,743**, `taint_sinks` **122**, `range_vars` **1,372**, `files` **229**, `functions` **3,643**, `statements` **26,490** (all unchanged); `elapsed_ms` **24,315 -> 22,752** (the machine). Project families before -> after: `INDEX-OOB` **454**, `TAINT-INDEX` **407**, `BUDGET-EXCEEDED` **184**, `INTEGER-OVERFLOW` **132**, `UNSUPPORTED` **111 -> 0**, `TAINT-ABORT` **0 -> 111**, `UNREACHABLE` **2**, `DIVISION-BY-ZERO` **1**, `NONE-DEREF` **1**, `INFINITE-LOOP` **1**. The before and after sidecars, summaries and reports are pinned under `docs/qa/round14/` with the probes (59 checks); `docs/qa/STATUS_2026-12-13.md` section 25 has the full tables.

**THE ECOSYSTEM BASELINE WAS REWRITTEN FOR THE NEW FAMILY AND SEVERITY, AND THE TOTALS DID NOT MOVE.** `docs/qa/ecosystem/baseline.json` was re-measured (2026-12-17): `moonbitlang/x@0.5.9` **307** findings (error 266 -> 267, warning 33 -> 32, `TAINT-ABORT` 1, `findings_actionable` 285, `clusters` 53), `moonbitlang/async@0.22.11` **165** (error 107 -> 110, warning 57 -> 54, `TAINT-ABORT` 3, `findings_actionable` 165, `clusters` 71), `moonbitlang/lexer@0.4.5` **3** (unchanged; `clusters` 3); the new numeric fields (`max_steps`, `findings_actionable`, `clusters*`) and the new sidecar sha256 are recorded in the baseline. `ecosystem_regression.mjs` PASS (3 comparisons, 0 differences), `ecosystem_regression_falsify.mjs` **16** assertions, 0 failures.

**THE BOOKKEEPING.** `moon test src/app` reads **614 passed, 0 failed** on native, wasm and js (**610 -> 614**; the new `qa_round14_wbtest.mbt` holds four tests, and three existing test files were updated deliberately where the model changed: `eva_test.mbt`, `qa_round10_wbtest.mbt`, `qa_round11_wbtest.mbt`). `root_package.mjs` reads **137 passed, 0 failed** (was **124**: the 13 new checks -- S1 identity, S4 budget and actionable, S5 family scope split, S6 cluster key and the section 0 join). The self-scan row reads **98 files, 1,745 functions, 15,438 statements, 1,116,381 events, 286,558 steps, 167 L2 findings, 358 findings (project 358, test excluded 29), 3 dead, 1 unreachable, 3 infinite-loop, 29 taint sinks and 646 range_vars** (97 files / 1,739 functions / 15,261 statements / 1,115,542 events / 286,340 steps / 181 L2 findings / 372 findings at v0.1.52); its six runs read **5,297 ms to 6,514 ms** (6,259 / 6,046 / 5,868 / 5,297 / 6,514 / 5,919 ms). The register reads **296 claims** (was 310), 151 rows (was 151), `selfscan_register.mjs` PASS (311 passed) -- the move is the cluster grouping moving from `report.mbt cluster_table` (41 `INDEX-OOB`) to `report.mbt finding_clusters` (27 `INDEX-OOB`): 310 - 41 + 27 = 296, and the L2 finding count moves with it (181 -> 167). The local gate is **81 passed, 0 failed, 0 unknown**.

### What changed in 0.1.52

**THE QA TOOL'S NAME AND VERSION ARE IN EVERY OUTPUT FILE NAME.** A suggestion from the moonbit_causalnex QA round (2026-12-18): the output stem carried only `<module>_<version>` — the analysed target's — so a result file could not say which QA tool and version produced it, and two versions of the tool run over the same tree wrote the same names. Since 0.1.52 every output stem ends with `lunaflow-<tool version>`: `riantr_causalnex_0.1.1_lunaflow-0.1.52.md`, `..._lunaflow-0.1.52_summary.json`, `..._lunaflow-0.1.52_findings.jsonl`, `..._lunaflow-0.1.52_counterexamples.jsonl`, `..._lunaflow-0.1.52_trace.jsonl` (or one `..._lunaflow-0.1.52_<package>_trace.jsonl` per package) and `..._lunaflow-0.1.52_contracts_template.txt`. The target module and its version stay at the front; the tag at the end names the QA tool and its version. MEASURED on the fixture: `local_module_0.0.0_lunaflow-0.1.52.md`, `local_module_0.0.0_lunaflow-0.1.52_summary.json`, `local_module_0.0.0_lunaflow-0.1.52_findings.jsonl`, `local_module_0.0.0_lunaflow-0.1.52_root_trace.jsonl`; the self-scan writes `riantr_LunaFlow_0.1.52_lunaflow-0.1.52.md` and one `riantr_LunaFlow_0.1.52_lunaflow-0.1.52_<package>_trace.jsonl` per package.

**THE VERSION IN THE TAG IS THE COMPILED CONSTANT, PINNED TO `moon.mod`.** `src/command/command.mbt` holds `tool_version()` (`"0.1.52"`) and `tool_tag()` (`"lunaflow-" + tool_version()`); `scripts/qa/root_package.mjs` runs the built binary, asserts the produced report name ends with `_lunaflow-<moon.mod version>.md`, and asserts the source constant equals the manifest version — so a release that bumps `moon.mod` without bumping the constant goes red. `root_package.mjs` reads **124 passed, 0 failed** (was **122**: the two new checks).

**THE QA HARNESS FOLLOWED THE NAMES.** `scripts/qa/tool_tag.mjs` is the one place the tag is computed (`lunaflow-<moon.mod version>`); the harness scripts that named a fresh output (`root_package.mjs`, `e2e.mjs`, `gherkin.mjs`, `counterexamples.mjs`, `counterexamples_falsify.mjs`, `deep_nesting_probe.mjs`, `depth_sweep.mjs`) now build the stem through `stamped()`; `e2e.mjs` takes the resolved target version out of the name before the tool tag, and `depth_sweep.mjs` — which had been reading a pre-tag name and silently printing `-1`s — reads the report again. `counterexamples.mjs --artefacts` reads the stem from the directory's own report file instead of assuming this tree's tag, so the published 0.1.51 artefact (whose names carry no tag) is still checked. The harness population reads **87** (was **86**: `tool_tag.mjs` is the new file). `gherkin.mjs` **7/7**, `e2e.mjs` **70/70**, `counterexamples.mjs` **52/52**, `deep_nesting_probe.mjs` **2/2**, `selfscan_register.mjs` **311/311**, `published_items.mjs --registry-only` **16 passed**.

**THE COMMITTED `reports/` CORPUS WAS NOT RENAMED.** It is a historical snapshot written by 0.1.51 and earlier, and its names are what the analyser wrote then; `scripts/verify.mjs` and `scripts/qa/readme_table.mjs` keep matching it, and new runs over the same recipe write the tagged names beside it. The self-scan row moved with the two new functions: **15,259 → 15,261** statements, **1,737 → 1,739** functions, `events` **1,115,536 → 1,115,542**, `steps` **286,337 → 286,340**, `cfg_functions` **1,127 → 1,129** of 1,129; every finding count is unchanged (97 files, 181 L2 findings, 372 findings, 3 dead, 1 unreachable, 3 infinite-loop, 29 taint sinks, 639 range vars, VCs 2 / 1 / 3); six runs read **4,809 ms to 5,550 ms** (5,120 / 5,026 / 4,974 / 5,235 / 5,550 / 4,809 ms). The tests stay **610 passed, 0 failed** on native, wasm and js. The local gate is **81 passed, 0 failed, 0 unknown**. The published interface is unchanged (no new or removed public declaration in `src/app`).

### What changed in 0.1.51

**THE CAUSALNEX QA A SECOND TIME: SEVEN REVISION SUGGESTIONS ON ENTRY SOURCE, OBSERVED-IN-RANGE, PARAMETER BOUNDS, L2 MAY-CLAIMS, TEST SCOPE, COUNTEREXAMPLE COVERAGE AND CFG COVERAGE, EACH ACTED ON, TESTED AND MEASURED BEFORE AND AFTER ON THE SAME TREE. 0.1.51 IS THE RELEASE THAT TAGS EVERY FINDING WITH ITS ENTRY SOURCE (`standalone_synthesized` / `public_entry` / `test_entry`) AND TREATS A PRIVATE HELPER'S SYNTHESIZED ENTRY AS A MAY-CLAIM, STOPS CALLING AN OBSERVED IN-RANGE INDEX A FINDING, CALLS A SYNTHESIZED OUT-OF-RANGE INDEX OUT-OF-BOUNDS INSTEAD OF ASSUMING IT IN BOUNDS, MAKES EVERY L2-EVA FINDING UNDECIDED WITH `may-*` / `proven-*` REASON CODES, EXCLUDES TEST SCOPE FROM THE DEFAULT REPORT AND SUMMARY WITH `--include-tests` TO INCLUDE IT, COUNTS `BUDGET-EXCEEDED` APART FROM `counterexamples_requested` AND MINIMISES TAINT-INDEX FINDINGS WITH THEIR TRIGGERING ARGUMENTS, AND MODELS THE WHOLE CFG BY DEFAULT (1,427 OF 1,427 ON CAUSALNEX) -- and the causalnex findings fall from 422 to 365 while the certain count falls from 189 to 0.**

**THE PUBLISHED INTERFACE CHANGES, AND THESE NOTES DECLARE IT.** `pub(all) struct MinimizeResult` gains `budget : Int32` (the `BUDGET-EXCEEDED` rows counted apart), so a consumer that constructs it as a struct literal has to name the field. New public functions: `entry_source_of`, `entry_source_of_func`, `func_is_exported`, `Finding::with_entry_source`, `Finding::as_standalone_may` and `Finding::entry_source_tag`; `render_report` gains two optional parameters (`include_tests?`, `test_out?`), which do not break a caller; `Finding` gains the private field `entry_source`. `scripts/qa/release_interface.mjs` finds **1** break a consumer can see, `MinimizeResult`, and it is named here.

**S1 -- EVERY FINDING CARRIES ITS ENTRY SOURCE.** `Finding` gains `entry_source`, `Finding::with_entry_source`, `Finding::as_standalone_may` and `Finding::entry_source_tag`, and `scope.mbt` derives it from the function: `test_entry` for a test file, `public_entry` for a `pub` function, `standalone_synthesized` otherwise (`entry_source_of_func` / `entry_source_of`, with `func_is_exported` public). A dynamic `certain` finding whose entry is `standalone_synthesized` is downgraded to undecided (the same degradation is applied by the funnel's deduplication, where a public copy replaces an unknown standalone copy, and by the counterexample replay). The JSONL `entry` field is the three-valued tag when the finding carries one. MEASURED on causalnex after: `public_entry` **185**, `standalone_synthesized` **180**; of the 72 witnessed dynamic `TAINT-INDEX` rows, **21** are standalone and **51** public.

**S2 -- AN OBSERVED IN-RANGE INDEX IS NOT A FINDING.** In the dynamic interpreter, when the observed index is inside the modelled array the `TAINT-INDEX-RANGE` finding is not pushed at all (the former `observed-in-range` row is retired). MEASURED on causalnex project scope: `TAINT-INDEX-RANGE` **20 -> 0** (the **6** observed-in-range rows are gone; the **14** assumed-in-bounds rows are moved by S3).

**S3 -- A SYNTHESIZED OUT-OF-RANGE INDEX IS A `TAINT-INDEX` OUT-OF-BOUNDS CLAIM.** The same interpreter branch now pushes `Finding::new(FTaintIndex, ...)` with the evidence "observed index is negative" or "observed index is past the modelled length" when the observed index is negative or past the modelled length -- for parameter arrays and local arrays alike -- and no "index assumed in bounds" text. MEASURED on causalnex project scope: `TAINT-INDEX` **119 -> 133** (+14, exactly the parameter-assumed-in-bounds rows; the standalone ones stay undecided under S1), and a round-11 whitebox test is updated to pin the new `TAINT-INDEX` semantics.

**S4 -- L2-EVA IS A MAY-CLAIM, NOT A CERTAIN ONE.** Every L2/EVA finding is `Finding::undecided` and `witnessed` is `no`; the reason codes say which claim was made -- `INDEX-OOB.may-out-of-bounds` / `.proven-out-of-bounds` / `.witnessed`, `INTEGER-OVERFLOW.may-overflow` / `.proven-overflow` / `.witnessed`, `DIVISION-BY-ZERO.may-zero` / `.proven-zero` / `.witnessed` -- and the assumption texts say "may". `certain` is kept for findings with a witness or a static proof outside L2-EVA. MEASURED on causalnex: `INDEX-OOB` **94** (all `may-out-of-bounds`, unknown), `INTEGER-OVERFLOW` **61** (58 `may-overflow` + 3 `proven-overflow`, all unknown), `DIVISION-BY-ZERO` **1** (`may-zero`, unknown); L2-EVA rows **157**, of which **0** certain; before/after certain **164 -> 0** in project scope.

**S5 -- TEST SCOPE IS EXCLUDED FROM THE DEFAULT OUTPUT.** `--include-tests` is the new explicit flag; without it the report's tables, the summary's counts and the console exclude test-scope findings and publish `findings_test_excluded` (48 on causalnex), `include_tests: false`, and a line in §10.1 saying how many test-scope findings were excluded and how to include them. `dead_code` / `unreachable` in the summary are scoped the same way. MEASURED on causalnex: default findings **365** (project **365**, test **0**), `findings_test_excluded` **48** (the test scope was **51** before, 3 rows retired by S2); with `--include-tests` the total is **413**.

**S6 -- COUNTEREXAMPLE COVERAGE.** `BUDGET-EXCEEDED` is counted apart from `counterexamples_requested` (`budget` in the summary, the console, §5.12 and the reconciliation table, where `requested + not_input + budget == total` and `minimised + without + not_minimised + skipped == requested`); every `TAINT-INDEX` / `TAINT-INDEX-RANGE` finding with concrete candidate inputs is minimised by default, including the undecided ones, and the minimal input keeps the triggering argument (`-1`, negative index) instead of a meaningless `[0]`. MEASURED on causalnex: requested **172 -> 73**, reproduced **8 -> 72**, unreproduced **3 -> 0**, not minimised **161 -> 1** (the undecided `INFINITE-LOOP`), not input **250 -> 218**, budget **74** counted apart, tried **92 -> 166**; the 72 minimised rows include `convert_realisations` with `-1`, `parse_float` with `-1`s, `get_cut` with `ind = -1` and `select_rows` with `[-1]`.

**S7 -- CFG COVERAGE IS FULL BY DEFAULT.** `--max-cfg-functions` defaults to **0** (all functions); the summary and console always print `cfg_functions`, `cfg_universe` and `unsupported_functions`, and `contracts_found`, `vcs_status`, the cluster tables and the full reconciliation are kept. MEASURED on causalnex: `cfg_functions` **600 -> 1,427 of 1,427**; `unsupported_functions` **608** (unchanged, still printed); `contracts_found` **0** and `vcs_status` `skipped_no_contracts` unchanged.

**MEASURED, BEFORE AND AFTER, ON `moonbit_causalnex@0.1.1`.** Before: the released 0.1.50 binary (`5452dbc` tree, binary from v0.1.50); after: this tree. Command: `analyze --dir ... --level 2 --funnel --counterexamples --per-package`. Findings **422 -> 365** (project **371 -> 365**, test **51 -> 0** excluded **48**, dependency 0); error / warning / info **311 / 111 / 0 -> 289 / 76 / 0**; certain / unknown **189 / 233 -> 0 / 365**; dynamic **172 -> 147**, abstract **250 -> 218**; `BUDGET-EXCEEDED` **83 -> 74** (74 distinct functions); `taint_sinks` **88 -> 79**; trace events **1,471,251** and steps **212,290** unchanged; wall time **12,115 ms -> 9,561 ms**; statements, functions, files, unsupported statements and expressions unchanged (114 files, 1,976 functions, 13,966 statements, 16 unsupported statements, 37 unsupported expressions). Project-scope families before -> after: `TAINT-INDEX-RANGE` **20 -> 0**, `TAINT-INDEX` **119 -> 133**, `INDEX-OOB` **94 -> 94**, `INTEGER-OVERFLOW` **61 -> 61**, `DIVISION-BY-ZERO` **1 -> 1**, `INVALID-CAST` **1 -> 1**, `INFINITE-LOOP` **1 -> 1**, `BUDGET-EXCEEDED` **74 -> 74**. The before and after sidecars, reports, summaries and counterexample dumps are pinned under `docs/qa/round12/` with the probes; `docs/qa/STATUS_2026-12-13.md` section 23 has the full tables.

**THE BOOKKEEPING.** `moon test src/app` reads **610 passed, 0 failed** on native, wasm and js (**603 -> 610**; the new `qa_round12_wbtest.mbt` holds seven tests, and five existing test files were updated deliberately where the model changed: `verdict_wbtest.mbt`, `qa_round11_wbtest.mbt`, `qa_round10_wbtest.mbt`, `minimize_wbtest.mbt`, `interp_hole_wbtest.mbt`). The self-scan row reads **97 files, 1,737 functions, 15,259 statements, 1,115,536 events, 286,337 steps, 181 L2 findings, 372 findings (project 372, test excluded 29), 3 dead, 1 unreachable, 3 infinite-loop, 29 taint sinks and 639 range_vars** (96 files / 1,725 functions / 15,028 statements / 1,115,880 events / 181 L2 findings / 398 findings at v0.1.50); its six runs read **3,463 ms to 4,297 ms**. The register reads **310 claims** (was 341), 151 rows (was 178), `selfscan_register.mjs` PASS (311 passed), `counterexamples.mjs` PASS (52 passed) -- the move is the default exclusion of the 29 test-scope rows. The one frozen probe claim a later rule takes back is named in `workbuddy_corpus_check.mjs` (`p5_int32_operand`: `TAINT-INDEX-RANGE` at line 10, retired by S2 since 0.1.51) and the check stays exact for every other claim (121/121), its falsifier 55/55. The ecosystem baseline was rewritten (measured 2026-12-17): `moonbitlang/x@0.5.9` findings **314 -> 307**, `moonbitlang/async@0.22.11` **172 -> 165**, `moonbitlang/lexer@0.4.5` **3 -> 3**, `ecosystem_regression.mjs` PASS (3 comparisons, 0 differences).

### What changed in 0.1.50

**THE OPENSSL QA ROUND: TEN MODELLING AND REPORT SUGGESTIONS FROM THE AGENT THAT READ THE ANALYSER OVER `moonbit_openssl`, EACH ACTED ON, TESTED AND MEASURED BEFORE AND AFTER ON THE SAME TREE. 0.1.50 IS THE RELEASE THAT KEEPS COMPILER INTRINSICS OUT OF THE C ADDRESS SPACE, MODELS A CALLER-SUPPLIED ARRAY AS LENGTH N WITH THE INDEX ASSUMED IN BOUNDS, TREATS `raise` AS PATH TERMINATION, GIVES `@random` A FRESH VALUE PER CALL, TRACKS TYPED LITERALS AND BITWISE/MODULO/SHIFT RANGES, MAKES `certain` MEAN WHAT IT SAYS WITH STABLE REASON CODES AND A CLUSTER TABLE AT THE TOP OF THE REPORT, SPLITS TEST SCOPE OUT OF THE PROJECT TOTAL, AND ATTRIBUTES THE STEP BUDGET TO THE ENTRY FUNCTION THAT OWNS IT -- and the openssl findings fall from 3,185 to 2,868 while the FFI address findings fall from 337 to 0.**

**THE PUBLISHED INTERFACE CHANGES, AND THESE NOTES DECLARE IT.** `pub(all) enum ExprKind` gains one variant -- `ETypedInt(Int64, String)` -- so a consumer that matches `ExprKind` exhaustively has to name it. `Finding` gains six new public functions (`reason_code`, `assumption`, `witnessed`, `model_state`, `cluster_message`, `cluster_evidence`) and the package gains `is_test_helper_file`; new public functions are not breaks. `scripts/qa/release_interface.mjs` finds **1** break a consumer can see, `ExprKind`, and it is named here.

**S1 -- A COMPILER INTRINSIC IS NOT A C ADDRESS-SPACE CALL.** A binding whose symbol starts with `%` or `moonbit_rt_` (`%fixedarray.make`, `%fixedarray.make_uninit`, `%identity`, `moonbit_rt_init_ip_addr`, ...) is no longer treated as a C call whose slot 0 might carry a pointer; slot 0 of those intrinsics is a count. Both FFI walkers and both address-collection loops skip them, and the remaining `FFI-ADDRESS-UNKNOWN` / `FFI-ADDRESS-CONFLICT` findings are undecided instead of certain. MEASURED on `moonbit_openssl`: `FFI-ADDRESS-UNKNOWN` **335 -> 0**, `FFI-ADDRESS-CONFLICT` **2 -> 0**, `FFI-USE-AFTER-MOVE` **1 -> 0** (the intrinsic move was never a C move).

**S2 -- A CALLER-SUPPLIED ARRAY HAS SYMBOLIC LENGTH N.** An index into a parameter array is assumed to be inside `[0, N)`; it is no longer reported as a witnessed or certain out-of-range index, and the dynamic layer suppresses `RANGE-VIOLATION` for that index. It reads `TAINT-INDEX-RANGE.parameter-assumed-in-bounds` (undecided, with the assumption in the message) when it is not witnessed, and the certain in-range message now says "inside the modelled array" with a reason code. Local and computed arrays keep the ordinary `TAINT-INDEX` / `RANGE-VIOLATION` behaviour; a round-11 whitebox test pins both sides. MEASURED: `TAINT-INDEX` **772 -> 636** (-136), `TAINT-INDEX-RANGE` **23 -> 132** (+109: 102 `parameter-assumed-in-bounds` and 30 `observed-in-range`).

**S3 -- `raise` IS PATH TERMINATION.** The dynamic interpreter tracks a per-trial `raised` flag: statements after a `raise`, loop iterations and calls stop once it is set, a `catch` saves/clears/restores it, and it resets per trial. The abstract layer already refined `if len < 0 { raise }` to `len >= 0`; a round-11 whitebox test now pins the dynamic side and the abstract refinement together.

**S4 -- `@random` IS A FRESH VALUE PER CALL, NOT A CONSTANT.** Premise corrected by measurement: 0.1.49 did not model `@random.uint32()` as 0 -- it returned `VUnknown`, and a comparison with a typed byte literal was unmodelled, so `while octet == 0` still ran to the iteration cap. The interpreter now returns a deterministic fresh value per call (the call ordinal, the trial, and a fixed constant) for `@random.{uint32, uint64, int32, next_uint32, next_uint64, next_int32}`, models `to_byte` (`& 255`), and compares a byte literal with `VInt`; a loop over `@random` now terminates and stays deterministic across runs.

**S5 -- TYPED LITERALS AND BITWISE / MODULO / SHIFT RANGES.** `256U`, `0xffU`, `0x00UL` and friends are one `ETypedInt(Int64, String)` literal now; the abstract layer computes unsigned `%`, `&`, `|`, `^`, `<<`, `>>` bounds and interval membership, the interpreter evaluates unsigned arithmetic/comparison, and `to_byte` / `to_int` / `reinterpret_as_int` / `to_uint` / `reinterpret_as_uint` keep the integer range. A table of constant lookups (`x % 256U`, `x & 0xffU`, `x << 8U`) reads clean in both layers while a raw out-of-range index still fires; a round-11 whitebox test pins the table.

**S6 / S7 -- `certain` MEANS CERTAIN, WITH STRUCTURED FIELDS AND STABLE REASON CODES.** Every finding now carries `reason` (a stable `RULE.condition` code, 28 distinct codes on the openssl run), `assumption`, `witnessed` (`yes`/`no`/`static`) and `model_state`, in the JSONL sidecar and through the report helpers (`Finding::reason_code`, `assumption`, `witnessed`, `model_state`, `cluster_message`, `cluster_evidence`). A hedged claim is never certain: `FFI-ADDRESS-*` findings are undecided, `TAINT-INDEX-RANGE` assumed-in-bounds is undecided, and the certain in-range message no longer says "no ... witnessed". On the openssl run the number of `certain` rows whose message hedges ("no ... witnessed" or "If that slot carries an address") is **358 -> 0** (23 `TAINT-INDEX-RANGE` + 335 `FFI-ADDRESS-UNKNOWN`), and distinct message shapes are **94 -> 87**.

**S8 -- TEST SCOPE, AND BUDGET AS A COVERAGE NUMBER.** A module's own `*_test.mbt` / `*_wbtest.mbt` findings are the **test** scope, separate from **project**; the summary publishes `findings_test` and `budget_functions` (the number of distinct functions whose claim is `BUDGET-EXCEEDED`), the family table and section 10.1 carry a Test column, and section 2 states the budget-undecided functions by name (109 on openssl, 118 `BUDGET-EXCEEDED` rows). On openssl: project **573**, test **21**, dependency **2,274**.

**S9 -- THE CLUSTER TABLE IS AT THE TOP OF THE REPORT.** Section 0 groups every distinct finding by rule, reason code, message shape and evidence shape: 0.1 project and test findings (594 findings grouped into 35 table rows: 573 project + 21 test) and 0.2 dependency findings separately (2,274 findings grouped into 262 rows). The table is rendered from the same deduplicated set as section 10.1 and the sidecar.

**S10 -- THE BASELINE IS STURDIER AND THE BUDGET NAMES ITS OWNER.** A run on the default `_build/qa/lunaflow` now prints a `NOTE` that it overwrites the previous report and that `--out <dir>` keeps runs separate. Budget attribution is fixed for open defect 4.1: a `BUDGET-EXCEEDED` claim names the ENTRY function whose trial owns the step counter (file, line and function name), not the innermost callee that happened to be executing. Per-frame budget isolation was tried and reverted: in a single-variable test it amplified work and dropped the doubleML full run's taint sinks from 283 to 21 (below the 60 floor), so the shared per-trial counter stays and only the attribution changed. The fix is deterministic: two runs with the final binary produce identical sidecars.

**MEASURED, BEFORE AND AFTER, ON `moonbit_openssl@0.1.0`.** Before: the released 0.1.49 binary (`32fde03`); after: this tree. Command: `analyze --dir ... --level 2 --funnel --counterexamples --per-package`. Findings **3,185 -> 2,868** (-317); by scope (the old project count held test files; normalised) project **668 -> 573**, test **32 -> 21**, dependency **2,485 -> 2,274**; error / warning / info **2,578 / 259 / 348 -> 2,478 / 372 / 18**; certain / unknown **1,953 / 1,232 -> 1,574 / 1,294**; dynamic **559 -> 542**, abstract **2,626 -> 2,326**; `BUDGET-EXCEEDED` **112 -> 118** (109 distinct functions); trace events **3,562,564 -> 2,806,287**, steps **375,179 -> 322,442**, wall time **55,618 ms -> 19,238 ms**; statements, functions, files, CFG functions and unsupported statements unchanged (1,591 files, 16,227 functions, 86,679 statements, 600 of 7,546 CFG functions, 3,372 unsupported statements); unsupported expressions **7,596 -> 7,593**, unsupported functions **3,192 -> 2,973**. The triage of the 2,868 after-findings reads **1,170** model artifacts (may-claims from synthesized inputs and assumed parameter arrays, plus the FFI ownership/conflict families), **131** coverage gaps (118 `BUDGET-EXCEEDED` + 12 `UNSUPPORTED` + 1 capped `INFINITE-LOOP`) and **1,567** sites that need source reading (836 `INTEGER-OVERFLOW`, 560 `INDEX-OOB`, and the witnessed/static families). The before and after sidecars are pinned under `docs/qa/round11/` with the triage probes; `docs/qa/STATUS_2026-12-13.md` section 22 has the full tables and the three-bucket reasons.

**THE BOOKKEEPING.** `moon test src/app` reads **603 passed, 0 failed** on native, wasm and js (**592 -> 603**; the new `qa_round11_wbtest.mbt` holds ten tests, and the other tests were updated deliberately where the model changed). The self-scan row reads **96 files, 1,725 functions, 15,028 statements, 1,115,880 events, 286,300 steps, 181 L2 findings, 398 findings (project 369 + test 29), 0 dead, 0 unreachable, 2 infinite-loop, 31 taint sinks and 637 range_vars** (94 files / 1,693 functions / 14,396 statements / 1,137,282 events / 136 L2 findings / 333 findings at v0.1.49); its six runs read **2,421 ms to 2,641 ms**. The register reads **341 claims** (was 276), 178 rows, `selfscan_register.mjs` PASS (365 passed) -- the move is the entry-function budget attribution (78 new entry rows, 6 callee rows leave) and `cluster_table`'s own claims. The ecosystem baseline was rewritten (measured 2026-12-17): `moonbitlang/x@0.5.9` findings **295 -> 314**, `moonbitlang/async@0.22.11` **173 -> 172**, `moonbitlang/lexer@0.4.5` **3 -> 3**, `ecosystem_regression.mjs` PASS (3 comparisons, 0 differences).

### What changed in 0.1.49

**THREE QA PASSES: THE LITERAL SUFFIX, THE PIPE, AND THE CAUSALNEX QA. 0.1.49 IS THE RELEASE THAT READS THE `UL` SUFFIX AND HEX `_` SEPARATORS AS PART OF THE LITERAL, READS `x |> f` AS A CALL, AND MAKES THE ANALYSER'S VERDICTS HONEST — an unmodelled loop body makes the iteration cap undecided, the abstract layer's may-claims are `unknown` not `certain`, a product relation suppresses the loop-bound divisor, test assertion helpers are not findings, §5.12 states its full partition, and the console and summary publish `contracts_found`, `vcs_status`, `cfg_functions`, the per-family confidence split and the counterexample counts — and the 70-project corpus's unsupported expressions fall from 1,313 to 1,015 while its findings fall from 1,871 to 1,797.**

**THE PUBLISHED INTERFACE GAINS, AND NO CONSUMER BREAKS.** The `.mbti` gains `functions_with_unsupported` (a new public function) and `AbsContext.premises` (a field of a plain `pub struct`, private outside the package). `scripts/qa/release_interface.mjs` finds **0** breaks a consumer can see against `v0.1.48`, so these notes declare none.

**THE SEVENTH PASS: THE `UL` SUFFIX AND HEX `_` SEPARATORS BELONG TO THE LITERAL.** `take_int_suffix` takes the two-character `UL` in one step, the hex scan accepts `_` separators, and `int_literal_type` returns `UInt64` for a `UL` literal. MEASURED on the corpus: `unsupported_statements` **557 → 343** (−214), `unsupported_expressions` **1,313 → 1,103** (−210), findings **1,871 → 1,877** (+6), abstract findings **1,227 → 1,230** (+3), statements **79,286 → 79,205** (−81), events **3,670,618 → 3,691,071** (+20,453), steps **715,766 → 716,066** (+300), tests **561 → 566**.

**THE EIGHTH PASS: THE PIPE OPERATOR IS A CALL.** `left |> f` becomes `ECall(f, [left])`, `left |> f(a)` becomes `ECall(f, [left, a])`, the chain is left-associative, a line starting with `|>` continues the expression, and any other right-hand side is declared as an `unmodelled expression` gap with `EUnknown("pipe")`. MEASURED: `unsupported_statements` **343 → 255** (−88), `unsupported_expressions` **1,103 → 1,015** (−88), statements **79,205 → 79,192** (−13), findings **1,877 → 1,878** (+1), abstract findings **1,230 → 1,231** (+1), events **3,691,071 → 3,692,141** (+1,070), steps **716,066 → 716,065** (−1), tests **566 → 577**.

**THE NINTH PASS: THE CAUSALNEX QA — A MAY-CLAIM IS NOT A CERTAIN CLAIM.** The seven suggestions: a `for ... in` whose range bound or iterable is not modelled records one `EvUnsupported` "for-in" event and makes a capped loop's `INFINITE-LOOP` undecided instead of certain (S1); the five L2 may-claim sources carry verdict `unknown` (S2), call-site premise summaries narrow a private callee's parameters and an early return on a length alias bounds the array; `@prod:` / `@nonzero:` facts from `for` and `for-in` bounds suppress `DIVISION-BY-ZERO` when the divisor is a known-nonzero name (S3); assertion helpers in `_test.mbt` / `_wbtest.mbt` are not findings (S4); `l3_status_of` and `contracts_found` / `vcs_status` say when L3 had no contracts (S5); unknown and budget rows are not minimised and §5.12 states its full partition and reconciliation table (S6); §2.1's column is `Finding observations`, the console prints the findings total, severity and verdict distributions, per-family confidence and counterexample counts, and `--contracts-template` writes starting contracts (S7). The gate also found and fixed two things: §5.10's undecided table is bounded by `--max-findings` (the doubleML module report went **410,818 B → 734,240 B** when S2 made the may-claims undecided, and **445,944 B** after the bound; the full run **933,275 → 603,824 B**), and the counterexample checker reads an old §5.12 with no not-minimised sentence as its own contract, so published 0.1.48 stays green. MEASURED on causalnex (level 2, one variable): findings **472 → 409** (−63), abstract **312 → 249** (−63), error / warning / info **364 / 104 / 4 → 327 / 82 / 0**, certain / unknown **341 / 131 → 209 / 200**, events **1,454,130 → 1,500,841** (+46,711), steps **215,521 → 215,697** (+176), `contracts_found` 0 / `vcs_status` `not_run` at level 2 and `skipped_no_contracts` at level 3; §5.12 reads **28** minimised of **160** execution findings, **4** unreproduced, **128** not minimised, **249** not claims about an input, **0** left out, **155** inputs tried (28 + 4 + 128 + 0 = 160; 160 + 249 = 409). On the corpus: findings **1,878 → 1,797** (−81), abstract **1,231 → 1,151** (−80), events **3,692,141 → 3,716,755** (+24,614), steps **716,065 → 715,361** (−704); files, functions, statements and the unsupported counts unchanged; tests **577 → 592**.

**THE TOTALS ACROSS THE THREE PASSES.** On the same 70-project corpus snapshot: `unsupported_statements` **557 → 255** (−302), `unsupported_expressions` **1,313 → 1,015** (−298), findings **1,871 → 1,797** (−74), abstract findings **1,227 → 1,151** (−76), statements **79,286 → 79,192** (−94), events **3,670,618 → 3,716,755** (+46,137), steps **715,766 → 715,361** (−405). `moon test src/app` reads **592 passed, 0 failed** on native, wasm and js (**561 → 592**; three new test files: `uint64_literal_wbtest.mbt`, `pipe_operator_wbtest.mbt` and `qa_round10_wbtest.mbt`, plus one wbtest in `verdict_wbtest.mbt` for the §5.10 bound). The self-scan row reads **94 files, 1,693 functions, 14,396 statements, 1,137,282 events, 285,124 steps, 136 L2 findings, 333 findings, 0 dead, 0 unreachable, 2 infinite-loop, 31 taint sinks and 615 range_vars** (91 files / 1,620 functions / 13,590 statements / 1,002,604 events / 135 L2 findings / 325 findings / 588 range_vars at v0.1.48); its six runs read **2,489 ms to 5,413 ms**. The ecosystem baselines (measured on 2026-12-16) read `moonbitlang/x@0.5.9` findings **306 → 295**, `moonbitlang/async@0.22.11` **197 → 173**, `moonbitlang/lexer@0.4.5` **4 → 3** — `ecosystem_regression.mjs` **PASS (3 comparisons, 0 differences)**, `ecosystem_regression_falsify.mjs` 16 assertions, 0 failures.

### What changed in 0.1.48

**SIX QA PASSES READ CODE THE PARSER USED TO DECLARE AND SKIP. 0.1.48 IS THE RELEASE THAT READS INTERPOLATION HOLES, A FUNCTION HEADER'S `raise` AND `noraise` CLAUSES, `try` EXPRESSIONS, `match` AND `if` IN EXPRESSION POSITION, AND `catch` / `noraise` HANDLER BLOCKS AS ARMS — and the 70-project corpus's unsupported expressions fall from 10,228 to 1,313.**

**THE PUBLISHED INTERFACE CHANGES, AND THESE NOTES DECLARE IT.** `pub(all) enum ExprKind` gains four variants — `EInterp(String, Array[Expr])`, `EMatch(Expr, Array[MatchArm])`, `EIf(Expr, Array[Stmt], Array[Stmt])` and `ECatch(Expr, Array[MatchArm], Array[MatchArm])` — so a consumer that matches `ExprKind` exhaustively has to name the four new arms. `Tok` gains `hole_bodies : Array[(String, Int32)]`, a field of a plain `pub struct`, which a consumer cannot see, so it is not a break. `scripts/qa/release_interface.mjs` finds **1** break a consumer can see, `ExprKind`, and it is named here.

**THE FIRST PASS: THE HOLES ARE READ.** `"v=\{xs[i]}"` arrived as one `TString` whose text held the interpolation, and nothing downstream parsed it. The lexer now hands over each hole's body and source line, and `parse_primary` reads hole bodies as expressions: a token with modelled holes becomes `EInterp(String, Array[Expr])`; a hole that is not modelled stays declared. MEASURED on the corpus: `string interpolation` declarations **5,205 → 850** (−4,355), `unsupported_expressions` **10,228 → 5,873** (−4,355), findings **1,634 → 1,654** (+20), tests **488 → 498**.

**THE SECOND PASS: THE `raise` CLAUSE IS CONSUMED.** A typed `fn f() -> Int raise Error {` had its return type read as `"Int raise Error"`, and a bare `fn main raise {` skipped its whole body. `collect_type` stops a return type at a top-level `raise`, and `parse_fn_head` consumes the clause without modelling exception values. MEASURED: functions **11,494 → 11,501** (+7), statements **76,956 → 77,150** (+194), `unsupported_expressions` **5,873 → 5,821** (−52), findings **1,654 → 1,655** (+1), tests **498 → 504**.

**THE THIRD PASS: `try` IS AN EXPRESSION.** `try e catch { ... }` has the value of `e`, `(e : T)` is consumed as a type ascription, and a header `noraise` clause is consumed; skipped handler bodies are declared under the new shape `noraise handler` instead of turning into a garbage statement. MEASURED: statements **77,150 → 76,857** (−293), `unsupported_statements` **870 → 545** (−325), `unsupported_expressions` **5,821 → 5,630** (−191), findings **1,655 → 1,663** (+8), `noraise handler` **0 → 85**, tests **504 → 516**.

**THE FOURTH PASS: `match` IN EXPRESSION POSITION IS AN `EMatch`.** The **1,692** `match-expression` gaps — whose blocks carried 16,909 arms and 8,233 pattern bindings that no layer read — are parsed into `EMatch(Expr, Array[MatchArm])`, with L2 and the interpreter joining the arms and every expression walker entering them; FFI move tracking is per arm. MEASURED: `match-expression` **1,692 → 0**, statements **76,857 → 79,021** (+2,164), `unsupported_expressions` **5,630 → 3,882** (−1,748), findings **1,663 → 1,751** (+88), tests **516 → 531**.

**THE FIFTH PASS: `if` IN EXPRESSION POSITION IS AN `EIf`.** The **1,698** `if-expression` gaps become `EIf(Expr, Array[Stmt], Array[Stmt])`: the condition is refined true and false in L2, the branch values are joined, and the interpreter runs the taken branch or both when the condition is unknown. MEASURED: `if-expression` **1,698 → 0**, statements **79,021** unchanged, `unsupported_expressions` **3,882 → 2,184** (−1,698), findings **1,751 → 1,867** (+116), tests **531 → 547**.

**THE SIXTH PASS: THE CATCH HANDLER BLOCK IS READ AS ARMS.** `e catch { err => ... }` and `e noraise { b => ... }` were one declared `catch handler` / `noraise handler` shape and a skipped block. They are `ECatch(Expr, Array[MatchArm], Array[MatchArm])` now; a shared `parse_arm_block` reads handler arms without counting them in the `match` inventory, a new `P::stop_arrow_at` stops an arm guard's closing `=>` from being read as an arrow lambda, and the handler arms enter L2, the interpreter and every expression walker. MEASURED: `catch handler` **615 → 35** and `noraise handler` **85 → 12**, `arrow lambda` **330 → 216** (−114; the 118 guards less 4 same-line arms in `moonbit_Ghidra`), string interpolation **573 → 468** (−105), `unmodelled expression` **581 → 582** (+1), statements **79,021 → 79,286** (+265), `unsupported_expressions` **2,184 → 1,313** (−871), findings **1,867 → 1,871** (+4), tests **547 → 561**.

**THE TOTALS ACROSS THE SIX PASSES.** On the same 70-project corpus snapshot: `unsupported_expressions` **10,228 → 1,313** (−8,915), findings **1,634 → 1,871** (+237) — each pass attributed line by line in the QA sections below. `moon test src/app` reads **561 passed, 0 failed** on native, wasm and js (488 at v0.1.47; six new test files: `interp_hole_wbtest.mbt`, `fn_raise_wbtest.mbt`, `try_catch_wbtest.mbt`, `match_expr_wbtest.mbt`, `if_expr_wbtest.mbt`, `catch_handler_wbtest.mbt`). The self-scan row reads **91 files, 1,620 functions, 13,590 statements, 1,002,604 events, 269,369 steps, 135 L2 findings, 325 findings, 0 dead, 0 unreachable, 2 infinite-loop, 31 taint sinks and 588 range_vars** (85 files / 11,469 statements / 851,067 events / 128 L2 / 27 taint sinks at v0.1.47). The ecosystem baselines (measured on 2026-12-15) read `moonbitlang/x@0.5.9` unsupported **1,068 → 540**, findings **296 → 306**; `moonbitlang/async@0.22.11` **2,089 → 1,518**, findings **181 → 197**; `moonbitlang/lexer@0.4.5` **103 → 75**, findings **4** — `ecosystem_regression.mjs` **PASS (3 comparisons, 0 differences)**, `ecosystem_regression_falsify.mjs` 16 assertions, 0 failures.

### What changed in 0.1.47

**THE ANALYSER READ ONE OF MOONBIT'S TWO MULTILINE MARKERS, AND IT COUNTED INTERPOLATION HOLES BY SPLITTING TEXT. 0.1.47 IS THE RELEASE THAT DECLARES THE INTERPOLATIONS IT CANNOT READ, AND READS BOTH `#|` AND `$|` — and the hole counter now asks the lexer, which is the only layer that knows which chunk a `\{` sits in.**

**THE GAP NOBODY COUNTED.** `"v=\{xs[i]}"` arrives as ONE `TString` whose text still holds the interpolation, and nothing downstream parses it: the subscript inside is never an index site, so no rule reports it and no counter mentioned it. `parse_file` now counts the holes from the token stream and reports the total under the shape `string interpolation`. MEASURED on the corpus (70 projects, 1,431 `.mbt` files): **5,205** interpolations, **13** of the 70 projects writing none, **46** of them holding a paired subscript; the corpus's own text holds **5,213** `\{` and the census pattern matches **5,202**, a bar of **+3 / -8** with both sides attributed — eight holes in two projects sit behind an unescaped inner quote, three in one file are regex text. The ecosystem baselines moved by exactly the shape's count in each tree: `moonbitlang/x` **900 → 1,068**, `moonbitlang/async` **1,396 → 2,087**, `moonbitlang/lexer` **74 → 103**, and nothing else in those runs moved.

**THE TWO MARKERS.** The 2024-10-21 language update gave a multiline literal per-line control: `#|` marks a line as raw text, `$|` enables interpolation and escape sequences, and the two may be mixed in one literal. The lexer accepted `#|` only, so a `$|` literal was read as an operator and code, and the counter — which joined the string tokens and split them on `\{` — both invented holes inside raw text and lost the ones inside interpolating text. Now `lex_block_string` accepts both markers per line: a `$|` chunk is unescaped the way a quoted literal is, a `#|` chunk is copied as typed, the count travels on the token (`Tok.holes`) and `interp_gap_count` sums it.

**MEASURED, EACH ON ONE VARIABLE.** This repository's own `interp_gap_test.mbt`: **3 → 0** interpolations — its `\{` are data inside `#|` lines. The corpus: **5,205 → 5,205** over all 70 projects, **13** writing none, **0** errors — it writes no `$|` line and no `\{` on a `#|` line, so the repair is free there. `moonbitlang/async@0.22.11`, the one pinned tree that writes `$|`: interpolations **691 → 692**, and its baseline moved **four** lines, not one — statements **7,759 → 7,764**, steps **18,258 → 18,261**, events **191,948 → 191,964**, unsupported expressions **2,087 → 2,089** — all attributed on that one file with both binaries (old 35 / 215 / 25 / 9 / 29, new 40 / 231 / 27 / 10 / 32; every delta equals the project's). The findings count is **181** on both and the findings sidecar's SHA-256 is unchanged.

**THE NEW PINS ARE POLICED BY A MUTATION.** `src/app/interp_marker_wbtest.mbt` holds four tests; the falsifier (`scripts/qa/byte_literal_falsify.mjs`, **13** checks) swaps in the lexer as it was before both repairs and requires the three `$|` pins to go **red**, while the `#|` pin stays **green** — raw chunks were already right. `block_string_test.mbt` is unchanged and still passes.

**THE BOOKKEEPING.** `moon test src/app` reads **488** passed on native, wasm and js (484). The self-scan row reads **85 files, 11,469 statements, 851,067 events, 128 L2 findings, 0 dead and 27 taint sinks**. `Tok` gained a field; `scripts/qa/release_interface.mjs` finds **0** breaks a consumer can see — a plain `pub struct`'s fields are private outside the package.

### What changed in 0.1.46

**THE ANALYSER SAID "PROVES" ABOUT A PATH THAT LEAVES THE FUNCTION, AND IT FILED CLAIMS NOBODY WITNESSED AS DECIDED ERRORS. 0.1.46 IS THE RELEASE THAT MODELS A `raise` AS THE DIVERGENCE IT IS, THAT KEEPS THE NARROWING OF AN ABORTING GUARD, THAT COUNTS THE ELEMENTS A LOOP TAKES OUT, AND THAT CALLS AN UNWITNESSED CLAIM UNDECIDED — and the four repairs are measured, not asserted.**

**THE SYMPTOM.** MEASURED (2026-12-12) on `riantr/moonbit_image@0.3.15`: the guard

    if i == 0 { raise Failure::Failure("DEFLATE: rep with no prev") }
    let pv = cls[i - 1]

reached the `cls[i - 1]` with `i` **exactly 0** — the facts of the *raising* branch — and the abstract interval **PROVED** the index `-1` out of bounds. It was the **one** finding in that whole run whose wording said "proves", and the guard says `i` is not 0 there.

**THE CAUSE.** The parser read `raise` as an IDENTIFIER and swallowed the rest of the line as an unmodelled tail, so **the one statement that says "this path stops here" was the one statement the analyser could not see**. A branch that raises was therefore read as a branch that FALLS THROUGH, and the facts the raising branch excluded were joined into the state that reaches the code after the `if`.

**THE REPAIR.** The parser has a branch for `raise`, and the divergence test follows it: `raise` has type `!`, it propagates to the CALLER, the code after it does not run, and the facts the raising branch excluded are not joined into the state that does. **THE ASYMMETRY IS THE POINT, AND IT IS NOT THE RULE OF A BRANCH THAT RETURNS:** `raise` leaves the FUNCTION, while `abort`, `panic` and `fail` end the PROGRAM — and the model follows each of them with its own rule.

**THE ABORTING GUARD KEEPS ITS NARROWING.** MEASURED (2026-12-12) on `riantr/moonbit_dowhy@0.0.118`: the division and the modulo after

    if n_splits <= 0 { abort("the number of the splits has to be positive") }

were reported as DIVISION-BY-ZERO — **two** false findings. The join of the aborting branch and the branch that continues threw the narrowing of the guard away, so the divisor's interval was the whole range of an Int32. Now the branch that aborts does not reach the code after the `if`, and the state there is the branch that continues, **refined by the condition** — and the bindings made before the guard are still known, which is what `bool_literal_wbtest.mbt` pins.

**THE COUNT THAT GOES DOWN ENDS THE LOOP.** The abstract layer modelled an array's length as an INTERVAL, grew it by one on a push, and **never shrank it** when an element was taken out — so a loop that emptied its own stack never emptied it in the abstract state, the condition held for the whole abstract input set, and the loop was reported INFINITE-LOOP. MEASURED (2026-12-12) on `riantr/moonbit_dowhy@0.0.118`: the family holds **six** findings and **five** of them are this one shape — a `while` whose condition reads the length of an array and whose body pops that array. Now the removals that shrink the receiver are counted — `pop` takes exactly **one** (the last), `remove` and `remove_at` take **at most one** (the element may not be there), `remove_if` may take **any** number, `clear` empties the array, `truncate(n)` sets the count to `min(old, n)` — and a method that returns a **new** collection (`copy`) does **not** shrink the receiver.

**THE CLAIM NOBODY WITNESSED IS AN UNDECIDED CLAIM.** MEASURED (2026-12-12) on `riantr/moonbit_image@0.3.15`: **89** of the **143** dynamic TAINT-INDEX findings carried an index the analyser could not even compute, and **41** of the **55** dynamic TAINT-ALLOC findings carried a size it could not compute. Every one of them was filed as a decided error, and every one of them rested on a value the analyser made up. Now the strong claim needs a **witness**: an index observed **outside** an array of a known length is still a decided error, an index observed **inside** one is the weaker claim, and a claim whose array has no known length — or whose index is not a number the analyser computed — is **undecided**, and the report says why.

**AND THE REPAIRS ARE PAIRS, NOT SILENCES.** Every one of the four has a CONTROL in the tree: the same index **without** the guard is still reported, a divisor without the guard is still a division by zero, an aborting guard that does **not** exclude zero still reports the division, a loop that takes nothing out is still infinite, and the index observed outside an array of a known length is still a **decided** claim. A repair that silenced the family would silence the control too, and the controls are what say so.

**THE PUBLISHED INTERFACE DOES NOT CHANGE.** The `.mbti` this release publishes is **byte-identical** to the one 0.1.45 published — **27,908** bytes over **1,336** lines — so no consumer's build can break, and `scripts/qa/release_interface.mjs` still finds **0** breaks a consumer can see. The repairs are in the analysis, not in the API.

### What changed in 0.1.45

**THE TRACES WERE ALL HELD IN MEMORY AT ONCE, AND THE PUBLISHED ARTIFACT RAN OUT OF MEMORY WRITING THEM. 0.1.45 IS THE RELEASE THAT WRITES ONE PACKAGE'S TRACE AT A TIME — and 0.1.43 and 0.1.44 are the first releases whose published artifact cannot analyse a large module at all.**

**THE SYMPTOM.** `moonx riantr/LunaFlow@0.1.44 --dir <riantr/moonbit_openssh@0.2.4> --metrics --per-function --max-cfg-functions 100000 --counterexamples` exits **1** with `RuntimeError: unreachable`, and the artefacts it did manage to write say where it died: the **report** is there, **14 of the 103** trace files are there, and the findings sidecar, the summary and the counterexamples are **not**. The write order is report, traces, sidecars — so the abort is inside the trace writing.

**THE CAUSE.** The trace writer made a builder per package and filled **all of them** before it wrote a single file, so the memory was the size of **every** package's trace at once, and then it copied each builder out of it, so the memory was that **plus a copy of the largest one**. MEASURED on `riantr/moonbit_openssh@0.2.4` with the flags above: the traces of that tree are **964 MB** in **103** files, and the largest one is **132 MB** — so the writer held about a gigabyte before it wrote the first file, and the wasm module ran out of memory in the middle of the copy.

**THE REPAIR.** The events are now grouped by package first — a reference to an event, not its text — and the text of **one** package is built and written at a time. The memory is the size of the **largest** package's trace, not the size of all of them.

**AND IT IS MEASURED, NOT ASSERTED.** The same command, against the same tree, with the same flags: before the repair it aborted after **14** of **103** traces; after it, **exit 0**, **103** of **103** traces, the sidecar and the summary written. **AND THE OUTPUT IS THE SAME OUTPUT**: the repaired wasm writes **1,010,777,119 bytes** in **103** files, and the native build of the same source writes **1,010,777,119 bytes** in **103** files — the same bytes — and the two finding sets are **470** rows each with a **symmetric difference of 0**. A repair that changed the analysis would have moved those numbers, and it did not.

**THE PUBLISHED INTERFACE CHANGES, AND THIS RELEASE'S NOTES DECLARE IT.** `StmtKind` gains the variant `SMatch(Expr, Array[MatchArm])`, because a `match` statement is now modelled as a statement with arms instead of being skipped whole; and `ReportInput` gains five public members — `unsupported_shapes`, `unsupported_kinds`, `unsupported_expressions`, `unsupported_expression_shapes` and `inventory` — because the report now carries the inventory of what the analyser could not model. A consumer that matches `StmtKind` exhaustively has to name the new arm, and a consumer that builds a `ReportInput` has to fill the new fields, so `scripts/qa/release_interface.mjs` finds **2** breaks a consumer can see and **2** of them named here.

### What changed in 0.1.44

**THE PUBLISHED-ARTEFACT CHECK WAS READING A TABLE SHAPE THE REPORT STOPPED PRINTING, AND IT WENT RED ON A PUBLISHED RELEASE THAT WAS PERFECTLY GOOD. 0.1.44 IS THE RELEASE THAT REPAIRS THE CHECK AND RE-READS THE PUBLISHED 0.1.43 AGAINST THIS TREE — and 0.1.43 is the first release whose README was never re-read against what the registry actually serves.**

**THE DEFECT IS IN THE CHECK, AND IT WAS FOUND BY RUNNING THE CHECK.** `node scripts/qa/published_items.mjs 0.1.43` came back with **four of its fourteen checks failed**, all four of them saying the same thing: *"a published table is capped at 3 and its count table sums to the whole set it names — cap 3 of 6, the count table sums to **0**"*. **THE PUBLISHED ARTEFACT WAS FINE.** Everything else it measured passed: the sidecar holds every finding the tables did not show (**29** findings, **12** shown), the counterexample section is there (**8** rows) and its table, its sidecar and its counts agree, the published and the local build's counterexample sidecars are **byte-identical** (**1,938 B** each), and the published report matches the local build on the same corpus (**29** findings each). **AND THE FALSIFIER WAS RED FOR THE SAME REASON**: its control — the UNMUTATED copies — did not stay green, and a falsifier that starts from a broken baseline proves nothing, which is the harness's own rule, written in the falsifier's own header.

**THE CAUSE: THE REPORT's COUNT TABLE GREW A COLUMN, AND THE CHECK STILL COUNTED CELLS.** The report used to print one number per family (`| Family | Findings |`) and now prints the two scopes and their total (`| Family | Project | Dependency | Total |`) — the scope repair's change. The check found that table by its **cell count** (`cols !== 2`) and read the number out of the second cell, so against the new shape it found no table at all and summed nothing. **A reader that hard-codes the OLD shape reads the NEW table as no table — and a check that cannot find the thing it checks reports the thing as missing, which is how a good artefact was accused of being bad.**

**THE REPAIR FINDS THE TABLE BY ITS HEADER, AND ASKS FOR MORE.** The shapes are the SHARED ones — `scripts/qa/report_matrix.mjs` owns the header strings, so there is one of them, not a second copy to forget to update — and the count table is located by the header it carries. The **Total** column is what is summed, and the check now also holds the table to a **STRONGER** claim than before: the two scopes have to add up to the Total, or the table is not counting what it says it counts. **MEASURED: `published_items 0.1.43` is now 18 of 18, its falsifier is 6 of 6, and the check STILL reads an older published release — `published_items 0.1.42` is 14 of 14 on the legacy shape.** A repair that fixes a shape and drops the old one would have narrowed the check; this one widened it.

**AND THE PUBLISHED 0.1.43 WAS RE-READ AGAINST THIS TREE, AND IT IS THIS TREE — MEASURED, NOT ASSERTED.** The registry's own answer: `latest_version` **0.1.43**, `build_status` **success**, published **2026-12-06 21:56 +0800**, and the checksum it reports is **74ad8b337e9705f8034d48bda1d6f7e21105b9fb90e0fa66865e2b45e0b7bc2e**. The archive the registry serves, read from the registry's own copy and not from this tree: **2,214,814 bytes**, and **its SHA-256 IS THE CHECKSUM THE REGISTRY REPORTS** — the same digest, byte for byte. Unpacked it is **216** files and **4,387,449** bytes, the largest entry `LunaFlow_Logo.png` at **993,480** bytes, and **0** raw traces and **0** corpus files.

**AND EVERY ONE OF THE 216 FILES IS BYTE-IDENTICAL TO THE BLOB GIT HOLDS FOR IT AT THE COMMIT THE RELEASE WAS MADE FROM — 216 OF 216, COMPARED AS BYTES AND NOT AS SIZES.** The release commit is **22019cb**, and for every path in the archive the blob's own hash is the hash of the file in the archive: **0** differ and **0** are missing from the tree.

**AND THE PUBLISHED CHECKS AGREE.** `verify_published 0.1.43` **4 of 4** — `moon add` pins `riantr/LunaFlow@0.1.43` from a clean consumer, the consumer builds and runs, and the published library API answers. `published_items 0.1.43` **18 of 18**. `published_items_falsify 0.1.43` **6 of 6** — the published-artefact check goes red when the local counterexamples differ by one byte, and when they are absent altogether (on a **copy** of the local artefacts).

**THE PUBLISHED INTERFACE DOES NOT CHANGE.** The `.mbti` this release publishes is byte-identical to the one 0.1.43 published — **26,686** bytes over **1,295** lines — so no consumer's build can break, and `scripts/qa/release_interface.mjs` still finds **0** breaks a consumer can see.

**The gate is green: 75 steps, 75 passed, 0 failed, 0 unknown. The tests are 438 on all three targets.**

### What changed in 0.1.43

**THE PATTERN TEST WAS NOT AN OPERATOR, A REMAINDER WAS BOUNDED BY THE DIVIDEND, AND AN OWNERSHIP ANNOTATION NAMED ONE PARAMETER. ALL THREE DEFECTS WERE FOUND BY CLAIMS THAT WERE WRONG, AND ALL THREE ARE REPAIRED HERE — on a corpus of sixty-seven published MoonBit projects the analyser had never been run over before.**

**THE CORPUS IS THE WORKBUDDY SET: 67 projects, 1,073 `.mbt` files, 65 module manifests.** The analyser at 0.1.42 read it in **275,265** steps and made **1,337** claims over **15** families, with **4,772** statements it could not model. It reads it now in **274,770** steps and makes **1,321** claims over **13** families, with **4,747** unmodelled statements. The report is in `docs/qa/WORKBUDDY_REPORT.md`, and every number in it is recomputed by `scripts/qa/workbuddy_measure.mjs`; `scripts/qa/workbuddy_report_check.mjs` goes red when the report and the measurement disagree, and `scripts/qa/workbuddy_report_falsify.mjs` breaks copies of both four ways and requires the check to go red and to name the right thing. Both are gate steps now.

**THE PATTERN TEST WAS NOT AN OPERATOR.** `x is None` IS an operator in MoonBit — MEASURED on the toolchain, the compiler's own diagnostic says "Operator `is` and `==` are ambiguous", and it reports no such warning for `x is Some(v) && v > 0`, so `is` binds tighter than `&&` and sits at the same level as `==`. The LEXER read `is` as an IDENTIFIER and the expression parser only looked for an operator among the operator TOKENS, so `whole is None` was read as the expression `whole` and `is None` was swallowed as an unmodelled tail. The condition said nothing, so the branch the test selects was never narrowed. Three things are repaired: the parser reads `is` as an operator; the facts are narrowed on each branch (`x is None` holding means x IS None, `x is Some(_)` holding means x is NOT None) and ONLY A NAME THAT MAY ALREADY BE None IS TOUCHED, so no None-ness is invented; and the JOIN now follows the rule the abstract state already followed — a branch that RETURNS does not reach the code after the `if`, so it must not be joined into the state that reaches it. The corpus case is `moonbit_TCPDump/src/util/util.mbt:240`, where `if whole is None { return None }` sits three lines above a `whole.unwrap()`. The claim was FALSE, and the NONE-DEREF family is now EMPTY over the whole corpus.

**THE REMAINDER WAS BOUNDED BY THE DIVIDEND.** `v % 16` was given the range of the whole Int32, because the bound came from the larger of the two magnitudes. A remainder is bounded by the DIVISOR. MEASURED on the toolchain: `-7 % 3 = -1`, `7 % -3 = 1`, `-7 % -3 = -1` — the remainder keeps the sign of the DIVIDEND and its magnitude is below the divisor's. The wrong bound cost three INDEX-OOB claims and two INTEGER-OVERFLOW claims, and one UNREACHABLE claim that was not merely wrong but INVERTED: in `moonbit_dmalloc/types.mbt:123` the code is `let r = v % 256; if r < 0 { ... } else { r }`, and the old bound said `r` is never negative, so the then-branch was reported as unreachable.

**AN OWNERSHIP ANNOTATION NAMED ONE PARAMETER.** `#borrow(dev, errbuf)` is ONE attribute that applies to BOTH parameters. MEASURED on the toolchain: the declaration with both names compiles, and the declaration with only `#borrow(dev)` is Error [0055] unannotated_ffi ON THE SECOND PARAMETER. The parser read the first name in the attribute's argument list and dropped the rest, so every parameter but the first was reported as unannotated. All TEN claims of the family on the corpus were false, and the family is now EMPTY.

**THE COMPARISON IS A CONTROLLED EXPERIMENT.** Both sides were measured by `scripts/qa/workbuddy_measure.mjs` over the same corpus, with one thing changed: the binary. The BEFORE binary is the tree at 79d7e65, built in a worktree, and the driver REFUSES to write the comparison unless the two runs read the same number of files in the same project. Claim by claim the two sweeps differ in 18 places: 17 claims are gone — 10 FFI-UNANNOTATED-OWNERSHIP, 1 NONE-DEREF, 3 INDEX-OOB, 2 INTEGER-OVERFLOW and 1 UNREACHABLE — and one is new. The one that is new is a TRUE claim the old parser had DROPPED: `moonbit_ThreadSanitizer/thread.mbt:175` ends in `.state is Finished`, and before the repair the `is` was swallowed as a tail, which turned the WHOLE statement into an unmodelled expression, so the index `target.tid` was never evaluated and never judged.

**EVERY REPAIR HAS A TEST, AND EVERY ONE OF THE REPAIRS WAS PUT BACK, ONE AT A TIME, IN A COPY OF THE TREE, AND THE PACKAGE'S OWN TEST SUITE WAS REQUIRED TO GO RED: 26 of 26 checks pass.** The control copy, unmutated, is 438 of 438 green.

**THE ECOSYSTEM BASELINE MOVED WITH THE ROUND, AND EVERY MOVE IS NAMED.** The set is three pinned modules, re-measured with the analyser at 79d7e65 and the analyser with the repairs reading the SAME trees: `moonbitlang/x` **252 → 249** findings, `moonbitlang/async` **185 → 178**, `moonbitlang/lexer` **4 → 4**. TWELVE false FFI-UNANNOTATED-OWNERSHIP claims are gone — five in x and seven in async. TWO false UNBOUNDED-GROWTH claims are gone — `offsets` and `transitions` in x's `time/zone_windows_data.mbt`, which are `let`s INSIDE a function and not module-level collections: MEASURED on that file alone, the old analyser reads **24** statements and puts both in the module's GLOBAL table (2 top-level globals), the new one reads **56** statements and puts both in the FRAME, and the ONE change that reproduces the new reading on the OLD analyser is removing the `is` from the guard.

**AND FOUR FALSE CLAIMS CAME — and they are named here rather than buried in a re-baselined file.** One UNREACHABLE and three INDEX-OOB, all in the same `Zone::from_windows_rules`, all with the evidence `index [0,0] vs length [0,0]`: the analyser believes `records` is EMPTY, because the three `records.push(...)` calls are inside the `match (start, end)` the frontend cannot model — MEASURED on a three-case probe, a push inside a `match` leaves the array's length at `[0,0]`, and the same push inside an `if` leaves it at `[0,1]`. The program cannot reach that state: the guards that make `rules` non-empty are inside a DIFFERENT `match`, the one over `first_year`, which is not modelled either. **WHICH REPAIR BROUGHT THEM WAS ISOLATED, ONE CHANGE AT A TIME, ON A REPRODUCTION OF THE SAME SHAPE** — a `guard` whose condition is a pattern test inside a loop, the array's pushes inside a `match`, and the array's first element read after the loop. The analyser at 79d7e65 says nothing about it; the analyser with the repairs says the index is out of bounds, with the SAME evidence the real file carries. Four variants were built, each with ONE change taken back: the parser that does not read `is` as an operator makes the claim GONE, and taking back the join, the narrowing of the true branch or the narrowing of the false branch does NOT. It is the PARSE, and the parse is the repair.

**THE COMMITTED CORPUS WAS REGENERATED, BECAUSE THE ANALYSER IS WHAT PRODUCES IT.** `reports/` holds what the analyser wrote; a snapshot of an older analyser is a report of what the analyser used to say. MEASURED with the published recipe (`--funnel --trials 4`, one slice each) over the same two registry corpora and the same fixture: doubleML statements **30,333 → 30,160**, unmodelled **281 → 205**, L1 events **507,978 → 516,391**, L2 findings **3,429 → 3,430**, taint sinks **77 → 78**, findings **3,525 → 3,528**; static_analysis statements **18,397 → 18,354**, unmodelled **776 → 725**, L1 events **677,003 → 675,959**, L2 findings **218 → 216**, taint sinks **144 → 143**, findings **396 → 394**. The FIXTURE corpus is the control that makes this readable: it is a directory in this repository, so it cannot move, and its nine counters do not move either — its trace is **byte-identical**, sha256 `bce2f61b6e4e5df…`.

**THE PUBLISHED INTERFACE GROWS BY ONE LINE.** `BinOp` gains the variant `OpIs`, because the pattern test IS an operator and modelling it as one is what lets the analyser narrow the Option the test selects. A consumer that matches on `BinOp` exhaustively has to name the new arm, so this release's notes declare it. It is the first interface change this tree carries since 0.1.36, and it is the price of reading `is` as what it is.

**AND THE MEASUREMENTS MOVED WITH THE SOURCE, AS THEY ALWAYS DO.** The self-scan over this tree: **78** files, **8,726** statements, **324,844** L1 events, **121** L2 findings, VCs **2 / 1 / 3**, **0** dead, **17** taint sinks. The register of the analyser's claims about its own source is **109**, one more than before, and the one that came is `ffi_check_signature_conflicts` in `ffi.mbt` — a COVERAGE claim, not a defect: the function's own step budget (2000) was exhausted, so no claim about the rest of that function was decided. The tests are **438** on all three targets.

**THE GATE IS GREEN, ALL OF IT: 75 steps, 75 passed, 0 failed, 0 unknown.**

**AND WHAT THIS RELEASE DOES NOT CLOSE IS STATED RATHER THAN PAPERED OVER.** A `match` the frontend cannot model leaves the facts STALE: 35 of the 44 UNREACHABLE claims are in such a function, and this round's own repairs MEASURED the cost of it on the ecosystem — the four false claims named above. The repair is to invalidate the names a skipped construct may have assigned, and the parser can find them in the tokens it already has; it is the next round's list, and it is not forced here. A `.length()` guard does not bound the index it guards: 58 of the 201 INDEX-OOB claims have that shape. The interval domain cannot hold a hole, so a divisor that is known not to be zero still divides by zero. The pattern's binding `v` is not bound. 51 functions were not decided, and the BUDGET-EXCEEDED family says so honestly.

### What changed in 0.1.42

**THE PARAMETER SEEDING WAS A SAMPLE, AND A SAMPLE MADE THE ANALYSER SAY FALSE THINGS. THIS IS THE RELEASE THAT REPLACES THE SAMPLE WITH THE TYPE'S WHOLE RANGE — and the false things it said were "this branch is unreachable" and "this arithmetic cannot overflow". Both were the sample's opinion, not the program's.**

**THE SEED WAS: an `Int` parameter in [-1000000, 1000000]; an array's count in [0, 64]; a `String` in one of three literals; an `Int64`/`UInt`/`UInt64` squeezed into the same interval it could not hold.** The value domain is an over-approximation of the values a caller may pass, and a sample is not an over-approximation — it is a subset, and every conclusion the analyser draws from it is a conclusion about the subset. MEASURED on `riantr/moonbit_openssh@0.2.4` (branch `loop41-m2-fault-console`, **383** `.mbt` files): **eleven** findings said a branch was unreachable, and **seven** of them were unreachable only because the sample was too small. `if key.length() > block_size` in the HMAC key preparation, `if v > 0x7FFFFFFF` in the SFTP u64 conversion, `if text.length() == 1` in the octal parser — every one of them **is** reachable, because a caller can pass a long key, a u64 past 2^31, or a one-character string. The seven are gone: **`11` → `4`**, and the four that remain have three other root causes, named below.

**THE SEED IS NOW THE TYPE'S WHOLE RANGE.** An `Int`/`Int32` parameter is seeded `[-2147483648, 2147483647]`; a `Byte` is `[0, 255]`; a `Double` is `±1.7976931348623157e308`; an array's count is `[0, 2147483647]`. And **where the domain cannot hold the range, the cell is TOP and says so**: `Int64`, `UInt` and `UInt64` cannot be seeded exactly — their values above 2^31-1 do not fit the domain — and a `String` or a `Char` has no literal representation, so both are TOP. A narrower seed would have re-created the defect it was supposed to fix: a value the type can hold but the seed cannot would be reported unreachable again.

**THE COST IS STATED HERE, NOT BURIED: THE OVERFLOW FAMILY MOVED FROM 4 TO 285 ON THE SAME CORPUS.** With the sample, an arithmetic on a parameter could not overflow — because the sample's numbers were small. With the type's range, it can, and the analyser says so: `k * 16` where `k` is an `Int32` parameter really does leave the range of an `Int32` (`cmd/u128_test/main.mbt:27` in openssh, result up to **34,359,738,352**). MEASURED: openssh **`4` → `285`**, `moonbitlang/x` **`1` → `43`**, `moonbitlang/async` **`0` → `29`**, `moonbitlang/lexer` **`0` → `1`**, this tree's own scan **`0` → `38`**. These are **true** may-claims, and the old count was the sample's lie: "cannot overflow" was false for every one of them. The decision to keep them was taken deliberately, and the reason is the one that matters for a tool people act on: **a finding that is true and numerous is still a finding, and a finding that is false and quiet is a defect in the tool.**

**THE SEED BROKE THE ARITHMETIC, AND THE ARITHMETIC WAS FIXED RATHER THAN THE SEED.** A domain that reaches the type's extremes makes every bound arithmetic an overflow candidate, and the code that maintains the domain was doing `+ 1`, `- 1` and `INT_MIN / -1` in thirty-two bits. **MEASURED: `moon test src/app` died** — `STATUS_INTEGER_OVERFLOW` (`0xC0000095`) in the native build, a `PanicError` in the release build, and the blackbox test binary took the whole suite with it rather than reporting a failure. Six sites were repaired: two new saturating helpers (`sat_inc`, `sat_dec`), and the integer division, the modulo, the negation and the two interval refinements moved to sixty-four bits and clamped back. **A domain that cannot represent its own bounds is not a domain, and this one had just been given the bounds it could not hold.**

**THE FOUR ASSERTIONS THE SEED CHANGED WERE MADE STRONGER, NOT WEAKENED.** A branch that is unreachable because the sample could not satisfy the comparison is a FALSE claim, and the test that pinned it was pinning the false claim: the `Int` version became a `Byte` version (`b == 300` is unreachable for a `Byte`, and is reachable for an `Int` — so a new test pins the `Int` case as *reachable*), and the `+`-built array's count arithmetic moved onto a **bounded** count, because with a caller's array at its whole range the sum saturates at the domain's top and the sum can no longer be told from the maximum. **A check that cannot tell the sum from the maximum is not a check, and the fix was to give it a count where the difference is visible** — plus a new test that pins the seed itself, so the saturation cannot come back unnoticed.

**THE REGISTER OF THE ANALYSER'S CLAIMS ABOUT ITS OWN SOURCE IS 70 CLAIMS NOW, NOT 35.** The thirty-five that came are all `INTEGER-OVERFLOW` or `INVALID-CAST`, and they came with the seed: `max_steps * 20`, `start + 2`, `d.to_int()` on a double that may be larger than an integer type. Every one of them is a may-claim the analyser cannot discharge, and every one of them is now registered **with the guard that answers it** — `src/app/selfscan_guards_wbtest.mbt` grew from 35 rows to 29 rows over **70** claims, and the checker now reports 70 registered and 70 measured.

**THE COMMITTED CORPUS WAS REGENERATED, AND THE L1 TRACE DID NOT MOVE BY ONE BYTE.** The seed is a change in the **abstract** layer, so the **dynamic** layer's output is untouched: every trace file of all three corpora — doubleML's **80,181,891** bytes, the static-analysis module's **79,109,599**, the fixture's **80,882** — is **byte-identical** to the artefact the previous release published. Only the abstract layer's output moved: doubleML's L2 findings **3,356 → 3,429** and its sidecar **3,452 → 3,525**, the static-analysis module's **190 → 218** and **368 → 396**, and the fixture's **15 → 16** and **28 → 29**. `node scripts/qa/release_rehearsal.mjs` re-runs the published recipe against `@latest` and agrees with the committed artefacts again, and the fixture's recipe reproduces its own artefact **exactly**, which is the question that tells a corpus that moved from an analyser that moved.

**AND THE FOUR UNREACHABLE CLAIMS THAT REMAIN ON OPENSSH HAVE THREE OTHER ROOT CAUSES, NAMED SO THEY CAN BE FIXED NEXT.** `src/keyfile/log.mbt:96` and `:102` and `src/sftpserver/longname.mbt:301` are the **`to_string` model**: the analyser says every `to_string` returns the eight-character string `"<string>"`, so a one-character octal digit is "unreachable". `src/sshcopyid/msg.mbt:212` is the **`match` blind spot**: the parser reads a `match` statement as a statement it does not model, so the assignment inside a match arm is invisible and the guard below it looks constant. Neither is the seed, and neither is claimed to be fixed here.

**THE PUBLISHED INTERFACE DOES NOT CHANGE.** The `.mbti` this release publishes is byte-identical to the one 0.1.41 published — **26,207** bytes — so no consumer's build can break, and `scripts/qa/release_interface.mjs` finds **0** breaks a consumer can see.

**AND THE MEASUREMENTS MOVED WITH THE SOURCE, AS THEY ALWAYS DO.** The self-scan over this tree: statements **7,984 → 8,003**, events **231,354 → 231,610**, L2 findings **48 → 84**, findings **91 → 127**. The tests are **371** on all three targets — **369** before, plus the two the seed's change needed. **THE GATE IS GREEN, ALL OF IT: 68 steps, 68 passed, 0 failed, 0 unknown.**

**AND THE PUBLISHED 0.1.42 WAS RE-READ AGAINST THE SAME OPENSH TREE AFTER THE RELEASE, AND IT AGREES WITH THE LOCAL BUILD TO THE BYTE.** The published `riantr/LunaFlow@0.1.42` and this tree's native build were both run over `riantr/moonbit_openssh@0.2.4` with `--funnel --trials 4`: **18 of 18** summary fields equal, **0** different, and the two findings sidecars are **byte-identical** — sha256 `fce9c98351b7c0a6…`. The reading is **383** files, **3,077** functions, **25,088** statements, **3,662** unsupported, **3,227,536** events, **664,256** steps, **216** taint sinks, **913** range variables, **1,221** L2 findings and **1,548** findings. **Every one of the seven `UNREACHABLE` claims that the seed removed was checked against the source line it was reported on, and every one of them is a comparison between a CALLER-SUPPLIED length or value and a constant** — `s.length() >= 32`, `key.length() > block_size`, `v > 0x7FFFFFFF`, `n_bytes.length() * 8 < RSA_MIN_MODULUS_BITS`, `key.length() > 64` — so every one of them is reachable. **The measurement, the adjudication and the one NEW false positive this round found are in `docs/qa/OPENSSH_REPORT.md` §8.**

**AND THE PUBLISHED RELEASE IS THIS TREE — MEASURED, NOT ASSERTED.** `moonx riantr/LunaFlow@0.1.42` over this tree and the local build over the same tree, with the same `--funnel` the live table is read with, agree on **every one of the eighteen counters** — files **69**, functions **1,254**, statements **8,003**, unsupported **385**, trace events **231,610**, steps **28,602**, taint sinks **16**, range variables **426**, dead code **0**, unreachable **0**, infinite loop **0**, level **3**, L2 findings **84**, findings **127**, VCs **2** proved / **1** failed / **3** unknown, slices **0** — and the two findings sidecars are **IDENTICAL**: **127** rows each, and **not one** of them differs in its rule, its severity, its method, its function, its file, its message or its evidence.

**AND THE PUBLISHED PACKAGE IS THE COMMITTED TREE, FILE BY FILE.** Measured from what the registry serves, not from the tree that was pushed: the archive is **2,063,869** bytes and its SHA-256 is `bf7010bdb055df71aebaad7b1e206c8e5ae7c0bd2b7c9c0a8857b68a29d35110`, **which is the checksum the registry itself reports**. Unpacked it is **189** files and **3,930,269** bytes, the largest entry `LunaFlow_Logo.png` at **993,480** bytes, and **0** raw traces and **0** corpus files. And every one of the **189** files is **byte-identical to the blob git holds for it at the commit the release was made from** — **189 of 189**, compared as bytes and not as sizes.

**AND THE MEASUREMENT FOUND A 248-BYTE GAP THAT WAS NOT THE PACKAGE'S FAULT, AND A HOLE IN THE TREE'S OWN RULE FOR IT.** The tree's package model and the registry's archive disagreed by **248** bytes over two files: `assets/LunaFlow.svg` (**3,930** B in the model, **3,866** B in the archive) and `scripts/verify.mjs` (**7,197** B, **7,013** B). **The cause was this working copy, not the release**: the two files carried **CRLF** here, and the committed blobs — what CI checked out, and what the registry serves — carry **LF**. **And `git status` did not report it**: the tree was clean and `git diff` was empty, while the file on disk hashed to something the commit did not contain. **A file that can differ from the copy the registry serves without the repository noticing is a defect in the repository, not a curiosity about Windows**, and the cause was in this tree's own `.gitattributes`: it pins `*.mbt`, `*.md`, `*.mjs` and the rest to `text eol=lf`, and its own comment says a clone must not depend on the cloner's `core.autocrlf` to reproduce the tree — but **three text file types of the package were outside the list**: `*.mbti`, `*.ps1` and `*.svg`. They are pinned now, and the two local copies were written back as LF, so this working copy's two files are the bytes the registry serves — **measured**: `git hash-object` on each of them is now the blob's own hash.

**AND THE PUBLISHED CHECKS AGREE.** `verify_published 0.1.42` **4 of 4** — `moon add` pins `riantr/LunaFlow@0.1.42` from a clean consumer, the consumer builds and runs, and the published library API answers. `published_items 0.1.42` **14 of 14** — over the fixture corpus the published report matches the local build's, **29** findings each, with the counterexample sidecar **byte-identical** at **1,938** bytes and **8** rows. `published_items_falsify 0.1.42` **6 of 6**. The registry's own answer: `latest_version` **0.1.42**, `build_status` **success**, published 2026-12-05.

### What changed in 0.1.41

**THE ANALYSER CRASHED ON THE LARGEST PUBLISHED MOONBIT MODULE IN THE REGISTRY, AND THE CRASH WAS THE ANALYSER'S OWN BUG: AN EMPTY ARGUMENT LIST WAS READ AS AN ARRAY. 0.1.41 IS THE RELEASE THAT CARRIES THE FIX — and it is the first crash that was found by SCANNING the ecosystem rather than by a user. The published interface does not change: the `.mbti` this release publishes is byte-identical to the one 0.1.40 published, so no consumer's build can break.**

**THE DEFECT, MEASURED ON THE ECOSYSTEM'S LARGEST MODULE.** `moonx riantr/LunaFlow@0.1.40 moonbitlang/typst@latest --funnel --metrics` exits **1** with `RuntimeError: unreachable`, and it prints **not one line** before it dies — the whole report is lost. `moonbitlang/typst` is the largest published MoonBit module: **803,441** lines of `.mbt` in **1,335** files. The fault is in the analyser, not in the target.

**THE CAUSE: A `push` WITH NO ARGUMENTS.** `conc_collect_arrays_in` in `src/app/conc.mbt` walked the arguments of a `push` call and read `args[0]` without asking whether there was one. `typst`'s `pdf/convert.mbt` has **4** such calls — `fc.push()`, an empty argument list — and each one indexed an empty array. A **six-line** reproduction, an empty `push` and nothing else, reaches the **same wasm offset** as the 803,441-line module, which is what makes the claim checkable instead of plausible.

**THE FIX IS A GUARD, AND THE TEST IS A CRASH TEST.** The walk now asks `args.length() > 0` before it reads the first argument. The new test — *"a push with no arguments puts no closure into the array"* — is a crash test **first**: with the guard removed the analysis **panics** and takes the whole test binary with it, so the suite does not report a count at all, and the test cannot pass while the defect is there. MEASURED both ways, and re-measured after `moon fmt`: guard removed **the run dies**, guard restored **369 / 369** on native, wasm and js.

**AND THE SCAN THAT FOUND IT IS PUBLISHED HERE.** Seven targets — the three largest published modules, the three with the most dependents, and one stress case. One crashed; six did not:

| target | published `.mbt` | result |
| --- | ---: | --- |
| `moonbitlang/typst` | 803,441 lines / 1,335 files | **exit 1** — `RuntimeError: unreachable`, the crash above |
| `moonbitlang/core` | 324,496 lines / 1,542 files | exit 0 — 1,217 findings (990 error / 151 warning / 76 info) |
| `moonbitlang/pdflite` | 220,465 lines / 957 files | exit 0 — 774 findings (593 / 142 / 39) |
| `moonbitlang/parser` | 182,614 lines / 225 files | exit 0 — 1,404 findings (1,321 / 64 / 19) |
| `moonbitlang/async` | 46,842 lines / 363 files | exit 0 — 49 findings (36 / 7 / 6) |
| `moonbitlang/x` | 38,289 lines / 185 files | exit 0 — 185 findings (148 / 31 / 6) |
| `moonbitlang/pagelayout` | 13.7 MB / 104 files | exit 0 — 95 findings (82 / 11 / 2) — the stress case |

**AND THE REPAIR CHANGES NONE OF THE PUBLISHED TOOL'S CONCLUSIONS.** On `riantr/moonbit_openssh@0.2.2` — **383** `.mbt` files, **106,801** lines, **103** packages, published 2026-11-30 — the published `0.1.40` and this build agree on **19 of 19** counters (only `elapsed_ms` differs), and their findings sidecars are **IDENTICAL**: **1,821** rows each, and **not one** row differs in its rule, severity, method, function, file or message. `typst` could not be compared this way, because the published tool crashes on that tree — so this is the first module on which the repair can be shown to **preserve** the published tool's conclusions, and not merely to survive a tree the published tool cannot analyse at all.

**AND THEN A USER REPORTED THREE THINGS THAT WERE ALL FALSE POSITIVES, AND ALL THREE WERE THIS ANALYSER'S OWN BUGS. MEASURED ON `riantr/moonbit_openssh@0.2.4`** — **383** files, **103** packages, the same module as the paragraph above:

| the report | the measurement | the verdict |
| --- | ---: | --- |
| `FFI-LENGTH-MISMATCH` — all false | **27** rows, **0** true | **the check compared NAMES, not LENGTHS** |
| `TAINT-INDEX` / `TAINT-INDEX-RANGE` — systematic | **500** rows removed (wasm), **0** true | **the dynamic layer still had the blanket loop rule** |
| `DEAD-CODE` — all false | **0** rows | **not reproduced on 0.2.4** |
| the scan crashes — **455** events overflow the wasm memory | **5,033,310** events, **749.1 MB** of trace, exit **0** | **not reproduced on 0.2.4** |

**THE FFI CHECK WAS COMPARING NAMES WHEN IT SHOULD HAVE COMPARED LENGTHS.** The family says "the C side is told the length of an object it was NOT given" — that is a claim about LENGTHS. The check compared the **name** the length was spelled with against the **name** the object was passed under, so `let view = Bytes::from_array(bytes); c_call(view, bytes.length())` was reported as a disagreement: *"'c_call' is given the length of 'bytes', which is not one of the objects it is given ('view')"*. `view` IS `bytes`, with the same length — the copy is a different object holding the same data. The same shape runs through an ALLOCATION: `let bytes = FixedArray::make(path.length(), b'\x00')` is `path.length()` bytes long. The repair follows the bindings — a length-preserving copy, and an allocation named by its size — and compares the **DATA** each object holds. **27 → 0** on openssh, and the family is not silenced: a length of an object the call is **not** given is still reported, and a pin proves it.

**THE DYNAMIC LAYER STILL HAD THE BLANKET LOOP RULE, AND THE ABSTRACT LAYER HAD DROPPED IT EIGHT RELEASES EARLIER.** The rule: when a loop's condition is tainted, every NUMBER it reads is tainted too. So `for i = 0; i < s.length(); i = i + 1 { s[i] }` made the **counter** tainted — it was compared with a tainted bound and incremented by one — and every `s[i]` in the body fired `TAINT-INDEX`. The counter's value was the observed **0, 1, 2, …**. On the wasm artifact the repair removes **500** rows — `TAINT-INDEX` **600 → 426** and `TAINT-INDEX-RANGE` **352 → 23** — and on the native build **422** (**581 → 422** and **282 → 16**). The abstract layer lost that rule in IFDS Phase 1 for exactly this reason — *"the tainted value is the BOUND, and the counter does not carry the bound's taint"* — and `docs/qa/IFDS_PHASE1.md` recorded that the dynamic layer kept it, and left the repair to a later release. That is this release. **The honest claim survives where it belongs:** the counter's value is BOUNDED by the bound, so the index MAY be out of bounds — and the abstract layer says so in its value domain.

**AND THE CROSS-CHECK IS THE EVIDENCE THAT NONE OF THOSE WAS TRUE.** The abstract layer NEVER had the blanket rule, so its verdict on every one of those sites is an independent adjudication of the row the dynamic layer published there. MEASURED: of the **500** removed rows, **490** are at sites where the abstract layer makes **no** tainted-index claim at all — the dynamic layer had invented them — and **10** are at sites where the abstract layer **does** claim it, and there the claim SURVIVES: the row that remains is the abstract layer's, an **error** that names the parameter (`tainted value from parameter 'buffer_len' may reach an array index`), where the one that went away was the dynamic layer's weaker **warning** about the same site. **NOT ONE CLAIM WAS LOST.** And the abstract layer's own rows did not move: **313 → 313, 0 gone, 0 added** — the repair touched the dynamic layer and the abstract layer's output is bit-for-bit the same, which is what the design says it should be.

**AND THE LENGTH IS THE CONTAINER'S SIZE, WHICH IS A SPLIT AND NOT A BLANKET.** The repair follows the abstract layer, which says it in two parts: an ARRAY's length takes the **size's** taint (*"the sources that decide HOW MANY elements there are. It is NOT the contents' taint"*), and a STRING's length takes the **string's own** taint, because a string's length is a function of the string's bytes. GROUND TRUTH 2 and GROUND TRUTH 3 of `src/app/ifds_spike_wbtest.mbt` need the string's half — `let n = user.length(); ys[n]` is a real sink, and `Array::make(user.length(), 0)` is a real tainted allocation — and nothing needs the array's half. MEASURED on this toolchain, `"é".length()` is **1**, so a string's length is a character count, not a byte count.

**AND EVERY PIN IS FALSIFIABLE, WHICH IS THE ONLY WAY A PIN IS WORTH ANYTHING.** `src/app/loop_taint_wbtest.mbt` and `src/app/ipc_test.mbt` hold the pins, and `scripts/qa/loop_taint_falsify.mjs` puts the old behaviour back — **three** mutations — and requires the pin that polices each one to go red: the blanket rule returning (2 pins red), an array's length inheriting its contents' taint again (1), and the FFI check comparing names again (2, while the pin that must stay green stays green). The mode is the gate's own: **exit 1 when a pin stayed green**, because a pin that cannot fail is not a pin. **AND IT RUNS ON A COPY, BECAUSE A GATE STEP THAT CANNOT RUN WHEN THE TREE IS DIRTY IS NOT A GATE STEP.** The first version rewrote the tracked files and refused to run while they carried uncommitted work — and the files it polices are uncommitted by definition until the release is made, so the step was **UNKNOWN** (exit 2) exactly when it was most needed. It now copies the tree into a scratch directory outside the repository, mutates the **copy**, runs `moon test` there, and checks a control: the **unmodified** copy must be green, or "the pin went red" would say nothing.

**AND THE REGISTER OF THE ANALYSER'S CLAIMS ABOUT ITS OWN SOURCE WENT RED, WHICH IS HOW THE REPAIR WAS CHECKED.** `src/app/selfscan_guards_wbtest.mbt` holds the register: every claim the analyser makes about its **own** source, and the guard that answers it, and `scripts/qa/selfscan_register.mjs` re-measures it on every gate run. It said **62** claims. The analyser now makes **35** — the twenty-seven that went are the claims that rested on the two rules this release removed, and each of them is accounted for: the abstract layer, which never had the blanket rule, makes **no** claim at **490** of the **500** sites the repair removed on `openssh`, and a **stronger** one at the other ten. The register was rewritten from the measurement, row by row, and the checker now reports **35 registered and 35 measured**. A register that kept the twenty-seven would be stating claims the analyser does not make; a register that dropped them without saying why would be hiding the repair.

**AND THE ANALYSER FOUND A FALSE CLAIM OF ITS OWN IN THE CODE THE REPAIR ADDED — AND THE CAUSE WAS A BLIND SPOT IT HAS ALWAYS HAD.** The same check reported one claim the analyser still made and the register did not carry: an **unreachable** branch in `src/app/ffi.mbt`, in the FFI repair's own new code. The claim was **FALSE** — the branch is reached whenever the analyser cannot name an object's length — and the cause was that the analyser reads a `match` **statement** as a statement it does not model, so the flag the new code sets inside one is invisible to the abstract layer, which read the guard below it as always true. The code was rewritten to set the flag with an `if`, the abstract layer can see it, and the `UNREACHABLE` row is gone: the family count went **30 → 31 → 30**. The blind spot itself is **not** fixed — a `match` statement is still not modelled — and it is recorded here rather than left for the next reader to find.

**AND TWO OF THE THREE REPORTS DID NOT REPRODUCE, AND THE HONEST THING TO SAY ABOUT THAT IS THAT THEY DID NOT.** The `DEAD-CODE` report: **0** rows on `openssh@0.2.4` — native, wasm and the published `0.1.40` all report **0** — so whatever was reported was not this module at this version. The crash: **5,033,310** events, **749.1 MB** of trace, exit **0**, on native, on wasm and through `moonx` — so the crash is not in this analyser on this module either. **Neither of those is closed by this release, because neither was reproduced here.**

**AND THE CORPUS MOVED WITH THE REPAIR, BECAUSE THE CORPUS IS WHAT THE ANALYSER SEES.** `reports/` was regenerated with the published recipe: doubleML's taint sinks **265 → 77**, static-analysis's **293 → 144**, doubleML's events **508,422 → 507,978** — and the L2 column did **not** move at all (**3,356** and **190**), because the abstract layer had already dropped the rule. The ecosystem baseline moved with it: `moonbitlang/x` **194 → 187** findings, `moonbitlang/async` **268 → 265**, and the `FFI-LENGTH-MISMATCH` row in `moonbitlang/async` is **gone**. A repair that removes false positives is not a repair that changes nothing, and the numbers here say which of the two happened.

**AND THE FIXTURE CORPUS MOVED TOO, AND IT WAS THE ONE THAT PROVED THE REPAIR.** The blanket rule had invented one finding in `fixtures/vuln_demo`, and the fixture corpus is the one the published checks are run over: its taint sinks **8 → 7**, its findings **29 → 28**, and one of its four bounded tables went from **8** rows to **7**. MEASURED with the recipe RECONSTRUCTED from the committed artefact — the slice target read out of the artefact's own report heading, `--trials 4` from the documented release recipe — so that every field except the three the repair moved reproduces the old artefact **exactly**: files **1**, functions **12**, statements **32**, trace events **604**, steps **156**, dead code **3**, unreachable **1**, infinite loop **1**, range variables **13**, L2 findings **15**, VCs **2 / 1 / 3**, slices **1**. **And the fixture artefact was stale in a way that could have been read either way: the PUBLISHED 0.1.41 over the same corpus reports 28 findings, while the committed artefact said 29.** The corpus is evidence ABOUT this tree, so an artefact that the shipped analyser does not reproduce is not evidence any more — and it was regenerated. **AND THE REHEARSAL NOW ASKS THE SECOND QUESTION, BECAUSE THE FIRST ONE COULD NOT SEE IT.** The rehearsal's question was *does the registry still serve what the reports record?* — a **version** question — and the fixture corpus is a **directory in this repository**, so it cannot move and no version check can reach it. The rehearsal now also re-runs the fixture's recipe, reconstructed from its own artefact, and requires the committed artefact to reproduce **exactly**: a difference there is the **ANALYSER**, not the corpus. MEASURED: with the pre-repair artefact restored, the check goes **red** and names the two counters that moved.

**AND THE PUBLISHED RELEASE IS THIS TREE — MEASURED, NOT ASSERTED.** `moonx riantr/LunaFlow@0.1.41` over this tree and the local build over the same tree agree on **every one of the counters** — files **69**, functions **1,249**, statements **7,984**, unsupported **384**, trace events **231,354**, steps **28,559**, taint sinks **16**, range variables **426**, dead code **0**, unreachable **0**, infinite loop **0**, level **3**, findings **91** — and the two findings sidecars are **IDENTICAL**: **91** rows each, and **not one** of them differs in its rule, its severity, its method, its function, its file, its message or its evidence.

**AND THE PUBLISHED PACKAGE CARRIES NEITHER THE CORPUS NOR A RAW TRACE.** Measured from what the registry serves, not from the tree that was pushed: **189** files, **3,894,213** bytes unpacked, the largest entry `LunaFlow_Logo.png` at **993,480** bytes, **0** raw traces and **0** corpus files — the package is **2,053,355** bytes and its SHA-256 is `47b73260b401cb5e13c1cce06ccf1bc03242c37f1939149bab1c79b9ceff7893`, **which is the checksum the registry itself reports**. The measurement method was proved on the previous release first: the same reader over `0.1.40.zip` reproduces that release's published numbers to the digit — **183** files, **3,745,009** bytes unpacked, the logo at **993,480**.

**AND THE PUBLISHED CHECKS AGREE.** `verify_published 0.1.41` **4 of 4** — `moon add` pins `riantr/LunaFlow@0.1.41` from a clean consumer, the consumer builds and runs, and the published library API answers. `published_items 0.1.41` **14 of 14** — and over the fixture corpus the published report matches the local build's, **28** findings each, with the counterexample sidecar **byte-identical** at **1,938 bytes** and **8** rows. `published_items_falsify 0.1.41` **6 of 6**. The registry's own answer: `latest_version` **0.1.41**, `build_status` **success**, published 2026-12-03.

**AND THE DEFECT WAS FOUND BY A USER, NOT BY THE HARNESS — WHICH IS THE PART THIS PROJECT OWES.** The three reports came from someone pointing the published tool at `riantr/moonbit_openssh@latest` and reading the output. The harness that should have caught it did not: the ecosystem regression set measures three targets, and none of them is a module with loops over network data, so the blanket rule was invisible to it — **the set is three modules chosen by DOWNLOAD RANK, and a rule that only shows up in code that reads the network is not exercised by three cryptographic libraries.** That is a real gap in the harness, and the honest thing to say about it is that the release notes now name it rather than the harness quietly becoming "complete". The regression set is still three targets; what changed is that this tree's own source is now a regression target for the rule (`src/app/loop_taint_wbtest.mbt`), and the repair is falsifiable.

**AND THE ECOSYSTEM HAS A FIXED REGRESSION SET NOW.** The three modules the ecosystem points at most, by the registry's own download ranking (`GET /api/v0/modules?popular=N`, the `trends` field — downloads in the last 7 days): `moonbitlang/x` **32,435**, `moonbitlang/async` **28,985**, `moonbitlang/lexer` **10,706**. The set is **fixed** and the versions are **pinned** — 0.5.9, 0.22.11, 0.4.5 — because a ranking that moved with the check would compare this week's code with last week's baseline. The expected counters, the expected finding families, the expected per-file counts and the expected sidecar hash live in `docs/qa/ecosystem/baseline.json`, and the check **reads** them: a checker that carries the numbers it is looking for cannot tell a fix from a coincidence. **Three verdicts, not two** — a target the registry will not serve is **UNKNOWN** (exit 2), a target the analyser **crashed** on is a **FAIL** (exit 1), a difference from the baseline is a FAIL. `scripts/qa/ecosystem_regression_falsify.mjs` proves the check can go red, with **16** assertions over a drifted counter, a drifted family count, a drifted per-file count, a drifted sidecar hash, an unobtainable target and a crashing analyser. The step is **local only, on purpose**: the CI runner installs the newest toolchain, and a count the newest parser reads differently would fail there for a reason that has nothing to do with this tree.

**THE PUBLISHED INTERFACE DOES NOT CHANGE.** The `.mbti` at `v0.1.40` and the one this release publishes are **byte-identical** — **26,207** bytes, **1,279** lines each — so `scripts/qa/release_interface.mjs` finds **0** breaks a consumer can see.

**THE MEASUREMENT MOVED, BECAUSE THIS TREE MEASURES ITSELF.** The per-package measurement was re-run with the driver after the version bump, not edited by hand: this tree's trace grew by **142** bytes, **22,729,567 → 22,729,709**, and the largest per-package entry **21,961,574 → 21,961,716**. The two corpus rows moved too, because the corpus they measure moved: they now read the **0.6.1** and **0.164.71** corpora, and their byte counts are **76,698,408 / 112,282,734** and **80,035,384**. **AND THE MEASUREMENT WAS RE-RUN AGAIN AFTER THE LOOP-TAINT REPAIR, AND IT MOVED AGAIN** — this tree's trace is now **22,818,603** bytes with a largest entry of **22,050,335**, and the corpus rows are **76,894,898 / 112,505,229** and **80,173,782**. The repair removed the taint the blanket loop rule invented, and the trace is where that taint was recorded: the **events** moved and the **bytes** moved with them.

**AND THE COMMITTED CORPUS WAS REGENERATED, BECAUSE THE REGISTRY HAD MOVED UNDER IT.** MEASURED 2026-12-03: `@latest` resolved to doubleML **0.164.71** — three releases past the **0.164.68** the artefacts named — and static-analysis **0.6.1**, and `node scripts/qa/release_rehearsal.mjs` printed the rows the README would have to publish. So `reports/` was regenerated with the published recipe against the corpora the registry serves, and every published number was rewritten from the new artefacts: static-analysis statements **18,336 → 18,397**, events **676,331 → 677,028**, steps **137,326 → 137,437**, unsupported **774 → 776**, functions **3,305 → 3,318**; doubleML moved its version three times and **not one** number the report shows moved with it — **220** files, **30,333** statements, **508,422** events, **3,356** L2 findings and **265** taint sinks are identical across 0.164.68, 0.164.70 and 0.164.71. The rehearsal exits **0** against the regenerated corpus; it will exit **1** the day the registry moves again, and that is what it is for.

**AND THE README WAS AUDITED, LINE BY LINE, AGAINST THE TREE — because a release note is also a set of claims, and a claim that was true when it was written is not a claim that is true now.** Every number in the live text was re-measured: the badge, the trace size, the host contract, the compatibility contract, the file and test counts, the harness population, the matrix and counterexample numbers, the funnel, the coverage formats, the `.mbti` baseline, the published-artefact pin — and the ones that had drifted were rewritten from the measurement, not from memory. **A WHAT IS NOT VERIFIED section now says plainly what this project does not claim**: that a target which cannot be found still exits **0** (a defect, still open), that the corpus is a snapshot, that no production-load test and no same-workload head-to-head has been run, that the performance numbers are one machine's, and that the `.mbti` has not changed since 0.1.36. **AND ONE OF THOSE CLAIMS WAS WRONG IN THE OTHER DIRECTION, AND THE AUDIT CAUGHT IT.** The page used to say "**355 of 361** tests run on wasm-gc"; MEASURED 2026-12-03, with `supported_targets` widened so the toolchain would compile there at all, `moon test src/app --target wasm-gc` exits **1** on `Error: [4021] Value run_async_main not found in package 'async'` — the one white-box test file that asks for a runtime entry point the core's wasm-gc stub does not have stops the **compiler**, so it costs the whole test target and not the six tests it used to be credited with costing. Move that file aside and **363 of 369** pass, and `moon build src/app --target wasm-gc` is exit **0**. The honest statement is the stricter one, and it is the one now published.

**AND THE GATE IS GREEN, ALL OF IT: 68 steps, 68 passed, 0 failed, 0 unknown.** The tests are **369** on all three targets. The new step is the falsifier of the loop-taint repair — the check that puts the old behaviour back and requires the pins to go red, because a pin that cannot go red is not a pin — and the two ecosystem steps are **local only** — the parity invariant is one-way ("every check CI runs must also run in the local gate"), so a gate-only step is the harmless direction.

### What changed in 0.1.40

**THE DEFAULT OUTPUT DIRECTORY WAS THE REPOSITORY'S OWN COMMITTED CORPUS, AND A SELF-CHECK OVERWROTE THE EVIDENCE IT WAS MEANT TO BE COMPARED AGAINST. 0.1.40 IS THE RELEASE THAT CARRIES THE FIX — and the fix is a DECISION that was written down and then made: the 2026-11-25 QA round diagnosed this failure mode, left the behaviour unchanged and said, in so many words, "it is a decision for the maintainers". This is that decision.** The published interface does not change: the `.mbti` this release publishes is byte-identical to the one 0.1.39 published, so no consumer's build can break.

**THE DEFECT, MEASURED ON THIS REPOSITORY.** A bare `moonx riantr/LunaFlow@latest` wrote **13** files into `reports/` — and `reports/` is, in this repository, the **COMMITTED CORPUS**: the report, the sidecar and the summary of the two corpora and of the fixture. The self-check therefore **overwrote the evidence it was supposed to be compared against**, and the overwrite read as a change in the analysis. MEASURED again while this release was being prepared: the same 13 files, `riantr_LunaFlow_0.1.39.*`, written into the corpus by a run with no `--out`.

**THE FIX: THE DEFAULT IS A BUILD DIRECTORY.** It is `_build/qa/lunaflow` now. A build directory is what it is for — it is disposable, it is never tracked, and a run that nobody asked to keep leaves **nothing** behind in the tree it was pointed at. The corpus is still WRITTEN there, **deliberately**: the measurement driver passes `--out reports` on purpose, and the corpus stays committed evidence.

**AND THE REPORT NO LONGER PRINTS A COMMAND THAT OVERWRITES THE CORPUS.** The reproduction line in the report's §10 used to read `--out reports/`. In a tree that carries a corpus, `reports/` IS the corpus, so the command the report handed to a reader was a command that **overwrote the evidence**. The output directory is not in `ReportInput` — adding a field to a `pub(all)` struct would break every consumer that builds one — so the command now says **nothing** about it and the default applies.

**THE CHECK MEASURES THE REPOSITORY'S OWN CORPUS, BEFORE AND AFTER.** `scripts/qa/default_output.mjs` runs the analyser with no `--out` and asserts that the committed corpus is **byte-identical** afterwards — the same files, the same sizes, the same SHA-256 — and that the artefacts landed in the default build directory and in **nothing** else. **The default is READ OUT OF THE TOOL'S OWN SOURCE** — `Opts::default()` in `src/command/command.mbt` — because a check that carries the answer it is looking for cannot tell a fix from a coincidence, and cannot notice a change to the declaration. Its expectation is a **parameter**, so it can be asked a different question, and `scripts/qa/default_output_falsify.mjs` uses that: pointed at the old default (`reports`) the check goes **red** and says where the artefacts are not. **7** checks in the check, **13** in the falsifier.

**AND THE GHERKIN SCENARIO CARRIES IT TOO.** The malformed-command-line scenario now asserts that nothing is written into the **corpus directory** as well as into the working directory — the two are different directories, and only the second was checked.

**AND THE GATE WAS BLIND — THE CHECK THAT WAS SUPPOSED TO PROTECT THE CORPUS DELETED IT, AND 63 GREEN STEPS DID NOT SEE IT.** MEASURED 2026-11-28, while this release was being prepared: the first version of the new default-output check **cleared** the directory it was told to expect artefacts in, and its falsifier pointed that at the **old default** — which IS this repository's committed corpus. So the check DELETED all **28** corpus files — **194,178,849** bytes of committed evidence — and the gate came back **GREEN**, because **NOTHING IN IT LOOKED AT THE WORKING TREE**. `git status` showed 28 deleted files; the gate said "63 passed, 0 failed". The files were restored from the index, and the tree is clean again: **28** tracked, **28** on disk.

**THE BLIND SPOT WAS NOT THE CHECK — IT WAS THE QUESTION THE GATE WAS ASKING.** A gate that runs 63 checks and says GREEN has answered "did every check agree with what it claimed?". It has NOT answered "is the tree still the tree?". Those are different questions, and only the second one catches a check that destroys what it measures. So the gate now ends with **two** steps that ask it: `scripts/qa/tree_intact.mjs` asks **git's own three** questions — is every tracked file still on disk, is the corpus byte-identical to the index, and did a check leave stray files under the corpus — and it is **last** on purpose, because a step that runs early cannot see what a later step did. `scripts/qa/tree_intact_falsify.mjs` proves it can go red on a tracked file **deleted**, on a corpus file **overwritten**, and on a **stray** file, against git repositories of its own.

**AND THE CHECK THAT DELETED THE CORPUS WAS REWRITTEN, NOT PATCHED.** The default is now **read out of the tool's own source** instead of carried by the check, so a change to the declaration cannot pass unnoticed; the expected directory is cleared **only when it is inside the build tree**, so the corpus is never cleared whatever the expectation is; and every falsifier case runs against a **replica**, so the real corpus is never the thing at risk.

**THE PUBLISHED INTERFACE DOES NOT CHANGE.** The `.mbti` at `v0.1.39` and the one this release publishes are **byte-identical** — **26,207** bytes, **1,279** lines each — so `scripts/qa/release_interface.mjs` finds **0** breaks a consumer can see. The default lives in a private `Opts` and in the usage text, and neither is published.

**THE MEASUREMENT MOVED, BECAUSE THIS TREE MEASURES ITSELF.** The per-package measurement was re-run with the driver. On this tree: **7,926 → 7,927** statements, and the trace grew by the one statement. The two corpus rows did not move — they measure **pinned** corpora.

**AND THE PUBLISHED RELEASE IS THIS TREE — MEASURED, NOT ASSERTED.** `moonx riantr/LunaFlow@0.1.40` over this tree and the local build over the same tree agree on **every one of the eighteen counters** — files **68**, functions **1,234**, statements **7,927**, unsupported **382**, trace events **230,893**, steps **28,459**, taint sinks **45**, range variables **421**, dead code **0**, unreachable **0**, infinite loop **0**, level **1**, findings **72** — and the two findings sidecars are **IDENTICAL**: **72** rows each, and **not one** of them differs in its message or in its evidence.

**AND THE PUBLISHED DEFAULT OUTPUT DIRECTORY IS THE BUILD DIRECTORY.** MEASURED against the registry's own copy: a bare `moonx riantr/LunaFlow@latest` writes **4** files into `_build/qa/lunaflow`, into **nothing** in the working directory, and into **nothing** in `reports/` — and a corpus placed in the tree before the run is **byte-identical** afterwards, the same sizes and the same SHA-256. The report it prints names **no** output directory: `LunaFlow analyze <coord>@latest --funnel`.

**AND THE PUBLISHED PACKAGE CARRIES NEITHER THE CORPUS NOR A RAW TRACE.** Measured from what the registry serves: **183** files, **3,745,009** bytes unpacked, the largest entry `LunaFlow_Logo.png` at **993,480** bytes, **0** raw traces and **0** corpus files — package digest `626ca51d8ae49ebc1fe7471e2265ce39c4b2b3a896a1cc8f6b9c7555788452fc`.

**AND THE GATE IS GREEN, ALL OF IT: 65 steps, 65 passed, 0 failed, 0 unknown.** The tests are **360** on all three targets. The last two steps are new: `tree_intact_falsify.mjs` proves the tree check can go red, and `tree_intact.mjs` asks it — **last**, because a step that runs early cannot see what a later step did.

### What changed in 0.1.39

**`@latest` PINNED THE OLDEST VERSION, AND THE REPORT DESCRIBED A TREE 24 DAYS OLDER THAN THE ONE THAT WAS ASKED FOR. 0.1.39 IS THE RELEASE THAT CARRIES THE FIX — and it is the first one that does: the published 0.1.38 still pins the OLDEST version the fetch left behind, for every module whose version carries a build hash, which is every module the toolchain itself ships. The published interface does not change: the `.mbti` this release publishes is byte-identical to the one 0.1.38 published, so no consumer's build can break.**

**THE DEFECT, MEASURED ON THE TOOLCHAIN'S OWN STANDARD LIBRARY.** `moonx riantr/LunaFlow@latest moonbitlang/core@latest` analysed `moonbitlang/core` **0.1.20261102+97801ee1b** while the registry's latest was **0.1.20261126+3c0520448** — **24 days** newer — and the report's title named the OLDER tree. Every number in that report described the older tree: **1,444** files against the **1,542** of the tree that was asked for, **14,967** functions against **15,836**, **99,586** statements against **105,518**.

**THE CAUSE IS THE COMPARISON, NOT THE FETCH.** The analyser pins the **newest** of the directories the fetch wrote, and the version comes from the FILESYSTEM rather than from a parsed log — that part was right. But a toolchain module's version is a DATE with a build hash on the end — `0.1.20261126+3c0520448` — and the comparison read the **whole** third segment as a number, so the hash made it unparseable: **every** toolchain version degraded to `[0, 1, 0]`, compared **equal** to every other toolchain version, and the first directory in the list won. The list is sorted, so the **oldest** won. `parse_int` returned its fallback for the whole segment the moment it met the `+`.

**THE SCOPE IS EXACTLY THE MODULES THAT CARRY A BUILD HASH.** The three-number versions — `riantr/moonbit_doubleML@0.164.68`, `riantr/moonbit_static_analysis@0.6.0` — were never affected, and the committed corpus over them did not move. The toolchain's own modules all carry the hash, and all of them were affected.

**THE FIX.** A version segment is read as its **leading number** (`20261126`), **every** segment is compared rather than the first three, and a tie is broken by the byte order of the two strings — so the comparison is an **order** and not "whichever directory the list handed over first". `parse_int` keeps its strict semantics on purpose: it reads CLI arguments and numbers in the tree, and a leading-digits rule there would change what `--max-functions 100abc` means. The fix is at the version layer, where the hash actually is.

**THE FALSIFICATION IS PROVEN, NOT ASSUMED.** `scripts/qa/version_pin.mjs` plants a **DECOY** — a version directory one day older than the registry's latest, in a scratch probe of its own — so the candidate list holds a **wrong answer** and the check has something to reject. MEASURED: **with the fix reverted the check goes red and names what it analysed — the decoy, `files=1`** — and with the fix it is green, `files=1,542`. `scripts/qa/version_pin_falsify.mjs` proves the check can fail: a candidate **newer** than the registry's latest turns it red, a registry version that cannot be fetched takes it to **UNKNOWN** (exit 2) rather than to a pass, and the ordinary run stays green. Both are **gate steps now** — in the local gate and in CI.

**THE PUBLISHED INTERFACE DOES NOT CHANGE.** The `.mbti` at `v0.1.38` and the one this release publishes are **byte-identical** — **26,207** bytes, **1,279** lines each — so `scripts/qa/release_interface.mjs` finds **0** breaks a consumer can see. The two new helpers are private.

**AND THE MEASUREMENT MOVED, BECAUSE THIS TREE MEASURES ITSELF.** The per-package measurement was re-run with the driver after the version bump, not edited by hand. On this tree: **871 → 873** functions entered, **27,585 → 27,610** steps, **139,746 → 139,896** events, **22,707,387 → 22,729,567** bytes of trace, largest entry **21,939,394 → 21,961,574**. The two corpus rows did not move: they measure **pinned** corpora.

**AND THE GATE IS GREEN, ALL OF IT: 61 steps, 61 passed, 0 failed, 0 unknown.** The tests are **360** on all three targets.


**AND THE PARITY THIS RELEASE WAS FOR IS MEASURED: `@latest` NOW SAYS WHAT THIS TREE SAYS.** `moonx riantr/LunaFlow@latest` over this tree resolves **0.1.39** — the artefact it writes is named `riantr_LunaFlow_0.1.39` — and its summary was compared with the local build's, field by field: **all 18 counters are equal** — files **68**, functions **1,234**, statements **7,926**, unsupported **382**, trace events **230,893**, steps **28,459**, taint sinks **45**, range variables **421**, dead code **0**, unreachable **0**, infinite loop **0**, level **3**, findings **120** — and the two findings sidecars are **IDENTICAL**: **120** rows each, and **not one** of them differs in its message or in its evidence. **The published release is the tree.** Before this release the same comparison said otherwise: the published 0.1.38 pinned the OLDEST version the fetch left behind, so it analysed a tree 24 days older than the one that was asked for.

**THE PUBLISHED BYTES, MEASURED FROM THE REGISTRY'S OWN COPY — not from this tree.** A local build says what this source produces; it does not say what a reader downloads. So the record below is the cached package the registry served, `~/.moon/registry/cache/riantr/LunaFlow/0.1.39.zip`:

| what | measurement |
|---|---|
| the published package | **1,980,777 bytes** |
| SHA-256 | `dcfaee7a80981ffae5daea6e3127d9d6648bee98bf4e895df38c4ff9e5d7440b` |
| what is in it | **179** files, **3,686,749** bytes unpacked, largest entry `LunaFlow_Logo.png` at **993,480** bytes, and **no raw trace** — the traces stay in the repository |
| a clean consumer resolving it | `scripts/qa/verify_published.mjs 0.1.39` → **4 of 4 PASS**, `moon add` pins `riantr/LunaFlow@0.1.39`, the consumer builds and runs, and the published library API answers |
| the published artefact over the fixture corpus | `scripts/qa/published_items.mjs 0.1.39` → **14 of 14 PASS**, and the published report matches the local build's on the same corpus — **29 findings** each. The published artefact also carries the **counterexample section**: its table and its sidecar agree, and the sidecar is **byte-identical** to the local build's — **2,204 bytes**, **9** rows |
| the check that would catch a published artefact that does not | `scripts/qa/published_items_falsify.mjs 0.1.39` → **6 of 6 PASS**, on **copies** of the local artefacts |

That is the release verified through the artefact a reader actually gets. It cannot be checked from the tree, which is why it is a separate row. And the **package the registry read** is the one the envelope check measured against the **real archive**: **179** files, **3,686,749** bytes unpacked, largest entry **993,480** bytes — inside the envelope the registry has already accepted (**46,274,868** and **39,479,846**).
### What changed in 0.1.38

**THE RECURSION GUARD WAS SILENT, AND A TRUNCATED ANALYSIS LOOKED LIKE A CLEAN ONE. 0.1.38 IS THE RELEASE THAT CARRIES THE FIX — and it is the first one that does: the published 0.1.37 was cut from `7cccda8` (2026-11-24, 23:12), and the fix landed the next morning (`32ca2e9`, 2026-11-25, 07:52), so the version the registry served until now truncated recursion SILENTLY. The published interface does not change: the `.mbti` this release publishes is byte-identical to the one 0.1.37 published, so no consumer's build can break.**

**THE DEFECT.** The L1 interpreter followed a call chain until the recursion depth budget was spent, and then returned `VUnknown` — no claim, no event, no trace. A guard that returns "unknown" without saying so is not a guard: the report read as a clean run where the analyser had stopped looking.

**THE FIX REPORTS THE TRUNCATION; IT DOES NOT DEEPEN THE ANALYSIS.** The depth limit itself is unchanged — it is **6**, at `src/command/command.mbt:1044` — and **no** `--max-depth` flag was added, because the scope of this fix is the REPORT, not the budget. At the guard the interpreter now emits an UNDECIDED `BUDGET-EXCEEDED` claim and an `EvBudget` trace event, exactly as the step budget already does. **No new family was needed**: `BUDGET-EXCEEDED` already means "an analysis budget was exhausted", and the two budgets are told apart by the claim's MESSAGE and EVIDENCE, the same way the L1 and the L2 step budgets already share the family. The claim is made **once per function run**, mirroring the step budget's own flag.

**MEASURED, ON PROBES THE ANALYSER RUNS ITSELF.**

| probe | before the fix | after the fix |
|---|---|---|
| a self-recursive function | 0 claims | **1** claim, verdict `unknown`, evidence `max_depth=6 depth=6 call=r_rec` |
| a mutually recursive pair | 0 claims | **2** claims, one per entry point |
| an ordinary, non-recursive call chain | 0 claims | **0** claims — the analyser must not claim a depth budget for an ordinary call |

**THE FALSIFICATION IS PROVEN, NOT ASSUMED.** With the fix reverted the two new test files fail CLEANLY — `expected 1, actual 0` and `false is not true`, no panic and no abort — and with it they pass. A test that aborts the binary takes the other tests' results down with it, so every read of a claim is guarded. **12** new test blocks, in `src/app/recursion_test.mbt` (**6**) and `src/app/recursion_wbtest.mbt` (**6**): 339 → 351, on all three targets.

**THE ATTRIBUTION NEEDS CORRECTING, AND IT MATTERS.** The L2's loss of `INDEX-OOB` over a recursive call is NOT recursion's: the L2 does not follow user calls at all — a disclosed limitation — so it loses that claim on an ordinary, non-recursive call too. What the recursion fix repairs is the L1's depth guard.

**AND THE PUBLISHED 0.1.37 SAID 71 FINDINGS WHERE THIS TREE SAYS 72 — THE DIFFERENCE IS THE FIX, MEASURED ON THE SAME TREE WITH THE SAME INVOCATION.** The published 0.1.37 and the build of this tree were both run over this tree, with the same arguments, and their two summaries were compared field by field:

| counter | published 0.1.37 | this tree | what moved |
|---|---|---|---|
| trace events | 230,666 | **230,667** | the fix's one `EvBudget` event |
| findings | 71 | **72** | the fix's one `BUDGET-EXCEEDED` claim |
| files · functions · statements | 68 · 1,230 · 7,888 | 68 · 1,230 · 7,888 | nothing |
| unsupported statements | 382 | 382 | nothing |
| steps | 28,434 | 28,434 | nothing |
| taint sinks | 45 | 45 | nothing |
| range variables | 416 | 416 | nothing |
| dead code · unreachable · infinite loop | 0 · 0 · 0 | 0 · 0 · 0 | nothing |
| level | 1 | 1 | nothing |

**Sixteen** counters are equal and **two** moved, and the findings sidecars say the same thing: the one claim that is new is `BUDGET-EXCEEDED | src/app/parser.mbt:1300` — verdict `unknown`, evidence `max_depth=6 depth=6 call=parse_expr` — the analyser's own recursive-descent parser reaching the depth budget while it analyses its own source. The other **71** findings are identical, claim for claim: **not one** of them changed its message or its evidence. A budget cannot be answered by a guard, because THE BUDGET IS THE BOUND, so the claim is REGISTERED in `src/app/selfscan_guards_wbtest.mbt` rather than guarded away.

**THE COMMITTED ARTEFACTS DID NOT MOVE, AND THAT WAS MEASURED, NOT ASSUMED.** `doubleML` **0.164.68** reports **19** `BUDGET-EXCEEDED` claims and `static_analysis` **0.6.0** reports **34** — every one of them a **step**-budget claim (`max_steps=2000`), and **not one** a depth-budget claim (`max_depth`). So `reports/` was NOT regenerated and the published totals stand.

**THE PUBLISHED INTERFACE DOES NOT CHANGE.** The `.mbti` at `v0.1.37` and the one this release publishes are **byte-identical** — **26,207** bytes, **1,279** lines each — so `scripts/qa/release_interface.mjs` finds **0** breaks a consumer can see. The recursion guard lives inside the interpreter, and `Interp` is a private type: no declaration changed shape, so no consumer's build can break.**

**AND THE MEASUREMENT WAS RE-RUN AFTER THE VERSION BUMP, AND EVERY COUNTER CAME BACK THE SAME.** The per-package measurement names this tree's traces after the module coordinate, so a version bump renames them; the artefact was regenerated with the driver, not edited by hand. On this tree: **871** functions, **27,585** steps, **139,746** events, **22,707,387** bytes of trace, largest entry **21,939,394** — every one of them the number the committed artefact already carried, and the two corpus rows the same: `static_analysis` **0.6.0** at **76,591,727** bytes module-wide and **112,175,918** per package, `doubleML` **0.164.68** at **80,035,384**. **Only the trace FILE NAMES moved, and they moved with the version in them.**

**AND THE GATE IS GREEN, ALL OF IT: 59 steps, 59 passed, 0 failed, 0 unknown.** The tests are **358** on all three targets.

**AND THE PARITY THIS RELEASE WAS FOR IS MEASURED: `@latest` NOW SAYS WHAT THIS TREE SAYS.** `moonx riantr/LunaFlow@latest` over this tree resolves **0.1.38** — the artefact it writes is named `riantr_LunaFlow_0.1.38` — and its summary was compared with the local build's, field by field: **all eighteen counters are equal** — files **68**, functions **1,230**, statements **7,888**, unsupported **382**, trace events **230,667**, steps **28,434**, taint sinks **45**, range variables **416**, dead code **0**, unreachable **0**, infinite loop **0**, level **1**, findings **72** — and the two findings sidecars are **IDENTICAL**: **72** rows each, and **not one** of them differs in its message or in its evidence. **The published release is the tree.** Before this release the same comparison said otherwise: the published 0.1.37 was one event and one claim short, and that gap WAS the fix.

**THE PUBLISHED BYTES, MEASURED FROM THE REGISTRY'S OWN COPY — not from this tree.** A local build says what this source produces; it does not say what a reader downloads. So the record below is the cached package the registry served, `~/.moon/registry/cache/riantr/LunaFlow/0.1.38.zip`:

| what | measurement |
|---|---|
| the published package | **2,132,359 bytes** |
| SHA-256 | `8c7da2df2800a3ab6d1253f0c76f10236b57a0257ed76a71f5f01fd71b2770c4` |
| what is in it | **186** files, **5,516,792** bytes unpacked, largest entry `LunaFlow_Logo.png` at **993,480** bytes, and **no raw trace** — the traces stay in the repository |
| a clean consumer resolving it | `scripts/qa/verify_published.mjs 0.1.38` → **4 of 4 PASS**, `moon add` pins `riantr/LunaFlow@0.1.38`, the consumer builds and runs, and the published library API answers |
| the published artefact over the fixture corpus | `scripts/qa/published_items.mjs 0.1.38` → **14 of 14 PASS**, and the published report matches the local build's on the same corpus — **29 findings** each. The published artefact also carries the **counterexample section**: its table and its sidecar agree, and the sidecar is **byte-identical** to the local build's — **2,204 bytes**, **9** rows |
| the check that would catch a published artefact that does not | `scripts/qa/published_items_falsify.mjs 0.1.38` → **6 of 6 PASS**, on **copies** of the local artefacts |

That is the release verified through the artefact a reader actually gets. It cannot be checked from the tree, which is why it is a separate row. And the **package the registry read** is the one the envelope check measured against the **real archive**: **186** files, **5,516,792** bytes unpacked, largest entry **993,480** bytes — inside the envelope the registry has already accepted (**46,274,868** and **39,479,846**).

### What changed in 0.1.37

**THE DEFAULT SCAN NOW RUNS PACKAGE BY PACKAGE. A scan with no mode flag does what `--per-package` did, and `--module-wide` is the new name for what it used to do. The measurement that justified the mode is the measurement that decided the default: a module-wide budget is spent on the FIRST packages in file order, so the rest of the tree is never interpreted.**

**WHAT CHANGED, EXACTLY.**

- **The CLI's default.** `Opts.per_package` is now **true**, so `LunaFlow analyze` scans package by package and writes **one trace file per package**. The flag `--per-package` still exists and still means the same thing — it is now the default, stated explicitly.
- **The new flag `--module-wide`.** One step budget for the WHOLE module, spent on the first packages in file order, and **one** trace file for the module. This is what the scan used to do by default, and it is still the right choice when the modules compared are of very different sizes, because then the per-package budget multiplies the work by the package count.
- **The library.** `run_module_packages(..., per_package?)` now **defaults to true**. `run_module` is **unchanged** and stays the **module-wide** runner: its `max_total_steps` means "the module's budget", and a budget that silently became a per-package one would change what the number MEANS for every caller that already passes it — a change no signature check would catch. `release_interface.mjs` still finds **0** breaks a consumer can see.
- **The count cap stays module-wide.** `--max-functions` bounds the dynamic layer's entry points across the whole module, because a reader who asked for "150 functions" did not ask for "150 functions per package".

**THE COMMITTED ARTEFACTS WERE REGENERATED** under the new default, with the same recipe (`--funnel --trials 4` and one slice each), and the numbers moved because the mode reads more:

| corpus | what moved | module-wide | the per-package default |
|---|---|---|---|
| `static_analysis` 0.6.0 | L1 events | 464,097 | **676,331** |
| | taint sinks | 188 | **293** |
| | findings | 406 | **517** |
| | trace files | 1 | **17** |
| `doubleML` 0.164.68 | — | one package, so the mode changes nothing | |
| `fixtures/vuln_demo` | — | one package; the trace is **byte-identical** | |

**AND THE REGISTRY MOVED UNDER THE MEASUREMENT.** doubleML is now **0.164.68**, not 0.164.66, so the committed artefact names the version the registry served and the measurement was re-run against that same corpus. The fixture's trace is **byte-identical** across the two modes — one package, one file, the same bytes — which is the cleanest possible statement that the mode changes nothing when there is only one package.

**AND THE DEFAULT FLIP BROKE THREE CHECKERS — ONE OF THEM HAD BEEN PASSING FOR THE WRONG REASON.** A run writes **one trace file per package** now, and three harnesses still assumed one file per run. The gherkin runner **named** the trace, so it read a file that does not exist and the scenario crashed. The e2e harness named it too, and it read a **leftover** from a run before the flip: it compared that leftover with itself and called the run deterministic. And the coverage check demanded the report's wording "the step budget was not reached", which the per-package report words as "none of them was reached". **THE E2E ONE MATTERS MOST: its size ceiling took the FIRST trace file in the directory — which, for the static-analysis module, was a **0-byte** file — and called it the run's evidence.** The trace is now **FOUND**: every `*_trace.jsonl` in the output directory, sorted, and **summed**, and the output directory is emptied before the run, for the same reason the module runs already emptied theirs. A check that measures nothing is not a check, and this one measured nothing **and passed**.

**AND THE PUBLISHED 0.1.37 REPRODUCED THIS TREE EXACTLY AS IT STOOD AT THE RELEASE.** The peer round was run again against the published release, and `moonx riantr/LunaFlow@latest .` over the tree of that day agrees with the local build on **every** counter: 66 files, 1,202 functions, 7,746 statements, 230,577 events, 28,420 steps, 48 L2 findings, 45 taint sinks, VCs 2 / 1 / 3 — and their findings sidecars are **byte-identical**. The published release writes **ten** traces, one per package, exactly as the local build does: the new default is what a reader gets, not only what the source says. The peer analyzer's own verdict on the tree did not move: **73 of 76** files fully understood, **0** findings withheld, and all **3** actionable findings in the deliberately vulnerable fixture corpus, none in the source that ships.

**AND THE PEER ROUND WAS RUN AGAIN OVER THE TREE THAT CARRIES THE FIX, AND THE ONE DIFFERENCE IS THE FIX.** Over the tree as it stands now the published **0.1.37** and the local build agree on **every** counter except **two**: the published release reports **230,666** trace events and **119** findings, the local build **230,667** and **120**. Everything else is identical — 68 files, 1,230 functions, 7,888 statements, 28,434 steps, 48 L2 findings, 45 taint sinks, VCs 2 / 1 / 3. The difference is exactly the one claim the recursion fix adds and the one trace event it writes: **one of each**.

**AND THE GATE IS GREEN, ALL OF IT: 59 steps, 59 passed, 0 failed, 0 unknown.** The tests are **358** on all three targets — 0.1.37 shipped **339**, the recursion fix that followed it added **12**, the sink test that closed the last untested family added **1**, the two CFG self-loop tests added **2**, and the four allocation tests that closed the last whitebox-only families added **4**. 0.1.37 itself shipped with the same **54** steps as 0.1.36 — the default flip added no step, because the claims it needed went into the checks that already existed — and a **55th** was added after the release, when one of the gates turned out to be **blind**. A **56th** followed the peer round: `scripts/qa/peer_scan.mjs` was CI step 56 all along and was **not** in the local gate, so a local 55/55 could sit beside a red CI — and did, for five commits, until the peer round named the failing step. The **57th and 58th** closed what that investigation exposed: the peer scan's own falsifier, which CI ran and the gate did not, and `scripts/qa/gate_parity.mjs`, which asserts the one-way invariant the failure taught — **every check CI runs must also be run by the local gate**.
**AND ONE OF THE GATES WAS BLIND — the coverage-route check could not fail, and it said it could.** `scripts/qa/coverage_route.mjs` strips comments and string literals before it looks for the identifiers the coverage reporter's lexer reserves, and its stripper treated a `#|` as the start of a block string closed by `|#`. **MoonBit's multi-line string has NO terminator** — the literal opens with `#|`, every content line carries the prefix, and it ends at the first line that does not. So the closer was never found, and the stripper blanked **the rest of the file**. MEASURED by evaluating the stripper out of the tracked source: the check read **20,964** of the tree's code lines where it reads **24,321** now — **3,357 more, 16.0 % more**. `src/command/command.mbt` was the worst case: its 65-line usage text is one multi-line literal, and the **1,158** code lines after it were invisible.

**THE CONSEQUENCE WAS A CHECK THAT MEASURED NOTHING AND SAID OK.** A reserved identifier planted after that literal left the check **green** — proved on a **copy**, by a falsifier that now ships: `scripts/qa/coverage_route_falsify.mjs` plants one in three places (after a multi-line literal, in a file with no literal, and before any literal) and asserts the check goes **red** for the right reason and names the file, plus a **control** it must not notice. **11 checks.**

**AND THE 0.1.27 NOTES HAD SAID IT WAS ALREADY FALSIFIED.** They published "the gate is **falsified** against both failure modes: it is proved to fail, not assumed to" — and no falsifier for this check ever existed in the repository. It is true from this fix on, and it was false for the seven days in between.


**THE PEER ROUND FOUND A REAL DEFECT, IN THE LOADER.** `moonx riantr/moonbit_static_analysis@latest .` over this tree reported `src/app/scan.mbt` as a file it could not parse — and that file IS the loader: the file that walks the tree. The cause was a tuple pattern in a `for` header (`for (rel, pkg) in st.files`), one of the peer's three known blind spots, which 0.1.36 had introduced. The tuple is now unpacked inside the loop, and the peer reads the file whole again: **73 of 76** files understood (**96.0 %**), the three gaps are exactly the ones in `docs/qa/PEER_PARSE_GAPS.json`, and **0** findings are withheld. The peer's own classification of the tree improved with it (`unreliable` 44 → **39**).

**THE CHECKERS THAT CARRIED THE OLD CORPUS VERSION WERE FIXED, NOT PATCHED.** **Seven** of them named the corpus version in their own source, and the registry moved doubleML from 0.164.66 to 0.164.68 while this was being written. A checker that carries the version stops finding the artefact the day the registry moves, and then compares **nothing**, which looks exactly like a pass. **Four** of them now **FIND** the committed artefact in the tree's own reports directory — through one shared helper, `scripts/qa/committed_artefact.mjs` — and the README's table row says which version it names. The other three still carry a version **on purpose**, and each says why: `verify.mjs` validates a named artefact, the envelope falsifier must name a real path to build a failing package, and the measurement driver pins the corpus it measured and falls back to the newest one that is there.

**THE PUBLISHED BYTES, MEASURED FROM THE REGISTRY'S OWN COPY — not from this tree.** A local build says what this source produces; it does not say what a reader downloads. So the record below is the cached package the registry served, `~/.moon/registry/cache/riantr/LunaFlow/0.1.37.zip`:

| what | measurement |
|---|---|
| the published package | **2,092,218 bytes** |
| SHA-256 | `2bcb6b9dbf89e56c0ee0d50e379f9131e0cd1f6e90e72803e39c5dda9f54b635` |
| what is in it | **180** files, **5,396,019** bytes unpacked, largest entry `LunaFlow_Logo.png` at **993,480** bytes, and **no raw trace** — the traces stay in the repository |
| a clean consumer resolving it | `scripts/qa/verify_published.mjs 0.1.37` → **4 of 4 PASS**, `moon add` pins `riantr/LunaFlow@0.1.37`, the consumer builds and runs, and the published library API answers |
| the published artefact over the fixture corpus | `scripts/qa/published_items.mjs 0.1.37` → **14 of 14 PASS**, and the published report matches the local build's on the same corpus — **29 findings** each. The published artefact also carries the **counterexample section**: its table and its sidecar agree, and the sidecar is **byte-identical** to the local build's — **2,204 bytes**, **9** rows |
| the check that would catch a published artefact that does not | `scripts/qa/published_items_falsify.mjs 0.1.37` → **6 of 6 PASS**, on **copies** of the local artefacts |

That is the release verified through the artefact a reader actually gets. It cannot be checked from the tree, which is why it is a separate row. And the **package the registry read** is the one the envelope check measured against the **real archive**: **180** files, **5,396,019** bytes unpacked, largest entry **993,480** bytes — inside the envelope the registry has already accepted (**46,274,868** and **39,479,846**).

### What changed in 0.1.36

**THE SCAN CAN NOW RUN PACKAGE BY PACKAGE, and the measurement says exactly what that buys: it gets PAST the analysis cap on a module that has several packages, and it does NOT get past the publish ceiling. The ceiling is a limit on the TOTAL size of the evidence, and more coverage means MORE evidence — so the mode moves the publish problem away, not past it.**

**THE MODE.** A MoonBit package is the directory that holds its `moon.pkg`. The step budget is a bound on the WORK, and the work of a module is the work of its packages — so a module-wide budget is spent on the FIRST packages in file order, and the rest of the tree is never interpreted. `--per-package` gives each package its own budget: a module of N packages has a budget of N times the one. The `--max-functions` count cap stays **module-wide** — a reader who asked for "150 functions" did not ask for "150 functions per package". The trace is written **one file per package**, and the report gains a package table: what each package cost, and whether its own budget was reached.

**THE MEASUREMENT (A) — THE ANALYSIS CAP.** Three corpora, three modes: `--module-wide`, `--per-package` (**the default since 0.1.37**), and `--per-function` with no budget at all, which is the ceiling the analyser can reach. Measured with `--trials 4` on the corpora as they are fetched — doubleML is **0.164.68** now, the version the registry serves.

| corpus | packages | `--module-wide` | `--per-package` (the default) | every function |
|---|---|---|---|---|
| this tree | 10 | 873 functions · 27,610 steps · 139,896 events · **65 of 68** files | **873** functions · 27,610 steps · 139,896 events · **65 of 68** files | 873 · 27,610 · 139,896 · 65 of 68 |
| `riantr/moonbit_static_analysis@latest` | 17 | 711 functions · 100,958 steps · 464,053 events · **70 of 270** files | **1,231** functions · 137,326 steps · 676,287 events · **132 of 270** files | 1,457 · 157,232 · 887,177 · 158 of 270 |
| `riantr/moonbit_doubleML@latest` | **1** | 274 functions · 100,020 steps · 508,366 events · **27 of 220** files | **274** functions · 100,020 steps · 508,366 events · **27 of 220** files | 1,411 · 466,031 · 2,107,384 · 145 of 220 |

**THE MODE IS WORTH EXACTLY WHAT THE PACKAGE COUNT SAYS.** On the static-analysis module the per-package budget takes the scan from **711** functions to **1,231** — **sixteen of the seventeen packages whole**, and only `src/flow` spending its own budget — and it reads **132 of 270** files against the module-wide **70 of 270**. On this tree the module-wide budget is never reached, so the two modes are the same scan. And on **doubleML the mode does NOTHING AT ALL**: that module is **FLAT** — one `moon.pkg`, at its root, so all **220** of its files sit in the root package. There is one package, the package's budget IS the module's budget, and every number above is identical on both sides. That last fact is what decides the publish question.

**THE MEASUREMENT (B) — THE PUBLISH CEILING.** The ceiling is the envelope the registry has ALREADY accepted, read from `docs/qa/PUBLISH_ENVELOPE.json`: the whole package at **46,274,868** bytes unpacked and the largest single entry at **39,479,846**. The per-package mode splits the TRACE, so the largest-entry half is the half it could have addressed:

| corpus | mode | trace files | total bytes | largest entry |
|---|---|---|---|---|
| this tree | module-wide | 1 | 22,856,293 | 22,856,293 |
| this tree | `--per-package` | **10** | 22,856,293 | **22,088,025** |
| `static_analysis` | module-wide | 1 | 76,894,898 | 76,894,898 |
| `static_analysis` | `--per-package` | **17** | **112,505,229** | **79,109,599** |
| `doubleML` | module-wide | 1 | 80,173,782 | 80,173,782 |
| `doubleML` | `--per-package` | **1** | 80,173,782 | 80,173,782 |

**THE ANSWER IS NO, AND THERE ARE THREE REASONS, ALL MEASURED.**

1. **The TOTAL is the binding constraint, and a split does not touch it.** The parts sum to the whole: this tree's ten files add up to the same **22,856,293** bytes its one file held. And the mode interprets MORE, so the total GROWS — on the static-analysis module from **76,894,898** to **112,505,229** bytes, because the extra coverage is extra evidence.
2. **The LARGEST ENTRY does not reliably shrink either.** On the static-analysis module it GREW, from **76,894,898** to **79,109,599** bytes: `src/flow` holds **478,594** of the module's **676,984** events, so the coverage gain inside the biggest package outweighed the split. The split only helps when one package does not hold the whole module — and on this tree it took the largest entry from **22,856,293** to **22,088,025**, a **3.4 %** shave, because `src/app` holds almost everything.
3. **The module whose trace BROKE the envelope is a single-package module.** The upload that 0.1.35's first attempt refused carried an **80,863,997**-byte entry — the doubleML trace, `reports/riantr_moonbit_doubleML@latest_0.164.64_trace.jsonl` as it was named then — and doubleML's files are all in its root package, so that trace **cannot be split at all**: one package, one file, **80,173,782** bytes either way.

**SO THE WAY PAST THE PUBLISH CEILING IS THE ONE 0.1.35 TOOK**: the raw traces stay in the repository and out of the package. The per-package mode's contribution is to the ANALYSIS cap, and that one is real.

**AND THE MEASUREMENT IS REPRODUCIBLE, NOT JUST PUBLISHED.** `scripts/qa/measure_per_package.mjs` is the driver that produced the numbers above, and `docs/qa/PER_PACKAGE_MEASUREMENTS.json` is its output — **tracked**, and it names the corpus version it measured, so a re-run on a newer corpus says so instead of quietly reporting the old numbers. Run it again and the numbers come back; and the table above is compared with that artefact by `scripts/qa/readme_table.mjs`, so a table that drifts away from the measurement goes **red** instead of standing there. The driver now **prints the rows of the table above, ready to paste** — the numbers used to be retyped by hand, and they were retyped wrong once, which is how the table came to disagree with the artefact it was measured from. And the checker compares not only the table but the **prose that repeats these numbers** — here, and in `docs/design.md` §7.2 — because a number that drifts in the prose is published just as loudly as one that drifts in the table.

**THE REGISTER GREW BY ONE CLAIM, AND FOUR MORE WERE FIXED RATHER THAN REGISTERED.** The analyser now makes **61** claims about its own source, was **60**, and the per-package mode's own code is the reason: **five** new claims, of which **four** were answered by making that code better rather than by writing them down. The package's functions and counters are now looked up **by name** — a package is NAMED, not indexed, and a name is not an index — so `functions_by_package` and the trace splitter hold no index that could be out of bounds, and the self-scan's `INDEX-OOB`, `TAINT-INDEX` and `TAINT-INDEX-RANGE` claims on them are GONE. The **fifth** is REGISTERED: `parser.mbt parse_file` **BUDGET-EXCEEDED**, the interpreter's own 2,000-step budget running out inside the parser — the same family as the `is_op`, `ffi_signature`, `run_function` and `top_funcs` rows, and a budget cannot be answered by a guard, because the budget IS the bound.

**THE PUBLISHED INTERFACE GROWS, ADDITIVELY.** Declared here, field by field:

- **New functions**: `run_module_packages(ModuleAst, RunOptions, per_function?, max_total_steps?, per_package?) -> (RunResult, Array[PackageRun])`, `module_packages(ModuleAst) -> Array[String]`, `package_of_files(ModuleAst) -> Map[String, String]`, and `SourceFile::set_package_path(SourceFile, String) -> Unit`.
- **New type**: `PackageRun`, a `pub struct` holding one package's counts.
- **New optional parameter**: `render_report(..., packages? : Array[PackageRun])`. It has a default, so **every existing call still compiles**.
- **`SourceFile` gained a field**, `package_path : String`. `SourceFile` is a plain `pub struct`, so the field is private to the package and a consumer that only reads the type is unaffected.

No declaration **changed shape**, so no consumer's build can break: `scripts/qa/release_interface.mjs` compares the `.mbti` at `v0.1.35` with the one this release publishes and finds **0** breaks a consumer can see. `run_module` itself is **unchanged** — it is the per-package runner without the breakdown, so a caller that does not want the mode compiles and behaves exactly as before.

**THE NEW CHECKS.** `scripts/qa/per_package.mjs` measures the mode: every package the report names is a directory of the tree that holds a `moon.pkg`; the per-package traces hold **every** event of the module, **once**; every event of a package's trace belongs to that package; the report's package table adds up to the module's counts; the report states the rule it followed; the module-wide mode writes **one** trace file and the per-package mode writes **one per package**; and with the **same one-step budget** the module-wide scan enters **one** function while the per-package scan enters one in **every** package. `scripts/qa/per_package_falsify.mjs` proves it can go red, on **copies**: an event in the wrong package's trace, a trace that lost an event, a package table that does not add up, a report that states the module-wide rule — and a **control** it must not notice. The gate is **54 steps** and the tests are **337**.

**THE FLAGS.** `--per-package` is the new one: scan package by package, each package with its own step budget, and write one trace file per package. `--max-total-steps <n>` is the budget, default **100000**, and under `--per-package` it is the budget of **each** package rather than of the module. `--max-functions` still bounds the dynamic layer's entry points, module-wide. `--per-function` lifts both.

**THE PUBLISHED BYTES, MEASURED FROM THE REGISTRY'S OWN COPY — not from this tree.** A local build says what this source produces; it does not say what a reader downloads. So the record below is the cached package the registry served, `~/.moon/registry/cache/riantr/LunaFlow/0.1.36.zip`:

| what | measurement |
|---|---|
| the published package | **2,073,778 bytes** |
| SHA-256 | `9ca710c56f28b1890de188c8ba5f0fa7275a9c3701d23a4f13a16b9a4ec20785` |
| what is in it | **178** files, **5,282,722** bytes unpacked, largest entry `LunaFlow_Logo.png` at **993,480** bytes, and **no raw trace** — the traces stay in the repository |
| a clean consumer resolving it | `scripts/qa/verify_published.mjs 0.1.36` → **4 of 4 PASS**, `moon add` pins `riantr/LunaFlow@0.1.36`, the consumer builds and runs, and the published library API answers |
| the published artefact over the fixture corpus | `scripts/qa/published_items.mjs 0.1.36` → **14 of 14 PASS**, and the published report matches the local build's on the same corpus — **29 findings** each. The published artefact also carries the **counterexample section**: its table and its sidecar agree, and the sidecar is **byte-identical** to the local build's — **2,204 bytes**, **9** rows |
| the check that would catch a published artefact that does not | `scripts/qa/published_items_falsify.mjs 0.1.36` → **6 of 6 PASS**, on **copies** of the local artefacts |

That is the release verified through the artefact a reader actually gets. It cannot be checked from the tree, which is why it is a separate row. And the **package the registry read** is the one the envelope check measured against the **real archive**: **178** files, **5,282,722** bytes unpacked, largest entry **993,480** bytes — inside the envelope the registry has already accepted (**46,274,868** and **39,479,846**).

### What changed in 0.1.35

**THE DEFAULT SCAN NO LONGER STOPS AT 150 FUNCTIONS. It enters EVERY function of the module, and the bound that stops it is a budget on the WORK — the module's step count — not a count of functions. Two real defects came out of the lifting, and both are fixed. The published interface grows, additively: one constant and one optional parameter.**

**THE MEASUREMENT THAT DECIDED IT.** The cap was not a sample of a module — it was the module's **first directory**. Measured on three corpora, the default against `--per-function`:

| corpus | default (150 functions) | every function |
|---|---|---|
| this tree | **7,608** events · 74 findings · 6 sinks | **850** functions · **130,844** events · 111 findings · 39 sinks |
| `riantr/moonbit_doubleML@latest` | **243,472** events · 3,516 findings · 192 sinks | **1,411** functions · **2,103,552** events · 4,630 findings · 1,225 sinks |
| `riantr/moonbit_static_analysis@latest` | **11,520** events · 195 findings · 7 sinks | **1,436** functions · **884,300** events · 533 findings · 310 sinks |

At the **file** level the default read **8 of 64** files here, **20 of 220** on doubleML and **18 of 262** on the static-analysis module — a whole directory's worth of files, and nothing after it. With the cap lifted: **61 of 64**, **145 of 220**, **153 of 262**.

**THE ABSTRACT LAYER WAS NEVER CAPPED.** Its counts are identical on both sides — **47** findings here, **3,316** on doubleML, **188** on the static-analysis module — because `run_abstract` was already bounded by a step budget over the whole module. Only the **dynamic** layer moved.

**WHY A BUDGET AND NOT A BIGGER COUNT.** The same 150 functions cost **3,011** steps here and **47,835** on doubleML — a **16×** spread. A count is not a bound on work, and a file-order count takes whole directories and leaves whole directories uninterpreted. So the cap became a **work budget**, the same shape the abstract layer already had.

**THE DEFAULT SCAN'S BOUND IS 100,000 STEPS.** It covers this tree's **850** functions (**25,153** steps) with **4.0×** headroom, and it is the bound that keeps a large module bounded: on doubleML the budget is spent after **275** of the module's **1,411** functions, and on the static-analysis module after **711** of **1,437**. So the honest statement is *"every function, until the module's step budget is spent"* — and report §2 says exactly that, in the **Entry selection** row, so a reader can tell a complete analysis from a truncated one without inferring it.

**THE COST, MEASURED.** The committed artefacts: doubleML **16.1 s** (was 11.8 s) and a **77.1 MB** trace (was 37.6 MB); the static-analysis module **8.4 s** (was 1.6 s) and a **73.1 MB** trace (was 1.7 MB). The A12 trace ceiling moves with them, **64 MB → 128 MB**, as it has moved before. The self-scan over this tree reads **1,068 ms** (was 743 ms) and enters **850** functions where it entered 150.

**THE PACKAGE THE REGISTRY COULD NOT READ, AND WHY IT COULD NOT.** The first upload of this release was **refused**: `400 Bad Request, detail: Invalid ZIP archive` — and the message names no limit, so the cause had to be measured rather than guessed. `moon publish` packs the working tree minus the files the ignore rules match, and the package carried the **raw traces**: **162,703,756** bytes unpacked and an **80,863,997**-byte entry. The largest archive the registry had served — **0.1.34**, read from the registry's own copy — carried **46,274,868** bytes and a **39,479,846**-byte entry. The compressed size was never the constraint: the registry serves a **14,725,180**-byte package (`moonbitstack/mooncrypt@0.5.2`), larger than the one it refused.

**THE TRACES STAY IN THE REPOSITORY; THE PACKAGE DOES NOT CARRY THEM.** One `.gitignore` line keeps the raw traces out of the archive while they stay committed, and the artefacts a reader uses — the report, the sidecar, the summary — stay in it. The package this release publishes is **172 files**, and its largest entry is **993,480** bytes. **That is what 0.1.35 published, and this section is its record: the rule changed afterwards — the whole corpus leaves the package now — and the record is not rewritten.** See [The corpus is not in the package](#the-corpus-is-not-in-the-package). `scripts/qa/package_envelope.mjs` keeps the package inside the envelope the registry has already accepted, so a release that would be refused fails **here** instead.

**TWO REAL DEFECTS CAME OUT OF THE LIFTING, AND BOTH ARE FIXED.** `contract_above` walked up the source lines with no upper bound, while the loop below it had one — and `start_line` is a parameter of a **published** function, so a caller could read past the end of the file. `P::peek` had no lower bound where `P::peek_at` had one. Both are fixed in the source rather than registered: a claim about this source that a guard can answer is **fixed**.

**THE REGISTER WAS REWRITTEN, because the analyser now makes more claims about itself.** The lifted scan raised the claims from **29** to **60**, in **35** sites, and the register — which is generated from the measurement and refuses to emit a table whose counts disagree with it — was rewritten to match. The register's matcher was **tightened** in the same pass: a row without a trailing `...` now answers exactly one function, so a row for `P::peek` can no longer answer for `P::peek_at`.

**AND THE COUNTEREXAMPLE SAID THE WRONG INPUT, and the GATE caught it.** With the
limit at **64** the minimisation reaches findings it never reached before — and
one of them made the minimiser record an argument that was **not** one of the
analyser's own candidates, with the candidate index **−1**. The cause: the
function under analysis may **write into the array it was given** — MoonBit's
arrays are mutable and aliased — so by the time the counterexample was
recorded, the array no longer held the value the walk had chosen. The
minimiser now reads every candidate index **before** it runs anything, while
the values are still the ones the walk handed over, and the argument it
records is the candidate at that index. `scripts/qa/counterexamples.mjs` was
the check that caught it, and two new tests pin it.

**AND THE COUNTEREXAMPLE LIMIT WAS RAISED, because it was silently dropping findings.** With the limit at **20**, **27 of the 50** dynamic findings were left out of the minimisation; at **64**, **0** are left out — **44** reproduced and **6** that no input reproduced, and the report **lists those six**. The rule is restated: every claim an execution produced is **reproduced or listed as one no input reproduced**, and the minimisation must leave **0** findings out by its limit.

**THE NEW CHECKS.** `scripts/qa/l1_coverage.mjs` measures the coverage rule: the default scan is truncated by no bound at all, it entered **exactly the module's analysable universe** — the number the abstract layer's own scope line names — the step budget stops it when it is made small, the count cap stops it when it is made small, the budget the run used is the one the source declares, and the report's coverage rows agree with the metrics that state them. `scripts/qa/l1_coverage_falsify.mjs` proves it can go red, on **copies**. `scripts/qa/package_envelope.mjs` measures the package the registry has to be able to read — the file set is **git's own** answer to "which files are not ignored", and the packer was **measured** to agree with it — and `scripts/qa/package_envelope_falsify.mjs` proves that can go red too, on **copies**. The gate is **52 steps** and the tests are **332**.

**THE FLAGS.** `--max-functions` still bounds the dynamic layer's entry points, but its default is now **0** — no cap — and it is for a caller who wants a count of its own. `--max-total-steps <n>` is the new one: the module-wide step budget, default **100000**, `0` meaning no budget. `--per-function` lifts both.

**THE PUBLISHED INTERFACE, DECLARED.**

- `pub const DEFAULT_MAX_TOTAL_STEPS : Int32 = 100000` — the default module-wide step budget of the dynamic layer.
- `run_module(ast, opts, per_function?, max_total_steps?)` — the new optional parameter, defaulting to `DEFAULT_MAX_TOTAL_STEPS`.
- `RunResult` gained three fields — `max_total_steps`, `stopped_by_budget`, `stopped_by_count`. It is a plain `pub struct` with private fields, so this is **not** a breaking change.

**THE PUBLISHED BYTES, MEASURED FROM THE REGISTRY'S OWN COPY — not from this tree.** A local build says what this source produces; it does not say what a reader downloads. So the record below is the cached package the registry served, `~/.moon/registry/cache/riantr/LunaFlow/0.1.35.zip`:

| what | measurement |
|---|---|
| the published package | **2,043,877 bytes** |
| SHA-256 | `0269cc5859feb58c411434a7c064dc44ad7a8138875a72973eb253eddb844df0` |
| what is in it | **172** files, **5,187,128** bytes unpacked, largest entry `LunaFlow_Logo.png` at **993,480** bytes, and **no raw trace** — the traces stay in the repository |
| a clean consumer resolving it | `scripts/qa/verify_published.mjs 0.1.35` → **4 of 4 PASS**, `moon add` pins `riantr/LunaFlow@0.1.35`, the consumer builds and runs, and the published library API answers |
| the published artefact over the fixture corpus | `scripts/qa/published_items.mjs 0.1.35` → **14 of 14 PASS**, and the published report matches the local build's on the same corpus — **29 findings** each. The published artefact also carries the **counterexample section**: its table and its sidecar agree, and the sidecar is **byte-identical** to the local build's — **2,204 bytes**, **9** rows |
| the check that would catch a published artefact that does not | `scripts/qa/published_items_falsify.mjs 0.1.35` → **6 of 6 PASS**, on **copies** of the local artefacts |

That is the release verified through the artefact a reader actually gets. It cannot be checked from the tree, which is why it is a separate row.

### What changed in 0.1.34

**A FINDING NOW COMES WITH THE INPUT THAT REPRODUCES IT, AND THE REGISTER OF THE ANALYSER'S CLAIMS ABOUT ITS OWN SOURCE IS NOW CHECKED INSTEAD OF ONLY WRITTEN. The published interface grows — additively, and every declaration is declared at the end of this section.**

**THE COUNTEREXAMPLE: THE SMALLEST INPUT THAT REPRODUCES A FINDING.** Section 5.12 of a report now says, for every finding an execution produced, the smallest input that reproduces it **on its own**, and a `_counterexamples.jsonl` sidecar carries the same table in machine form.

"Smallest" has a boundary, and the boundary is stated rather than implied. The input is minimal over **the analyser's own candidate set** — the values `value.mbt` synthesizes for a parameter's type, in the order that file lists them — and over the analyser's own **product walk**, with the last parameter varying fastest. The counterexample is the **first** input in that walk that reproduces the finding, so **every input before it was tried and did not reproduce**. It is not a globally minimal program and not a minimal source, and the report says so in those words.

The reproduction is matched on the finding's **SITE** — its family, its file, its line and its function — and never on its message or its evidence, because the evidence carries the observed value and the observed value is exactly what the smaller input changes. The **entry** is the function the finding sits in, entered on its own, so no call graph is needed.

**WHAT IS NOT A CLAIM ABOUT AN INPUT IS COUNTED APART, AND WHAT IS LEFT OUT IS NAMED.** The CFG families are claims about the program's shape and the L2 families are may-claims over the whole input set: neither has an input to minimise, and both are counted in their own number — **67** on this tree. A finding an execution produced that **no** input reproduced is **listed**, with its message, because a count is not a list.

**IT IS OPT-IN AND BOUNDED.** `--counterexamples` turns the section on, `--counterexample-limit <n>` bounds how many findings are minimised (default **20**), and a shared budget of **4,000** inputs bounds the work. A bound that stopped the minimisation is reported, not hidden.

MEASURED on this tree: **8** counterexamples for the **9** findings an execution produced, **22** inputs tried in total, **1** finding with no counterexample — `BUDGET-EXCEEDED` at `src/app/ffi.mbt:391`, a claim about the analyser's own step budget and so not a claim about an input — **0** left out by the limit. Over the fixture corpus: **9** counterexamples for **9** findings, **12** inputs tried, e.g. `lookup(values = [], index = 0)` and `copy_prefix(buffer = [], len = 1)`.

**THE REGISTER DRIFTED, AND IT IS NOW CHECKED.** `src/app/selfscan_guards_wbtest.mbt` holds the register: every claim the analyser makes about its **own** source, and the guard that answers it. It was measured on 2026-11-22 against **26** claims. The tree makes **29** — three of them `INDEX-OOB` in `rule_dimension_matrix`, a function that section 5.11 added afterwards, and **nobody had answered them**. That is exactly what the register itself calls *"a claim nobody has answered, and that is the kind that hides a real defect"*.

`scripts/qa/selfscan_register.mjs` re-measures the register on every run. Every claim the analyser makes about this source must be **in** the register with the count that was measured; every claim in the register must **still** be made; the headline count must be the count that was measured; the register's own rows must add up to that headline; every family it names must be a family the analyser **has**, read from `src/app/model.mbt` rather than from a list the checker carries; and every site it names must still be in the source. The comparison does not depend on the toolchain: the claims come from this module's **own** parser (`src/app/parser.mbt`) reading this module's **own** source, so a newer MoonBit does not move them. A difference means the **tree** changed, which is exactly when the register has to be written again.

`scripts/qa/selfscan_register_falsify.mjs` proves the check can fail. It breaks the register **on a copy** — a dropped claim, a count that was not measured, a stale headline, a claim that is not made, a family that does not exist — and asserts that the check goes red **and names the right reason**, plus a control it must not notice.

**THE `srcs_label` CLAIM, MEASURED RATHER THAN ASSUMED.** The counterexample for `srcs_label` (`srcs = [""]`) says the analyser reproduces its own claim there. The claim is a **MAY**-claim the analyser cannot discharge, because the interpreter does not model `String::split` and so does not know the array's length — and the answer is `split`'s contract, not a guard in the source. MEASURED on this toolchain: `"".split(":")` has **length 1**; `split` yields at least one part for every input, so `parts[parts.length() - 1]` is `parts[0]` and reads **inside** the array. The claim is **registered, not fixed**: there is nothing to reach. The register now states the measurement, and a test pins the empty source.

**MEASURED, before and after.** "Before" is what `v0.1.33` published; "after" is this tree.

| what | before | after |
|---|---:|---:|
| the analyser's claims about its own source | 26 registered | **29 registered, 29 measured** |
| claims with no registered answer | **3** | **0** |
| the self-scan's L2 findings | 44 | **47** |
| `moon check` warnings, native / wasm / js | 79 / 79 / 90 | **80 / 80 / 91** |
| `moon test src/app`, each of the three targets | 309 | **325** |
| the peer's actionable findings in `src/` | 0 | **0** |
| the gate | 41 steps | **48 steps** |

The **+1 warning** is `missing_priv` on `struct Minimizer` in the new file: the toolchain's standing suggestion for an internal type, the same one it makes for `struct Interp` and six others in this package, whose opaque types the published `.mbti` lists on purpose. The **L2 count moved 44 → 47** because section 5.11's matrix is new source in `src/app/report.mbt` and the analyser analyses its own source — and the three claims it added are the three the register had missed. Every one of them is guarded by the loop bounds in the source.

**THE PUBLISHED INTERFACE GROWS, ADDITIVELY.** Declared here, field by field:

- **New function**: `minimize_counterexamples(ModuleAst, RunOptions, Array[Finding], Int32, Int32) -> MinimizeResult`.
- **New types**: `Counterexample` and `MinimizeResult`, both `pub(all)` structs, plus the method `Counterexample::input_text`.
- **New optional parameters**: `render_report(..., counterexamples? : MinimizeResult?)` and `run_function(..., inputs? : Array[InputSet])`. Both have defaults, so **every existing call still compiles**.

No declaration **changed shape**, so no consumer's build can break: `scripts/qa/release_interface.mjs` compares the `.mbti` at `v0.1.33` with the one this release publishes and finds **0** breaks a consumer can see. A consumer that constructs a `Counterexample` or a `MinimizeResult` by struct literal has to add the fields; a consumer that only reads them is unaffected.

**THE PUBLISHED BYTES, MEASURED FROM THE REGISTRY'S OWN COPY — not from this tree.** A local build says what this source produces; it does not say what a reader downloads. So the record below is the cached package the registry served, `~/.moon/registry/cache/riantr/LunaFlow/0.1.34.zip`:

| what | measurement |
|---|---|
| the published package | **2,407,451 bytes** |
| SHA-256 | `2d7d50354c4794e0a30c26a197232738c0d2c5b022aa0d8ac04719da6d3e884c` |
| a clean consumer resolving it | `scripts/qa/verify_published.mjs 0.1.34` → **4 of 4 PASS**, `moon add` pins `riantr/LunaFlow@0.1.34`, the consumer builds and runs, and the published library API answers |
| the published artefact over the fixture corpus | `scripts/qa/published_items.mjs 0.1.34` → **14 of 14 PASS**, and the published report matches the local build's on the same corpus — **29 findings** each. The published artefact also carries the **counterexample section**: its table and its sidecar agree, and the sidecar is **byte-identical** to the local build's — **2,204 bytes**, **9** rows |
| the check that would catch a published artefact that does not | `scripts/qa/published_items_falsify.mjs 0.1.34` → **6 of 6 PASS**, on **copies** of the local artefacts |

That is the release verified through the artefact a reader actually gets. It cannot be checked from the tree, which is why it is a separate row.

### What changed in 0.1.33

**A finding now carries a VERDICT, two guards that were one-sided are total, and a dead definition the peer was right about is gone. The published interface changes additively, with one removal — both are declared at the end of this section.**

**THE VERDICT: a claim the analyser could not decide is now reported as one.** Before this, a finding was a CLAIM or it was nothing, and a claim the analyser could not decide simply did not exist — so a report that never mentions it reads exactly like a report about a module with no claims to make. A claim can end in **three** ways, and now two of them are states a finding can be in: decided (`VerdictCertain`), and not decided (`VerdictUnknown`) — the third, *absent*, is the one that used to be indistinguishable from *clean*. `Finding` carries `verdict : FindingVerdict`:

| verdict | meaning |
|---|---|
| `VerdictCertain` | the analyser decided the claim |
| `VerdictUnknown` | the analyser **could not** decide it, and says so — with the reason |

`Finding::new` has the same eight arguments and produces `VerdictCertain`, so a consumer that BUILDS findings through it is unaffected. `Finding::undecided` is the producer for the other state. The **policy** is fail-closed and it is one table: an undecided claim about **safety** is an **error** — safety was not established — any other undecided claim a **warning**, never *informational*. `undecided_severity` is that table, `Finding::severity` reads it, and `undecided_findings` / `count_undecided` are the accessors the report uses.

The producer is the analyser's **own step budget**: a function whose loop runs past the interpreter's 2,000 steps was never finished, so nothing about the rest of it was decided. That fires on the corpora (8 in doubleML, 1 in the static-analysis module) and it is reachable from the command line.

The **report** gained a `Verdict` column in every findings table and a section, *"Claims that could not be decided"*, that counts them and gives the reason. The `_findings.jsonl` sidecar gained `"verdict"`, and it carries the policy's severity rather than the family's, so the table and the sidecar cannot disagree.

**TWO GUARDS WERE ONE-SIDED, AND THE SELF-SCAN SAID SO.** Running the analyser over its own source put **28** MAY-claims in `src/`. Twenty-six were answered by a guard already in the source; **two were not**, and they were fixed rather than registered:

- `render_tokens` bounded its token range only from **above**, so a negative start read before the first token. The range is clamped at zero now.
- `arg_value` bounded its argument index only from **above**, so a negative index read before the first argument. The guard is `i >= 0 &&` now.

MEASURED: `render_tokens`' two claims are **gone** from the self-scan. `arg_value`'s claim **survives** — the analyser still cannot prove the array's length — but its evidence moved from `index [-999999,1000001]` to `index [1,1000001]`, which is the analyser **seeing** the new lower bound. The self-scan's L2 count moved **46 → 44**.

The other 26 are **registered** in `src/app/selfscan_guards_wbtest.mbt`, and that file states its own limit rather than papering over it: a test exists for every guard the package can reach honestly (13 tests), and the ones it cannot reach are named with the file that pins them instead.

**A DEAD DEFINITION WHOSE SIGNATURE LIED, AND THE PEER WAS RIGHT ABOUT IT.** `src/app/scan.mbt` held **two** definitions of `walk_dir`:

```moonbit
#cfg(any(target="native", target="wasm"))
async fn walk_dir(dir, rel, st, limit, depth, excludes) -> Unit   // SIX

#cfg(not(any(target="native", target="wasm")))
async fn walk_dir(dir, rel, st, limit, depth) -> Unit             // FIVE
```

The guards are mutually exclusive, so no build ever saw both — and `moon check --target js` had been reporting the five-parameter one as **`Unused function 'walk_dir'`** on every backend it compiled. A definition nothing calls, whose shape disagrees with the definition it stands in for, is dead code that lies to every reader and to every analyser that does not evaluate `#cfg`. It is **deleted**; on a backend with no filesystem, `load_module` returns an empty module and never walks anything.

**`WalkState` left the published interface**, and that is the one removal in this release. It is the walker's own state type: it was never part of any signature a consumer could name, and once the walker was confined to the targets that have a filesystem, the type had to follow it. The compiler had been saying so — *"Unused type 'WalkState'"* on js, *"consider marking it as `priv`"* on native — and it is `priv` now.

**THE THREE QA HARNSESSES THAT MAKE THE ABOVE STAY TRUE.** None of them is decoration; each fails on a regression:

- `scripts/qa/cfg_signatures.mjs` — **a signature must not depend on the target.** Within a compilation unit, every definition of one name must take the same number of parameters. That is the invariant the peer could not check, and it is the defect class the dead `walk_dir` belonged to. Its falsifier, `cfg_signatures_falsify.mjs`, breaks the invariant **on a copy** of the tree and asserts the check goes red **and names the right function**.
- `scripts/qa/peer_scan.mjs` — the peer's verdict on this source, as a step that has to stay green. It excludes the deliberately-vulnerable fixture corpus and **prints the exclusion**, and it exits **2** — "could not decide" — rather than passing quietly when the registry is unreachable.
- `scripts/qa/finding_verdicts.mjs` — the verdict mechanism itself, exercised against a module whose loop is past the interpreter's budget.

**MEASURED, before and after, on this tree:**

| what | before | after |
|---|---:|---:|
| `moon check` warnings, native / wasm / js | 80 / 80 / 105 | **79 / 79 / 90** |
| `moon test src/app`, each of the three targets | 296 | **309** |
| the peer's actionable findings in `src/` | 10 | **0** |
| the analyser's claims about its own source | 28 | **26** |
| the self-scan's L2 findings | 46 | **44** |

**What the artefacts did, stated precisely, because it is easy to say this wrongly.** The QA-round commit that fixed the guards **did not touch `reports/` at all** — measured: `git diff --stat e7f2e9c..HEAD -- reports/` is empty. The committed artefacts were regenerated by the commit that preceded it, and **the two traces that carry the corpora's evidence are byte-identical to 0.1.32's**: `git diff --stat v0.1.32..HEAD` over `riantr_moonbit_doubleML@latest_0.164.64_trace.jsonl` and `local_module_0.0.0_trace.jsonl` is empty. What DID move there is the third artefact, and it moved because the **corpus** moved, not because the analyser did: `riantr/moonbit_static_analysis` went **0.5.0 → 0.5.3** between the registry's answer and this tree, so its committed set is the 0.5.3 one (254 → 262 files, 17,450 → 17,797 statements, 198 → 195 findings), and the two `.md` reports carry the new `Verdict` column. That is recorded in full under **Reproduction status (2026-11-22)**, in the Verification section.

**THE PUBLISHED INTERFACE CHANGES.** Declared here, field by field:

- **`Finding` gained a member**: `verdict : FindingVerdict`. `Finding` is a plain `pub struct`, so its members are not callable from a consumer, but a consumer that constructs one by **struct literal** must add the field — and `Finding::new` does not need to change.
- **`FindingVerdict`** is new, a `pub(all)` enum with `VerdictCertain` and `VerdictUnknown`, plus `FindingVerdict::code`, `::equal` and `::not_equal`.
- **New functions**: `Finding::undecided`, `Finding::severity`, `undecided_severity`, `undecided_findings`, `count_undecided`.
- **Removed**: the type `WalkState`. It was not in any callable signature, and no declaration that remains names it.

`scripts/qa/release_interface.mjs` enforces exactly that list against `.mbti` at `v0.1.32` and the notes above.

**THE PUBLISHED BYTES, MEASURED FROM THE REGISTRY'S OWN COPY — not from this tree.** A local build says what this source produces; it does not say what a reader downloads. So the record below is the cached package the registry served, `~/.moon/registry/cache/riantr/LunaFlow/0.1.33.zip`:

| what | measurement |
|---|---|
| the published package | **2,337,805 bytes** |
| SHA-256 | `ea383ea1acc554d7ba12b2a599cdc9ba3e34e537d64ee7c33a4c74444be27d19` |
| a clean consumer resolving it | `scripts/qa/verify_published.mjs 0.1.33` → **4 of 4 PASS**, `moon add` pins `riantr/LunaFlow@0.1.33`, the consumer builds and runs, and the published library API answers |

That is the release verified through the artefact a reader actually gets. It cannot be checked from the tree, which is why it is a separate row.

### What changed in 0.1.32

**The SIZE of a `+`-built array is computed, not inherited from the elements'. The published interface is UNCHANGED, and that is measured rather than claimed.**

**The defect.** `abs_binop` had no case for two arrays, so an array built by `+`
— MoonBit's concatenation — had **no value at all**: it was TOP, and
`.length()` on a TOP fell back to the receiver's own sources, the **elements'**
taint. So the claim about the size named the element, and when the count was a
constant the claim was false outright: `[user] + [user]` holds **two**
elements, and the claim said that a tainted value from parameter `user` might
control the allocation size.

**The repair.** The concatenation has a value now, and the two taints stay
apart:

| | the result |
|---|---|
| the **count** | the **sum** of the two counts — `a + b` holds `a.len + b.len` elements |
| the **size's** taint | the union of the two **size** taints — the sources that decide the COUNT |
| the **contents'** taint | the union of the two **contents'** taints — the sources that decide the VALUES |

`xs + [user]` has a count that `xs` decides and a content that `user` decides,
and the claim about the size must name the first and not the second. Phase 2's
`AbsVal::AArr` already carried the size's taint as its third component, so
**no new value-domain shape is needed** — this is a case in a match.

**`+` and `push` build the same array, and now the model says so.** `acc + [x]`
and `acc.push(x)` append the same element, and the model has always known the
count of a **push**-built one. MEASURED over two shapes that build the same
array the two ways, the L2's answer is now **identical**: both report
`INDEX-OOB … index [0,0] vs length [0,6]`. The phase does not invent a rule
for `+`; it makes the model treat the two ways of building an array the same.

**MEASURED**, the analyser built from this tree, over the three committed
corpora, before and after, with the same flags (`--funnel --trials 4` and one
slice each):

| corpus | measurement | before | after |
|---|---|---:|---:|
| `fixtures/vuln_demo` | sidecar rows / L2 rows | 29 / 9 | **29 / 9 — unchanged** |
| `riantr/moonbit_static_analysis@0.5.0` | sidecar rows / L2 rows | 198 / 93 | **198 / 93 — unchanged** |
| `riantr/moonbit_doubleML@0.164.64` | sidecar rows | 3,504 | **3,519** |
| `riantr/moonbit_doubleML@0.164.64` | L2 table rows | 2,515 | **2,503** |
| `riantr/moonbit_doubleML@0.164.64` | `TAINT-ALLOC` | 959 | **945** |
| `riantr/moonbit_doubleML@0.164.64` | `TAINT-INDEX` | 326 | **328** |
| `riantr/moonbit_doubleML@0.164.64` | `INDEX-OOB` | 682 | **709** |
| `riantr/moonbit_doubleML@0.164.64` | the L2's steps | 185,516 | **272,316** |

**The trade is a real one and it is registered in BOTH directions.**
`docs/qa/IFDS_PHASE3_LEDGER.json` names the **fourteen** allocation-size claims
the repair **removed** and the **twenty-nine** it **added**, with the class each
belongs to and the reason, and `scripts/qa/plus_size.mjs` fails if a removed
claim comes back **or** an added claim goes missing.

* The **fourteen removed** claims were **true**: their count is the **trip
  count** of a loop that grows a `+`-built array — the number of distinct ids,
  the number of kept units, the number of distinct event times — and the trip
  count is a function of the tainted input. The model does not carry the loop
  bound's taint into the count, so the count's taint comes out clean and the
  claim is lost. **A coverage cost of fourteen findings, registered rather than
  silent**, and the trip count is the next phase's work.
* The **twenty-nine added** claims are the index rules reaching a class of
  arrays they could not reach before: the container is now **known** to be an
  array, so `INDEX-OOB` and `TAINT-INDEX` apply to it, exactly as they already
  applied to every push-built array (682 such claims on this corpus). The index
  is in bounds in the source — the counter is bounded by the array's **own**
  length, through a binding (`n = arr.length()`) the model does not relate to
  the array — and the count's lower bound is 0, so the model's own value domain
  **cannot refute** the claim.

**M1 now PASSES.** M1 is "no lost sink": every taint site the L2 found must
also be a site the independent flow-sensitive fixpoint found. Over doubleML the
L2's sites went **1,090 → 1,078** and the sites the L2 has and the fixpoint
does not went **3 → 0** — so the check that failed at
`did_aggregation.mbt:202/203/204` in 0.1.31 passes now. **The harness is not
weakened**: the same definition, the same reference, the same comparison, and
no site removed from either side. The reference's own surplus grew by nine,
which is the other side of the same trade.

**THE ASSERTIONS COME IN PAIRS**, so a repair that made every `+`-built size
clean would pass the first half and fail the second: a count the caller really
does choose must still be claimed, and the claim must name the caller and not
the element. Twelve assertions in `src/app/plus_size_wbtest.mbt` — six on the
**value** the layer computes and six on the **claims** it files — and
`scripts/qa/plus_size.mjs` runs the **analyser** over six shapes end to end and
checks the same thing, plus the ledger. Four cases **falsify** the repair — the
change reverted, the count's taint inheriting the contents' again, the count
dropped, and the count's taint dropped — and each fails the assertions it
should, with the source restored **byte-identically** afterwards. Those four
cases ship as `scripts/qa/plus_size_falsify.mjs`: a manual, local tool, because
it rewrites tracked files — it refuses to run on a dirty tree and it is
deliberately not a gate step.

**The published interface is UNCHANGED**, and that is **measured**, not claimed:
`abs_binop` is a private `fn` and is absent from `src/app/pkg.generated.mbti`,
and `AbsVal`'s shape — `AArr(Int32, Int32, Array[String])` — is not touched.
`scripts/qa/release_interface.mjs` compares the `.mbti` at every release's tag
against that version's notes and fails when the version being prepared breaks
the published interface without saying so; this release declares **no break**.

**The plan is in `docs/qa/IFDS_PHASE3.md`, and the measurement corrected two of
its expectations** — that only `TAINT-ALLOC` could move, and that three claims
would go rather than fourteen. Both corrections are recorded in the plan, and
the acceptance record is `docs/qa/IFDS_PHASE3_ACCEPTANCE.md`.

### What changed in 0.1.31

**A container's SIZE taint is not its CONTENTS' taint any more, and the value domain says so. The change is published: `AbsVal`'s array case grew a component, so a consumer that constructs an `AbsVal::AArr` has to change.**

**The defect.** A cell held **one** source set, and for an array that set meant
"the elements may come from these sources". Reading the **length** produced a
cell with the **same** source set, so an array whose element was tainted had a
tainted length — and the count of the elements says **nothing** about the taint
of the values in them. The claim it produced was false: *"a tainted value from
parameter `n` may control an allocation size"*, where `n` said how **many**
elements there were and not **what** they were.

**The repair.** `AbsVal`'s array value carries the **size's** taint, and the
size's taint is computed where the size is produced:

| where the array comes from | the count is | the size's taint is |
|---|---|---|
| a literal `[e1, e2]` | fixed by the code | **empty** — the count is 1 whatever the elements are |
| `Array::make(n, x)` | `n` | the sources of `n` |
| a parameter `xs : Array[T]` | the caller's choice | the parameter's own source |
| `a.push(x)` | the old count plus one | the old size's taint |
| a join of two arrays | the two counts together | the union of the two size taints |

And the contents' taint stops carrying the size's: for `Array::make(n, x)` it is
the **element's** sources, not the union of all the arguments.

**MEASURED**, the analyser built from this tree, over the three committed
corpora, before and after, with the same flags:

| corpus | L2 findings before | L2 findings after |
| --- | ---: | ---: |
| `fixtures/vuln_demo` | 15 | 15 |
| `riantr/moonbit_static_analysis@0.5.0` | 188 | 188 |
| `riantr/moonbit_doubleML@0.164.64` | 3,321 | **3,301** |

Nothing else moved: the L1 events, the steps, the dead-code counts, the VCs and
the taint sinks are identical on all three corpora. The **only** family that
moved is `TAINT-INDEX`, and it moved by exactly the **twenty** claims that
`docs/qa/IFDS_PHASE2_LEDGER.json` names — every one of them read against the
source: **two** are self-refuting (the tainted parameter fixes only a loop's
trip count, so its value cannot change the index), and **eighteen** are in
bounds but data-dependent, which is a **coverage cost** and is registered
rather than left silent.

**M1 is not weakened.** Over doubleML the Phase-1 spike's M1 still **fails**, at
the same three sites — `did_aggregation.mbt:202`, `:203` and `:204` — because
they are the length of an array built by `+`, which is `ATop`, and
`.length()` on an `ATop` is a different rule from the one this release
repairs. The claim there is **true** (the count of distinct event times is a
function of the tainted inputs), so the layer is still **more complete** than
the reference, and the reference is still not a complete reference.

**The assertions come in pairs**, so a repair that made every size clean would
pass the first half and fail the second: a container whose **contents** are
tainted and whose count is **not** the untrusted input's to choose must produce
**no** allocation-size claim, and a size that **is** the untrusted input's to
choose must still produce one — and must name only the sources that decide the
size. Ten assertions in `src/app/size_taint_wbtest.mbt`, and
`scripts/qa/size_taint.mjs` runs the **analyser** over nine shapes end to end
and checks the same thing, plus the ledger. Four cases **falsify** the repair —
the change reverted, the size inheriting the contents' again, the contents
inheriting the size's again, and every size clean — and each fails the
assertions it should, with the source restored **byte-identically** afterwards.
Those four cases ship as `scripts/qa/size_taint_falsify.mjs`: a manual, local
tool, because it rewrites tracked files — it refuses to run on a dirty tree
and it is deliberately not a gate step.

**The published-interface change, declared here.**

| before | after |
| --- | --- |
| `pub(all) enum AbsVal { AArr(Int32, Int32) }` | `pub(all) enum AbsVal { AArr(Int32, Int32, Array[String]) }` |

`AbsVal` is `pub(all)`, so its variants are **public**, and a consumer that
**constructs** an `AbsVal::AArr` — or that **matches** one with two fields —
does not compile against 0.1.31. The third component is the **size's** taint:
the sources whose values decide how many elements the array has. It is **not**
the contents' taint, and that distinction is the whole point of the change.

This declaration is **enforced**, not trusted:
`scripts/qa/release_interface.mjs` compares the `.mbti` at every release's tag
against that version's notes, and fails when the version being prepared breaks
the published interface without saying so. It found its own first gap the day
it was written — the `ReportOptions.max_findings` field of 0.1.30.

**Published as `riantr/LunaFlow@0.1.31`, and the page is frozen.** The registry
takes a version's README **at the moment it publishes it**, so the 0.1.31 page
is the README as it stood at that tag — and at that tag the Verification
table's row still named **0.1.30**, because 0.1.31 was not published yet and
the check could not be measured against it. The row is corrected **here**,
after the publish, so the next page carries it; the same thing happened for
0.1.25 (fixed in 0.1.26) and for 0.1.30. The **declaration** is in the tag, so
the published page carries it: `scripts/qa/release_interface.mjs` fails the tag
without it.

### What changed in 0.1.30

**The findings table is BOUNDED, five rules that could never fire are alive, and the taint engine is a kill-exact fixpoint instead of a blanket rule. All three were found by measurement, and each one is now checked by a command that RUNS it.**

**The bound.** A findings table can be long enough to bury the finding you were
looking for, so it is capped at **300 rows** and the cap is stated in the table
itself: the marker row reads *(truncated at 300 of 2541 rows)*, and the note
under it says which of the whole set were not shown. **No finding is lost to the
bound** — every one of them is in the report's `_findings.jsonl` sidecar, one
JSON object per finding, and the count table above the rows is the **whole set,
family by family**: it sums to exactly the number the marker names. Measured on
the committed doubleML artefact, the L2's table shows 300 of **2,541**, its count
table sums to **2,541**, and the sidecar holds **3,528**.

**D1 — five rules that could never fire.** Five rules matched only the `::`
spelling of a qualified path, and the parser renders a qualified path with a
DOT — so `Array::make` never arrived, and the rules were **dead code**: the
`TAINT-ALLOC` family reported **0** findings on any input, and the
allocation-size VC and the L1's allocation taint never fired either. They answer
to both spellings now, and the same repair covers the other route to the same
call (`Array.make(n, 0)` is a *method* call, not a qualified path). The family
that could not fire now reports **918** findings in the committed artefact.

**D2 — the de-duplication dropped the file.** The findings array is the
module's, and the key that kept it from growing had no file in it: the same
finding at the same line in two files collided, and the second was dropped. The
key carries the file now, and it is still exact *within* a file. Measured on
doubleML with D2 alone, that is **+312** findings.

**The taint engine.** The L2's taint was a blanket rule: a tainted value
anywhere near a loop bound made the counter tainted. It is a **labelled,
kill-exact, flow-sensitive fixpoint** now, with a shipped harness
(`scripts/qa/ifds_spike.mjs`) that measures it against the L2 on three corpora —
M1 (no lost sink), M2 (the rule's contribution), M3 (the model's coverage) — and
a falsification mode that breaks each check on purpose and requires it to fail.

**The published-interface changes, declared here.** The taint is a set of sources
now, and a findings table has a cap, so the published `app` package changes with
both:

| before | after |
| --- | --- |
| `pub struct AbsCell { v : AbsVal, t : TaintMode }` | `pub struct AbsCell { v : AbsVal, srcs : Array[String] }` |
| `pub fn AbsCell::new(AbsVal, TaintMode) -> Self` | `pub fn AbsCell::new(AbsVal, Array[String]) -> Self` |
| `pub(all) enum TaintMode { TClean, TMaybe, TTainted }` | **removed** |
| `pub fn TaintMode::{code, equal, join, not_equal}` | **removed** |
| `pub(all) struct ReportInput { … abs_universe : Int32 }` | `pub(all) struct ReportInput { … abs_universe : Int32, cfg_universe : Int32 }` |
| `pub(all) struct ReportOptions { max_cfg : Int32, max_taint_nodes : Int32, max_slice_nodes : Int32, max_path_events : Int32 }` | `pub(all) struct ReportOptions { … max_findings : Int32 }` |

`TaintMode` is gone because a set of sources is not a mode. `AbsCell`'s fields are
private, so a consumer can build a cell but cannot read it — the practical break is
`AbsCell::new`'s second argument and `TaintMode`'s disappearance. `ReportInput` and
`ReportOptions` are `pub(all)`, so their fields are **public**, and a consumer that
builds one has to name the new field: `cfg_universe` on the first, and
`max_findings` — the cap on a findings table — on the second. **A consumer that
called `AbsCell::new`, or that builds a `ReportInput` or a `ReportOptions`, does not
compile against 0.1.30.** Those are the changes in this release that need a change
on the consumer's side.

`render_report` also grew an **optional** parameter, `findings_out? : Array[Finding]`.
That one is additive: it has a default, so every existing call still compiles.

**These declarations are checked, not remembered.** `scripts/qa/release_interface.mjs`
compares the `.mbti` of every released version against that version's notes and
fails when a break is not declared — it found the `ReportOptions` row above the
first time it ran.

**Four defects, found by measuring and repaired.** A boolean **literal** was
modelled as a value that can be neither true nor false, and the contradiction
pruned the branch that guarded a loop body — so the sinks inside it were never
seen. The value domain could not relate two arrays' lengths, so eight
provably-in-range accesses were reported. And a size that is provably constant
was reported as a size untrusted input chose — the finding refuted itself, with
the evidence `Array.make([1,1])` for a one-element array. The fix is the guard,
not the model: a size whose interval is a singleton is not a size untrusted
input chose.

**The numbers moved because the layer had been silent, not because it got
stricter.** The L2's findings on doubleML went **1,282 → 3,305** (the five dead
rules and the de-duplication key) and then **3,321** (the boolean literal), and
the L1's taint sinks went **123 → 199**. These are the measurements taken
**as the tree changed** during that release — `docs/qa/IFDS_SPIKE.md` §7 has
the table the dead-rule repair was measured with — not the committed
artefact's counts, which are the ones the measured table above publishes.

**And the checks are shipped.** `scripts/qa/loop_acceptance.mjs` re-checks the
three items by **running** them, and `scripts/qa/readme_table.mjs` re-derives
every number this page publishes — a published measurement goes stale the
moment the tree moves, and this page had let one. Each check was broken on
purpose and had to fail.

### What changed in 0.1.29

**The abstract layer now analyses the WHOLE module, and the 87 deprecated core
APIs are gone. Both were found by a deep QA pass over this module's own source,
and both are measurements rather than opinions.**

**The scope.** `--max-functions` (default **150**) capped the **dynamic** layer's
entry points, and it used to cap the **abstract** layer too: the two took the same
number, so on a 957-function module the L2 analysed 150 functions — **16 %** — and
report §5.2 printed `_No findings._` with no scope caveat. A reader could not tell
that 84 % of the module had never been looked at. The two caps now bound different
things: `--max-functions` still bounds the dynamic layer and therefore the trace
(which is what it was always for), and the abstract layer is bounded by its own
**total** step budget instead. Measured on this module's own source:

| | before | after |
|---|---:|---:|
| L2 abstract findings (default scope) | **1** | **46** |
| L2 abstract findings (`--max-functions 1000`) | 46 | **46** |

The second row is the fix: the L2 reads the same on both sides, and the cap moves
the dynamic layer alone. On doubleML the L2 goes from **187** findings to **1,282**
(220 files, 30,258 statements), and report §5.2 now states the scope in words — *"The
abstract layer analysed 1411 of 1411 — every function the abstract layer can
analyse, in 167271 steps."* The cost is registered, not hidden: the doubleML report
grows from **134 KB to 445 KB** (87 % of the documented A12 limit) and the run from
8.0 s to **10.8 s**. The L1 trace is **byte-identical** — the same 38,549,443 bytes,
the same SHA256 — so nothing about the dynamic layer moved.

**The deprecations.** 87 warnings were calls to core APIs the toolchain has marked
deprecated: 36 × `StringBuilder::new()`, 28 × `Map::new()`, 17 × `String::to_string()`,
4 × `not(x)`, 1 × `Show`, 1 × `Ref::new`. All 87 are migrated to the forms the
compiler names. The migration was driven by **the compiler's own site list**, not by
a blanket replace — only 17 of the 37 `.to_string()` calls were deprecated, because
the other 20 are on a `String` and only a `StringView` receiver is — and it had to be
a **loop**: the compiler flags a deprecated *impl* at one site, so fixing that site
moves the warning to the next one. `moon check` goes from **167 to 79 warnings** on
native and wasm (90 on js), and **`deprecated` is 0** — on this toolchain *and* on
the newest one (`moon 0.1.20261117`), where the whole gate was re-run side by side.

**One published-interface change**, declared here: `ReportInput` — a `pub(all)`
struct no consumer can construct — gains the field `abs_universe : Int32`, which
carries the module's analysable-function count to the report. It is one line in
`src/app/pkg.generated.mbti`.

**What else is in this release.** A **Phase-0 IFDS spike** (`docs/qa/IFDS_SPIKE.md`):
a flow-sensitive, kill-exact, labelled taint fixpoint over the module's own CFG,
measured against the L2 on three corpora. It loses **no sink** on any of them, and
it found **three real defects in this module** — the allocation-size family is dead
code, the finding de-duplication omits the file, and a boolean **literal** is
modelled inexactly, so the branch that holds a loop body is pruned and the body is
never analysed. (The spike first blamed an *exact array length* for the third one;
the repair falsified that attribution — an empty array's length IS exactly 0, and
the length was 0 because the array never grew. `docs/qa/IFDS_SPIKE.md` §7 has the
measurement.) Repairing the three turned up a **fourth**: a size that is provably
constant was reported as a size untrusted input chose, and the finding refuted
itself — `Array.make([1,1])` for a one-element array.

The spike is a **measurement, not a feature**: no CLI flag, no report line, no
funnel place, and **zero** published declarations — and so are the repairs. The
published `pkg.generated.mbti` is byte-identical to the one the release before
them published.

A **deep QA report of the 0.1.29 pass** (`docs/qa/REPORT_0_1_29.md`) — sixteen
dimensions plus a registry self-check and a peer scan, with every finding
attributed. Two of
the harness defects it records were fixed in the same pass, and both are the same
shape: **a harness that measures something other than what it just produced.** The
E2E harness ran whatever `cli.exe` was on disk, so it measured the analyser as it
*was*; it now **builds what it tests**. And it read the **first** file matching the
artefact's name prefix, in a directory that accumulates one set of files per resolved
version — so it measured a **nine-day-old** artefact while the run had just written a
new one. It now empties the directory before each run.

The committed `riantr/moonbit_static_analysis` artefact moved with that module's own
release, **0.4.50 → 0.5.0** (254 files, 17,428 statements, 184 L2 findings), and the
acceptance verifier's pin follows it.

**The gate is 28 steps and the deep-QA driver is 30, both green, on this toolchain
and on the newest one. 229/229 tests on native, wasm and js.** The committed
artefacts are regenerated by this release's build, and the recipe in
[Verification](#verification) reproduces all three of them.

### What changed in 0.1.28

**`moon coverage analyze` works again — with the DEFAULT report format — and a
gate holds it there.**

**The coverage route had two independent causes, and the note that excused it
was wrong twice.**

The first was a **stale build tree**, not a source defect. `_build/native` still
held the `.trace.source` files of the 2026-11-10 build, written before the
module was renamed, and their 368 coverage points pointed at lines of
`src/cli/main.mbt` that no longer exist. The reporter discovers trace sources
**recursively from the current directory**, so any stale trace under the
repository poisons every report — and `moon coverage clean` does not remove
them. Moving that tree out fixed it, and the Cobertura route then worked: the
old claim that *"the Cobertura route fails"* was false.

The second was **this tree's**. The default report format (`simp_caret`) is the
only one that *parses* the covered sources, and the reporter's lexer
**reserves** identifiers the MoonBit compiler accepts — `method` and
`abstract` among them. One parameter named `method` and one field named
`abstract` made three files unreadable to it. They are renamed now: `method`
became `conv_method`, and `ReportInput.abstract` became
**`ReportInput.abstract_result`** — the name the deep-QA report had already
asked for, while it was still only a compiler warning. The bare
`moon coverage analyze` now runs, exit 0, and the whole tree parses.

**One published field was renamed.** `ReportInput.abstract` is now
`ReportInput.abstract_result`. It is the only API-visible change in this
release: a consumer that constructs a `ReportInput` renames that one field,
and everything else stays source-compatible.

**A gate holds the route.** `scripts/qa/coverage_route.mjs` fails on a reserved
identifier and on a stale trace tree, and CI runs it — together with the
coverage route itself, so a reserved word the peer adds later is caught too.
The gate is **falsified** against both failure modes: it is proved to fail, not
assumed to.

**The coverage number is re-measured.** On a clean trace set it is **57.35 %**
(4,052 / 7,065 coverable lines of `src/app`), the same figure in two
independent test runs. The old **44.25 %** row was a measurement of a smaller
tree, taken through a route that was broken.

**The analyser is unchanged in behaviour.** The source change is a rename; the
committed artefacts still reproduce exactly (`scripts/verify.mjs` 87/87,
`e2e.mjs` 56/56), and the finding counts are the same as 0.1.27's.

### What changed in 0.1.27

**The analyser now tests itself with generated programs, and the core
compatibility contract covers the new import.**

**Property-based tests over the analyser.** The hand-written tests in this
package state **one case each**: *"a division by a divisor that is not zero is
not reported"* pins one program, and the guard tests pin one guarded program. A
property states the **invariant** once and checks it over generated inputs, so
it covers the shape space a hand-written case cannot. Three properties now run
on every target:

| Property | What it states |
|---|---|
| a literal divisor is a division by zero **exactly when the literal is zero** | the generated value decides the expected verdict |
| a guarded divisor is **never** a division by zero, whatever the shape | paired with the unguarded twin, which always is one |
| the analyser produces a verdict for **every generated shape** | no parse issue, no missing function, no crash |

**MEASURED, and this is the part that matters: the properties catch the defect
class.** Run against the **pre-fix** parser — the tree at v0.1.24, before
`guard` was modelled — they **fail**:

```text
test "PROBE: a guarded divisor is never a division by zero" failed
QuickCheck falsified after 1 test(s)
counterexample: (0, 0)
```

The hand-written test caught that defect too. What the property adds is that the
invariant now holds for **every generated divisor and program shape**, and that
the **shrink** reports the *smallest* failing input rather than the one that was
written down.

**The generator is bounded, and that is not a detail.** `Arbitrary for Int32`
draws from the whole 32-bit range, so the first version of this file sized work
from a generated count, built a program with **billions** of statements, and
**never finished**. Every generated *count* is clamped; the generated *values*
are not, because the analyser reads a literal's value and the whole range is
meaningful — MEASURED: `count / 0` reports one division by zero, `count / 10`
reports none, `count / -5` reports none, and the extremes (`2147483647`,
`-2147483648`) report none and parse without an issue.

**The driver is the toolchain's own core, not the registry module.**
`moonbitlang/core/quickcheck` ships inside the `moonbitlang/core` every
toolchain bundles, so it is imported **for tests only**:

```moonbit
import {
  "moonbitlang/core/quickcheck" @coreqc
} for "test"
```

`moon.mod` keeps its **empty** import block, the published library declares no
dependency, and the published artifact is **byte-identical** with and without
these tests (2,041,711 bytes, the same SHA256). The registry module
`moonbitlang/quickcheck` would have needed an import block in `moon.mod` —
which is the one thing this module's architecture is built to avoid. The cost
is **within noise**: three properties over 300 generated cases measure 3.91 s
against 4.01 s for the same suite without them, alternating and minimum of four.

**And the core-compatibility contract now covers that import.** The gate
compares a **13th** declaration, `quickcheck.check`, and counts it separately
from the 12 the published library depends on — because a core without the
package breaks this module's **tests**, not its library. Two things had to be
fixed in the gate for it to see the declaration at all, and both were real:

- a declaration with **type parameters** was invisible — the core spells it
  `pub fn[A : Arbitrary + @shrink.Shrink] check(...)`, and the pattern required
  the name to follow `fn` directly;
- a parameter whose **type contains parentheses** ended the parameter scan
  early — `property : (A) -> Bool raise?` is the first parameter, and the scan
  stopped at its `)`, so the whole signature read as one parameter named
  `property : (A` and the `count` label was reported as a label no core
  declares.

MEASURED: the gate now reports *"12 library + 1 test-only declaration(s)
identical in every core compared"*, and it **catches a rename** — a core with
`count` renamed to `cases` is reported as *"no parameter with label count"*.
Every core in the contract, including the oldest one the README supports
(`0.1.20261102`), declares it with the same signature.

### What changed in 0.1.26

**A documentation release, and it exists because of how the registry fixes a
page.**

The registry takes a version's README **at the moment it publishes it**: the
page for 0.1.25 is the README as it stood at that tag, and nothing afterwards
can change it. The Verification table has one row that prints a copyable
command with a version in it — `node scripts/qa/verify_published.mjs
<version>` — and that row was corrected on master *after* the 0.1.25 publish,
so the **0.1.25 page still names 0.1.24** in it. A reader copying that line
there verifies the version before the one they installed.

This release carries the correction, so the 0.1.26 page names **0.1.26** in that
row, and the command it prints verifies the version the reader is looking at.

**The row is measured, not asserted.** After the 0.1.25 publish,
`node scripts/qa/verify_published.mjs 0.1.25` passes **4 of 4** from a clean
consumer — `moon add` resolves and pins the version, the consumer builds and
runs, and the published library API answers — and the same check runs the same
way against this release.

**Nothing else changed.** The analyser, the source and the three committed
artefacts are byte-identical to 0.1.25, and the gate is the same 26 steps with
the same counts: **173 / 173 / 198 warnings**, 0 errors, and **220 tests**
passed on native, wasm and js.

### What changed in 0.1.25

**A QA pass over another module found two gaps in the parser, and this one closes
them.**

The pass starts from the command a user would type —

```sh
moonx moonbitlang/quickcheck@latest
```

— and it fails:

```text
Error: Prebuilt wasm asset does not exist
```

That is **not** a defect in quickcheck. It is a **library module**: it has no root
executable, so the registry publishes no wasm artifact for it and `moonx` has
nothing to run. The module itself is published and healthy (`build_status =
success`); it is `moonx`'s *runner* that needs a root package, exactly as this
module's own README says. The way in is its **source**, and analysing that source
is what exposed the two gaps below.

**Gap 1 — `guard` was not modelled at all.** MoonBit's `guard` is a statement that
refines the state and, when the condition fails, runs an `else` block instead. The
parser had no rule for it, so it fell through to the expression branch, the
refinement was lost, and the analyser reported a division by zero on a divisor the
guard excludes.

The proof is a probe, not an argument. Three functions, each dividing `count` by
`total`:

| Function | Body | Reported before |
|---|---|---|
| `guarded` | `guard total > 0 else { return 0 }` … `count / total` | **DIVISION-BY-ZERO** |
| `unguarded` | no guard … `count / total` | DIVISION-BY-ZERO |
| `guarded_by_if` | `if total <= 0 { return 0 }` … `count / total` | clean |

`guarded` and `unguarded` reported the **same** thing, and `guarded_by_if` was
clean — so the analyser was blind to the refinement a `guard` writes, and only to
that. After this release `guarded` is clean and `unguarded` still reports.

**`guard`'s semantics were measured on the toolchain, not assumed.** In a function
declared `-> String`, `guard total > 0 else { "0%" }` returns **"0%"** when the
condition is false: the `else` block's value **is** the return value, and the else
path never falls through. So `guard c else { body }` is an `if` whose *then* branch
is empty and whose *else* branch returns.

**Gap 2 — a parameterised `test` block was parsed wrongly.** MoonBit's benchmark-style
blocks bind a parameter:

```moonbit
test (b : @bench.T) { ... }
```

The parser consumed the `(` and used it as the name, so the block was reported as
*"function 'test (' has no body"* — **5 parse issues** in quickcheck, one per
block. The parameter list is now left to the function head and rendered without
being consumed, so the block is named `test (b : @bench.T)`.

**The measured effect, over `moonbitlang/quickcheck` 0.15.1 — the published 0.1.24
artifact and this build, same tree, same recipe:**

| | published 0.1.24 | this build |
|---|---:|---:|
| Functions extracted | 370 | **375** |
| Statements understood | 1,519 | **1,549** |
| Statements unsupported | 358 | **355** |
| Frontend coverage | 80.9 % | **81.3 %** |
| Parse issues | 5 | **0** |
| L2 findings | 4 | **2** |

The two findings that disappeared were **false positives**: `format_percent` in
`src/internal/state/coverage.mbt` divides by `total`, and guards it with
`guard total > 0 else { "0%" }`. The two that remain are honest ones — an
`INTEGER-OVERFLOW` on `count * 10000` (true as an abstraction, unreachable in
practice: it needs 214,748 tests) and an `UNSUPPORTED` info row on
`finish_report`, whose purpose *is* to abort on a tainted value.

**The fix is parser-local.** `src/app/parser.mbt` gains the `guard` branch and the
parameterised-`test` branch; `src/app/abs.mbt` gains the **symmetric** join rule
that makes the desugaring sound — a branch that **returns** contributes no join, on
either side of the `if`, so the state after `if c { } else { return }` is the
then-branch's refined state rather than a join with a branch that left the
function. No other analyser file changed, and five new tests pin the two gaps.

**And the analyser still finds exactly what it found everywhere else.** The
self-scan over this tree is **31 rows, 0 removed, 0 added** against the published
0.1.24; the fixture's report and trace are **byte-identical**; doubleML's 38.5 MB
trace is **byte-identical**; and the static-analysis module, at the version the
registry serves now, gives the same **20 rows, 0 removed, 0 added**.

### What changed in 0.1.24

**A toolchain drift broke the 0.1.23 release, and this one fixes it.**

The 0.1.23 tag was cut, and the CI runner — which installs the **newest** MoonBit, not
the one the gate was verified against — failed at the very first check:

```text
Error: [4085]
  ╭─[ src/command/command.mbt:1103:35 ]
 1103 │   @fs.mkdir(path, recursive=true, allow_exist=true) catch {
    │                                   ─────┬─────
    │                                        ╰─────── This function has no parameter with label allow_exist~.
───╯
Failed with 171 warnings, 1 errors.
```

**The core renamed a parameter.** The runner's toolchain was `moon 0.1.20261117`, whose
core is 0.10.21; this module had been verified against `moon 0.1.20261104`, core
0.10.20. Between them:

| Declaration | core 0.10.20 | core 0.10.21 |
|---|---|---|
| `fs.mkdir`'s last parameter | `allow_exist~ : Bool = false` | `allow_existing~ : Bool = false` |

The types are identical. The **label** is not, and a label is part of the call.

**The fix in the source is one argument.** The call passes no such label now: the
parameter it suppressed raised AlreadyExists, and the call's `catch` swallows every
error anyway, so the behaviour is the same on every core. That matters more than it
looks — this module has to build against every toolchain a user may have, and a label
that was renamed under it cannot be passed at all.

**The fix in the gate is the one that matters.** The gate had reported *"12 declarations
identical in every core"* on the very commit that could not compile, and it was wrong
for a reason worth stating plainly: **it never compared a label.** It collected a
call's arguments with the opening parenthesis still attached, so the first argument
looked like a nested call and *no* argument was ever recognised as a labelled one —
`fs.mkdir` read as `path : StringView | -> Unit` for a call that passes `recursive=true,
allow_exist=true`. And it took a parameter's whole head (`"recursive~ : Bool"`) as its
name, so no label could ever match a declared parameter. Both are fixed, and a label the
core does not declare is now reported as a break.

MEASURED, locally, on the runner's own toolchain (`moon 0.1.20261117`, core
0.10.21+06da1ed44): a probe that passes `allow_exist=true` fails there with the same
message the runner printed, and this module compiles with **171 / 171 / 196 warnings, 0
errors** on native, wasm and js, with **215 tests passed on each of the three**.

**The analyser is unchanged.** The change is in the CLI layer's `ensure_dir`, not in
`src/app`, so the analyser finds exactly what it found: the self-scan over this tree
is **31 rows, 0 removed, 0 added** against the published 0.1.22, and the three
committed artefacts are unchanged.

**And the core-compatibility text 0.1.23 was cut to publish finally reaches the page.**
0.1.23 was tagged to carry it and never published, because the runner failed first, so
the registry kept serving 0.1.22 — whose page said *"identical in **3** cores"* in the
prose and *"identical in **2** cores"* in the gate table, and named a core version two
registry releases behind the current one. This page now states the invariant — **12
declarations, identical in every core compared** — and says that a fetch which unpacked
nothing is **UNKNOWN**, never a compatibility break.

### What changed in 0.1.22

**The peer analyzer found a defect in this module's own source — and this release
fixes it.**

The cross-check is not decorative. `riantr/moonbit_static_analysis` was pointed at
this module's source, and it reported **14 actionable findings**. Most were its own
limits, but **one was real, and it was in this module**:

```
src/app/conc.mbt:1676:3 - warning: parameter 'tasks' may not be used (UnusedParam)
```

`conc_cycles(edges, tasks, reach)` was handed the task list and **never read it**. The
MoonBit compiler said the same thing independently — `Warning (unused_value): Unused
variable 'tasks'` — and the parameter is now gone, along with its argument. The
function's results are unchanged: the self-scan over this tree is **31 rows before and
after, with 0 rows removed and 0 added**, and the three committed artefacts regenerate
**byte-identically**, traces included.

**The other 13 are the peer's limits, and each was established by a probe rather than
by reading.**

| count | what it is | why it is not a defect here |
|---:|---|---|
| 10 | `ArgTypeMismatch` and `UnusedParam` in `src/app/scan.mbt` | **The peer does not model `#cfg`.** `walk_dir` is defined twice — 6 parameters for native/wasm, 5 for the js stub — and the peer binds the name to the stub, so it reports the real 6-argument call sites as arity errors and the empty stub's parameters as unused |
| 2 | `DivisionByZero` and `NegativeIndex` in `fixtures/eva_demo/lib.mbt` | the fixture's **deliberate** defects, and LunaFlow reports the same two at the identical file, line and column |
| 1 | `DeadStore` on `x` in `fixtures/eva_demo/lib.mbt:138` | literally true — the initial `None` is overwritten on both branches — but the fixture's stated contract is about the **unwrap** being safe, and LunaFlow correctly reports nothing there |

The `#cfg` claim is reproduced by a **25-line file** with two `#cfg` definitions of one
name: the peer says *"too many arguments to 'gated': expected 1, got 2"*, exactly as it
does for `walk_dir`.

**And the peer is behind the language in three places.** It parses **46 of 49** of this
module's `.mbt` files; LunaFlow parses **49 of 49**. Each gap is now pinned to a
construct and reproduced by a minimal probe:

| the construct | the peer's error |
|---|---|
| a block string with bare `#|` continuation lines | `expected ')'` |
| a `for` whose pattern is on the next line | ``unexpected token `,` `` |
| a tuple pattern in a `for` header | `expected loop variable` |

The peer's other 505 notices are its subset boundary, not findings: 129 printed
`if`-as-expression notices (MoonBit's `if` **expression**, as in `AInt(if al < bl { al }
else { bl }, …)` — `if` **statements** are fine), 11 closure literals, and 365
aggregated by shape.

**The warning counts drop by one on every target** — **171 / 171 / 196** — because the
fixed code adds none and removes one.

**The timing does not move.** With the two builds alternating and the **minimum** of
five rounds each, over the same trees and the same recipe, the deltas are the
machine's noise: **+2.4 %** on doubleML, **-0.5 %** on the static-analysis module,
**0 %** on the fixture and **-1 %** on this module's own tree. The table is in
[Verification](#verification). Over the **published wasm** artefact, the same
comparison reads the same rows as the local build: **319 rows, 0 removed, 0 added**.

### What changed in 0.1.21

**A documentation-only release — and the reason is a fact about how the registry
publishes a README.**

The 0.1.20 release corrected two measurement cells in this file **after** the tag was
cut: the self-scan row and the regression counts. A tag cannot be re-published, and the
registry serves the README **as it stood at the tag**, so the page for 0.1.20 shows
numbers the analyser never printed — `6,010 / 9,736 / 6` and `28 rows | 30 rows`. A
reader who copied the install line from that page got a working release; a reader who
read its measurement table got a table that does not exist.

A release is the only thing the registry serves, so the fix is a release.

**The analyser is unchanged.** No source file is touched: the published 0.1.21 artefact
is the same program as 0.1.20's, and it finds the same things.

**And the correction was re-measured through the registry's own runner** — the
published wasm artefact, fetched and executed by `moonx`, not the local build. That is
a stronger check than a local run, because it is the artefact a reader actually gets.

| Tree | published 0.1.19 | published 0.1.20 / 0.1.21 | Difference |
|---|---|---|---|
| LunaFlow itself (49 files) | 29 rows | 31 rows | **2 removed, 4 added** |
| `riantr/moonbit_doubleML@0.164.64` (220 files) | 319 rows | 319 rows | **none** |
| `riantr/moonbit_static_analysis@0.4.50` (239 files) | 20 rows | 20 rows | **none** |

The **2 removed** rows are the `TAINT-INDEX` and the `INDEX-OOB` that the index/length
relation's single-length limitation produced **on the analyser's own source**; the **4
added** are one per new family, each on its fixture's defect half. The two **real**
modules do not move by a single row.

**The published artefact and the local build are the same analyser**, compared row by
row over the same tree:

| Comparison | Rows | Removed | Added |
|---|---:|---:|---:|
| published 0.1.21 vs the local build, over LunaFlow's own tree | 29 | 0 | 0 |
| published 0.1.21 vs the local build, over `moonbit_doubleML` | 319 | 0 | 0 |
| published 0.1.21 vs the local build, over `moonbit_static_analysis` | 20 | 0 | 0 |

**And the self-scan row, as the published artefact prints it:**

| Module | Files | Statements | L1 events | L2 findings | L3 VCs | Dead | Taint sinks | Time |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `LunaFlow` itself (`--dir .`) | 49 | 6,022 | 9,892 | 1 | 2 / 1 / 3 | 0 | 7 | 0.43 s |

The **4 IPC rows** in that self-scan all sit in `fixtures/ipc_demo/` — the analyser's
own source has **none**, which is the invariant `scripts/qa/root_package.mjs` holds.

**The timing rows carry over unchanged**, because the artefact is the same program:
the wasm comparison below reads **5.59 s** for 0.1.20 and for 0.1.21 alike.

### What changed in 0.1.20

**Four classes that safe MoonBit cannot express are real at a C boundary — and this
release reports them there.**

The roster carries `MEMORY-LEAK`, `USE-AFTER-FREE`, `POINTER-ARITHMETIC` and
`FORMAT-STRING` as **reserved**: MoonBit has no raw pointer, no `free`, no format
string and no pointer arithmetic to be wrong, so the evolved value analysis can never
produce them, and their contracts say so. That was true, and it was incomplete: the
classes are real on the **other** side of a C boundary, and the analyzer can see the
MoonBit side of that boundary. Four new families do it now.

| The reserved class | The family that covers it at the boundary | How it is recognised |
|---|---|---|
| `MEMORY-LEAK` | `FFI-ALLOCATION-NOT-RELEASED` | a C function that **allocates** — its name says so and it returns an address — and nothing in the module ever releases the allocation |
| `FORMAT-STRING` | `FFI-FORMAT-STRING` | a parameter **named** like a format, holding a string the module did not write out |
| `POINTER-ARITHMETIC` | `FFI-ADDRESS-OOB` | a constant base plus a constant offset, past the end of the region the module carved |
| `USE-AFTER-FREE` | `FFI-DOUBLE-FREE`, `FFI-USE-AFTER-FREE`, `FFI-USE-AFTER-MOVE` | already there since 0.1.16 — the same class, seen from the other direction |

The reserved contracts keep their "NOT APPLICABLE IN MOONBIT" wording and now **name**
the family that covers their class at the boundary, so `--explain MEMORY-LEAK` answers
the question a reader is actually asking.

Each family's contract also states what it does **not** cover, because the C source is
invisible and the **name** is all the analyzer has:

- a **release** is recognised by the symbol's name (`free`, `release`, `destroy`,
  `close`, …);
- an **allocation** needs the name (`alloc`, `mmap`, `create`, `reserve`, …) **and** a
  return type that is an address — an `#external` type, which is one by construction, or
  an integer, which may be one. That second half is what keeps `map_page` out of the
  set: a function that returns an `Int32` is not an allocation on the strength of its
  name alone;
- a **format slot** is recognised by the parameter's name (`fmt`, `format`, `template`,
  `spec`, `pattern`), and the rule is the one GCC's `-Wformat-security` uses: a format
  slot with **no other argument after it**, and a value that comes from **outside** the
  function that makes the call;
- a **region** is nameable only when its base and its size are both **constants**, and
  an **address** only when both halves are.

**And the MoonBit-side answer to `MEMORY-LEAK` is `UNBOUNDED-GROWTH`.** The collector
reclaims unreachable storage, so storage cannot leak in safe MoonBit — but a
**module-level collection that is only ever added to**, inside a **loop whose trip count
the analyzer cannot bound**, holds every element it is given for as long as the module
lives. That is the nearest real exhaustion the language allows. What is *not* claimed:
a collection that is trimmed somewhere, a **local** collection (it dies with the
function that made it), and a collection filled in a loop the analyzer **can** bound.

**Two real defects, both found by the analyzer's own source.**

- **One defect was reported once per visit.** The FFI walk descended into nested
  statements itself, and the collector it used descended as well: a double free inside
  an `if` was reported **three** times, at three different lines. The collector is now
  the one that does **not** descend, and the nested defect is reported **once** — the
  same as the flat one next to it.
- **The index/length relation could hold only ONE length.** An index can be below
  several lengths at once: `for i in 0..<xs.length()` says the index is below `xs`'s
  length, and a guard `if i >= other.length() { continue }` says it is below `other`'s
  length too. The relation kept one and dropped the other, so an index that was
  **provably inside** the array it indexes was reported as an offset that untrusted
  input chose. The relation now holds the whole **set**, and a join keeps the
  **intersection** of its two sides.

**No regression, and it is proved over the same tree — twice.** The **local build** and
the **published 0.1.19** were both run over the **same** trees, and the finding sets
were compared row by row.

| Tree | Published 0.1.19 | Local build | Difference |
|---|---|---|---|
| LunaFlow itself (49 files) | 29 rows | 31 rows | **2 removed, 4 added** |
| `riantr/moonbit_doubleML@0.164.64` (220 files) | 319 rows | 319 rows | **none** |
| `riantr/moonbit_static_analysis@0.4.50` (239 files) | 20 rows | 20 rows | **none** |

The **two rows that go away** are the `TAINT-INDEX` and the `INDEX-OOB` the relation's
single-length limitation produced **on the analyzer's own source** — the second defect
above. The **four rows that appear** are one per new family, each on the fixture's
defect half. On the two **real** modules — 220 and 239 files — **not one row moves**:
the new families do not fire on a module with no C boundary and no unbounded
collection, and the relation fix does not change what the analyzer says about them.

**The numbers.** Tests move 191 → **215** (24 new ones: the three FFI families with
their safe halves, the growth family with its three safe halves, the double-count fix,
and the two relation cases); the CLI-surface checks move 106 → **122**; the library is
21 files and the test suite 19 files; the finding roster moves 37 → **41**; and the
warning counts stay exactly where they were — **172 / 172 / 197** — because the new
code adds none.

### What changed in 0.1.19

**The analyzer read `for i in 0..<n` as no loop at all — and this release fixes the
parser, not the symptom.**

The self-check found **two** out-of-bounds findings in the analyzer's own source,
and **both** were false positives. Both sat inside a range loop, and the cause was
in the frontend: the lexer emitted `..` and `<` as **two tokens**, so the parser
never saw a range. The `for` loop degraded to an iterator of `0`, **the loop body
was left behind**, and its statements became statements of the enclosing function.
The guard that said the index was inside the array was in that body, so it never
reached the abstract state, the index could not be narrowed, and the index was
reported as out of bounds.

The range is now a first-class expression — `ExprKind::ERange(start, end,
inclusive)` — and the frontend learned it end to end:

| Where | What it does now |
|---|---|
| the lexer | `..<` and `..<=` are lexed as **one** operator (`..` stays the fallback) |
| the parser | the range is read in every `for .. in` form, the body is **kept**, and the trip count is recorded |
| the interpreter | the loop runs its **real** trip count, and the bound is evaluated **once** |
| the abstract layer | the binder gets the range's interval, and the relation that says the binder is below an array's length when the range's end **is** that length |

The range's semantics are the toolchain's, measured: `0..<3` is 0, 1, 2 and
`0..<=3` is 0, 1, 2, 3; the end is evaluated once; and a range is only legal in a
`for .. in` loop — the compiler says so.

**Four more defects of the same family, all found by the same self-check.**

| Defect | What it did | The fix |
|---|---|---|
| a comparison of two **overlapping** intervals | `x < 0` with `x` in `[-1000000, 1000000]` read as **impossible**: both branches were "unreachable" and the code after them was analysed as dead | a comparison can hold when the smallest left value is below the largest right one, and can fail when the largest left value reaches the smallest right one |
| the **widening** of a loop variable | a counter that starts at 0 lost its lower bound, so an index that cannot be negative became one that might be | only the bound that **moved** goes to the top; the other one stays where it was |
| the state after a branch that **returns** | the state after `if cond { return }` was a **join** with a branch that left the function, so the narrowing the guard was written to give was thrown away | the state after the `if` is the **false** branch's state |
| an index **inside** an array | the index's interval and the array's length interval are independent numbers, so the comparison of them said the index MAY be past the end even when the code says it cannot be | the relation "this index is below that array's length" is kept as its own fact — set by a comparison, by the false side of its opposite, and by a range whose end is that length |

**And the loop model itself was wrong in two ways, in the same family.**

- The body of a `for .. in` loop was analysed on the loop's **own** state, so a
  body that grows an array (`arr.push(x)`) **erased** the fact that the loop may
  run **zero** times.
- The body was analysed **once**, so an array the loop grows looked like it had
  exactly **one** element — and every refinement of that length was then wrong.

Both are fixed: the body is analysed on a **copy** of the loop's entry state, once
**per iteration**, with the state joined and widened between the iterations — the
way a `while` loop is analysed.

**A tainted index is only claimed when the container is known to be an array.** The
abstract layer's tainted-index rule claims that "a tainted value may reach an array
index or a buffer offset". That claim needs the container to **be** an array: the
analyzer reads a container's type from its **declared** type, and a **field** of a
struct is opaque to it — the frontend does not carry a struct's field types. A
container it cannot see may well be a **Map**, where the index is a **key**: a key
cannot be out of bounds, and it is not an offset that untrusted input chose. The
dynamic layer sees the container's **runtime** type and files the witnessed claim;
the abstract layer files the may-claim only where it can stand behind the words
"array index".

**No regression, and it is proved over the same tree.** The **local build** and the
**published 0.1.18** were both run over the **same** tree, and every summary number
is the same (45 files, 816 functions, 9 497 events, 2/1/3 VCs, 0 dead, 5 taint
sinks) with **one** difference in the statements — 5 528 → **5 569** — and it is
the point: the new parser understands **41 more statements** in the old tree,
because a range loop's body is no longer left behind. The findings: **47** rows
become **23**, and **every** one of the 24 that went away was a false positive —
21 `UNREACHABLE` (every one of them a claim that a condition the code can satisfy
was impossible), 2 `INDEX-OOB` (the two this release is about) and 1 `TAINT-INDEX`
that the dynamic layer had already reported at the same line. **Nothing new
appears.**

**The numbers.** Tests move 166 → **191** (25 new ones: the range's parsing and
trip count, the guard narrowing, the length refinement, the coupled index, the
relation, the loop model and the tainted-index rule); the CLI-surface checks stay
at **106**; the library is 21 files and the test suite 18 files; the finding roster
stays at **37** — this release fixes what they say, it does not add any.

### What changed in 0.1.18

**A peek is a view only when the value is used AS one — and 0.1.17's rule
reported the analyzer's own `peek` calls thirteen times.**

0.1.17 shipped the IPC model with the rule "the analyzer matches the METHOD
NAME". That rule is right about the core's API and **wrong about `peek`**:
`peek` is a common name, and a **parser has one** — and it returns a
**token**, not a view. The self-scan caught it: the analyzer's own source
produced **thirteen** `IPC-VIEW-STALE` findings, from **four** distinct
`peek` results, every one of them a false positive.

The fix is not a whitelist of names; it is **evidence**. A `peek` is treated
as a view only when the analyzer can *see* the value used as one:

| Evidence | What it is |
|---|---|
| the binding is annotated `BytesView` | the source says what it is |
| the value is passed to a parameter declared `BytesView` | the module's own signature says so |
| the value is handed to the core's writer — `write`, `write_reader` | the core's signature says so |
| the value is the receiver of a method only a view has — `to_owned`, `exact_view`, `get_view`, … | only a `BytesView` has them |
| the value is passed to a callee the analyzer **cannot see** — a function of another module | its parameter types are not visible, so the argument MAY be a view |

A peek whose result is only **matched on** is not a view, and is not
reported. The result: the analyzer's own source now reports **zero** IPC
findings, and the fixture still reports exactly its four.

**Two more defects of the same family, both fixed.** A name holds **one**
view: a new binding of it replaces the old one, so two `let t = p.peek()`
lines no longer make two views out of one name. And a stale view that is used
**twice** is **one** finding, not one per use.

**`BytesView` is a pointer type, and that was measured.** The FFI model's
pointer-type set is the set the toolchain's own **E0055** fires for, one type
at a time — and `BytesView` was missing from it. Measured: an
`extern "C" fn takes_view(v : BytesView)` trips **E0055** exactly as a
`Bytes` parameter does. A `BytesView` that crosses the boundary is an address,
so it needs the same ownership annotation, and it now gets
`FFI-UNANNOTATED-OWNERSHIP` when it has none.

**No regression, and it is proved over the same tree.** The **local build** and
the **published 0.1.17** were both run over the **same** tree: every summary
number is identical (45 files, 806 functions, 5 483 statements, 9 973 events,
25 findings, 2/1/3 VCs, 4 taint sinks) and every finding family matches
**exactly** — with one exception, and the exception is the point:
`IPC-VIEW-STALE` is **14** in the published 0.1.17 (thirteen false positives
plus the fixture's one) and **1** in this build.

**The numbers.** Tests move 162 → **166** (four new ones: the evidence rule,
the once-only report, the shadowed binding, and the `BytesView` pointer type);
the CLI-surface checks move 103 → **106**, and the two new ones scan **the
analyzer's own source** and assert that it reports **no** IPC finding at all.
The families stay at **37** — this release fixes what they say, it does not
add any.

### What changed in 0.1.17

**The analyzer now checks memory safety on both sides of a boundary: the C
boundary, and MoonBit's own IPC.**

The question was asked in two halves — *shared memory, IPC and buffers* — and
the C half was already there from 0.1.13. What was missing was the IPC half,
and the way to find out what the IPC contract even **is**: the core's
`BinaryReader` and `BinaryWriter` traits. So the release starts with
measurements, because the contract is not what a reader expects.

**A read can come back SHORT, and the bytes past the count were never
written.** Measured: a 16-byte buffer pre-filled with `0xFF`, a pipe with 3
bytes in it, one `read_into` → returned **3**, and the buffer afterwards was
`61 62 63 FF FF FF … FF`. The count is the only thing that says so. A program
that discards it cannot tell a short read from a full one, and it reads the
bytes that were there before.

**The offset is the caller's job.** Measured: `read_into(buf, offset=8)`
returned 3 and wrote at `buf[8..11]`; `buf[0..8)` was untouched. Nothing
advances the offset for you.

**EOF is zero.** Measured: at the end of the stream `read_into` returns **0**
and `read()` returns **None**. So `0` is both "no progress" and "the stream
ended", and a loop that discards the count cannot tell them apart.

**A peeked view goes stale, and the core says so.** "The caller of `peek`
MUST NOT use the returned slice after any other `BinaryReader` operation is
invoked on the same reader" — because the reader keeps **one** buffer and
reuses it. Measured: peeked `61 62 63`; after two `read()` calls the **same
view** read `78 79 7A`.

**A pending write is not a snapshot.** Measured: a 4-byte buffer of 'A' handed
to `write`, then overwritten with 'B' while the write was still pending → the
reader received `42 42 42 42`, the 'B's, not the 'A's that were in the buffer
when the write was issued. So a buffer the parent keeps using after the task
started is a buffer whose bytes the two sides can both decide.

**One measurement refused to support a family, and it is in the report.**
`write` is **exhaustive** — it loops until every byte has been handed over
(measured: 5 bytes written and read 2 at a time → 5 bytes in 3 reads) — so
there is no partial-write defect at the `write` level, and this release does
not claim one.

**Four families, under their own method `L2-IPC`, in report §5.9:**

| Code | What it asserts |
|---|---|
| `IPC-PARTIAL-READ` | a read's count is discarded and the buffer is then used, so the bytes past the count are the bytes that were there before |
| `IPC-READ-EOF` | a loop reads until the stream ends with the count discarded, so the loop cannot see the end |
| `IPC-VIEW-STALE` | a view into a reader's buffer is read after the reader has reused that buffer, so the bytes it shows are not the bytes that were read |
| `IPC-BUFFER-SHARED` | a buffer is written by a task and used by the function that started it, so the two writes can land in the same bytes |

**Three more families on the C side, under `L2-FFI`:** `FFI-DOUBLE-FREE` (the
same object handed to a C function that frees it, twice), `FFI-USE-AFTER-FREE`
(an object the C side freed, used afterwards) and `FFI-LENGTH-MISMATCH` (the C
side is told a length that is not the length of the object it is given). The C
source is not visible, so a **release is recognised by the symbol's name** —
and the family contract says so, so the limit is stated rather than implied.

**The parser learned the byte literal.** `b"abc"` is how MoonBit writes a
`Bytes`, and the lexer splits it into an identifier and a string. Left alone,
the identifier was read as a name and the string as a second expression, so a
call that takes a byte buffer **lost an argument** — which is exactly where a
byte buffer crosses the C boundary and its length has to be checked. It is now
its own expression kind.

**The safe shapes are not reported.** The fixture holds the defect and the
shape next to it: the read with its count **kept** is not reported, the view
used **before** the next read is not reported, and the task with a buffer of
its **own** is not reported. A check that fires on the safe half is a false
positive, so the gate asserts both halves — 84 → **103** checks.

**What the model does not cover is in the report.** §5.9.4 lists it: a reader
the analyzer does not recognise by name, a length that comes **from** the
stream (the taint families are where a source has to be declared for that), a
buffer reached through a field or a container, a view that was copied, a count
that is used but an offset that is not advanced, and the C side of a socket.

**The numbers.** Tests move 146 → **162** (sixteen new ones); the finding
roster moves 30 → **37** families; the library is 22 files and the test suite
16; the CLI-surface checks move 84 → **103**. The self-scan row moves too, and
the reason is worth stating: the module gained 83 functions, and
`--max-functions` (150 by default) selects the **first** 150 — so the analysed
set changed, not the analyzer. Measured: the **new** analyzer over the **old**
tree reproduces the 0.1.16 row exactly (42 files, 5 150 statements, 10 576
events, 3 dead, 19 findings), and over the new tree it is 45 files, 5 483
statements, 9 973 events, 0 dead and 25 findings.

### What changed in 0.1.16

**The analyzer now models what happens when more than one task runs.**

The question was asked in the sharpest form: *race conditions across all
execution paths, deadlocks, resource conflicts* — and the answer had to start
with a measurement, because the interesting thing about MoonBit's concurrency
is that it is not what a race-condition checker expects.

**MoonBit tasks do not run MoonBit code on several OS threads.** That was
measured, not assumed: a spin-lock whose spin loop contains no `await`
**hangs** — the spinner printed its marker and the second task never printed at
all, because it never got to run. The runtime's thread pool
(`max_worker_count = 1024` by default) executes the **blocking I/O**; the
coroutine waits on the event-loop thread.

So a task yields **only at an await point**, and an await point is where another
task may run. That makes the defect class here **interleaving sensitivity**,
not a thread-level data race — there is no second thread for a MoonBit value
to race with. The report says *interleaving sensitivity*, and it says in
§5.8.5 that a thread-level data race is **not** covered.

The measurement that pins the defect down: a read-modify-write with **no** await
inside it loses nothing (8 tasks × 200 000 increments = exactly 1 600 000
counted), while a read-**await**-write over a shared `Ref[Int]` lost **21 000 of
24 000** updates — and the **same interleaving every run**. The interleaving
space is finite and reproducible, so a conflict can be **found** rather than
waited for. That is why the model is a state-space model and not a sampler.

**Four families, under their own method `L2-CONC`, in report §5.8:**

| Code | What it asserts |
|---|---|
| `CONC-RACE-LOST-UPDATE` | a task reads a shared cell and writes it back after an await point, and another writer of that cell can run at the same time — the write is not atomic with its read, so the update can be lost |
| `CONC-RACE-STALE-READ` | a task reads a shared cell, the value is used after an await point, and another task writes that cell without a common lock |
| `CONC-DEADLOCK-CYCLE` | the tasks take the locks in a circular order — each holds a lock the next one wants — so none of them can proceed |
| `CONC-RESOURCE-UNRELEASED` | a lock is acquired and not released on that path, so every later acquire of it waits forever |

**The model is careful about which tasks may interleave.** A closure handed to
a spawn API is a task; the closure's body is parsed into a **function of its
own** so the model can walk it. A closure written **inside a loop** is created
once per iteration, so more than one instance of that body may be running at
once — and two instances of the same body conflict exactly as two different
tasks would. A shared cell is a `Ref` a task **captures** from the function
that spawned it, keyed by the function that binds it, so two functions that
each bind `counter` are two cells and not one. And two tasks may interleave
**only if their owners may run at the same time**: the tasks of two functions
that never call each other do not interleave, and the model does not report a
conflict between them.

**The safe shapes are not reported.** The fixture holds the defect and the
shape next to it: the same counter under a mutex is **not** reported (the two
accesses are ordered by a common lock), and a counter only one task touches is
**not** reported (there is nothing to lose the update against). A check that
fires on the safe half is a false positive, so the gate asserts both halves.

**What the model does not cover is in the report.** §5.8.5 lists it: no
thread-level data race, no release on another path, no resource that is not a
lock, no task the model does not see, no `Ref` reached through a field or a
container, and nothing on the C side.

**The parser keeps a closure body instead of throwing it away.** The function
literal was parsed and **discarded**, which is why a task body was invisible.
It is now a function of its own — and the parser no longer lets the
call-argument depth leak into the closure's body, which used to swallow the
newline between two statements and merge them into one. The await point between
a read and a write is exactly what the model looks for, and it was being
merged away.

**Two QA tools changed.** `scripts/qa/core_compat.mjs` now strips **string
literals** before it looks for call sites: the fixtures embed MoonBit source
in block strings, and a package named in one of those is sample code, not a
call of this module. The block-string syntax was MEASURED, not guessed — it
opens with `#|`, every line carries the `#|` prefix, and a line whose content
after the prefix is empty is an **empty line** of the string, not the end of
it. The gate's count is unchanged at 12 declarations, and the two that failed
before were the two that were never calls. And `scripts/qa/root_package.mjs`
gained the gate for the concurrency fixture: 70 → **84** checks, and the new
ones assert the defect halves *and* the safe halves.

**The numbers.** Tests move 134 → **146** (twelve new ones, all about the
concurrency model); the finding roster moves 26 → **30** families; the
library is 21 files and the test suite 15; the CLI-surface checks move 70 →
**84**. The self-scan row moves too, and the reason is worth stating: the
module gained 81 functions, and `--max-functions` (150 by default) selects the
**first** 150 — so the analysed set changed, not the analyzer. Measured: with
the budget lifted, this analyzer and the published 0.1.15 produce **identical**
numbers over the same tree (99 752 trace events, 130 L2 findings), and over
the old tree they agree exactly as well (39 files, 642 functions, 4 601
statements, 16 674 events).

### What changed in 0.1.15

**The invocation is now the peer's invocation, and the README says so in one
place.**

`moonx riantr/LunaFlow@latest riantr/LunaFlow@latest` was already the standard
self-check form — it is the shape `riantr/moonbit_static_analysis` publishes,
and it was measured, not assumed: the peer scans itself with exactly this
shape, materialising the published version under `.repos/` exactly as this
analyzer does. What was missing was a **single canonical place** that says so,
and a table of the flags.

**The CLI reference.** The peer publishes

```
moonx riantr/moonbit_static_analysis@latest <target> [flags]
```

and this release publishes the same line for this module:

```
moonx riantr/LunaFlow@latest <target> [flags]
```

with the same `<target>` semantics — a registry coordinate
(`author/module[@version]`) or a path, and the current directory when the
target is omitted — and a table of the 25 flags the command line accepts.
Two tools that take the same invocation can be compared side by side, which
is the point: the two analyzers are alternatives, and a reader who has to
learn a different command line for each is being asked to do the work twice.

**The Quick Start leads with the no-install form.** The peer's quick start
opens with *"Scan another project — no dependency, no changes"* and the
`moonx` line; this one now opens the same way, with the checkout forms
below it.

**The exit code is not a verdict.** MEASURED on both tools: a target that
cannot be located prints an error and still exits 0, because MoonBit exposes
no process-exit entry point in the packages available here. The peer
documents this; now so does this README, because a caller who trusts the
exit code will read a failed run as a clean one.

**Two QA tools changed.** `scripts/qa/headings.mjs` no longer reads a shell
comment inside a fenced code block as a heading — it made a README with code
examples look like it had six extra top-level sections, and the comparison
against the peer's README reported a difference that was not one. And
`scripts/qa/root_package.mjs` gained the gate the peer has for its own
family table: **the set of flags the README documents is the set the CLI's
argument parser accepts**, in both directions. A flag added to the code
without a README line fails the gate, and a README line for a flag the code
does not accept fails it too. It caught its own gap the first time it ran —
`--backward` was documented inside a combined row — and it was proved to
fail by planting a flag that does not exist.

**The numbers.** Tests stay at **134**; the warning count stays at 150 on
native and wasm and 175 on js; the library is 18 files and the test suite 14
files; the finding roster stays at 26 families. The gate's CLI-surface checks
move 66 → **70** — the four new ones are the CLI reference and the two
invocation lines it asserts. No `.mbt` file changed, so the self-scan row
did not move either.

### What changed in 0.1.14

**The report's own reproduction command now resolves.**

This release is one defect, found by running the **published 0.1.13** over the
published coordinate with `moonx` and then running the command the report
printed.

**The defect.** The report's §10 *Reproduction* section prints the command that
reproduces the analysis. The coordinate a run was asked for may already carry a
version marker — `riantr/LunaFlow@latest` — and the report appended `@latest`
to it unconditionally. The printed command was therefore:

```text
LunaFlow analyze riantr/LunaFlow@latest@latest --out reports/ --funnel
```

and the registry refuses it:

```text
Error: Invalid package coordinate `riantr/LunaFlow@latest@latest`
Caused by:
    must contain a single version marker
```

A coordinate may carry **only one** version marker. A report that prints a
command which does not work is worse than one that prints none, and this was
reachable from the documented self-check path — the same `moonx` invocation
that found it is the one whose report carried the broken line.

**The fix.** The version marker is stripped from the coordinate before anything
is composed with it, so the reproduction line is the coordinate the reader was
asked for, and the report title carries the **resolved** version rather than
both:

| | 0.1.13 printed | 0.1.14 prints |
|---|---|---|
| §10 Reproduction | `riantr/LunaFlow@latest@latest` | `riantr/LunaFlow@latest` |
| Report title | `riantr/LunaFlow@latest@0.1.13` | `riantr/LunaFlow@0.1.14` |

Both forms now name a coordinate that resolves. §1 still shows the coordinate
**as requested** and the resolved version separately, which is where the
difference between the two belongs.

Three tests pin it: the helper strips exactly one marker, the rendered report
carries no doubled marker, and the reproduction line is the coordinate that
resolves.

**The numbers.** Tests 131 → **134**; the gate's CLI-surface checks stay at
**66**; the library is 18 files and the test suite 14 files; the finding
roster stays at 26 families. The warning count moves 149 → **150** on native
and wasm and 174 → **175** on js: the one extra notice is the pre-existing
`reserved_keyword` notice on `ReportInput.abstract`, now hit a second time
because the new test builds a report input of its own.

### What changed in 0.1.13

**The foreign address space: the C boundary, modelled as a second address
space — and the isolation between the two.**

This is the second half of the memory-model work. 0.1.12 modelled the MoonBit
side (the global region, the allocation classes, the layout-stability
self-check); this release models the **other** side: the address space the C
code lives in, and what may cross the boundary.

**MoonBit has no addresses at all** — no pointer type, no address arithmetic,
no address space. So the foreign address space does not live in the language;
it lives on the other side of the C boundary, and everything the analyzer
knows about it has to be *measured*, not assumed:

| The question | What the toolchain says |
|---|---|
| What is the C form? | `extern "C" fn name(args) -> Ret = "c_symbol"` — and the `= "c_symbol"` part is **required** (E4140/E3002 without it). |
| Which targets accept it? | **native only.** The wasm backend rejects `extern "C"` (E4156); native rejects a *module import* (`fn f() = "pkg" "path"`) with the same code. The two forms are not interchangeable. |
| What is `#external type T`? | An **opaque** type. Natively it is a GC-managed external object — the toolchain's own `moonbit.h` builds one with `moonbit_make_external_object(finalize, payload_size)` — so the **payload belongs to the C side**. |
| How does a `String` cross? | As `uint16_t *` (`moonbit_string_t`): the C side receives the **address** of a MoonBit heap object. A `Bytes` crosses as `uint8_t *`. |
| How do the scalars cross? | By value. `Int` arrives as a 32-bit signed integer, `Int64` as a 64-bit one, `Double` as a C `double` in a **floating-point register** — read through an `int64_t` prototype it arrives as garbage, which is exactly what a wrong C prototype does to a value. |
| Is there an 8-bit integer? | **No.** `Int8`/`UInt8` do not exist; `Int16`/`UInt16` do. |
| Who owns a pointer parameter? | The toolchain **refuses** one without `#borrow(x)`/`#owned(x)` (E0055) and says the current default — `#owned` — "will be changed in the future". |
| Does the compiler enforce it? | **No.** Using an `#owned` argument *after* the call compiles clean. |
| Does the compiler catch two claims about one C symbol? | **No.** Two declarations of the same symbol with different signatures compile clean — and the C function has ONE prototype. |

**1. Two spaces, and a table for each.** The model has the **MoonBit** space
(reference-counted heap, global region, frame) and the **foreign** space (what
the C code owns, plus the payload of an `#external` object). A C call is where
a value crosses from one to the other, and the **declared type** says which
side it lands on — so the analyzer classifies every parameter and every return
value:

| Declared type | Space | Why |
|---|---|---|
| `Int`, `Int32`, `Int64`, `UInt`, `Double`, `Bool`, `Char` | **value** | copied by value; the C side receives the bits |
| `String`, `Bytes`, `Array`, `Option`, `Result`, `Map`, a `struct` | **heap pointer** | the C side receives the **address** of a MoonBit object — and this is the case that needs an ownership annotation |
| `#external type T` | **foreign address** | the payload belongs to the C side |
| a plain `type T` | **heap pointer** | opaque, but a MoonBit value |
| a fieldless `enum` | **value** | no heap representation |

The pointer set is not guessed: it is the set the toolchain's own E0055 fires
for, measured one type at a time — `String`, `StringView`, `Bytes`, `Array`,
`FixedArray`, `Option`, `Result`, `Map`, a user's `struct`, an `enum` that
carries a field, and a plain opaque `type`; and *not* the scalars, *not* a
tuple, and *not* an `#external` type.

**2. Six new finding families, in their own section and their own method.**
Report **§5.7 The foreign address space** carries the declarations, the named
addresses, the calls, and the findings, all filed under the method `L2-FFI`
so they are never mixed into the classic abstract findings:

| Code | What it asserts |
|---|---|
| `FFI-SIGNATURE-CONFLICT` | one C symbol is declared with two different MoonBit signatures — so one of the two claims is wrong. **The toolchain does not notice this.** |
| `FFI-USE-AFTER-MOVE` | an object given to C as `#owned` is used afterwards, although the C side owns it from the call on. **The toolchain does not enforce this either.** |
| `FFI-UNANNOTATED-OWNERSHIP` | a pointer parameter relies on the toolchain's current default, which the toolchain says will change. |
| `FFI-TARGET-MISMATCH` | the module declares a foreign function its **published** target cannot build — and a `#cfg(target = "native")` guard is respected, so a guarded declaration is not a false positive. |
| `FFI-ADDRESS-UNKNOWN` | a slot the module fills with a constant at one call site and computes at another: if it carries an address, the region cannot be named. |
| `FFI-ADDRESS-CONFLICT` | the same constant reaches two different C symbols: if it is an address, at most one of them can own it. |

**3. The named addresses.** The analyzer does **not** claim that an integer
argument to a C function is an address — it may be an address, a length or a
plain value, and nothing in the MoonBit source says which. What it does is
collect every fixed number that crosses the boundary, with the symbols it
reaches and the other fixed numbers it travels with:

| Constant | C symbols | Along with | Sites |
|---|---|---|---|
| `0x40000000` | `map_page`, `poke` | `0x1000`, `0x7` | `map_page@lib.mbt:47`, `poke@lib.mbt:60` |

**4. A value from C is a FOREIGN value.** A C call used to be an *unknown*
function to the interpreter, so its result was `?`. It is now a distinct
value — `foreign(read_reg)` — that says where it came from, and the report
shows it in the value tables.

**5. What the boundary does NOT cost.** A `#borrow` cannot be checked: the C
side is invisible to the analyzer, and the compiler does not enforce it
either. The report says so in those words rather than implying a check that
is not there.

**The numbers.** Tests 107 → **131**; the gate's CLI-surface checks 51 → **66**;
the library is 18 files and the test suite 14 files; the finding roster is 26
families. The self-scan row moved because the analyzer is one of the modules
it analyses — and because the new fixture is one of the files it reads.

### What changed in 0.1.12

**The memory layout: the global region, the allocation classes, and a
self-check that says which conclusions depend on the run.**

The request behind this release was a hardware memory model — stack, heap,
global region and physical addresses; per-architecture word size, alignment,
endianness and memory maps; MMIO registers and address spaces; and a guarantee
that no conclusion depends on the layout of one lucky run. **MoonBit has none
of the hardware**, and that is not an opinion — it was measured:

| The question | What the toolchain says |
|---|---|
| Is there a pointer type? | **No.** No `unsafe_ptr`, no `Pointer`, no address arithmetic anywhere in the core. |
| Is there an address space? | **No.** No MMIO, no physical address, no `mmap`. |
| Is the word size the target's? | **No.** `Int` is 32 bits on native *and* on wasm: it wraps after 2^30 on both. The toolchain's own Why3 prelude pins the same range. |
| Is the byte order the machine's? | **No.** Only `_be` and `_le` variants exist — the *program* chooses the order. |
| Is there layout introspection? | **No.** No `size_of`, no `align_of`, no reflection. |
| Is there an ARM or RISC-V target? | **No.** The targets are `wasm`, `wasm-gc`, `js`, `native`, `llvm`. |
| What *is* there? | A GC, immutable values, and **one** route to a raw address: `extern "C"` with `#external type`, which the wasm backend rejects. |

So the honest translation is not a smaller hardware model — it is the
**placement** question, which has a real answer in MoonBit, plus the
**soundness** question, which is the part that actually mattered.

**1. The global region.** Top-level `let` and `const` bindings were not parsed
at all: they were skipped, so every read of a global was an *unknown* value.
They are now parsed, and the region is evaluated **once, in dependency order**,
because MoonBit resolves top-level bindings by dependency and not by file
order. The fixture proves it:

```moonbit
let derived : Int32 = base + 2   // reads a global declared LATER
let base : Int32 = 10
```

`derived` is **12**, not unknown — and the order in the file does not matter.
The global region's values are computed *outside* the trials, so a global's
value does not depend on the input the analyzer happened to sample.

**A top-level binding is immutable**: `let mut` at the top level is a **parse
error** (E3002), measured against the real compiler. So a global is a constant
of the module. The analyzer still leaves a global unknown when the module
assigns to it, because the analyzer does not compile the target and cannot know
that the assignment is an error.

**And the globals are where a real defect shows up.** A global whose
initializer leaves the type's range is now reported *at the initializer*:

| The global | What MoonBit computes | What the analyzer says |
|---|---|---|
| `let overflowing : Int32 = 2147483647 + 1` | `-2147483648` | `INTEGER-OVERFLOW`, at the global's line |

**2. The allocation classes.** Every allocation site is classified by where it
can live, and the classification is **static** — computed over the AST, so it
does not depend on which inputs a run sampled:

| Class | Meaning |
|---|---|
| **GLOBAL** | bound to a top-level name: it lives in the module's global region. |
| **FRAME** | created in a function and never leaves it: a frame allocation would be sound for it. |
| **HEAP** | escapes — returned, stored into another object, or handed to a call the analyzer cannot see into. |
| **FOREIGN** | came from outside the analysed module: its region is not the analyzer's to name. |

The escape rules are the interesting part, and two of them are easy to get
wrong: `a.set(0, 7)` **mutates** the allocation and does not hand it over,
while `consume(b)` **does** — and a call nested inside a larger expression
(`consume(b) + x`) hands its arguments over too. The fixture carries all
three shapes, and the analyzer puts each one where it belongs.

**3. The layout-stability self-check.** This is the part that answers "does
the conclusion depend on one run's luck?", and it is now a measurement rather
than a promise. `--stability` re-runs the analysis at several sample sizes and
compares the findings row by row:

| Finding | Engine | Rows | In every run | Depends on the sample? |
|---|---|---:|---:|---|
| `TAINT-INDEX` | L2-abstract | 1 | 1 | no |
| `UNREACHABLE` | L2-abstract | 18 | 18 | no |
| `TAINT-INDEX-RANGE` | dynamic+symbolic | 2 | **0** | **yes** |

That last row is the whole point: on LunaFlow's own source the
`TAINT-INDEX-RANGE` class appears **only** in the main run, so it is a
property of the *sample*, not of the program — and the report says so instead
of letting a reader take it for a finding. The abstract layer's classes do not
depend on the sample, and the check confirms it: they are a may-analysis over
the whole input abstraction, not a sample of it.

**4. A tail value, and a frontend fact that came with it.** A MoonBit function
body ends with its last **expression**, and that expression is the function's
value: `fn f() -> Int { 42 }` returns 42. The analyzer returned Unit for
every such function, which hid the globals behind them. Now the tail value is
the function's value — and the value is looked up by the statement's id, so
the expression is not evaluated twice and its side effects do not run twice.

**5. The parse issues are listed, not just counted.** The report printed
`| Parse issues | 3 |` and nothing else, so a reader could not tell *what* the
frontend could not model — and the FFI declarations are exactly the
constructs a reader needs to know about. They are listed now, with the
location and the reason.

**The numbers.** Tests 93 → **107**; the gate's CLI-surface checks 41 → **51**;
the library is 17 files and the test suite 13 files. The self-scan row moved
because the analyzer is one of the modules it analyses.

### What changed in 0.1.11

**A self-check with the published 0.1.10 against LunaFlow's own source found a
filing bug, and this release fixes it.**

The self-check ran the **published 0.1.10** module — `moonx` over the released
coordinate — over this repository's source, not the local build. Two results came
out of it. The first is the good one: the published wasm build's report is
**byte-identical** to the local native build's report, down to the finding list —
only the wall-clock line differs. The second is a real inconsistency, and it is
in the EVA itself.

**`INDEX-OOB` was filed in the wrong section.** The family roster declares six
EVA families, and `INDEX-OOB` is one of them. But its finding was produced by the
interval proof and filed with the mode `L2-abstract`, so the report put it in
§5.2 *L2 abstract findings* — while §5.3, the section that documents what the
EVA covers, listed only five of the six classes it claims. A reader auditing
"does this tool find out-of-bounds accesses?" would look at the EVA section and
not find it.

The fix is the filing, not the proof. The interval comparison is unchanged — the
array's length and the index's range are both known, so it covers the whole
input abstraction — and the finding now carries the mode `L2-EVA` and is listed
with the other evolved value findings:

| | before | after |
|---|---:|---:|
| classes listed in report §5.3 | 5 | **6** |
| EVA findings on the fixture | 9 | **11** |
| `INDEX-OOB` rows in §5.2 (classic) | 2 | **0** |

The proof is still the interval one; the check now lives with the other five in
`src/app/eva.mbt`, and the report says so in one sentence rather than leaving
the reader to infer it.

**Two tests changed, and one of them was wrong.** The new test pins the filing
contract: an out-of-bounds index carries the mode `L2-EVA` and no longer appears
among the classic findings. The other one asserted the mode of *every* finding
in a loop instead of the mode of the finding it meant to check, so it only
passed while the out-of-bounds class happened to be filed the classic way. It
now asserts what it says: the tainted-index finding's mode.

**The QA gate grew two checks** that would have caught this: every class the
roster declares as evolved must appear **inside the evolved section** of the
report, and no evolved class may appear in the classic one. The old check
scanned the whole report for the code, which is why it passed while the class
sat in the wrong section.

### What changed in 0.1.10

**The capability boundary now reaches the EVOLVED VALUE ANALYSIS: the
memory-safety and undefined-behaviour classes, mapped onto what MoonBit
actually does.**

The value analysis that existed before this one asked ONE question about a
value: *what is its range?* The evolved value analysis — EVA — asks the second
question, which is the one a defect actually turns on: **what happens when this
value is USED?** An index that escapes its array, a divisor that may be zero,
an integer operation that leaves its type's range, an `Option` that may be
`None` where it is unwrapped, an element read before it was written, a
conversion that saturates — every one of those is decidable from the ranges the
abstract interpreter already computes, so EVA is not a second engine: it rides
on the L2 fixpoint and asks the extra questions where the values are computed.

**Every class was mapped by RUNNING the real toolchain, not by reading it.**
The list you asked for is the classic C memory-safety taxonomy, and MoonBit is
not a C-like language, so each class had to be settled against what MoonBit
really does:

| The class | What MoonBit does — MEASURED | The family |
|---|---|---|
| buffer overflow | `Buffer` GROWS, so there is no fixed capacity to overflow; a fixed-size array's bounds are checked | `INDEX-OOB` |
| out-of-bounds read/write | `a[5]` on a three-element array is `RuntimeError: unreachable` at `Array::at`; so is `a[-1]` | `INDEX-OOB` |
| integer overflow | integer arithmetic **WRAPS silently** — `Int::MAX_VALUE + 1` is `Int::MIN_VALUE`, with no panic and no diagnostic | `INTEGER-OVERFLOW` |
| division by zero | `100 / 0` is `RuntimeError: divide by zero`, and `100 % 0` is `RuntimeError: remainder by zero` | `DIVISION-BY-ZERO` |
| null pointer dereference | there are no null pointers; `None.unwrap()` is `RuntimeError: unreachable` at `Option::unwrap` | `NONE-DEREF` |
| uninitialized memory read | `UninitializedArray::make(3)` read before `set` returns an **indeterminate value** and does NOT panic | `UNINITIALIZED-READ` |
| use-after-free | no raw pointers, the collector owns the storage, values are immutable | RESERVED |
| illegal pointer arithmetic | no pointer type in safe MoonBit | RESERVED |
| memory leak | the collector reclaims unreachable storage; there is no manual free | RESERVED |
| format string | there are **no format strings**: the language interpolates with a typed syntax and the core has no printf-style formatting | RESERVED |
| invalid type cast | `as` is a trait-object downcast and nothing else — a numeric `as` is a compile error; `Double::to_int` **saturates** silently | `INVALID-CAST` |

**The four RESERVED families are in the roster on purpose.** A roster that
silently omitted them would read as "this tool does not look for that", which
is a different claim from "that cannot happen here". So `--explain
USE-AFTER-FREE` answers, and its contract says why it never fires:

```text
USE-AFTER-FREE  UseAfterFree

  property    a value may be used after the storage it referred to was released

  assumption  NOT APPLICABLE IN MOONBIT: safe MoonBit has no raw pointers, the
              collector owns the storage, and values are immutable -- there is
              nothing to free and nothing to dangle

  excluded    nothing -- and note the kind is RESERVED: safe MoonBit cannot
              express the defect
```

The roster went from ten families to **twenty**, and every one of them has a
contract.

**The one that is worth more here than elsewhere.** `INTEGER-OVERFLOW` is the
class MoonBit makes WORSE than a trapping language. `Int::MAX_VALUE + 1` is
`Int::MIN_VALUE` in MoonBit, silently: the program keeps running with a value
the author did not intend. In a language that traps, the bug is a crash; here it
is silent corruption, which is exactly the kind of defect an analyzer is for.
MoonBit's `Int` is a **32-bit** signed integer — measured, not assumed:
`Int::MAX_VALUE + 1` is `-2147483648` — and `Int64` is 64-bit.

**The fixture carries the defects AND the ordinary shapes next to them.**
`fixtures/eva_demo/` has a positive half and a negative half, and it compiles
and runs under the real toolchain: every claim below was executed, not
inferred.

| The fixture's function | What the real runtime did | What the analyzer said |
|---|---|---|
| `overflow_literal` | returned `-2147483648` | `INTEGER-OVERFLOW`, confidence 0.95 |
| `divide_by_zero` | `RuntimeError: divide by zero` | `DIVISION-BY-ZERO`, confidence 0.95 |
| `index_past_end` | `RuntimeError: unreachable` at `Array::at` | `INDEX-OOB`, confidence 0.95 |
| `unwrap_none` | `RuntimeError: unreachable` at `Option::unwrap` | `NONE-DEREF` |
| `read_uninitialized` | returned **13036** — the garbage in the slot, silently | `UNINITIALIZED-READ` |
| `saturating_cast` | returned `2147483647` | `INVALID-CAST` |
| `safe_sum`, `safe_divisor`, `safe_index`, `safe_some`, `safe_some_on_both_branches`, `safe_initialized`, `safe_cast` | all ran and returned the right answer | **nothing reported** |

The negative half is the half that matters: a check that fires on
`safe_some_on_both_branches` is a false positive, and a check that does not
fire on `read_uninitialized` is a check that does not work.

**The facts are FLOW-SENSITIVE, and that was a bug first.** The idiomatic
mutable Option is

```moonbit
let mut x : Int32? = None
if flag { x = Some(1) } else { x = Some(2) }
x.unwrap()
```

A monotone accumulation reports that as a None dereference, because `None` went
in. It is not one: `x` is `Some` on both paths out. So the EVA facts are
joined with the abstract state, branch by branch, and the join is of the two
BRANCHES and not of the branches and the state before them.

**And the EVA work uncovered a real frontend bug.** The type annotation used to
run on through the initializer: `let x : Int32 = 5` recorded the type as
`"Int32 = 5"` and **the initializer was dropped**. Every `let` with a type
annotation therefore bound an *unknown* value — and an unknown value makes the
interpreter explore every branch, so the trace was full of paths that could not
happen. Measured on one identical tree:

| | before | after |
|---|---:|---:|
| statements understood | 3,283 | **3,341** |
| statements unsupported | 183 | **171** |
| frontend coverage | 94.7 % | **95.1 %** |
| trace events | 15,656 | 11,865 |

The coverage went UP and the event count went DOWN, and both directions are
right: the analyzer now understands more of the tree, and it stops inventing
paths through values it could not see.

**There is one published-signature change, and it is unavoidable.**
`FindingKind` gained ten variants, so a consumer that matches on it
*exhaustively* must add a case. There is no way to add a finding family
without a new kind — the kind IS the code the family is addressed by. Every
other published shape is unchanged: `load_module`, `run_module` and
`render_report` grew optional arguments, and no published struct gained a
field.

The EVA findings carry their own mode, `L2-EVA`, so report §5.3 lists them
apart from the classic abstract findings. The test suite is **92 tests**, up
from 73, and the gate's CLI-surface checks are **39**, up from 31.

### What changed in 0.1.9

**The five options the peer analyzer has and this one did not: `--exclude`,
`--families`, `--explain`, `--metrics`, `--per-function`.**

0.1.8 aligned the *input* surface with `riantr/moonbit_static_analysis`. This
release finishes the alignment by closing the *option* surface. The peer could
be told which directories to skip, which finding families to report, what a
family actually means, how much of the target it really understood, and it
could be pushed into every function instead of the first few. Now this one can
do the same, under the same rules.

**The families are the codes the report already shows.** There is no second
vocabulary to learn: a family is addressed by the code that appears on the
finding's own row.

```sh
moonx riantr/LunaFlow@latest --explain-all
```

```text
families: code, title, and the property each one asserts

  DEAD-CODE  DeadCode  --  a statement is unreachable after an unconditional exit
  UNREACHABLE  Unreachable  --  no execution reaches this statement: the flow arriving at it has already left the block
  INFINITE-LOOP  InfiniteLoop  --  the loop cannot terminate: its condition holds for every input and it has no break
  TAINT-INDEX  TaintedIndex  --  a tainted value may reach an array index or a buffer offset
  TAINT-INDEX-RANGE  TaintedIndexInRange  --  a tainted value reaches an index that is in range on every observed path
  TAINT-ALLOC  TaintedAllocation  --  a tainted value may control an allocation size
  RANGE-VIOLATION  RangeViolation  --  a value's range may be violated: an assertion may fail, or a size may be negative
  PARSE-GAP  ParseGap  --  a construct the frontend could not model, folded into the statement it belongs to
  BUDGET-EXCEEDED  BudgetExceeded  --  an analysis budget was exhausted, so the rest of the function was not analysed
  UNSUPPORTED  UnsupportedSink  --  a tainted value may reach abort/panic
```

The peer addresses its families by an `MSA-NNN` id; this one uses the finding's
own code. The **stability rule the peer wants is kept either way** — a code is
never renamed, because the code is what a reader sees in the report and what a
CI gate matches on.

**Each family carries a contract, and the contract is what `--explain` prints.**
Three clauses, and the third one is the interesting one: it says what the
finding does *not* cover.

```sh
moonx riantr/LunaFlow@latest --explain TAINT-INDEX
```

```text
TAINT-INDEX  TaintedIndex

  property    a tainted value may reach an array index or a buffer offset

  assumption  the taint source set was complete, and the sink was reached on an observed path

  excluded    an index the runtime clamps, and a value the source model did not mark tainted
```

`PARSE-GAP` is declared and never produced: the frontend folds an unmodelled
construct into the statement it belongs to and counts it as *unsupported*
instead, and the contract says so rather than pretending the family fires.

**Two profile rules, and they are the peer's.** A code the roster does not know
is a **WARNING** and the scan still runs — a typo in a filter must not silently
produce an empty report:

```text
WARNING	unknown family code in --exclude-families: TAINT-* (the roster is DEAD-CODE, UNREACHABLE, ...)
```

A code in **both** the include and the exclude set is an **ERROR** and the scan
does not run at all — the two rules contradict each other, and which one won
would otherwise be an accident of the order of two `if`s:

```text
ERROR	the profile includes and excludes the same family code: DEAD-CODE
```

Neither the peer nor this one supports a glob in a family list, and the peer
rejects `TAINT-*` in exactly the same way. The codes are literal.

**A CONTRACT REQUEST IS NOT A SCAN.** `--explain` and `--explain-all` answer
and stop *before* the profile is validated and before a single file is read, so
a contract request cannot be broken by the tree it is run in — and it needs no
target at all.

**`--metrics` prints the ADEQUACY block: how much of the target was really
understood.** Four TAB-separated lines, and every one of them carries its own
coverage — a number without its coverage is half a number.

```text
METRICS	read	files=1	parsed=1	partial=0	understood=100.0%
METRICS	stmts	statements=32	understood=32	unsupported=0	understood-share=100.0%
METRICS	funcs	functions=12	entered=12	skipped=0	entered-share=100.0%
METRICS	findings	total=12	error=6	warning=2	info=4
```

The `findings` total counts the **deduped reportable set** — the CFG findings,
the dynamic infinite-loop and budget findings, the taint sinks (already deduped
by site) and the abstract findings. It is not the raw observation list, which
holds one entry per trial and per loop iteration and would report dozens of
findings where the report shows twelve.

**`--per-function` lifts the `--max-functions` cap.** The peer's `--per-function`
switches the behavioural lens from the module to each function. LunaFlow's L1
already enters functions rather than executing module-level statements, so
there is no module-mode to toggle — the counterpart is the cap, and the option
lifts it: every function becomes an entry point. Measured on this module's own
source at `--trials 4`:

| | entered (of 428 extracted) | trace events | wall |
|---|---:|---:|---:|
| capped (default 150) | 150 (35.0 %) | 13,195 | 0.15 s |
| `--per-function` | **353 (82.4 %)** | **74,645** | 0.23 s |

The cost is real and it was measured on a module that is not this one: on
`riantr/moonbit_doubleML@0.164.64` (2,520 functions) the capped run takes
**4.1 s** and the uncapped one **65 s**, with 2,150,934 trace events instead
of 218,391. The cap is what keeps a large module bounded, so this stays
opt-in.

**`--exclude` skips a directory name**, and it is repeatable. It is the same
built-in skip list plus yours: `_build`, `.git`, `.mooncakes`, `.repos`,
`target` and `node_modules` are always skipped, and `--exclude vendor` adds a
name of your own. Measured on a two-directory tree, the files read went **2 →
1** and the functions extracted **2 → 1**.

**The public API grew by optional parameters and new functions only.** The
published signatures are unchanged for a caller that does not use the new
arguments: `load_module` takes an optional exclude list, `run_module` an
optional `per_function` flag, `render_report` an optional `per_function` flag.
No field was added to a published struct, so nothing that already compiles
against this module stops compiling.

**The gate moved with it.** `scripts/qa/root_package.mjs` grew from 21 checks
to **31**: the roster and one contract, an unknown code, families accepted,
an unknown code in a family list, the both-sets error, an excluded directory
present before and gone after, the metrics block, and `--per-function` entering
more functions than the cap allows. The analyser itself did not change
behaviourally — the same 73 tests pass, the wasm artifact is unchanged, and the
host contract is still **108 imports, 107 covered**.

### What changed in 0.1.8

**The input surface now matches `riantr/moonbit_static_analysis`, and the
default target is the current directory.**

The peer analyzer takes one positional target and defaults it to `.`. This
release adopts that rule, so the two tools take the same invocation:

| Target | What it is | What happens |
|---|---|---|
| `author/module[@version]` | a coordinate | fetched through `moon fetch` and analysed |
| `./path`, `/abs/path`, `C:\path` | a path | analysed where it stands |
| nothing | the default | the **current directory** is analysed |

```sh
moonx riantr/LunaFlow@latest .                          # the current directory
moonx riantr/LunaFlow@latest ./src/app                  # a tree, where it stands
moonx riantr/LunaFlow@latest riantr/LunaFlow@latest      # a coordinate, fetched
moonx riantr/LunaFlow@latest                             # no target: the current directory
```

**What changed in the parser.** The target slot used to accept a coordinate or
nothing: a path was refused, and a run with no target at all printed the usage
text. It now accepts a coordinate or a **path**, and it defaults to `.`. The
resolution rule is the peer's, and it was settled by measurement rather than by
reading: `moonx riantr/moonbit_static_analysis@latest fixtures/vuln_demo`
resolves that string as a COORDINATE and fails in the registry, while
`moonx riantr/moonbit_static_analysis@latest ./fixtures/vuln_demo` scans the
directory. This analyzer now answers the same way for both.

`--dir` still names a tree and `analyze` is still accepted as a subcommand —
both are in the published documentation and in every QA harness, so neither
was removed. The report says which of the two it analysed: the `pinning` line
now reads *"the current directory, by default"* when the target was defaulted,
and *"explicit local directory"* when it was named.

**The gate moved with it.** `root_package.mjs` used to assert that a local
path is REFUSED; that assertion encoded the old contract, and it was replaced
by the new one: the report's own `root` line has to name the tree that was
analysed, so a tree mistaken for another one cannot pass. The step count went
from 16 to 21 — four new checks for the default target, the `.` target, the
positional path and the `--dir` spelling, and one for the usage text naming
the default.

The analyser itself did not change: the same 73 tests pass, the wasm artifact
is unchanged, and the host contract is still **108 imports, 107 covered**.

### What changed in 0.1.7

**The module now builds and tests for JavaScript, and the library reaches
wasm-gc as well.**

`supported_targets` is `+native+wasm+js`. The question this release answers is
whether the analyzer's backends can be widened without touching what it
analyses, and the answer turned out to be: **yes, and the change is small** —
but removing `@fs`/`@process` is *necessary, not sufficient*. Two separate
things stood in the way, and neither is about the filesystem.

- **The filesystem and process calls sit behind `#cfg` guards now.** There are
  13 such call sites, in two files: ten in `src/app/scan.mbt` and three in
  `src/command/command.mbt`. Each one moves into a guarded declaration with a
  stub for the backends that have no filesystem, because `#cfg` guards
  *declarations* — a statement inside a function body cannot be guarded, so the
  `@fs.mkdir` call had to move into a helper of its own. The counters moved
  into `ScanStats::add_file` for the same reason: left in the caller, the
  `mut` fields would be unused on js and the compiler would reject the build.
- **On Node, the command line arrives one element later.** `env.args()` is
  `process.argv` there, so the node executable AND the script path come first:
  `[node, script.js, "analyze", ...]` where every other backend gives
  `[exe, "analyze", ...]`. The CLI read `args[1]` as the command, so on js it
  read the script path and printed the usage text instead of analysing. It is
  one helper now, and it is the only js-specific line in the source.

The result, measured rather than asserted:

| | native | wasm | js | wasm-gc |
|---|---:|---:|---:|---:|
| `moon check` (whole module) | 0 errors | 0 errors | **0 errors** | 1 error |
| `moon check src/app` | 0 errors | 0 errors | **0 errors** | **0 errors** |
| `moon test src/app` | 73/73 | 73/73 | **73/73** | **73/73** |

The wasm-gc column is measured with the target set widened past what the
module publishes. The libraries compile there and their 73 tests pass; the
EXECUTABLES do not, and the reason is upstream:

```
Error: [4021] Value run_async_main not found in package `moonbitlang/core/async`.
```

The core's wasm-gc async stub has no `run_async_main`, and `async fn main` is
the only way to reach the async runtime — a plain `fn main` may not call an
async function (`Error: [4149]`, on every backend alike). So wasm-gc is left
out of the published set: adding it would break the build.

**What js actually buys.** The js build compiles, runs under Node, and the
library's 73 tests pass there. But js has no filesystem in the core, so the
js *CLI* can only analyse what it is handed in-process; it cannot walk a
directory or write a report. The value is to **library consumers**:
`riantr/LunaFlow/src/app` is the analyzer — text in, CFG / taint / slice /
contracts out — and it now runs inside a Node or wasm-gc host as well as a
MoonBit one.

The wasm artifact is unchanged: `moon check --target wasm` still reports 131
warnings and 0 errors, and the host contract is still **108 imports, 107 of
them covered** by the bundled core.

### What changed in 0.1.6

**This release is what the peer analyzer found when it was pointed at this module.**

`moonx riantr/moonbit_static_analysis@latest riantr/LunaFlow@latest` scans
LunaFlow's own source. On 0.4.45 — and unchanged on 0.4.46 — it reported **3
actionable findings** against 229 rows: an unused parameter and two unused
locals. **All three were true**, and the MoonBit compiler's own `unused_value`
warning confirmed every one of them.

- **A contract clause carried the wrong line.** `parse_spec_expr` took a `line`
  and never used it. A clause is parsed out of ONE line of a file, so every
  contract expression claimed to be on line 1 of the file — and a reader who
  followed the pointer landed on the top of the file. The lexer now takes the
  base line (`lex_at`), and each clause of a contract carries the line it was
  actually written on.
- **Two unread bindings.** The `if` expression read its condition and its
  then-block into two locals it never used. They are discarded explicitly now;
  the parse is unchanged.

**Running our own analyzer over our own source then found five more false
positives**, and the MoonBit compiler contradicted every one of them: it
reports unreachable code in the fixture and nowhere else. Two causes, both
fixed:

- **A slice `a[i:j]` was not modelled.** `return line[i + 1:j].to_string()`
  became a return with an unmodelled expression plus three shredded fragments,
  and the fragments that followed the exit inherited its deadness. Slices are
  modelled now (`ESlice`), and because a slice is clamped by the runtime it
  carries the taint of its parts but raises no out-of-bounds claim.
- **A `while true` whose body holds a construct the parser does not model was
  called infinite.** The `break` inside such a construct is invisible to the
  CFG, so the loop looked non-terminating and the code after it looked dead.
  The analyzer now claims only what it can support: a loop with an unmodelled
  construct in its body is **not** proven infinite, and the code after it is
  **not** proven unreachable. A fully modelled `while true` is still reported —
  refusing to guess must not cost the real finding.

Measured on this module's own source: dead-code findings **8 → 3**, unreachable
**2 → 1**, infinite loops **2 → 1** — and the 3 / 1 / 1 that remain are the
vulnerability fixture's, which exists to be found. At that point on doubleML
and on the peer module every number was unchanged, and the committed doubleML
artefact was byte-identical apart from the wall clock.

**The second peer run, pointed at this working tree, and the one file neither
side could read.** `moonx riantr/moonbit_static_analysis@latest .` asks the
peer to scan the tree as it stands rather than the published module. It
reports **0 actionable findings** against 243 rows — 232 notices and 11
unreliable, nothing withheld: all three defects above are gone. The row left
worth acting on is the file it cannot parse — `src/command/command.mbt`,
`expected ')'` — and turning that one around found a defect on **our** side as
well, in the same construct:

- **A MoonBit multiline string (`#|`) was lexed as a string that ended at the
  end of its first line.** The construct is a *string literal*, not a comment:
  `#|` opens it, the text after the marker is the first chunk, every following
  line whose first non-blank characters are `#|` is one more chunk, and the
  value is the chunks joined with `"\n"`. The old lexer took the rest of the
  first line and left the rest of the literal in the token stream, so
  `usage()` was shredded into thirty-odd statements, the function was not
  recognised as a function at all, and the statements around it were counted
  as unsupported. The literal is modelled now, and so is the newline that ends
  its last chunk line: without that newline the statement after the literal
  was parsed as part of it, which is how one `let` in a test file became one
  unsupported statement instead of three understood ones.

Measured after it: on this module's own source the statements understood went
**3,346 → 3,093**, the unsupported statements **195 → 175**, and the functions
extracted **395 → 396** — the `usage()` function is a function again. (The
measured-runs table above re-measures the tree after this release's own test
file was added, and again after the 0.1.7 backend guards, the 0.1.8 argument
parser and the 0.1.9 family roster, so it reads 30 files and 3,283
statements.) On the peer module,
which writes its own block strings, the statements understood went
**12,997 → 12,970** and the unsupported statements **611 → 595**; on doubleML
every number is unchanged, and the committed doubleML artefact is byte-identical
apart from the wall clock. The test suite is **73 tests**, up from 59.

**The host floor moved with the toolchain, and the contract was re-measured.**
The published artifact imports **108 host symbols** now, one more than 0.1.5:
`fd_util/pipe`. That symbol comes from the toolchain's own runtime, not from
this module's source — the module itself did not grow a single host call — so
the floor is still a toolchain and not a pinned dependency. What changed is
that the set grew, and a host that carries the older core cannot instantiate
this artifact. The contract is measured, not asserted: against the core the
release was verified on (`moonbitlang/core` 0.10.19+bee578715) **107 of 107**
of the artifact's core-extern imports are covered, and
`docs/host_requirements.txt` records the list.

### What changed in 0.1.5

**This release fixes the parser, and the false findings it produced.**

`riantr/moonbit_static_analysis` runs LunaFlow against its own source and
reports what it finds. On 0.4.45 that produced **136 findings — 37 dead-code,
98 taint-index, 1 budget — and every one of them was a false positive.** All of
them had the same cause in LunaFlow's frontend: the parser shredded a construct
it does not model into one statement per fragment, and the fragments that
followed a `return` inherited its deadness.

- **Seven root causes, all in the frontend.** A struct literal was not
  modelled, so `{ a: x, b: 2, }` became one statement per field — and it ate
  the enclosing block's closing brace, which truncated the function. A binary
  expression did not continue across a newline. A `match` expression leaked
  its arms. `::` was lexed but not parsed, so `return CART::Leaf(...)` left its
  tail behind. A string or character literal whose content was `{` was counted
  as a brace, and the block ran on past the end of the function, taking the
  functions after it with it. A `for` that destructures left its loop body
  behind as a block. And an `if` without an `else` was treated as an
  unconditional exit, so the code after a guarded `return` was called
  unreachable.
- **The repair is two layers.** The constructs above are now *modelled* — the
  qualified path, the qualified record literal, the destructuring `for`, the
  named argument, the `if` expression, the function literal. And the parser no
  longer lets an unmodelled construct shred itself: a tail it has no rule for
  is folded into the statement it belongs to and counted as unsupported. The
  second layer generalises — without it the next construct the parser does
  not know would shred itself again.
- **Taint sinks are deduplicated by site**, not by whole-finding equality; the
  observed value is in the evidence, so one read observed in many trials became
  dozens of rows. And a tainted index whose observed value was *inside* the
  array is now a warning that says so; only an index witnessed out of range,
  or one whose bounds cannot be resolved, stays an error.
- **"No findings" no longer reads as "clean".** The CFG pass covers the first
  600 functions in file order, so the rest of a large module can carry no CFG
  finding. The report now says so in its ingestion table, and
  `--max-cfg-functions` makes the window configurable.

Measured on identical trees: dead-code findings on the static-analysis module
**37 → 0** and on doubleML **137 → 0**; taint sinks on the static-analysis
module **98 → 5**. The statement count for doubleML *fell* from 43,822 to
29,853, because the old number counted the shredded fragments and the
truncated function bodies. The full adjudication, including the one place the
peer report's own attribution was wrong, is in
[The cross-check against another analyzer's module](#the-cross-check-against-another-analyzers-module).

### What changed in 0.1.4

**This release moves the runtime to the toolchain and makes the module runnable
from the registry.**

- **The runtime comes from the toolchain.** The dependency on
  `moonbitlang/async` is gone; the async runtime is
  `moonbitlang/core/async`, part of the `moonbitlang/core` module the
  toolchain already bundles. `moon.mod` has no import block any more. The
  trade is stated above: the package is experimental, and the minimum host
  toolchain moved up, because the artifact asks the host for a bigger set of
  symbols than the standalone module provided. The set is measured, not
  asserted — 108 host imports, 107 of them covered by the bundled core, and
  the contract is in `docs/host_requirements.txt`.
- **The module has a root package, and `moonx` runs it.**
  `moonx riantr/LunaFlow@latest riantr/LunaFlow@latest` is the self-check, and
  it works. That needed three things: a root package that is an executable
  (without one, `moonx` says *"Prebuilt wasm asset does not exist"*), a
  wasm artifact for the registry to publish (`preferred_target = "wasm"`), and
  a CLI that treats a bare coordinate as an implicit `analyze`.
- **The module builds and runs for wasm, and the library also builds for js.**
  `supported_targets` is `+native+wasm+js`, and the wasm artifact fetches,
  analyses and writes the report. The js build is real — the library is checked
  and its 73 tests run there — but it has no filesystem, so the js *library* is
  what gains: text in, analysis out. wasm-gc is still excluded, and the reason
  is upstream's — see [The host contract](#the-host-contract).
- **The fetch log is gone, and with it a whole class of bug.** The version used
  to be scanned out of the `moon fetch` log — free-form text whose shape differs
  between platforms. It is now taken from the directories the fetch wrote. The
  log scan was the source of two separate defects (a garbage version on the
  Linux runner, a green run over an empty tree; a version of `"."` on Windows),
  and removing it removes both by construction. The Windows case is the
  sharper one: the fetch log prints the resolved path, and when the module name
  is a SUFFIX of the repository directory name — `moonbit_LunaFlow` for the
  module `LunaFlow` — the text after the name starts with `\.repos\`. A dot is
  a version character, so the token came out as `"."`. That candidate was then
  accepted because `base + "/."` **exists**: it resolves to the base directory
  itself. Analysing the module with itself therefore pinned the analysis to
  the BASE directory, and the report claimed the resolved version was `"."`.
- **The module builds against every core a user may have.** The runtime comes
  from the toolchain, so the core's API is allowed to change shape between
  toolchains — and it did, between core 0.10.19 and 0.10.20, in the middle of
  this release. The details are under
  [The core compatibility contract](#the-core-compatibility-contract); the
  short version is that the fetch no longer captures the child's output, so it
  uses only the API that is the same in both, and
  `scripts/qa/core_compat.mjs` checks the rest.

The package layout changed with the root package. The CLI implementation moved
out of `src/cli` and into `src/command`, because the module now has two
executables (the root package and `src/cli`) and two main packages cannot
import each other — the toolchain's own message says *"Move reusable APIs into a
non-main package and keep main packages as entrypoints"*. `moon run src/cli`
and `moon run .` both work, and there is one implementation behind them.

### What changed in 0.1.1

**0.1.0 was published, and this release fixes what it exposed.** 0.1.0 carried
a README that said the module "is not published yet" — a sentence that was
true when it was written and false the moment the CI published it — and test
counts from before the CI fixes. The registry serves the README as the
module's documentation page, so a stale README there is a defect in the
product, not in the repository.

This release also carries the three defects that the Linux CI runner found in
0.1.0, which are described below.

### What changed in 0.1.0

**This is the first release, and it is the first release under this name.**
The module was developed as `moonflow/moonflow` and was published nowhere — the
registry has no such coordinate and no consumer depended on it — so the rename
to `riantr/LunaFlow` breaks nobody. It also aligns the coordinate with the
product name and with the sibling modules in this account. The module's
`repository` is [github.com/riantr/LunaFlow](https://github.com/riantr/LunaFlow),
where the release artefacts and the CI live.

The interesting part of this release is not the rename but the **deep QA pass
that preceded it**, which found and fixed two defects that mattered for a tool
whose whole job is reading untrusted modules:

- **A hostile module could abort the process.** 5,000 nested `if` statements and
  2,000 nested parentheses exhausted the native stack
  (`0xC0000409`, STATUS_STACK_BUFFER_OVERRUN). The parser now refuses
  constructs nested deeper than 256 levels and records them as a **parse gap**
  instead: the region is skipped whole and counted as one unsupported
  statement, so the frontend-coverage number in the report stays honest rather
  than reading 100 % on a file that was skipped. This is pinned by
  `hardening_test.mbt` and by `scripts/qa/depth_sweep.mjs`.
- **A hostile module could steer the report path.** The output file name is
  built from the analysed module's own `moon.mod`, and only `/` was
  neutralised, so a `version` field of `..\..\..\..\escaped` wrote the report,
  the trace and the summary into an arbitrary directory. The stem now goes
  through a whitelist sanitiser, and `scripts/qa/path_traversal.mjs` is the
  regression.
- **A `--dir` scan could describe someone else's code.** The source walker
  skipped `_build`, `.git`, `.repos`, `target` and `node_modules`, but not
  `.mooncakes` — the directory the toolchain vendors a module's dependencies
  into. A self-scan of this repository therefore reported **384 parsed files,
  362 of them from the vendored `moonbitlang/async` module**: every file,
  function and statement count in that report described a third party's code.
  `.mooncakes` is skipped as well now, and `scripts/qa/vendor_isolation.mjs`
  plants one file behind every skipped directory name and asserts that exactly
  the module's own source is parsed.

Three smaller fixes came out of the same pass: `--out` with no value wrote
into the working directory instead of failing; `//@ assigns \nothing` recorded
a target literally named `\nothing`; and a function whose only annotation was
`//@ invariant` produced no verification conditions at all, because the
contract was considered absent. The published surface grew by those fixes and
nothing else changed shape.

**Three more defects surfaced when the release ran on the Linux CI runner**,
and they are worth naming because each one produced a *green* result that
meant nothing:

- **The version was scanned out of the `moon fetch` log**, which is free-form
  text whose shape differs between platforms. On Linux the scan took
  everything up to the next `" to "` and produced the version
  `0.164.64\nSuccess\nSuccessfully fetched …` — a name that matches no
  directory. The analyzer then read an empty tree and reported **0 statements,
  0 coverage, 0 findings, exit 0**. The filesystem is now the authority: the
  version is cut at the first character that cannot be part of a version, and
  a candidate is only accepted when the directory it names really exists.
- **The harness looked for the built CLI under the wrong name.** The MoonBit
  native target names the executable `cli.exe` on *every* platform, Linux
  included, where the file is an ELF binary with a Windows extension. The
  resolver picked the name by platform, so on the runner the CLI never ran and
  the failure surfaced three steps later as a missing output file.
- **The vendored-tree regression asserted the wrong thing.** It checked that
  the report does not contain the string `_build/`, but the report records the
  analysed root and the harness's scratch directory lives under `_build/`. It
  now asserts on ingested *content* — a foreign file name and a foreign
  function — and it was checked against a reverted fix to prove it can go
  red.

A green result that describes nothing is worse than a red one, because it is
indistinguishable from a real one. That is the whole reason the release is
gated in CI rather than run by hand: the runner is a different machine, and
these three defects were invisible on the machine that wrote the code.

### Packages and targets

| Package | Kind | Native | Wasm | Wasm-GC | JS |
|---|---|---:|---:|---:|---:|
| `riantr/LunaFlow` (root) | executable | yes | yes | — | yes |
| `riantr/LunaFlow/src/app` | library | yes | yes | yes | yes |
| `riantr/LunaFlow/src/command` | library | yes | yes | yes | yes |
| `riantr/LunaFlow/src/cli` | executable | yes | yes | — | yes |

A `—` means the runtime does not implement what the package needs there. The
analyzer needs the filesystem and process spawning, and the async runtime
implements both on native and wasm only — on js and on wasm-gc the `fs` and
`process` packages compile to nothing, so those call sites sit behind `#cfg`
guards and the package builds without them.

The wasm-gc column is measured with the target set widened past what the
module publishes: the two LIBRARIES compile there — `moon build src/app
--target wasm-gc` is exit **0** — and the **TESTS DO NOT BUILD**. MEASURED
2026-12-03, with `supported_targets` widened to include `wasm-gc` and the file
restored byte for byte afterwards:

| measurement | result |
| --- | --- |
| `moon build src/app --target wasm-gc` | exit **0** |
| `moon test src/app --target wasm-gc` | exit **1** — `Error: [4021] Value run_async_main not found in package 'async'`, at `src/app/ifds_spike_wbtest.mbt:1574` |
| the same, with that one file moved aside | exit **0** — **363 / 363** pass |

**AND THE OLDER CLAIM — "355 of 361 pass, the other 6 are in one white-box test
file" — NO LONGER REPRODUCES, AND THE DIRECTION OF THE TRUTH IS THE OTHER WAY.**
It was true when it was written; it is not true now, and the difference is not
a rounding error: the file that cannot compile there does not cost **six**
tests, it costs the **whole test target**. The toolchain refuses to build a
target the package does not declare, so the measurement is only possible with
`supported_targets` widened, and with it widened the compiler reaches
`ifds_spike_wbtest.mbt` and stops. **363** is the number of tests in this tree
that are backend-clean, and **6** is the number in that one file. So the honest
statement is **363 of 369**, and the honest statement about the target itself is
that **`moon test src/app --target wasm-gc` does not run at all** — not that it
runs with a gap.

The blocker is upstream and unchanged: the core's wasm-gc async stub has no
`run_async_main`, and `async fn main` is the only way to reach the async
runtime. The library's own code is backend-clean; the gap is one test file that
asks the runtime for an entry point wasm-gc does not have.

So `supported_targets` is `+native+wasm+js` and wasm-gc is not published —
publishing it would break the build.

## CLI reference

```
moonx riantr/LunaFlow@latest <target> [flags]
```

This is the same shape `riantr/moonbit_static_analysis` publishes, so the two
analyzers take the same invocation:

```
moonx riantr/moonbit_static_analysis@latest <target> [flags]
```

| flag | meaning |
|---|---|
| `<target>` | registry coordinate (`author/module[@version]`) or a path. Omit it to scan the current directory. |
| `--dir <dir>` | a tree to analyse, where it stands. It is the older spelling of the target slot and stays because every QA harness uses it. |
| `--out <dir>` | where the report, the summary and the trace are written (default **`_build/qa/lunaflow`** — a build directory, so a run nobody asked to keep leaves nothing behind in the tree it was pointed at). Every file is named `<module>_<version>_lunaflow-<tool version>.<ext>` (or `..._<suffix>`): the analysed module and its version, then the QA tool's own name and version (`lunaflow-0.1.52`). |
| `--funnel` | run the full funnel — L1 dynamic, L2 abstract, L3 contracts, taint and slicing — instead of L1 alone. It also sets `--level 3`. |
| `--level <n>` | the analysis level (default `1`). |
| `--trials <n>` | how many samples the dynamic layer runs (default `8`). |
| `--max-functions <n>` | an explicit cap on the functions the **dynamic** layer enters as entry points (default `0`, no cap). The default bound is the step budget below; this flag is for a caller who wants a count of its own. It does **not** cap the abstract layer: that one analyses the whole module, is bounded by its own step budget, and report §5.2 states how much of the module it covered. |
| `--max-total-steps <n>` | the **step budget** of the dynamic layer (default `400000`; `0` means no budget). It is **each package's own** budget by default, and the **module's** own under `--module-wide`. The default scan enters **every** function of the module, and this is the bound that stops it — a bound on the work, not on the count of functions. Report §2 says which bound stopped the scan. The default was **100000** until the QA round of 2026-12-12 raised it, because a `match` arm now costs steps to read and the old ceiling stopped the scan before the end of this tree — see [the round](#and-now-the-arms-are-modelled-and-the-price-is-measured). |
| `--slice <criterion>` | the slicing criterion, spelled exactly — a criterion that names no function yields an empty slice **and** one fewer function run. |
| `--forward` | the slice direction: forward from the criterion. |
| `--backward` | the slice direction: backward to the criterion (the default). |
| `--coverage <path>` | a compiled-coverage file to bridge in. |
| `--max-cfg <n>` | how many CFG diagrams the report renders (default `8`), taken by cyclomatic complexity. |
| `--max-cfg-functions <n>` | how many functions get a CFG (default `0`, every function; a positive `<n>` caps it). The console and summary state `cfg_functions` as `<covered>/<universe>`, so a capped run says how many functions had no CFG. |
| `--max-taint <n>` | how many taint sinks are rendered (default `40`). |
| `--max-slice <n>` | how many slice rows are rendered (default `40`). |
| `--max-findings <n>` | how many rows a findings table may show (default `300`). The findings the table does not show are in the report's `_findings.jsonl` sidecar, and a truncated table states the family mix of the whole set, so the bound costs no finding. |
| `--function <name>` | focus on one function in a large module. |
| `--list-functions` | list the functions the target exposes, then stop. |
| `--exclude <dir>` | a directory name to skip. Repeatable. It exists because a dot-directory rule cannot catch everything. |
| `--families <codes>` | report **only** these families, by their stable code. The codes are the ones `--explain-all` prints. |
| `--exclude-families <codes>` | report everything **except** these families. |
| `--fail-on <mode>` | the gate policy: `none` (the default, exit 0), `witnessed`, `certain`, `actionable`, `coverage` or `strict`. `witnessed` counts rows whose `modality` is `witnessed`; `certain` (and `strict`) count a decided defect that is not analysis state; `actionable` counts every row that is not analysis state (`BUDGET-EXCEEDED` / `UNSUPPORTED` are never counted in a defect mode); `coverage` adds one point when `coverage_complete` is false (`strict` is `certain` + `coverage`). A violated policy exits 1; an unknown mode prints an `ERROR` line and exits 2. |
| `--include-tests` | include test-scope findings (`*_test.mbt` / `*_wbtest.mbt`) in the report tables, the summary counts and the console. Off by default: test-scope findings are excluded from those and counted in `findings_test_excluded` (the sidecar still holds them when included). |
| `--explain <code>` | print that family's **contract** — what it asserts, the assumption it rests on, and what it does **not** cover — then stop. No scan runs. The value is mandatory, for the same reason `--slice`'s is: a bare word after the flag could equally be the value or the target. |
| `--explain-all` | the whole roster, each family's three parts, then stop. No scan runs. |
| `--metrics` | print the adequacy block: how much was checked, not what was found. It changes no finding count above it. |
| `--per-function` | enter the analysis at each **function** rather than at the module. |
| `--per-package` | scan **package by package**, each package with its own step budget. A module of N packages has a budget of N times the one, and the trace is written one file per package. **This is the default.** |
| `--module-wide` | one step budget for the **whole module**, spent on the first packages in file order, and one trace file for the module. This is what the scan did by default before 0.1.37. |
| `--stability` | re-run the analysis at several sample sizes and report which findings depend on the sample. |
| `--counterexamples` | re-run each finding an execution produced on its own input, and shrink that input to the smallest one that still reproduces it — report §5.12. It re-runs the analyser, so it is opt-in. |
| `--counterexample-limit <n>` | how many findings the counterexample minimisation may cover (default `256`). The findings it leaves out are counted in the report. |
| `--contracts-template` | write `//@ requires` / `//@ ensures` templates for the highest-risk contract-less functions to `<out>/<stem>_contracts_template.txt` (ranked by error-finding count, at most 20). Off by default; L3 behaviour is unchanged. |
| `--quiet` | print less. |

The **self-check** is the target slot pointed at this module itself, and it is
the one invocation both tools answer the same way:

```sh
moonx riantr/LunaFlow@latest riantr/LunaFlow@latest
moonx riantr/moonbit_static_analysis@latest riantr/moonbit_static_analysis@latest
```

Each fetches its own published version with `moon fetch`, materialises it
under `.repos/`, and analyses it there — measured, not asserted: the peer
scanned `270 files under .repos/riantr/moonbit_static_analysis/0.6.1`, and
this analyzer scanned `69 files` under `.repos/riantr/LunaFlow/0.1.42`.

> **A TARGET THAT CANNOT BE FOUND STILL EXITS 0, so a caller must read the
> output, not the exit code.** MEASURED on this analyzer: a coordinate the
> registry does not serve prints `ERROR could not resolve …` and exits **0**,
> and a directory that does not exist prints `files 0 / findings 0` and exits
> **0**. The peer behaves the same way.
>
> **THE REASON IS NOT THAT THE LANGUAGE CANNOT EXIT.** MoonBit **does** expose a
> process-exit entry point: the toolchain's own `moonbitlang/core/env` declares
> `pub fn[T] exit(code : Int32) -> T`, and it works on native, on js (through
> `process.exit`) and on wasm (through WASI `proc_exit`). This module's
> executables already import that package — for `@env.args()` — so `@env.exit`
> is one call away and needs no new dependency.
>
> **THE REASON IS THAT THIS CLI DOES NOT CALL IT.** The exit code was never
> wired to the outcome, so "the target is not there" and "the analysis found
> nothing" reach the caller as the same **0**. That is a **defect**, not a
> platform limit: it is the same defect the 0.1.40 notes record as **still
> open** — *"the non-existent target that exits 0 … still claims a clean scan
> of a tree that is not there"*. The 0.1.40 release fixed where the artefacts
> land (a build directory, not the committed corpus); it did not fix the exit
> code, and nothing here claims it does.

## Layout

```
LunaFlow.png               the mark this README shows
LunaFlow_Logo.png          the same artwork at 1024x1024
LICENSE                    MIT
moon.mod                   module metadata (native, wasm and js)
moon.pkg                    the ROOT package: the executable moonx resolves
main.mbt                    the root entrypoint, a forwarder to src/command
src/app/                   25 library files: parser, CFG, L1 interpreter,
                           L2 abstract interpreter, L3 contracts, funnel,
                           taint/slice, family roster, evolved value
                           analysis, memory layout model, foreign address
                           space model, concurrency model, IPC and buffer
                           model, index/length relation, report renderer
src/app/*_test.mbt         243 tests in 21 files
src/app/*_wbtest.mbt       126 white-box tests in 14 files -- 369 in all
src/command/                the CLI implementation, as a library
src/cli/main.mbt           the published CLI entrypoint
fixtures/vuln_demo/        taint / dead-code / infinite-loop / contract fixture
fixtures/eva_demo/         the evolved value analysis fixture: the defect
                           classes and the ordinary shapes next to them
fixtures/memory_demo/      the memory layout fixture: the global region, the
                           allocation classes, the tail value, and the
                           collection that only grows
fixtures/ffi_demo/         the foreign address space fixture: the C boundary,
                           the ownership contract, the named addresses, and
                           the classes safe MoonBit cannot express -- the
                           allocation that is never released, the format slot,
                           the address past the end of its region -- each
                           with its safe half next to it
fixtures/conc_demo/        the concurrency fixture: the lost update, the
                           deadlock, the unreleased lock, and the safe
                           shapes next to them
fixtures/ipc_demo/          the IPC and buffer fixture: the short read, the
                           invisible end of the stream, the stale view, the
                           shared buffer, and the safe shapes next to them
features/                  acceptance scenarios in Gherkin
docs/design.md             design, comparison, acceptance criteria (A1-A18)
docs/qa/REPORT_0_1_29.md   deep QA report of the 0.1.29 pass, kept as that
                           pass's record (security, coverage, metrics, the
                           registry self-check and the peer scan)
docs/qa/REPORT.md          the deep QA report of the 0.1.3 pass — kept as
                           that pass's record — PLUS the 2026-12-02
                           ecosystem round appended to it (the registry
                           sweep, the openssh module, and the fixed
                           regression set, §3.15-§3.17)
docs/qa/IFDS_SPIKE.md      the Phase-0 IFDS spike: four measurements and
                           their verdict
docs/qa/IFDS_PHASE1.md    IFDS Phase 1: the labelled, kill-exact taint
                           engine, the blanket rule's replacement, the CFG
                           defect and the coverage accounting
docs/qa/LOOP_ACCEPTANCE.md  the LOOP's three items and the one command that
                           re-checks each of them
docs/qa/OPENSSL_REPORT.md  the openssl round: six tool-side defects reported
                           from outside the project, each one reproduced on
                           the same tree with the same command, each number
                           carrying the rule that produced it
docs/qa/MARKDOWN_REPORT.md the markdown round: the 176 and the 124 located
                           in the version that produced them, six families
                           adjudicated against the source, and three
                           tool-side defects repaired
docs/qa/QODER_REPORT.md  the qoder round: forty projects and 1297 files,
                           the before and the after measured by the same
                           driver over the same corpus with two binaries,
                           and five defects in the analyser repaired
docs/host_requirements.txt  the published wasm's host contract, measured
reports/                   generated reports for the validation modules
scripts/verify.mjs         dependency-free acceptance checker
scripts/qa/                dependency-free QA harnesses
```

The library has **no external dependency**. The filesystem and process access
the CLI needs come from `moonbitlang/core/async`, part of the `moonbitlang/core`
module the toolchain already bundles — so there is no version to pin, and no way
for the build and the host to disagree about which runtime is in play. The
frontend is a structural parser for the MoonBit subset the analyses need;
`match` arms, `impl` bodies and functional `for` are counted as gaps, not
silently dropped. A construct the parser has no rule for at all is folded into
the statement it belongs to and counted as unsupported, so it cannot shred
itself into statements of its own. A slice `a[i:j]` is modelled — it is one
expression, and because the runtime clamps it, it raises no out-of-bounds
claim.

## Verification

**The whole gate is one command, and it is the command this release was verified
with:**

```sh
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\qa\gate.ps1
```

It runs the **81** steps in `scripts/qa/gate-steps.json` and prints one line per
step — `ok`, `FAIL(n)` or `UNKNOWN(2)` — and then the totals. MEASURED on
`moon 0.1.20261207` (454d7df, 2026-12-07), native backend, Windows 11, warm
`.repos` cache:

```text
GATE: 81 passed, 0 failed, 0 unknown (could not be verified)
```

**AND THE THREE COMMANDS UNDER IT, ON THEIR OWN**, for a reader who wants to
re-check the tree without the harness:

```sh
moon fmt --check
moon check --target native
moon test src/app --target native
```

**THREE VERDICTS, NOT TWO.** Exit **0** is a pass, exit **1** is a FAIL, and exit
**2** is an **UNKNOWN** — the check could not produce a verdict, because the
registry was unreachable or there was nothing to compare. An UNKNOWN still
blocks; it is reported as *unverified* rather than as a broken tree, so it is
re-run rather than "fixed". The gate's own exit code says which of the two bad
things happened: **1** for a FAIL, **2** for an UNKNOWN with no FAIL.

### What is NOT verified

Stated here rather than left to be inferred, because a reader who finds one of
these the hard way has been told a falsehood by omission:

* **A target that cannot be found still exits 0.** The CLI prints the error and
  exits **0**, so a caller must read the output, not the exit code. The reason
  is NOT that the language cannot exit — `moonbitlang/core/env` declares
  `exit(code : Int32)` — it is that this CLI never calls it. This is a **defect**
  and it is **still open**.
* **wasm-gc is not published**, and its tests do not build there at all. The
  library compiles (`moon build src/app --target wasm-gc` is exit **0**), but
  `moon test src/app --target wasm-gc` exits **1** on `Error: [4021] Value
  run_async_main not found in package 'async'` — one white-box test file asks
  for a runtime entry point the core's wasm-gc stub does not have, and the
  compiler stops there. Move that one file aside and **363 of 369** pass. An
  earlier version of this page said "**355 of 361** pass, the other **6** are in
  one white-box test file"; MEASURED 2026-12-03, that no longer reproduces,
  and the truth runs the other way — the file does not cost six tests, it costs
  the whole target.
* **NO MINIMUM TOOLCHAIN IS PUBLISHED, BECAUSE THE FLOOR IS A TOOLCHAIN AND NOT A
  VERSION.** The published wasm asks its host for **100** symbols under the ABI
  module name `moonbitlang/async`, and that set **grows** with the core — so the
  oldest toolchain that can instantiate this artifact moves with the toolchain's
  own history, and this project **measures** that coverage instead of pinning it.
  **MoonBit's [module manifest](https://docs.moonbitlang.com/en/latest/toolchain/moon/module.html)
  has no field for a toolchain requirement at all** — nothing in its documented
  fields (identity, dependencies, publishing metadata, targets, source layout,
  build settings) says which toolchain a consumer must have — **and the registry
  entry carries no such field either**;
  `docs/host_requirements.txt` records the artifact's 100 imports and nothing
  else, and this page does not invent a floor. What IS measured is stated: the
  release is verified against `moon 0.1.20261207`
  (core `0.1.20261207+ca74ebe6d`), which declares **276** host symbols and covers
  **97 of 97** of the artifact's core-extern imports (the other **3** are WASI
  imports). **A reader on an older
  toolchain gets the answer by running the check** — `moon build . --target wasm`,
  then `node scripts/qa/host_requirements.mjs` — which names the symbols their own
  core does not declare, and the failure mode on a toolchain that is too old is
  *"function import requires a callable"* at instantiation, not at build time.
* **A `match` STATEMENT is not modelled, and a value set inside one is invisible to
  the abstract layer.** `src/app/parser.mbt` reads a match statement as a statement
  it does not model, so an assignment inside one — the flag
  `every_object_measurable = false` in `src/app/ffi.mbt`, say — is invisible to the
  abstract layer, which can then read a guard that depends on it as always true and
  report the branch as **unreachable**. The analyser found this by scanning its own
  source during the 0.1.41 repair, and the code was rewritten so the flag is set by
  an `if`. **The blind spot is not fixed**: a reader who meets an `UNREACHABLE`
  claim should know that a `match` statement above it can make that claim false.
* **The committed corpus is a snapshot, and a snapshot goes stale.** `reports/`
  was regenerated on **2026-12-03** from doubleML **0.164.71** and
  static-analysis **0.6.1** — the versions the registry served that day — with
  the published recipe, and the **fixture** corpus was regenerated with the
  same recipe on **2026-12-04**, after the loop-taint repair, and the **whole**
  corpus was regenerated a **third** time on **2026-12-06** — because the
  **analyser** changed and not the registry: the corpora are still doubleML
  **0.164.71** and static-analysis **0.6.1**, and the numbers moved because the
  analyser moved. A corpus version that did not change can still need
  regenerating, because the artefact is what the analyser **wrote** and not what
  the corpus contained. The rehearsal re-runs that recipe against
  `@latest` **and** against the fixture corpus itself, and exits **0** on that
  day. It will exit **1** the day the registry moves again **or** the day the
  analyser changes and the committed artefact no longer reproduces it, and
  re-generating `reports/` is a **release** decision, not a QA one.
* **No production-load testing has been done**, and **no head-to-head
  comparison against another analyser on the same workload** has been run — the
  two analysers were pointed at different modules, so the numbers are not
  comparable. The comparison baseline in `docs/design.md` §8 covers Frama-C /
  TrustInSoft Analyzer, Joern, CodeQL, SVF and Soot as a **design** comparison,
  not as a measured head-to-head.
* **Performance was measured on one machine**, with a warm `.repos` cache and
  no cold-cache or Linux measurement. The wall clock in the table below is an
  observation of this machine; the counts are the claim.
* **The tree's own `.mbti` was byte-identical to every release since 0.1.36, and
  it is not any more.** MEASURED over every published tag: `v0.1.36` … `v0.1.42` all
  carry the same **26,207** bytes, and every earlier one differs (`v0.1.35` was
  **25,583** bytes, `v0.1.30` **24,120`). The next two releases carry the
  tree's own: `v0.1.43` was MEASURED — the archive the registry serves holds
  **26,686** bytes over **1,295** lines — and `v0.1.44` publishes the same file,
  because no source file changed between them. It has grown by **17** lines
  since 0.1.42:
  six public functions and a `SourceFile` field with its setter from the scope
  repair — `scope_of`, `is_dependency_file`, `unique_findings_exact`,
  `file_built_for_target`, `file_name_targets` and `parse_pkg_targets`, plus
  `abi`, `link` and `build_targets` — and the `BinOp::OpIs` variant from this
  round, because the pattern test IS an operator. **A new public function is
  not a break**: no consumer's build breaks, and
  `scripts/qa/release_interface.mjs` still finds **0** breaks a consumer can
  see. What ends here is the *byte-identical* claim, not the compatibility one.
* **The length-guard repair is DONE, and what it did NOT close is stated rather
  than papered over.** The round's §7.2 named the defect — a `.length()` guard
  does not bound the index it guards — and the repair is to let the index be
  provably below the length: the relation carries the MARGIN, how far below
  the length the value is at most, and a margin of one already puts the index
  inside the array. MEASURED on the corpus as it stands, with the same driver,
  the same walk, and two binaries that differ only in the analyser, **the
  repair took back 54 of the 1363 claims the before run made** — **42
  INDEX-OOB** and **12 TAINT-INDEX** — and made **none**; the steps are
  **280375** on both sides. **WHAT IT DID NOT CLOSE IS THE CLAIM WITH NO
  GUARD: 93 of the 172 `INDEX-OOB` claims the corpus still carries are in the
  class the open item named, and they are NOT false positives** — they are
  claims about an array that really may be empty. The repair silences a claim
  when a guard proves the read is inside the array, and never on the strength
  of a class of claims that looks alike: **not one claim it took back was one
  whose index may be negative.**
* **The WorkBuddy corpus is NOT in this repository, so comparing the record
  with a live corpus is out of band.** The census in
  `docs/qa/WORKBUDDY_CORPUS_ADDENDUM.md` is a **snapshot**, and a snapshot
  goes stale — the corpus moved **twice** in two days. The record therefore
  carries a **date** and a **fingerprint** over its own table of project file
  counts, and the check grew a mode —
  `node scripts/qa/workbuddy_corpus_check.mjs --corpus <dir>` — that walks the
  corpus with the committed driver and answers in the three verdicts:
  **UNKNOWN** when the corpus is not there, **FAIL** with the arrived, left and
  changed projects when it has moved, and a pass when it has not. It is a
  **mode and not a gate step**, because the gate and the CI both run where the
  corpus is not.
* **THE ADJUDICATION IS A JUDGEMENT AND NOT A MEASUREMENT.** The thirty-three
  claims the three arrived projects now make were read against their source and
  judged, and the verdicts are committed as data in
  `docs/qa/WORKBUDDY_ARRIVED_VERDICTS.json` — but a verdict cannot be
  re-derived by running something, only **re-counted** against the claims the
  sweep made, which is what the check does. **A reader who wants to disagree
  with a verdict has to read the source**: every entry names the project, the
  file, the line and the reason, so the judgement can be checked against the
  code it is about.
* **THE PUBLISHED CHECKS ARE IN THE GATE AND THE CI NOW, AND THE COMPARISON
  WITH THE LOCAL BUILD IS NOT.** `published_items.mjs` and
  `verify_published.mjs` measure the **registry's** artefact — the one a
  consumer installs — and they run on every commit and on every CI run. What
  they do **not** do is compare it with the local build: that comparison
  holds only when the tree **is** the published version, so on every other
  commit the gate step runs the published check in `--registry-only` mode and
  says so in its own output. The full comparison, and the falsifier that
  breaks it, are **release-time** checks: `published_items_falsify.mjs`
  proves that the published check goes red when the local counterexamples
  differ by one byte, and it can only start from a green baseline when the
  tree **is** the published version — so it has no row in the gate table and
  it is not a gate step. The version both checks use is the one the
  **registry** serves, not the one this tree is about to publish: a check
  that ran on every commit and asked the registry for a version that does not
  exist yet would be UNKNOWN on every commit between the bump and the
  release.
* **THE GATE TABLE'S `N passed` CELLS ARE NOW CHECKED IN THE TREE, AGAINST
  THE RUN THE README CITES.** `scripts/qa/gate_parity.mjs` reads the table
  and the citation — `docs/qa/GATE_TABLE_CITATION.json` — and the CI's
  **second job** downloads the log of the run the citation names and compares
  every cell with what that run **measured**. MEASURED against the run of the
  commit that published those cells — `d5d4ff7`, run `49072433321` —
  **24** of the **24** cells the run measured matched the log, **0** drift;
  the CI runs **30** of the **33** cells that publish a number, the other
  **3** are gate-only steps the CI does not run, and **36** of the rows
  publish no number at all. **The log the comparison is made against has to
  be the run of the tree that published the cells**, and that is now a rule
  the tree enforces rather than a habit: the second job verifies that the run
  it downloaded **is** the run of the cited commit, every row of the table
  must name a command the gate or the CI actually runs, and a cell that moved
  since the citation was written reads as **drift**. The citation is **data**
  and the README repeats its numbers, so a reader sees the claim where it is
  made and a machine can compare it.
  **AND THE CITATION IS REFRESHED BY A SECOND COMMIT, AND THAT IS THE RULE
  RATHER THAN AN ACCIDENT.** The cells of a tree are measured by a run **of that
  tree**, and a run cannot exist before the commit that publishes the cells
  does — so the commit that changes the cells is followed by the commit that
  names its run: `gate_parity.mjs --write-citation` writes that citation from
  the measurement it just made, so it is re-derived and not typed. The first
  commit's gate-table job therefore reports the **drift** between the cells it
  publishes and the cells the cited run measured, and the second commit's job
  is green. A red gate-table job on the commit that changed the cells is the
  expected state, and a green one that never mentions the cells is not.
* **The CI's MoonBit is NOT pinned, and cannot be.** The CDN serves only
  `latest` — every versioned path answers **403** — so the CI installs
  whatever is newest (**0.1.20261207** on the last run) and compares it with
  its own policy floor **0.1.20261102**: it **fails** if the installed one is
  *older* and only **warns** if it is *newer*. The local gate is verified
  against **0.1.20261207** (`454d7df`, 2026-12-07), the same version the last
  CI run installed; when the CDN serves a newer `latest`, the two run against
  different toolchains and a difference between them is not automatically a
  defect in this tree.
### The gate, step by step

The gate, and the result it produced for this version:

| Command | Result |
|---|---|
| `moon fmt --check` | exit 0 |
| `moon check --target native` | exit 0, 105 warnings, 0 errors |
| `moon check --target wasm` | exit 0, 105 warnings, 0 errors |
| `moon check --target js` | exit 0, 118 warnings, 0 errors |
| `moon test src/app --target native` | **638 passed, 0 failed** |
| `moon test src/app --target wasm` | **638 passed, 0 failed** |
| `moon test src/app --target js` | **638 passed, 0 failed** |
| `node scripts/qa/coverage_route.mjs` | **2 passed, 0 failed** (no reserved identifier, no stale trace) — and it reads the **whole** tree: the string-stripper it uses understands MoonBit's multi-line string, which has **no terminator**, so nothing after one is invisible to it |
| `node scripts/qa/coverage_route_falsify.mjs` | **11 passed, 0 failed** — the coverage-route check goes red on a reserved identifier planted **after a multi-line literal**, in a file with no literal and before any literal, and names the file; and it stays green on a control (on **copies** of the tree; the tracked sources are never touched) |
| `moon coverage report -f simp_caret` | exit 0 — `simp_caret` is the format that reads the whole tree; the reporter's own default is `bisect` |
| `moon build src/cli --target native` | exit 0 |
| `moon build src/cli --target js` | exit 0 |
| `moon build . --target wasm` | exit 0 |
| `moon build . --target js` | exit 0 |
| `node scripts/verify.mjs` | **87 passed, 0 failed** |
| `node scripts/qa/readme_table.mjs` | **every count in the measured table above matches the tree** (the artefact rows against their summaries, the self-scan row against a live run, the test count against a live run) **and the committed artefact's own totals match the prose that publishes them** **and the per-package measurement table matches the artefact the measurement driver wrote — in the table, in the prose that repeats it, and in `docs/design.md` §7.2** |
| `node scripts/qa/exact_counts.mjs` | **every check agrees** — the drift detector compares a published count with a measured count by **exact equality** and never by order: a threshold is the one shape that can pass vacuously, and the check reads the source with comments and strings stripped, so a comparison only *mentioned* in prose is not a comparison |
| `node scripts/qa/exact_counts_falsify.mjs` | **every check agrees** — the exact-counts check goes red when the drift detector's count comparison is weakened to an ordering one, and it stays green when the comparison is only mentioned in a comment or in a message (on a **copy** of the detector; the tracked source is never touched) |
| `node scripts/qa/release_interface.mjs` | **every check agrees** — the published `.mbti` of every released version against that version's release notes, and the version being prepared against the notes it will ship with |
| `node scripts/qa/loop_acceptance.mjs` | **every check pass** — the LOOP's three items (the bounded findings table, D1 + D2, the Phase-1 spike), each checked by running it |
| `node scripts/qa/size_taint.mjs` | **every check agrees** — the analyser over nine shapes: a container's SIZE taint is not its CONTENTS' taint, in both directions, and the twenty doubleML claims the repair removed stay removed |
| `node scripts/qa/plus_size.mjs` | **every check agrees** — the analyser over seven shapes: the size of a `+`-built array is the SUM of the two counts and names only the sources that decide the COUNT, and the claims the repair removed stay removed |
| `node scripts/qa/gate_verdicts.mjs` | **every check agrees** — a FAIL, an UNKNOWN and a PASS are three different things, the shipped checks exit 2 when they cannot decide, the runner resolves its own default list on the platform it runs on, and the failure summary carries **the reason** a step printed under its verdict and **the way out** it offered with it |
| `node scripts/qa/finding_verdicts.mjs` | **every check agrees** — a claim the analyser could not decide is reported as UNDECIDED, with the reason, and the policy decides what an undecided claim means |
| `node scripts/qa/metamorphic.mjs` | **every check agrees** — the findings do not depend on the source's spelling: the same program with other identifiers, with its functions in another order, or with `a + b` written as `b + a`, makes the same claims |
| `node scripts/qa/cfg_signatures.mjs` | **every check agrees** — a signature does not depend on the target: every definition of one name in a compilation unit takes the same number of parameters |
| `node scripts/qa/cfg_signatures_falsify.mjs` | **every check agrees** — the signature check goes red when the invariant is broken, and it names the function that broke it (on a **copy** of the tree; the source is not touched) |
| `node scripts/qa/peer_scan.mjs` | **every check agrees** — the peer analyzer reports **no actionable finding in this project's own source**; the fixture corpus is deliberately vulnerable, so it is excluded, and the exclusion is printed. The verdict has a **coverage** as well as a count: the peer must withhold **no** finding, and the files it did not fully parse must be exactly the ones in `docs/qa/PEER_PARSE_GAPS.json` — **93 of 95** files fully understood, the **2** gaps in the ledger. **It is a gate step now**, so a local run and CI measure the same thing — and it is re-measured against the LIVE peer: `0.7.3` reads `src/app/ipc.mbt` whole, so that file left the ledger on 2026-12-15 |
| `node scripts/qa/peer_scan_falsify.mjs` | **every check agrees** — the peer-scan check goes red when a gap is not recorded, when a gap that does not exist is recorded, when a construct's error kind is not the peer's own, and when the peer's report says it withheld a finding; and it stays green on a rewording it must not notice (on **copies** of the ledger and of the peer's captured report; the tracked files are never touched) |
| `node scripts/qa/version_pin.mjs` | **every check agrees** — the version `@latest` resolves to: the analyser analyses the **registry's latest**, not the oldest version the fetch left behind. The candidate list is given a **decoy** — a version directory one day older, in a scratch probe of its own — so the answer is a choice and not the only possibility, and the tree that was read is checked by its file count. MEASURED: with the fix reverted the check went **red** and named the decoy it had analysed (`files=1`); with the fix it analyses the registry's version (`files=1,542`) |
| `node scripts/qa/version_pin_falsify.mjs` | **5 passed, 0 failed** — the version-pin check goes red on a candidate **newer** than the registry's latest, and reaches **no verdict** (exit 2) on a registry version that cannot be fetched; and it stays green on the ordinary run |
| `node scripts/qa/default_output.mjs` | **7 passed, 0 failed** — the default output directory: a run with no `--out` writes into `_build/qa/lunaflow` and into **nothing** else, and the **committed corpus is byte-identical** afterwards — the same files, the same sizes, the same SHA-256. The default is **read out of the tool's own source**, not carried by the check, and the expected directory is only ever cleared when it is **inside the build tree** — the corpus is never cleared. MEASURED: with the old default the same check wrote 13 files into `reports/` and went **red** |
| `node scripts/qa/default_output_falsify.mjs` | **13 passed, 0 failed** — the default-output check goes red when it is pointed at the **old** default (`reports`), when it is handed a **source** that declares the old default, and when it runs against a replica whose corpus is at stake — and in every one of those cases **the corpus survives**. Every case runs against a **replica**, so the real corpus is never the thing at risk |
| `node scripts/qa/ecosystem_regression.mjs` | **every target agrees with the baseline** — the three most-**downloaded** modules in the ecosystem, chosen by the registry's own ranking: `GET /api/v0/modules?popular=N` carries a `trends` field, which is downloads in the last 7 days, and the three highest measured 2026-12-02 were `moonbitlang/x` (**32,435**), `moonbitlang/async` (**28,985**) and `moonbitlang/lexer` (**10,706**). The set is FIXED and the versions are PINNED in `docs/qa/ecosystem/baseline.json` — a ranking that moved with the check would compare this week's code with last week's baseline. Each target is fetched at its pinned version and analysed with this tree, and every counter of the run, the number of findings, the number per family, the number per file and the SHA-256 of the findings sidecar have to match the baseline. A target the registry cannot serve is **UNKNOWN** (exit 2), not a failure; a target the analyser **crashes** on is a failure (exit 1) |
| `node scripts/qa/ecosystem_regression_falsify.mjs` | **every check agrees** — the regression check goes red on a drifted counter, a drifted family count, a drifted per-file count and a drifted sidecar hash, and it says an **unobtainable** target is UNKNOWN rather than a failure while an analyser that **crashes** is a failure; and it stays green against the committed baseline, which it never writes to (on **copies**; the tracked baseline is never touched) |
| `node scripts/qa/qoder_report_check.mjs` | **52 passed, 0 failed** — the qoder round's report against its measurement: every number `docs/qa/QODER_REPORT.md` publishes has to be the number that was measured, and every row the measurement has has to be a row the report publishes — a number with no measurement behind it is as bad as a measurement with no number. It needs nothing but the two tracked files, so it runs in CI and in the local gate alike |
| `node scripts/qa/qoder_report_falsify.mjs` | **9 passed, 0 failed** — the report check goes red on a changed number, a dropped measurement row, a published row with no measurement and a dropped cell, and it names the right thing; an unmodified copy stays green |
| `node scripts/qa/tree_intact.mjs` | **4 passed, 0 failed** — the tree is still the tree: every tracked file is still on disk, the committed corpus is byte-identical to the index, and no stray file was left under the corpus. Git's own three answers, and the step is **last** on purpose — a step that runs early cannot see what a later step did |
| `node scripts/qa/tree_intact_falsify.mjs` | **8 passed, 0 failed** — the tree-intact check goes red on a tracked file **deleted**, on a corpus file **overwritten**, and on a **stray** file left under the corpus, and it says the right reason each time. Every case runs against a git repository of its own |
| `node scripts/qa/workbuddy_corpus_check.mjs` | **121 passed, 0 failed** — the corpus the round measured, **after** the round: the document that publishes what the corpus holds now against the measurement the committed driver wrote over it, in both directions, and the list of the claims that changed against the measurement's own list; the **open item** is **re-derived** from the committed evidence rather than transcribed, and the same numbers are required in the document's table, in the document's prose and in the README's prose; the **repair** is held to its own rule — **not one** of the claims it took back was one whose **index may be negative**, re-derived from the committed evidence — and every INDEX-OOB claim the **arrived** projects made is required to be **either** one the repair took back **or** one whose index may be negative, so the two lists the record measured apart cannot drift apart; the **adjudication** of the arrived claims is committed as **data** and re-**counted** against the claims the sweep made, so "fourteen of the thirty-three are false positives" is a number somebody checked and not a number somebody typed; the **census** is required to be **dated** and to carry a **fingerprint** that is **re-derived** from the committed table, so a snapshot that moved is a snapshot somebody can see moved, and every **bucket** is required to carry **the rule that produced it**, so a count can be read without opening the check; and the **probe** sources are written out and analysed **again**, so the record says what the analyser does today and not only what it did on the day it was written — by **count, rule and line**, because a verdict that moves without changing the count is a verdict that changed |
| `node scripts/qa/workbuddy_corpus_falsify.mjs` | **55 passed, 0 failed** — the corpus check goes red on a published number that was changed, on a row the document publishes and the measurement does not have, on a row the measurement has and the document does not, on a claim dropped from the list, on a claim the list does not have, on a probe's recorded count that no longer matches, on a **committed evidence** that no longer re-derives the open item, on a **prose** number the measurement does not have in the document or in the README, on a probe's recorded **line** — the one a count-only comparison cannot see — and on an **arrived** claim that is neither one the repair took back nor one whose index may be negative — and on a census whose **fingerprint** was changed, on a census **row** that no longer hashes to it, on a census that lost its **date**, on a **bucket count** the committed evidence does not yield, on a **bucket that lost its rule**, on the **second shape's** probe count, and on its **control** silenced in the record — and on a **verdict** dropped, on a **verdict's count** changed, on a **judgement without a reason**, and on a **verdict for a claim the sweep never made** — and on a taken-back claim given a **negative index**, on a changed **bucket breakdown**, on a changed **repair count**, and on the document's and the README's prose losing **where the repair's claims sat** — and every "the name is named" test looks for a **FAIL** line, because a break that goes red for another reason is not a proof that this one can fail — and it stays green on a control (on **copies**; the tracked files are never touched) |
| `powershell -NoProfile -ExecutionPolicy Bypass -File scripts\qa\gate.ps1` | **81 passed, 0 failed, 0 unknown** — the local gate, all of it: **81** steps on this release, and the last two are the tree checks. The runner reads the three verdicts apart — **0** is a pass, **1** is a failure, **2** is "could not be verified" — and an unexpected exit code is a failure, because the gate fails closed |
| `node scripts/qa/gate_parity.mjs` | **every check agrees** — every check CI runs is also a step of the local gate (the one-way invariant that a CI-only check broke once: a local 55/55 sat beside a red CI for five commits). The comparison is per SCRIPT, not per argument string, because CI runs `readme_table.mjs --no-selfscan` and `moon test --enable-coverage` where the gate runs the stricter full forms — those are reported as argument differences, not drift. The harmless direction (a gate check CI does not run) is **noted**, not failed. **AND THE TABLE'S OWN CELLS ARE CHECKED AGAINST THE RUN THE CITATION NAMES**: every row must name a command something runs, the citation is **data**, and with a log in hand every cell that publishes a number is compared with what the run **measured**. `--write-citation` rewrites that citation from the measurement just made, and it **refuses** without a log: a comparison that was not made cannot be recorded. Proved to go red on **copies**: a local step removed is reported, a CI check that vanished stops being reported, the unmodified pair gives the same answer, a table row that names no step is reported, a citation that miscounts the table is reported, and a log that measures a different number makes the cell comparison red while the same log with the published numbers stays green |
| `node scripts/qa/selfscan_register.mjs` | **every check agrees** — the register of the analyser's claims about its own source against a live self-scan: every claim is registered with the count that was measured, every registered claim is still made, the headline is the measured count, the rows add up to it, every family it names is a family the analyser has, every site it names is still in the source, and every claim an execution produced is either reproduced by an input or **listed in the report as one no input reproduced** |
| `node scripts/qa/selfscan_register_falsify.mjs` | **every check agrees** — the register check goes red on a dropped claim, a count that was not measured, a stale headline, a claim that is not made and a family that does not exist, and it stays green on a rewording it must not notice (on a **copy** of the register; the tracked source is never touched) |
| `node scripts/qa/loop_taint_falsify.mjs` | **6 passed, 0 failed** — the falsifier of this release's loop-taint repair: it copies the tree into a scratch directory **outside** the repository, puts the old behaviour back in the **copy**, and requires the pin that polices it to go **red** — the blanket loop rule returning (2 pins), an array's length inheriting its contents' taint again (1), the FFI check comparing names again (2, while the pin that must stay green stays green) — with a **control**: the unmodified copy must be green, or "the pin went red" would say nothing. It runs on a copy because a gate step that cannot run while the tree is dirty is not a gate step |
| `node scripts/qa/byte_literal.mjs` | **18 passed, 0 failed** — the byte literal and the scope of every finding, on a corpus the check builds itself: a byte literal at the end of a line, a byte literal inside a call, an index on a later line, and a **vendored copy** of the module under `.ref/`. Every index finding is filed on a line that HAS an index on it, the report's rows are the sidecar's rows, no table shows the same row twice, every table row has the shape of its header, the evidence names the source's index expression and says the value is the analyser's, and every finding says which side of the tree it is on — the report's scope section, the summary's two counts and the sidecar's per-row scope all agree |
| `node scripts/qa/byte_literal_falsify.mjs` | **13 passed, 0 failed** — the falsifier of the byte-literal repair: it copies the tree into a scratch directory **outside** the repository, puts the old behaviour back in the **copy**, and requires the pin that polices it to go **red** — the byte-literal branch gone (3 pins), the literal reader the old one (9 pins), the evidence the old one (1 pin), the vendored tree unrecognised (2 pins) — with a **control**, and with the **historical file** taken from git: the lexer as it was before the repair must make **exactly** the same pins red as the two minimal mutations together, or the minimal mutations are not the old behaviour. **AND THAT SAME HISTORICAL FILE PREDATES THE LATER TWO-MARKER REPAIR**, so it is the one mutation that can speak for those pins: the three `$|` pins must go **red**, and the `#|` pin must stay **green** — raw chunks were already right, and a pin that cannot go red under the mutation meant to break it is what this file exists to expose. The mutations are **marked, not quoted**: a mutation that quotes the text it replaces stops matching the day `moon fmt` re-lays the source out, and a mutation that silently does nothing is worse than one that fails |
| `node scripts/qa/l1_coverage.mjs` | **every check agrees** — the default scan's coverage rule, measured: the default scan is truncated by no bound at all, the step budget stops it when it is made small, the count cap stops it when it is made small, the budget the run used is the one the source declares, and the report's coverage rows agree with the metrics that state them |
| `node scripts/qa/l1_coverage_falsify.mjs` | **every check agrees** — the coverage check goes red when the metrics and the report disagree about how many functions were entered, when a truncation the report does not state is in the metrics, and when the report states the old count cap; and it stays green on a change that says nothing about the coverage (on **copies** of the artefacts; the tracked files are never touched) |
| `node scripts/qa/package_envelope.mjs` | **6 passed, 0 failed** — the package the registry can read: the tree's own file set (**git's** ignore rules, not a re-implementation of them) is measured against the envelope the registry has already accepted, read from `docs/qa/PUBLISH_ENVELOPE.json`, and it says in both directions whether the corpus is packed (it must **not** be — neither the raw traces nor the reports, the sidecars and the summaries) and tracked (it must be); when one of them is not tracked it says WHICH ignore rule matched it and prints the command that stages it, because the rule that keeps the corpus out of the package is the same rule that makes a plain `git add` refuse it |
| `node scripts/qa/package_envelope_falsify.mjs` | **25 passed, 0 failed** — the envelope check goes red on a package that carries more unpacked bytes than the registry has accepted, on one that carries a single file bigger than the registry has accepted, on a report that IS packed, on a report that is not tracked, and on a trace that is packed or untracked; it goes red on a package with no trace at all, so it cannot pass vacuously; the failure it reports NAMES the way out — which ignore rule matched the trace, and the command that stages it — and it says `git add` alone when no rule matches, so the advice is never the wrong one; that command is then taken from the check's OWN output and run against a replica of this tree, so the advice is **proved to work**, not merely printed; and it stays green on a control (on **copies**; the tracked files are never touched) |
| `node scripts/qa/per_package.mjs` | **21 passed, 0 failed** — the per-package mode: every package the report names is a directory that holds a `moon.pkg`, the per-package traces hold every event exactly once and every event belongs to its own package, the report's package table adds up to the module, the report states the rule it followed, the two modes agree when no budget was reached, and with the **same one-step budget** the module-wide scan enters **1** function while the per-package scan enters one in **every** package — and, since the mode is the DEFAULT, that the **default** scan writes one trace per package, states the per-package rule and is identical to the explicit `--per-package` scan, while `--module-wide` writes one trace and no package table |
| `node scripts/qa/per_package_falsify.mjs` | **12 passed, 0 failed** — the per-package check goes red when an event lands in the wrong package's trace, when a trace loses an event, when the report's package table does not add up, when the report states the module-wide rule, and when the **default** scan's metrics carry no packages line at all; and it stays green on a control (on **copies**; the tracked files are never touched) |
| `node scripts/qa/published_items.mjs --registry-only` | **16 passed, 0 failed** — the **published** artefact over the fixture corpus: the bounded tables, the lossless sidecar, D1, D2, and the counterexample section — its table and its sidecar agree — and each count table's two scopes add up to its total. The **local** build is NOT compared with it: the published version is not this tree on any commit but a release one, and comparing an older published analyser with this tree would report a version difference as if it were a defect. The version is the one the **registry** serves, not the one this tree is about to publish |
| `node scripts/qa/gherkin.mjs` | **7 passed, 0 failed** — the acceptance scenarios, and a tree where the CLI binary was never built is **UNKNOWN** (exit 2) rather than a failure: a check that cannot RUN says nothing about the tree, and reporting it as a failure accuses the tree of being broken |
| `node scripts/qa/e2e.mjs` | **70 passed, 0 failed** — the fixture, the two validation modules and the full doubleML run, with the trace **found** in the output directory and **summed** over the packages, and the output directory emptied before the run so no earlier run's file can be read |
| `node scripts/qa/fuzz.mjs` | **110 passed, 0 failed** |
| `node scripts/qa/path_traversal.mjs` | **7 passed, 0 failed** |
| `node scripts/qa/deep_nesting_probe.mjs` | **2 passed, 0 failed** |
| `node scripts/qa/vendor_isolation.mjs` | **13 passed, 0 failed** |
| `node scripts/qa/cli_resolver.mjs` | **6 passed, 0 failed** — the built CLI has to be found under either name the toolchain produces, and a harness that needs it must **stop with exit 2** and name the cause when it is not there: a missing binary says nothing about the tree, so it is UNKNOWN, never a failure that accuses the tree of being broken |
| `node scripts/qa/root_package.mjs` | **152 passed, 0 failed** |
| `node scripts/qa/dimension_matrix.mjs` | **every check agrees** — the rule × dimension matrix counts the findings the tables show: every row adds up to its own total, every column to its own, and every cell is the count of the findings of that family that that method found — over the three committed artefacts and over a live run |
| `node scripts/qa/counterexamples.mjs` | **every check agrees** — the counterexamples say what the report says: the table and the `_counterexamples.jsonl` sidecar agree row by row, every counterexample names a finding the report SHOWS, every argument IS the candidate its index points at, and the prose counts are the counts the sidecars imply — over the fixture and over a live self-scan of this tree |
| `node scripts/qa/counterexamples_falsify.mjs` | **every check agrees** — the counterexample check goes red when an argument is not its candidate, when a counterexample names a finding the report does not show, when a row disagrees with the sidecar and when a prose count is unsupported (on **copies** of the artefacts; the tracked files are never touched), and it stays green on a rewording it must not notice |
| `node scripts/qa/host_requirements.mjs` | **100 imports, 97/97 covered** (+3 WASI imports served by the host runtime) |
| `node scripts/qa/core_compat.mjs` | **15 library + 1 test-only declaration(s) identical in every core compared** |
| `node scripts/qa/verify_published.mjs` | **4 passed, 0 failed** — the published module from a **clean consumer**: `moon add` fetches the registry's current version, the consumer's build resolves the coordinate, and the consumer calls the published library API. A `moon add` that cannot fetch the module is an **UNKNOWN** (exit 2), not a failure that accuses the published module of being broken; a `moon run` that fails **is** a failure — the module was fetched and a consumer could not build it |
`moon 0.1.20261207` (454d7df, 2026-12-07), native backend, Windows 11, warm `.repos` cache.

**The gate has THREE verdicts, not two.** A check can end in three ways, and
the difference between them is the difference between *"the tree is broken"*
and *"nobody knows"*. Exit **0** is a pass; exit **1** is a **FAIL** — the
check ran, and a claim did not agree; exit **2** is an **UNKNOWN** — the check
could not produce a verdict at all, because the registry was unreachable, the
analyser wrote no findings, or there was nothing to compare. The harnesses
under `scripts/qa/` already used exit 2 for that, and for that alone; the gate
did not read it, so *"I could not verify"* was printed as `FAIL(2)` and
weighed the same as a real defect. It does now, and the gate's own exit code
says which of the two bad things happened: **1** for a FAIL, **2** for an
UNKNOWN with no FAIL. An UNKNOWN still blocks — a release whose interface
check could not run is not a release — but it is reported as **unverified**
rather than as a broken tree, so it is re-run rather than fixed.
`node scripts/qa/gate_verdicts.mjs` checks all of that, and the runner itself
is tracked at `scripts/qa/gate.ps1` with its step list at
`scripts/qa/gate-steps.json`, so the gate is reviewable instead of living in a
scratch directory. The runner also resolves **its own** default list when it is
called without an argument, and that path has to resolve on the platform the
runner runs on — a Windows separator is not a separator on Linux — so the check
asks the runner for its list (`gate.ps1 -ListOnly`) and compares it with the
shipped one.

**The ANALYSER has three verdicts too, and they are the same three.** A finding
is a CLAIM, and a claim can end in three ways: the analyser decided it, the
analyser decided it is false, or the analyser **could not decide it at all**.
Before this, the third one had nowhere to go: the claim was simply absent, and
an absent claim is indistinguishable from a claim that was decided and found
clean — which is exactly the price Phase 3 paid, where fourteen true claims
vanished and the report could not say *why*. A finding now carries a **verdict**
(`certain` or `unknown`), the findings table has a **Verdict column**, the
sidecar carries it per finding, and the report has a section — **5.10 Claims
that could not be decided** — that lists them with the reason instead of
leaving the reader to infer them from a row that is not there.

**And the report now says WHO found what, not only what was found — 5.11, the
rule × dimension matrix.** Every other table answers "what was found"; this one
crosses the families against the analysis method that produced them, so a reader
can tell a claim resting on **one** kind of evidence from a claim resting on
**two** without reading the Method column of every row. It carries row totals
(the family counts) and column totals (the method counts), so it adds up in
public; a cell with no findings reads `·`, so a lens that did not fire is visible
rather than blank; and it **names** the families more than one method found,
because that is the fact a reader deciding what to act on actually needs.

MEASURED on this tree: 30 families over 8 methods, and **three** of them —
`TAINT-INDEX`, `TAINT-ALLOC` and `INFINITE-LOOP` — are corroborated by two
lenses (`dynamic+symbolic` and `L2-abstract`). The other 27 rest on a single
kind of evidence. That is a fact
about coverage that no per-family count can express, and it is the difference
between a report that lists findings and a report that tells you how much to
trust each one.

**AND THE REPAIR MOVED THIS MATRIX, IN BOTH DIRECTIONS.** The dynamic layer's
blanket loop rule was one of the two lenses that put `TAINT-INDEX` on this
tree, and it was also what put `TAINT-INDEX-RANGE` there at all. MEASURED on
the live self-scan: `TAINT-INDEX` **29 → 20**, `TAINT-INDEX-RANGE` **22 → 2**,
and the grand total **121 → 92**. `INDEX-OOB` did not move (**24 → 24**),
`TAINT-ALLOC` did not move (**4 → 4**), and every other family is unchanged.

**AND ONE FAMILY APPEARED AND THEN DISAPPEARED AGAIN, WHICH IS THE MORE
INTERESTING HALF OF THE STORY.** The FFI repair introduced a `match` in
`src/app/ffi.mbt`, and the analyser reads a match **statement** as a statement
it does not model — so the flag the new code sets inside that `match` was
invisible to the abstract layer, which read the guard below it as always true
and reported the branch as **unreachable**. That claim was FALSE: the branch
is reached whenever the analyser cannot name an object's length. The code was
rewritten so the flag is set by an `if`, the abstract layer can see it, and
the `UNREACHABLE` row is gone — the family count went **30 → 31 → 30**. The
matrix is a rendering of the findings, so a repair that changes the findings
changes the matrix; the table above is regenerated with the report, not kept
beside it.

**The matrix is pinned by eight tests, and those tests are pinned by a
falsifier.** The tests run in `moon test src/app` on all three targets, so a
regression that drops the totals, the `·`, or the corroboration sentence fails
the gate. One of them pins the thing the section is *for*: the matrix and the
findings table are rendered from the **same** findings, and the test asserts
that the matrix's counts are the counts of the rows a reader can see — because
a matrix wired to the wrong set of findings would still add up, and would still
look like a matrix.

**And the matrix is checked against the REPORT, not only against itself.**
`scripts/qa/dimension_matrix.mjs` is a **gate step**: it reads the report, and
it checks that every row adds up to its own total, every column to its own,
every cell is the count of the findings of that family that that method found,
and the grand total is the number of findings the tables were given — including
the rows a truncated table left out, which the report states. It runs over the
three **committed artefacts** (the published reports, where a wrong matrix is
wrong in public) and over a **live run** of the analyser, which is what proves
the wiring on the tree as it stands now. MEASURED: **56 of 56 checks pass**, and
the live self-scan's matrix agrees with its own tables cell for cell — 30
families over 8 methods, 92 findings, no truncation.

`scripts/qa/matrix_falsify.mjs` is the proof that these checks can fail: **a
manual, local tool**, because it mutates the real source, and it is deliberately
not a gate step — the same arrangement `plus_size_falsify.mjs` and
`size_taint_falsify.mjs` use, for the same reason. It breaks the matrix **five**
ways, one at a time, and asserts that the check **about that defect** goes red.
MEASURED: **13 of 13 checks pass**, and it found a real defect in its first run —
the test that was supposed to pin the corroboration sentence asserted only that
the family name appeared *somewhere* in the output, and `TAINT-INDEX` also
appears as a row label, so it passed with the sentence's list emptied. The test
asserts the sentence now, and the falsifier's F3 case is what caught it.

The last two falsification cases are the ones the **unit tests cannot catch**,
and that is why the gate step exists: the tests call `rule_dimension_matrix`
directly, so a matrix wired to the wrong sink — or not rendered at all — still
passes every one of them. The falsifier mutates the wiring, asserts that the
**unit tests stayed green** and that the **report-level check went red**, and
that is the proof that the two kinds of check are not the same check twice.

**AND THE REPORT NOW SAYS WHAT TO FEED IT — 5.12, the counterexamples.** Every
other table answers *"what was found"*; this one answers *"what makes it
happen again"*. For each finding an **execution** produced, it re-runs that
finding on its own input and reports the smallest input that reproduces it.
On the fixture: `lookup(values = [], index = 0)` reproduces the out-of-bounds
read, and `copy_prefix(buffer = [], len = 1)` reproduces the tainted index.

The word **smallest** is bounded, and the section says so in the same breath:
the input is minimal over the **analyser's own candidate set**, in the order
the analyser lists those candidates in — the candidate product, with the last
parameter varying fastest. It is not a globally minimal program, and it is not
a minimal source. The reproduction is checked against the finding's **site**
(its family, its place, its function) and not against its message or its
evidence, because the evidence carries the observed value and the observed
value is exactly what the smaller input changes.

**WHAT HAS NO COUNTEREXAMPLE IS COUNTED APART, AND THE COUNT IS NOT A
SUBSTITUTE FOR THE LIST.** The L2 families are may-claims over the whole input
set and the CFG families are claims about the program's shape: neither has an
input to minimise, and §5.12 says how many findings were in that class —
**68** on this tree. The findings an execution produced and **no** input
reproduced are **listed**, with their message, and on this tree there are
**4** — and the most honest answer the feature can give is one of them:
`BUDGET-EXCEEDED` is a claim about the analyser's own step budget, and no
input reproduces a budget.

MEASURED on this tree: **23** findings an execution produced, **19** of them
minimised into a counterexample, **4** without one, **68** findings that are
not claims about an input, **0** left out by the limit, and **76** inputs
tried in total. The minimisation is opt-in (`--counterexamples`), because it
re-runs the analyser, and it is bounded — a limit on the findings and a budget
on the inputs tried — and the report says when a bound stopped it.

**The MINIMALITY is pinned by a unit test, and the pin has teeth.** The test
module guards its index, so the **first** input of the product does not reach
the read, and the test asserts that every input **before** the counterexample's
fails to reproduce the finding. A minimiser that returned the first input it
found would pass a test that only checked "something came back", and fail this
one. `scripts/qa/minimize_falsify.mjs` is the proof that the pin can fail: a
**manual, local** tool, because it mutates the real source, and it is
deliberately not a gate step — the arrangement `matrix_falsify.mjs` already
uses. It breaks the minimiser **three** ways (the walk stops at the first
input; the walk takes the last reproducing input; the counterexample
under-reports the inputs it tried) and asserts that the test **about the
minimality** goes red. It also MEASURES the division of labour: the
report-level check is **blind** to the second and third of those, because a
non-minimal counterexample produces artefacts that are internally consistent —
so the minimality is pinned by the unit test and by nothing else, and the
falsifier says so with a measurement instead of an assertion.

**And the artefacts are checked against the REPORT, not only against
itself.** `scripts/qa/counterexamples.mjs` is a **gate step**: it reads the
report and the `_counterexamples.jsonl` sidecar and checks that the table and
the sidecar agree row by row, that every counterexample names a finding the
report **shows**, that every argument **is** the candidate its index points at,
and that the counts in the section's prose are the counts the sidecars imply.
It runs over the **fixture** and over a **live self-scan** of this tree — the
self-scan is there because the fixture has no finding that no input
reproduces, and a check that never sees one is a check that never fires.
`scripts/qa/counterexamples_falsify.mjs` is its proof: it mutates **copies**
of the artefacts (an argument that is not its candidate, a counterexample that
names a finding the report does not show, a row that disagrees with the
sidecar, a prose count the sidecar does not support, a without-count the
without-list does not support) and asserts that the check goes red on each —
plus a **control**, a rewording the check must NOT notice, so a checker that
failed on every possible edit cannot pass for a checker that works.

**What an undecided claim MEANS is a policy, and the policy is fail-closed.**
An undecided claim about a **safety** property is an **error**: the module's
safety is then not established, and *"we could not decide"* is not *"it is
fine"*. An undecided claim about anything else is a **warning** — worth
knowing, and not by itself a safety claim. An undecided claim is never merely
informational: `info` is how this project renders the families that never fire,
and a claim that could not be decided is not a claim that never applies. The
policy lives in one table, `src/app/policy.mbt`, because adding a family should
be a decision somebody has to make.

The producer today is the analyser's own **step budget**: a loop that runs past
it means the rest of the function was never analysed, so nothing about it was
decided — and that is now said in words rather than implied by silence.
`node scripts/qa/finding_verdicts.mjs` drives the analyser into that state and
checks all of it: the vocabulary, the producer, the policy, the column, and the
count.

**THE METAMORPHIC GATE: the findings must not depend on how the source is
written down.** A check that runs the analyser once measures ONE shape of the
input. `node scripts/qa/metamorphic.mjs` runs it over the same program written
several ways and compares the claims:

- **RENAME** — the same program with different identifiers makes the same
  claims. An analyser whose claims depend on the *name* of a local is not
  analysing the program.
- **REORDER** — the same program with its functions in another order makes the
  same claims. A finding that depends on how many functions happen to precede
  it is a finding about the file order, and the report already says the CFG
  pass takes the FIRST functions in file order.
- **SWAP** — `a + b` and `b + a` make the same claims. The count of a
  `+`-built array is the sum of the two counts, and a sum does not remember
  which side was first.

And two more, because a metamorphic gate that cannot fail is decoration: the
comparison must be able to **tell two programs apart** (a program whose claims
really are different gets a different signature), and the same program analysed
**twice** must give the same findings **in the same order** — a hash-order
artefact would show up there and nowhere else.

**The gate is run against the NEWEST toolchain too**, because the CI runner installs
that one — the 0.1.23 release failed on the runner for exactly this reason. On
`moon 0.1.20261119` (738607b, 2026-11-19; core 0.10.22+124d61d05), installed into a
scratch home next to the verified one: `moon check` gave **82 / 82 / 107 warnings,
0 errors** on native / wasm / js, `moon test src/app` gave **296 passed, 0 failed**
on each of the three, `moon build src/cli --target native`, `moon build src/cli
--target js`, `moon build . --target wasm` and `moon build . --target js` were exit
0, and `moon fmt --check` was exit 0. **Those are the counts of the tree of that
day** — a snapshot of one run on two toolchains, like the Phase-3 table in
`docs/qa/` — and the live ones are in the gate table above. **`deprecated` is 0 on
both toolchains** —
which is the point of migrating the 87 deprecated APIs: the fix holds on the
toolchain the runner will actually take. The warning counts are **not** identical
any more — **82 / 82 / 107** against the verified toolchain's **80 / 80 / 105**,
on that day's tree —
and the difference is **exactly two warnings per target, all of them the same
code**: `[0029] unused_package`, *"Unused package 'moonbitlang/core/async'"* (and
on js, of `…/async/fs` and `…/async/process`), at `moon.pkg:32` and
`src/cli/moon.pkg:13`. The newer core resolves the import where the older one did
not, so an import the project keeps **deliberately** — the runtime comes from the
toolchain — is now **reported** rather than resolved; it is **recorded, not
silenced**. Every other warning code is identical in count on both toolchains, on
all three targets.
The toolchain the CDN serves as `latest` **has been rebuilt** repeatedly — it was
`moon 0.1.20261117` when the previous release was verified, and this release was
verified on `moon 0.1.20261126` — but the runner takes whatever `latest` is on
the day it runs, so this row is a measurement of a moving target and is kept
honest by re-running it against the newest one before every release.
**AND THE NUMBERS DID NOT MOVE WITH THE TOOLCHAIN.** MEASURED on
`moon 0.1.20261126` (ccd306a, 2026-11-26), the toolchain this release was
verified on: `moon check` gave **100 / 100 / 112** warnings and **0** errors on
native / wasm / js — the same three cells the gate table above publishes — and
`moon test src/app` gave **453 passed, 0 failed** on each of the three. The measured
runs committed with the reports — the
**Time** column is the `elapsed_ms` of the committed artefact itself, so every cell is
traceable to a file in `reports/`:

| Module | Files | Statements | L1 events | L2 findings | L3 VCs | Dead | Taint sinks | Time |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| `riantr/moonbit_doubleML@latest` → 0.164.71 | 220 | 30,160 | 516,391 | 3,430 | 0 (no specs) | 0 | 78 | 13.3 s |
| `riantr/moonbit_static_analysis@latest` → 0.6.1 | 270 | 18,354 | 675,959 | 216 | 0 (no specs) | 0 | 143 | 18.7 s |
| `fixtures/vuln_demo` | 1 | 32 | 604 | 16 | 2 / 1 / 3 | 3 | 7 | 23 ms |
| `LunaFlow` itself (`--dir .`) | 102 | 15,895 | 1,153,750 | 167 | 2 / 1 / 3 | 3 | 29 | 2,640 ms |

The last row has no committed artefact — the self-scan is a run over this
tree — so its time is the **minimum of six** runs, which is also how the deltas
below are measured. The wall clock is the **one noisy cell** in that table: the
six runs that produced this row read **2,640 ms** to **3,248 ms** (2,640 /
2,733 / 2,725 / 2,645 / 3,248 / 2,814 ms), while every count — files,
statements, events, L2 findings, VCs, dead, sinks — came back **identical on
every one of them**. The counts are the deterministic measure; the time is an
observation of this machine under its load — the previous published row's six
runs read **2,673 ms** to **2,979 ms** (2,941 / 2,887 / 2,742 / 2,803 / 2,979 /
2,673 ms). This row's six runs include the round that answers the WorkBuddy QA
(round 17): `src/app/qa_round17_wbtest.mbt` is one new file with nine tests, and
the `is_empty()` guard refinement plus the `OpEq` intersection in
`src/app/abs.mbt` are new source — **101 → 102 files**, **15,861 → 15,895**
statements (+34), **1,780 → 1,791** functions (+11), `events` **1,153,462 →
1,153,750** (+288), `steps` **291,180 → 291,227** (+47), `cfg_functions`
**1,151 → 1,153** of 1,153 — while every finding count is unchanged: 167 L2
findings, 358 findings (project 358, test excluded 31), 3 dead, 1 unreachable,
3 infinite-loop, 29 taint sinks and VCs 2 / 1 / 3; severity stays error 179,
warning 175, info 4, and the carried fields read `module_manifests` 1,
`ffi_cross_module_pairs` 0, `findings_analysis_state` 139,
`findings_actionable` 219, `coverage_complete` false. The previous row's six
runs included the round that answers the
LunaPack QA (round 16): `src/app/qa_round16_wbtest.mbt` is one new file, and
the module-boundary, coverage and gate-policy code makes `src/app/model.mbt`,
`src/app/scan.mbt`, `src/app/ffi.mbt`, `src/app/policy.mbt`,
`src/app/report.mbt` and `src/command/command.mbt` bigger — **100 → 101
files**, **15,674 → 15,861** statements (+187), **1,758 → 1,780** functions
(+22), `events` **1,118,212 → 1,153,462** (+35,250), `steps` **287,119 →
291,180** (+4,061), `range_vars 675 → 683` (+8), `cfg_functions` **1,138 →
1,151** of 1,151 — while every finding count is unchanged: 167 L2 findings,
358 findings (project 358, test excluded 31), 3 dead, 1 unreachable, 3
infinite-loop, 29 taint sinks and VCs 2 / 1 / 3; severity stays error 179,
warning 175, info 4, and the new fields read `module_manifests` 1,
`ffi_cross_module_pairs` 0, `findings_analysis_state` 139,
`findings_actionable` 219, `coverage_complete` false. The previous row's six
runs included the round that answers the tesseract and moonbit_openssl QA
(round 15): `src/app/digest.mbt` and `src/app/qa_round15_wbtest.mbt` are two
new files, and the range, modality, precondition and budget fields make
`src/command/command.mbt` and `src/app/report.mbt` bigger — **98 → 100
files**, **15,438 → 15,674** statements (+236), **1,745 → 1,758** functions
(+13), `events` **1,116,381 → 1,118,212** (+1,831), `steps` **286,558 →
287,119** (+561), `range_vars 646 → 675` (+29), `cfg_functions` **1,131 →
1,138** of 1,138 — while every finding count is unchanged: 167 L2 findings,
358 findings (project 358, test excluded 29), 3 dead, 1 unreachable, 3
infinite-loop, 29 taint sinks and VCs 2 / 1 / 3; the twenty provenance-only
rows move the severity split **error 199 → 179, warning 155 → 175**, info 4.
The row before that's six runs included the round
that answers the moonbit_doWhy QA (round 14):
`src/app/qa_round14_wbtest.mbt` is one new file with four tests, the new
`finding_clusters` function moves the cluster grouping out of `cluster_table`,
and the new summary and sidecar fields make `src/command/command.mbt` and
`src/app/report.mbt` bigger — **97 → 98 files**, **15,261 → 15,438**
statements (+177), **1,739 → 1,745** functions (+6), `events` **1,115,542 →
1,116,381** (+839), `steps` **286,340 → 286,558** (+218), `range_vars 639 → 646`
(+7), `cfg_functions` **1,129 → 1,131** of 1,131 — while `L2 findings` **181 →
167** (−14) and `findings` **372 → 358** (project 358, test excluded 29) move
with `report.mbt cluster_table` (41 `INDEX-OOB` claims) becoming
`report.mbt finding_clusters` (27 `INDEX-OOB` claims); every other finding count
is unchanged: 3 dead, 1 unreachable, 3 infinite-loop, 29 taint sinks and VCs
2 / 1 / 3. The row before that's six runs included the round that adds the QA
tool's name and version to every output file name (round 13): `tool_version()`
and `tool_tag()` in `src/command/command.mbt` are two new functions —
**15,259 → 15,261** statements (+2), **1,737 → 1,739** functions (+2), `events`
**1,115,536 → 1,115,542** (+6), `steps` **286,337 → 286,340** (+3),
`cfg_functions` **1,127 → 1,129** of 1,129 — while every finding count
is unchanged: 97 files, 181 L2 findings, 372 findings (project 372, test
excluded 29), 3 dead, 1 unreachable, 3 infinite-loop, 29 taint sinks, 639 range
vars and VCs 2 / 1 / 3. The row before that's six runs included the round that
answers the causalnex QA a second time (round 12), which adds
`src/app/qa_round12_wbtest.mbt` (the seven round-12 pins) and turns the CFG
default from the first 600 functions to **1,127 of 1,127**:
**96 → 97 files**, **15,028 → 15,259** statements (+231),
**1,725 → 1,737** functions (+12), `events` **1,115,880 → 1,115,536** (−344),
`steps` **286,300 → 286,337** (+37), `range_vars 637 → 639` (+2), `L2 181 → 181`
(unchanged: the round changes verdicts and emissions, not how many L2 claims
the abstract layer makes on this source), `findings` **398 → 401 across scopes**
(project **369 → 372**, test **29 → 29**; the default report now excludes the
test scope, so it prints **372** and `findings_test_excluded` **29**),
`dead` **0 → 3**, `unreachable` **0 → 1**, `infinite_loop 2 → 3` (all in
`fixtures/vuln_demo/lib.mbt`, now that the whole CFG — 1,127 of 1,127 functions
instead of the first 600 — is modelled) and `taint_sinks` **31 → 29** (S2
retires the observed-in-range `TAINT-INDEX-RANGE` finding, so an observed
in-range read is no longer a sink row). The row before that's six runs included
the round that answers the openssl QA (round 11: **94 → 96 files**,
**14,396 → 15,028** statements, +632; **1,693 → 1,725** functions, +32;
`events 1,137,282 → 1,115,880`; `steps 285,124 → 286,300`; `range_vars 615 → 637`;
`L2 136 → 181`; `findings 333 → 398` = project 369 + test 29). The round before
that answered the causalnex QA the first time (**93 → 94 files**, **13,761 →
14,396** statements; **1,643 → 1,693** functions; `events +125,037`; `steps
+13,648`; `range_vars 591 → 615`; `findings 326 → 333`; `L2 137 → 136`). The
counts that moved are attributed to the round's own source below.

**THE JUMP FROM 1,108 ms IS THE MACHINE, MEASURED PAIRED, NOT THE CHANGE.** The same tree **without** the recursion fix — the fix is one claim and one trace event — read **2,036 ms** to **2,343 ms** over five runs on this machine minutes earlier, and the tree **with** it read **2,092 ms** to **2,168 ms** minutes later, in that session. The two ranges overlap, and the medians — **2,100 ms** without the fix, **2,142 ms** with it — differ by **42 ms**, which is smaller than the **307 ms** spread the same binary showed over its own five runs. One further run, taken **immediately after the rebuild**, read **4,687 ms**: the binary was cold, and it is not in the published set. The change costs one claim and one event, and the wall clock does not see them.

The same holds for the three
committed artefacts: the committed doubleML artefact read **16.0 s**, and the
count it carries is the artefact's own. **The doubleML wall clock moved with
the machine, not with the analyser:** the same corpus read **10.0 s** when
0.1.33 was published and **11.7 s – 12.9 s** over four runs on this machine
today, while every count in the row is unchanged and the artefact's **trace
and findings sidecar are byte-identical**. The measured window ends before
the report is rendered (`src/command/command.mbt`: the clock is read before
`render_report` is called), so a new REPORT SECTION is not inside it.
**272,316** L2 steps are the deterministic measure behind it. Every Time cell in
the table above is the `elapsed_ms` of the artefact it names, so the cell and the
file always agree; what they do **not** promise is comparability across releases,
because the machine and its load are not part of the artefact. MEASURED, on the
same idle machine minutes apart: the doubleML artefact read 13.4 s on one run and
10.0 s on the next with **identical** counts, and the static-analysis one read
5.4 s, then 2.6 s, then 1.6 s — a 3.4× spread with nothing in the report
changed. The time is a machine measurement; the counts are the claim.

**The table above is CHECKED, not remembered.** Every count in it is a
measurement, and a measurement goes stale the moment the tree moves — which it
did, twice, in one session. The D1+D2 commit left the **previous release's**
numbers in the row: the tree at `7e35063` measures **53 files, 6,579 statements
and 59 L2 findings** — measured with the analyser built from that tree — where
the row still read 51 / 6,388 / 46, so the commit's own effect was missing from
the table that reports it. The fourth-defect repair left the **previous
commit's** numbers in it: 6,776 statements where the tree read 6,780, and a test
count of 262 where the tests read 264. Nothing noticed, because every gate step
that touched this README checked its HEADINGS or its version references, and no
step compared its NUMBERS with anything.

`node scripts/qa/readme_table.mjs` closes that. It compares the three
committed-artefact rows against the summaries they came from, the self-scan row
against a **LIVE run** of the analyser over this tree, the two places that
repeat the self-scan numbers against the row, and the gate table's test count
against a **LIVE run** of the tests. The CI runner runs the OFFLINE half
(`--no-selfscan`): it installs the NEWEST toolchain, and a count the newest
parser reads differently from the one that measured these numbers would fail
there for a reason that has nothing to do with this tree. The live measurement
is the LOCAL release-prep check, where the toolchain is the one that produced
the numbers.

**It also measures the committed artefact's OWN totals and compares them with
the prose that publishes them** — the L2 table's total (the marker row), the
sidecar's row count, the size of the family that could not fire, and the share
of the L2 table's findings that sit in test files. Those four numbers
**drifted once already**: Phase 2 regenerated the artefact, and the prose in
"What changed in 0.1.30" kept the **previous** artefact's totals (2,535 and
3,524) while the artefact said 2,515 and 3,504. Nothing caught it, because
the live table was compared with the summaries and the prose that repeats the
artefact's own totals was compared with nothing. It is measured from the
artefact now, and `node scripts/qa/readme_table.mjs --no-selfscan --falsify`
inverts those expectations on purpose and requires every one of them to fail —
so the detector is proved to be able to fail, not merely to be green.

The three committed artefacts are regenerated by this tree's build, with
`--funnel --trials 4` and one slice each (`theta_hat@aggregate_coef_se` for doubleML,
`buf@render_reports` for the static-analysis module, `i@copy_prefix` for the fixture).
`node scripts/verify.mjs` checks all three, and the version in each file name is the
version the registry served when it was generated.

**The L2 column has moved four times, and each move has a cause.** At 0.1.29 it moved
from **187** to **1,282** because the abstract layer's scope stopped being the
dynamic layer's entry-point cap and became the whole module — all **1,411**
functions — and the report says so in §5.2. It moved again, **1,282 → 3,305**,
because five taint rules matched only the `::` spelling of a qualified path and so
could never fire on any input; one of them is the L2's own source of allocation
findings. Repairing them turned dead code into findings, and the finding count
went up because the layer had been silent, not because it got stricter. It moved
once more, **3,305 → 3,321**, because the layer's value domain modelled a boolean
**literal** as a value that can be neither true nor false, and a contradiction
propagates: `if !flag { ... }` was pruned, the loop that grew an array was pruned
with it, and the allocation sites inside were never seen. The repair is one line
— a literal is exact — and the two real sinks it was hiding came back
(`did_aggregation.mbt:229` and `:231` in doubleML).

**And it moved once more, this time DOWN, 3,321 → 3,301.** The value domain let a
container's **size** inherit its **contents'** taint: `Array::make(n, x)` made
the array's elements carry `n`'s taint, and reading an element back produced a
value whose taint was the **count's**, not the element's. The repair puts the
size's taint in the array VALUE and leaves the contents' taint to the contents,
so the size's taint is computed where the size is read. It took **20**
`TAINT-INDEX` claims on doubleML back and added none — and **every one of the
20 was adjudicated against the source**: two were self-refuting (the tainted
parameter fixed only a loop's trip count, so its value could not change the
index), and eighteen were in-bounds but data-dependent, which is a **coverage
cost** and is registered in `docs/qa/IFDS_PHASE2_LEDGER.json` rather than left
silent. `docs/qa/IFDS_PHASE2.md` §9 carries the adjudication.

**The same repair took back some findings, and every one of them was a false
positive.** On doubleML the L2 lost **3** `INDEX-OOB` findings, on the
static-analysis module **1**, and on this tree **11**; each was checked against
the source and each was wrong — an index that the source proves is in range, or
a read that a short-circuiting guard means never happens. On this tree the eight
that were in one function whose accesses are provably in range are gone, and the
layer can now tell that shape from the same code with one of the two pushes
removed. `docs/qa/IFDS_PHASE1.md` §8 carries the measurement.

**The L1 event column moved with it, for the same reason.** The repaired
allocation rule now records an `EvAlloc`, so the trace carries the allocation it
was silently skipping: **237,904 → 243,528** events on doubleML, and the taint
sinks went **118 → 195**. The taint sinks are the L1's own allocation-taint rule,
one of the same five. The **other two artefacts' event counts did not move at
all** — the static-analysis module is still 17,029 and the fixture still 604.

Phase 1 then took **11** of doubleML's findings back — the ones the L2's blanket
taint rule invented — while leaving **2** that name a real source parameter. On
the static-analysis module it took **30** back (**220 → 190**). Every finding it
removed was a claim the layer had already made honestly at the same site: the
`INDEX-OOB` finding was already there.

**The absolute times move with the machine, so the comparison that counts is the
controlled one.** Over the same 220-file module, with the two builds alternating and
the **minimum** of three rounds each: the **0.1.19 native build** and the **0.1.20
native build** measured **6.36 s** and **6.40 s** — the new checks cost **0.6%** where
the local QA harness runs. Over the **published wasm** artifacts — the ones the registry
serves — the same comparison reads **5.11 s** for 0.1.19 and **5.59 s** for 0.1.20, so
the new checks cost **9.5%** there. (0.1.21 is the same program, republished, and reads
the same.) The difference is the artefact: the native build is
a debug build whose time is dominated by the interpreter, and the wasm one is a
release build that pays the new checks in full.

**And 0.1.22's change costs nothing, measured the same way.** The pre-fix native
build and this one, alternating over the same module with the same recipe,
measured:

| Run | pre-fix | this build | delta |
|---|---:|---:|---:|
| `riantr/moonbit_doubleML@latest` | 6.08 s | 6.23 s | **+2.4 %** |
| `riantr/moonbit_static_analysis@latest` | 1.30 s | 1.30 s | **-0.5 %** |
| `fixtures/vuln_demo` | 4 ms | 4 ms | **0 %** |
| `LunaFlow` itself (`--dir .`) | 398 ms | 394 ms | **-1 %** |

The change removes one unused parameter and adds no work, so the deltas are the
machine's noise, not the code's.

**Reproduction status (2026-11-19).** The rows above are the committed
artefacts, pinned to the versions resolved on the day they were generated. They were
**regenerated by this release's build**, and both registry artefacts' **traces are
byte-identical** to the ones they replace, while the L2 column moved — because the
abstract layer's scope is now the whole module instead of the dynamic layer's
entry-point cap. What moved on the registry side is the static-analysis module's own
version, and neither move is a regression:

- the **static-analysis module** is now **0.5.0** — the registry served a newer version
  — and it is a bigger module than the 0.4.46 the previous artefacts were made from
  (199 → 254 files, 12,970 → 17,428 statements);
- **doubleML** moved from 29,853 to **30,258** statements — the **0.1.19 parser fix**:
  a range loop's body used to be left behind, and the statements in it were never
  counted — and from 187 to **1,282** L2 findings, which is the abstract layer's scope
  moving from 150 functions to all **1,411** of them.

The earlier rows said 43,822 statements, 137 dead-code findings and 102 taint sinks for
doubleML, and 14,505 / 48 / 103 for the static-analysis module. The reason is
in the next section — the old numbers counted the shredded fragments of
constructs the parser did not model, and a shredded fragment ate the closing
brace of its function, so whole function bodies were truncated. The committed
numbers are now the honest ones: neither module has an unreachable statement,
and the analyzer says so.

**Reproduction status (2026-11-20).** The artefacts were regenerated on this
tree with the recipe above, and they reproduce **byte-identically** — all three
traces, all three findings sidecars; the reports differ in their wall time and
in the one sentence of §5.2 that names the L2's rules (it now names three of
them, not two).
**The recipe had drifted, and this is where it says so:** the artefacts
committed earlier on the same day were generated with the **default `--trials
8`** instead of the documented `--trials 4`, so they no longer matched the
recipe, the doubleML trace had doubled to 69.6 MB, and the 64 MB ceiling had to
be raised to 96 MB to hold it. The artefacts are back on the documented recipe,
the trace is **37.6 MB** again, and the ceiling is back to **64 MB**. The traces
are **not** byte-identical to the ones the 0.1.29 release committed: the
repaired allocation rule records an `EvAlloc`, so the trace carries the
allocation it was silently skipping.

**Reproduction status (2026-11-22).** The artefacts were regenerated on this
tree with the same recipe (`--funnel --trials 4` and one slice each), and two
things moved.

- **The static-analysis module moved from 0.5.0 to 0.5.3.** The registry served
  a newer version, and the artefact records the version it was generated from,
  so its committed set is now the **0.5.3** one and the acceptance verifier's
  pin follows it. Its counts moved with it: **254 → 262** files, **17,450 →
  17,797** statements, **198 → 195** findings. That is the corpus moving, not
  the analyser: the **doubleML** and **fixture** artefacts are on the same
  corpora as before, and both of their **traces are byte-identical** to the
  ones they replace.
- **The findings tables gained a Verdict column, and the sidecar a `verdict`
  key.** That is the analyser changing: a claim it could not decide is now
  reported as one, so the doubleML artefact's eight exhausted-budget findings
  and the static-analysis module's one are `unknown` rather than `certain`.

LunaFlow's OWN row moves because the analyzer is one of the modules it analyses, and
because the new checks are new source: 0.1.7 moved the statement count, 3,126 →
3,145, when the `#cfg` guards and the stubs behind them became statements, the
0.1.8 release moved it again to 3,150 and the L1 events from 12,560 to 12,552,
because the analyzer now reads its own source through the rewritten argument
parser, and 0.1.10 moved it once more — to 3,687 statements and 12,651 events
— because the family roster and the evolved value analysis are new source, and
because the type-annotation fix in the frontend recovered 58 statements that
the parser had been dropping. The 0.1.11 patch moved it once more, to 3,706
statements and 12,739 events, because the out-of-bounds check moved into the
evolved value engine; the two extra findings are the analyzer reporting its own
new branches as unreachable for the abstract input. The 0.1.12 release moved it
again, to 4,076 statements and 13,295 events, because the memory-layout model
is new source and because the tail-value fix changed what the analyzer
understands. The 0.1.13 release moved it again, to 4,574 statements and 16,634
events, because the foreign-address-space model is new source, because the
fixture that exercises the C boundary is a new file, and because the analyzer
now understands the FFI declarations it used to count as parse issues. The
0.1.14 patch moved it once more, to 4,601 statements and 16,674 events, because
the coordinate fix and its three tests are new source. At that release the
evolved value analysis reported **exactly one** finding on LunaFlow's own
tree, and it was the deliberate overflow in the memory fixture's global
initializer. **That figure is a 0.1.14 figure and it does not hold any more:
the EVA reports 32 findings on this tree, 14 of them in the library's own
source under `src/`.** Eight of the 23 it used to report there were in one
function whose accesses are provably in range — the layer could not relate two
arrays' lengths — and they are gone: the relation is in the value domain now,
and a paired fixture says the layer can tell that shape from the same code with
one of the two pushes removed. The number to read is the one in the table above.

On this tree the row reads **102 files, 15,895 statements, 1,153,750 events, 167 L2
findings, 3 dead and 29 taint sinks**, and it moved for the reasons this
paragraph has been naming all along: the new checks are new source, and the
analyzer is one of the modules it analyses. The **QA round of 2026-12-15, fourth
pass** moved it once more: a `match` in expression position is an `ExprKind::EMatch`
now, so the **239** expression matches in this tree's own source have their
subjects and arms read (the 192 declared gaps are gone, and the `if`-expressions
and nested `match`es inside the arms are counted). And the **QA round of
2026-12-15, fifth pass** moved it once more: `if` in expression position is an
`ExprKind::EIf` now, so the **376** `if-expression` gaps the previous binary
declared on this tree are gone — the same tree reads **412 → 29** unsupported
expressions across the two binaries — and the `EIf` branches are evaluated; the
new test file and the `EIf` walkers are new source (**89 → 90 files**, **12,869
→ 13,115 statements**). On the same tree the new binary reports **321**
findings and **133** L2 where the previous binary reports **300** and **127**,
and the previous binary counted **10** statements more than the new one — all
in `src/app/abs.mbt`, where it read a `=> if … { match … }` arm body out of step — so
the statement column carries both a new source file and that correction. And the
**QA round of 2026-12-15, sixth pass** moved it once more: `catch` / `noraise`
handler blocks are an `ExprKind::ECatch` now, so the **19** `catch handler` gaps
the previous binary declared on this tree are gone — the same tree reads **29 →
10** unsupported expressions across the two binaries — and the handler arms are
evaluated; the new test file is new source (**90 → 91 files**), the previous
binary on the same tree reads **13,581** statements where the new one reads
**13,590** (+9 statement arm bodies now parsed), and the two binaries agree on
**325** findings and **135** L2. And the **QA round of 2026-12-15, seventh pass**
moved it once more: `0UL` is one `UInt64` literal token now and hex `_`
separators stay inside a hex literal, so the new test file is new source
(**91 → 92 files**, **13,590 → 13,647** statements, +57: 54 in the new file and
3 in the edited lexer/parser), the lexer's `take_int_suffix` gains two
`INTEGER-OVERFLOW` claims (**135 → 137** L2, **325 → 327** findings, both in
`src/app/lexer.mbt take_int_suffix`), events **1,002,604 → 1,003,433** (+829),
steps **269,369 → 269,837** (+468), sinks 31 and range_vars 588 unchanged; the
previous binary on this same tree reads the same counts as this binary. And the
**QA round of 2026-12-15, eighth pass** moved it once more: `|>` is a call now
(`left |> f` is `f(left)`, `left |> f(a)` is `f(left, a)`, a line starting with
`|>` continues the expression), so the new test file and the edited parser are
new source (**92 → 93 files**, **13,647 → 13,761** statements, +114: 92 in the
new file and 22 in `parser.mbt`), events **1,003,433 → 1,012,245** (+8,812),
steps **269,837 → 271,476** (+1,639), range_vars **588 → 591** (+3, all in
`parser.mbt`), and the parser's one `BUDGET-EXCEEDED` claim on
`swallow_expr_tail` is gone (**327 → 326** findings, L2 137 unchanged): the new
continuation condition's `||` folds the branch away before the loop can exhaust
its budget, and the previous binary on this same tree reads the same counts as
this binary. And the
**QA round of 2026-12-16, ninth pass** moved it once more: the round answers
the causalnex QA (an unmodelled loop body makes the iteration cap undecided,
the abstract layer's may-claims are `unknown` not `certain`, a product relation
suppresses the loop-bound divisor, call-site premise summaries narrow a
private callee's parameters, an early return on a length alias bounds the
array, test assertion helpers are not findings, §5.12 states its full partition
and reconciliation, the console and summary publish `contracts_found`,
`vcs_status`, `cfg_functions`, the per-family confidence split and the
unsupported coverage counts, `--contracts-template` writes starting contracts,
and §5.10's undecided table is bounded by the same `--max-findings` cap as
every other findings table), so the new test file, the new `relation.mbt`
helpers, the premise pass and the new console/report code are new source
(**93 → 94 files**, **13,761 → 14,396** statements, +635), events **1,012,245
→ 1,137,282** (+125,037: every skipped `for-in` body records one `EvUnsupported`
event now, and the round's source reads and runs the new code), steps
**271,476 → 285,124** (+13,648), range_vars **591 → 615** (+24, the round's
new numeric locals and tests), and findings **326 → 333** (+7: the
`BUDGET-EXCEEDED` claims of the new `cfg.mbt` and `value.mbt` helpers against
the removed `abs.mbt` `sat_inc` overflow), L2 **137 → 136**. And the **QA
round of 2026-12-17, round 11** moved it once more: the round answers the
openssl QA, adding `src/app/classify.mbt` and `src/app/qa_round11_wbtest.mbt`
(**94 → 96 files**, **14,396 → 15,028** statements, +632; **1,693 → 1,725**
functions, +32), events **1,137,282 → 1,115,880** (−21,402: `raise` ends the
dynamic path and a loop over `@random` gets a fresh value per call), steps
**285,124 → 286,300** (+1,176), range_vars **615 → 637** (+22), L2 **136 →
181** (+45, the typed-int and bitwise/modulo/shift model and `cluster_table`'s
own `INDEX-OOB` claims), and findings **333 → 398** (project **369** + test
**29**; test files left the project total). The
**L2** column moved for a third
reason — the layer's blanket taint rule was replaced, and the five findings it
had invented on this tree (four in `src/app/interp.mbt`, one in the fixture) are
not in the count — and for a fourth: the value domain now relates two arrays'
lengths, so the eight false positives in `family_count_table` are not in the count
either. And it moved for a fifth reason, the one the **QA round of 2026-11-22**
brought: two of the claims the analyzer made about this tree were claims it
could not decide, and the guards that answer them were **incomplete**. They are
complete now, and the two claims are gone — see [the QA round](#the-qa-round-of-2026-11-22).
And for a sixth, the one the **QA round of 2026-12-12** brought: the `match`
**arms are modelled** now, so the statements that live inside them are read for
the first time — the tree's own source has **2,243** arms binding **1,570**
names, and every one of them was invisible to the analysis before this round.
The **dead-code** column is **0** and stays **0**, and it did not stay there by
luck: modelling the arms alone put **18** dead-code and **66** infinite-loop
claims on the corpus, because a `break` inside an arm was read as a name and
the loop it sits in looked like it could never end. Reading an arm body that
is a control statement as a statement took **116** claims back: `DEAD-CODE`
**18 → 0**, `UNREACHABLE` **55 → 37** and `INFINITE-LOOP` **74 → 8** are
**102** claims withdrawn, `BUDGET-EXCEEDED` **254 → 236** is **18** more, and
**4** came **back** — `INTEGER-OVERFLOW` **582 → 585** and `TAINT-INDEX`
**472 → 473** — because the repair reads code the false claim had stopped the
analysis at. **THE CORPUS CARRIES 116 FEWER CLAIMS IN ALL.**

**AND FOR A SEVENTH, THE PACKAGE'S OWN STEP CEILING WAS RAISED, AND THE COST OF
THAT IS MEASURED TOO.** The events column grew by **75%** — **485,116 →
846,600** — and the sinks went **19 → 27**, because the package-wide ceiling
went from **100,000** steps to **400,000** and the scan had been stopping
before it finished this tree. The **per-function** budget did not move: it is
still **2,000** steps, and **78** of the **197** claims the analyser makes about
its own source are budget claims — **the analyser says what it did not finish
instead of pretending.** The corpus does not move for the budget, and that was
measured on both sides; see [the round](#and-now-the-arms-are-modelled-and-the-price-is-measured).

**AND FOR AN EIGHTH, THE REPAIRS OF 0.1.46 ARE IN THIS TREE, AND THEY ARE NEW
SOURCE.** The four repairs — the `raise` that leaves the function, the aborting
guard that keeps its narrowing, the count that goes down, and the claim nobody
witnessed — are **four new files** and four changed ones, and the analyser
analyses its own source: **79 → 85 files** and **11,219 → 11,469 statements**.
The **events** column moved **849,936 → 851,067**: the column is the trace's own
record of the interpreter's work over this tree, and the trace of a tree that
carries six new test files and a new counting step is not the trace of the tree
without them. The **L2**, **dead-code** and **taint-sink** columns did **not**
move: **128**, **0** and **27** — the claims this tree's own source carries are
the same claims.

**AND THE LAST STEP OF THAT MOVEMENT IS THE INTERPOLATION DECLARATION, MEASURED
AS ONE STEP.** The tree this work was merged into — `d276451`, whose row the gate
checks live — reads **83 files / 11,372 statements / 849,521 events**; the tree
that first declared the gap reads **84 / 11,395 / 850,018**. The extra file is
`src/app/interp_gap_test.mbt`
and the **23** statements are the difference in the statement column. The events
moved **849,521 → 850,018**, and that column is not proportional to statements —
it is what the interpreter walked, and a step at the top of `parse_file` that
reads every string token changes where the per-function budget runs out: the
self-scan register's step-budget row for `parser.mbt` moved from `parse_file` to
`parse_attr` on the way, and the register states it.

**AND THE STEP AFTER IT IS THE TWO-MARKER REPAIR, MEASURED THE SAME WAY.** The
lexer now accepts `$|` as a multiline chunk marker beside `#|`, so a `$|` literal
is a string instead of an operator and code, and the hole counter reads the
lexer's per-chunk count instead of splitting joined text: **84 → 85 files**
(`src/app/interp_marker_wbtest.mbt`), **11,395 → 11,469 statements**,
**850,018 → 851,067 events**, with **128 / 0 / 27** unmoved. It costs **74**
statements — the four tests that pin the two markers, the two TOTAL readers they
read the token through (an index into an empty token list aborts the test binary,
and a test that aborts cannot report a failure name), and the helper that
unescapes a `$|` chunk — and no claim about this tree moved.

**AND THE STEP AFTER IT IS THE HOLE-READING REPAIR, WHICH MOVED THE ROW TOO.**
The interpolation holes are parsed as expression sites now (see the QA round of
2026-12-15 below):
**85 → 86 files** (`src/app/interp_hole_wbtest.mbt`), **11,469 → 11,662
statements**, **851,067 → 867,225 events**, **L2 128** unchanged, **dead 0**, and
**taint sinks 27 → 28**. The self-scan's `unsupported_expressions` reads **544 →
521**, and the two sides of that movement are measured apart: the NEW binary on
the OLD tree reads **517** with **3** `string interpolation` declarations left of
**30** — the analyser change takes **27** declarations back — and the OLD binary on
the old tree reads **544** with **30**; from there the new source adds **4**
declarations, of which the new test file alone, scanned by itself, carries **3**
(two interpolation holes and one `match`-expression; **17** functions and **102**
statements), the fourth being an `if`-expression in the edited source (the other
**5** functions and **91** statements). **2** new findings: `TAINT-INDEX` on
`p.interp_read_at[at]` in `parse_primary` — the register's headline moves **198 →
199** — and a `BUDGET-EXCEEDED` claim on the new `hole_bodies_in` in `lexer.mbt`
(a warning, not L2).

**AND THE STEP AFTER IT IS THE `raise`-CLAUSE REPAIR, WHICH MOVED THE ROW TOO.**
The `raise` clause in a function header is consumed now (see the second QA round
of 2026-12-15 below): **86 → 87 files** (`src/app/fn_raise_wbtest.mbt`),
**11,662 → 11,711 statements**, **867,225 → 876,035 events**, **175,387 →
176,752 steps**, while **L2 128**, **findings 256**, **dead 0**, **taint sinks
28** and **`unsupported_expressions` 521** (arrow lambda 6, catch handler 19,
if-expression 293, match-expression 192, string interpolation 5, unmodelled
expression 6) all stay where they were. The two sides are measured apart in a
2×2: the old binary on the new tree reads the row's new numbers exactly, and the
new binary on the old tree reads the old numbers exactly — so the movement is
the source, not the analyser's answer to it. The new test file alone carries
**1 file, 9 functions, 43 statements, 68 events, 10 steps**, 0 findings and 0
unsupported expressions; `parser.mbt` alone moves **+6 statements** (1,503 →
1,509), **+8,566 events** (47,893 → 56,459) and **+1,320 steps** (10,873 →
12,193) with the same **10** L2 findings (the whole-tree event delta leaves
**176** events that are not attributed to a single file).

**AND THE EVENTS COLUMN MOVED BY 25,708 IN THE FIRST PART OF THIS ROUND, AND THE
REASON WAS MEASURED RATHER THAN GUESSED.** (The column's later movement, from
**485,116** to **846,600**, is the step ceiling's, and it is measured in the
paragraph above.) The count did not move because the analyser
changed — the OLD binary, the tree at `65dd955` built in a worktree, reads
**290,259** events on THIS tree, and the new one reads **290,226** — it moved
because **this tree's own source moved**: the round's regression file was
rewritten as a WHITE-BOX test, so its calls on this package's own functions
lost their `@app.` qualifier. **A qualified call is not a call the analyser
can follow.** MEASURED, with a one-file module that differs in one thing: the
analyser reads **both** of them — **1 file, 2 functions** each — and follows
only the unqualified one: `helper(n)` gives **70** trace events and **5**
steps, `@app.helper(n)` gives **50** events and **3** steps. The reason is in
the parser and the interpreter: `@app` is read as a NAME (`EName("@app")`), the
`.helper` after it as a **field**, so the call becomes a **method call** — and
the interpreter's method branch, the one that answers `Array.make` and
`String::to_array`, records the call and returns an unknown value, and **never
enters a user function at all**.

**AND THE REASON THE FILE CHANGED SHAPE IS A TOOLCHAIN FACT, MEASURED ON THIS
TREE.** The qualified spelling is **valid MoonBit in a BLACK-BOX test file** —
`moon check` on this tree exits **0** with such a file planted — and **invalid
in a WHITE-BOX one**: the same file, renamed `*_wbtest.mbt`, gives
`Error: [4037] Cannot use @app: package app is not imported` and `moon check`
exits **1**. So the file had to become white-box — a black-box one cannot
call the private helper the round added — and a white-box one cannot spell the
call the old way, and the analyser's answer to the two spellings is not the
same. **The command that measures this is the one that works here**: the tree
without the planted file exits **0**, and the planted white-box file turns it
red. (A first attempt at this measurement used a probe directory and a
`moon check` that took the directory as an argument; that command **does not
check the directory it is given** — a planted syntax error still exited **0** —
so the reading it produced was void, and the measurement was redone on this
tree.)

**And the whole delta is attributed, and it closes exactly.** Four copies of
this tree, differing in one thing each: the tree as it is now reads
**290,226**; a copy with the five CALL names qualified reads **264,518**; a
copy with only the five TYPE names qualified reads **290,226**; a copy with
both reads **264,518**. **264,518 is the number this table published before
the round, to the digit** — so the regression file's qualifier spelling
accounts for **the whole 25,708**, and the TYPE names account for **none** of
it. The files, statements, L2 findings, dead code and taint sinks are
**unchanged by it**, because following more calls finds nothing new here.
**The lesson is the tree's, and it is the same one this project has been
making for twenty rounds: a published number that moved is a question, and the
question is answered by an experiment and not by an edit.**

**AND THE TAINT SINKS FELL FROM 45 TO 16, AND THAT IS THE REPAIR THIS RELEASE CARRIES.** The dynamic layer used to taint every number a tainted loop condition read, so a counter compared with a tainted bound was tainted, and every index under that counter fired `TAINT-INDEX`. On this tree that was **29** sinks, and the layer could not tell them from the real ones: the value it observed for the counter was **0, 1, 2, …**. The rule is gone, and the sink count with it. The L2 column moved by **one** for the same reason — the L2's own blanket rule was removed long ago, and the two layers now agree about what a counter carries.

The row moved once more after that round, and the reason is the same one again:
**§5.11, the rule × dimension matrix, is new source in `src/app/report.mbt`**, and
the analyzer analyses its own source. MEASURED: the matrix added **163 statements**
(7,045 → 7,208) and **3 L2 findings** (44 → 47), and all three are `INDEX-OOB` on
`rule_dimension_matrix` itself — `src/app/report.mbt:1502`, `:1525` and `:1553`,
one per loop that indexes a parallel array under a bound the layer cannot prove.
The check that ties the matrix to the findings it crosses added **15 more
statements** (7,208 → 7,223) and **no findings**: it is a test, and a test that
asserts what the report already says cannot make a new claim. Nothing else
moved: the traces and the findings sidecars of the three committed
artefacts are **byte-identical** to the ones they replace (git shows the `.md` and
the `_summary.json`, and no trace or sidecar), because §5.11 is a rendering of
findings that already existed and creates none. An addition that produced new
CLAIMS would be a different thing from an addition that crosses the claims already
there, and the trace is where that difference shows.

The row moved once more for **§5.12, the counterexamples**, and the reason is
the same one again: the minimiser is new source in `src/app/minimize.mbt`, and
the analyser analyses its own source. MEASURED: **+278 statements**
(7,223 → 7,501) and the **L2 count did NOT move** — it stayed at **47** —
because the one claim the new source produced was **fixed rather than
registered**. The minimiser's `value_arr_eq` indexed two arrays whose lengths
the layer cannot relate, so it reported an `INDEX-OOB` on itself
(`src/app/minimize.mbt:128`); the guard `if i >= b.length() { return false }`
was added, and the claim is gone. That is the rule this repository already
states for itself: a claim about this source that is not answered by a guard
is fixed, and only a claim the analyser cannot reach is registered in
`src/app/selfscan_guards_wbtest.mbt`.

The **events** moved by **+2** (10,249 → 10,251) and the **files** by **+2**
(62 → 64): the minimiser and its whitebox test are two new files in
`src/app/`. The **L1 events** are the trace's own record of the interpreter's
work, and the new file adds statements for it to walk.

The row moved once more for **the register check**, and the reason is the same one
again: the analyser analyses its own source, and the register's new content is
a doc comment and one pinned assertion. MEASURED: **+1 statement**
(7,501 → 7,502), the **events** did NOT move (10,251), the **files** did NOT
move (64), and the **L2 count did NOT move** — it stayed at **47**. What moved
is the number of claims the analyser makes about this tree that the register
answers: it went from **26 registered** to **29 registered and 29 measured**.
The three that were missing came with the matrix in section 5.11, and the
register was not written again after it — which is the failure this release
fixes, and the reason the register is now re-measured on every run instead of
only written once.

`scripts/verify.mjs` validates the committed artefacts by pinned file name;
`scripts/qa/e2e.mjs` validates fresh runs against the same thresholds.

**AND THE ROW MOVED ONCE MORE FOR THE WORKBUDDY ROUND, AND THE WHOLE DRIFT IS
ATTRIBUTED AND IT CLOSES EXACTLY.** The corpus was `D:/src/WorkBuddy` — **67**
projects, **1,073** `.mbt` files — and the round's repairs are three: the
pattern test `x is None` is an operator again (MEASURED on the toolchain: the
compiler's own diagnostic calls it "Operator `is`"), a remainder is bounded by
the **divisor** and not by the dividend (MEASURED: `-7 % 3 = -1`, `7 % -3 = 1`,
so the remainder keeps the sign of the dividend and its magnitude is below the
divisor's), and an ownership annotation that names SEVERAL parameters
annotates all of them (MEASURED: the toolchain's own Error [0055]
`unannotated_ffi` fires on exactly the parameter the annotation does not name).
On that corpus the claims went **1,337 → 1,321**, and **17** claims were taken
back against **1** added — the added one is a TRUE claim the old parser had
dropped, because `is` used to be swallowed as a tail that turned the whole
statement into an unmodelled expression. `docs/qa/WORKBUDDY_REPORT.md` has the
per-family table and the fifteen verdicts, and `scripts/qa/workbuddy_measure.mjs`
is the driver: it reads the corpus with the analyser at `79d7e65` and with the
analyser that has the repairs, and it **refuses to write the comparison unless
both runs read the same files in the same project**.

The **events** moved by **+34,618** (290,226 → 324,844), and the drift is
attributed here rather than left to a reader. **The two analyser builds differ
by 13 events over the same tree** (324,831 with the old build, 324,844 with the
new one) — so the repair itself accounts for **13** of it, and the tree's own
growth accounts for the rest: the new test file **+11,641**, the parser's own
fourteen new statements **+22,888**, `abs.mbt` **+56** and `eva.mbt` **+20**.
**13 + 11,641 + 22,888 + 56 + 20 = 34,618**, and it closes to the digit. The
count tracks the SIZE OF THE ANALYSED PROGRAM and not the quality of the
analysis: the analyser analyses its own source, and the dynamic layer's model of
a slightly larger parser walks a slightly larger tree. **THE REPAIRS COST
THIRTEEN EVENTS ON THIS TREE, AND THAT IS THE NUMBER THAT MATTERS.**

**THE PUBLISHED INTERFACE GAINS ONE LINE IN THIS TREE.** `BinOp` gains the
variant `OpIs`, because the pattern test IS an operator and modelling it as one
is what lets the analyser narrow the Option the test selects. A consumer that
matches on `BinOp` **exhaustively** has to name the new arm, so the next
release's notes have to declare it: `scripts/qa/release_interface.mjs` calls a
changed public enum a break a consumer can see, and this tree's `.mbti` is one
line longer than the one 0.1.42 published. It is the first interface change
this tree carries since 0.1.36, and it is the price of reading `is` as what it
is.

**TWO PUBLISHED NUMBERS WERE STALE IN THIS TREE, AND BOTH WERE MEASURED
AGAIN INSTEAD OF RESTATED.** The gate table above said `moon check` gave
**82 / 82 / 93** warnings on native / wasm / js. MEASURED on the toolchain
this release is verified on — `moon 0.1.20261126` (ccd306a) — this tree
gives **88 / 88 / 100**, and the tree at `79d7e65` gives **the same
88 / 88 / 100**: so this round's three repairs added **no** warning at all,
and the drift was inherited. The table now carries the measured numbers.
And the self-scan's REGISTER said **108** claims while the analyser made
**109**: the claim that came is `ffi_check_signature_conflicts` in `ffi.mbt`,
and it says the function's own step budget (2000) was exhausted, so the rest
of that function was not executed and no claim about it was decided. It is a
COVERAGE claim and not a defect, and it is registered now — with the
attribution measured rather than guessed, in four runs with the analyser and
the tree held apart: the analyser at `79d7e65` reading the tree at
`79d7e65` makes **108** and does not make this claim; the same analyser
reading THIS tree makes **109** and makes it; the same analyser reading the
old tree **plus the round's new test file and nothing else** makes **109**
and makes it as well; and the analyser with the repairs reading THIS tree
makes exactly the same **109**, claim for claim, with none added and none
dropped. So the repairs brought no claim here, and the new test file is what
tipped the function over its budget — the analyser analyses its own source,
and the analysed program grew.

**AND THE ECOSYSTEM REGRESSION SET MOVED WITH THE ROUND, AND EVERY MOVE IS
NAMED.** The set is three pinned modules — `moonbitlang/x@0.5.9`,
`moonbitlang/async@0.22.11`, `moonbitlang/lexer@0.4.5` — and
`docs/qa/ecosystem/baseline.json` records what **this** analyser says on
them, so the baseline was re-measured and re-written. The difference is
measured claim by claim, with the analyser at `79d7e65` and the analyser
with the repairs reading the **same** trees: `moonbitlang/x` **252 → 249**
findings, `moonbitlang/async` **185 → 178**, `moonbitlang/lexer` **4 → 4**.

- **TWELVE FALSE `FFI-UNANNOTATED-OWNERSHIP` CLAIMS ARE GONE** — five in
  `moonbitlang/x` and seven in `moonbitlang/async`. Every one named a
  parameter the annotation **did** name: `#borrow(dev, errbuf)` is one
  attribute that applies to both parameters, and the parser read the first
  name only.
- **TWO FALSE `UNBOUNDED-GROWTH` CLAIMS ARE GONE** — `offsets` and
  `transitions` in `moonbitlang/x`'s `time/zone_windows_data.mbt`. They
  named a "module-level collection" that is a `let` **inside** a function.
  That is the qoder round's F3, and it was **blocked** until now by the
  `is` parse. MEASURED, on that file alone, with the analyser at `79d7e65`
  and the analyser with the repairs: the old one reads **24** statements
  and puts `offsets` and `transitions` in the module's **GLOBAL** table
  (**2** top-level globals), and the new one reads **56** statements and
  puts both in the **FRAME** — the local they are. And the ONE change that
  reproduces the new reading on the **old** analyser is removing the `is`
  from the guard: the old analyser over the file with
  `(start == None) == (end == None)` reads **56** statements and has **no**
  top-level globals either. So it is the `is` in the guard, measured rather
  than assumed, and the locals are locals again — so the claims are gone.
- **FOUR FALSE CLAIMS CAME** — one `UNREACHABLE` and three `INDEX-OOB`, all
  in the same `Zone::from_windows_rules`. Their evidence is
  `index [0,0] vs length [0,0]`: the analyser believes `records` is
  **empty**. The three `records.push(...)` calls are inside the
  `match (start, end)` the frontend cannot model, and a push inside such a
  `match` is not seen — MEASURED on a three-case probe: a push inside a
  `match` leaves the array's length at `[0,0]`, and the same push inside an
  `if` leaves it at `[0,1]`. So the length the analyser knows is stale, and
  a read of the array's first element looks out of bounds. The program
  cannot reach that state: the guards that make `rules` non-empty
  (`rules.length() == 1` and `!rules.is_empty()`) are inside a **different**
  `match` — the one over `first_year` — which is not modelled either, so
  the analyser cannot see that the loop's array is non-empty.
  The four claims are FALSE.
  They are the price of repairing the parse, they are the first **measured**
  instance of the open item `docs/qa/WORKBUDDY_REPORT.md` §7 names, and they
  are named here rather than buried in a re-baselined file.
  **AND WHICH REPAIR BROUGHT THEM WAS ISOLATED, ONE CHANGE AT A TIME, ON A
  REPRODUCTION OF THE SAME SHAPE** — a `guard` whose condition is a pattern
  test inside a loop, the array's pushes inside a `match`, and the array's
  first element read after the loop. The analyser at `79d7e65` says nothing
  about it; the analyser with the repairs says the index is out of bounds,
  with the **same** evidence the real file carries (`index [0,0] vs length
  [0,0]`). Four variants were built, each with ONE change taken back: the
  parser that does not read `is` as an operator makes the claim **GONE**,
  and taking back the join, the narrowing of the true branch or the
  narrowing of the false branch does **not**. It is the **parse**, and the
  parse is the repair.
- `moonbitlang/lexer` keeps its **4** findings, and its statement count drops
  from **426** to **423** while the unmodelled count drops from **89** to
  **87**: the `is` test is an operator now, so the tails the old parser left
  behind as statements of their own are one statement each, and two of them
  are modelled instead of unmodelled.

The artefacts are regenerated with this recipe, and the slice criterion has to
be spelled **exactly** — a criterion that names no function yields an empty
slice *and* one fewer function run, so every number in the report moves while
nothing looks broken:

```sh
moon run src/cli --target native -- analyze --dir fixtures/vuln_demo \
  --out reports --funnel --trials 4 --slice "i@copy_prefix"
moon run src/cli --target native -- analyze riantr/moonbit_static_analysis@latest \
  --out reports --funnel --trials 4 --slice "buf@render_reports"
moon run src/cli --target native -- analyze riantr/moonbit_doubleML@latest \
  --out reports --funnel --trials 4 --slice "theta_hat@aggregate_coef_se"
```

**A CORPUS FILE THAT IS NEW IS COMMITTED WITH `git add -f`**, because the
whole of `reports/` is matched by an ignore rule — the rule that keeps the
corpus out of the published package. A plain `git add` refuses it, and the
envelope check prints the exact command when a corpus file is on disk but
not in the index. See [The corpus is not in the package](#the-corpus-is-not-in-the-package).

**There is NO `--max-functions` cap in that recipe, and adding one changes every
L1 number.** Measured on the committed artefacts: with `--max-functions 120` the
doubleML run produces **198,694** trace events; without it, **508,422**. The cap
binds the **dynamic** layer's entry points, and with them the trace.

**What bounds that recipe now is the STEP BUDGET, not a count of functions.**
The default scan enters **every** function of the module and stops when the
**400,000**-step budget is spent — a bound on the work, not on how
many functions there are — and since 0.1.37 that budget is **each package's
own**. Measured on the committed artefacts — which were made at the ceiling
that was in force then, **100,000** steps — the doubleML run is **one**
package, so its budget is the module's, and it stops after **100,020** steps
and **508,422** trace events; the static-analysis one has **17** packages and
spends **137,437** steps across them for **677,028** events — **sixteen of the
seventeen packages whole**, and only `src/flow` spending its own budget; and
the fixture's budget is never reached, so **every one of its 12** functions is
entered. `--max-total-steps <n>` raises the budget; `--per-function` lifts it, and `--module-wide` spends it once for the whole module.

**The abstract layer's scope is NOT that cap.** It analyses the whole module — all
**1,411** doubleML functions — and is bounded by its own step budget instead, so the
L2 row of the funnel reads **3326 findings, 1411 functions, 272404 steps** in *both*
runs — the capped run's L1 row drops to 120 functions and its L2 row does not move.
Report §5.2 states that scope in words, so a reader can tell a complete analysis
from a truncated one instead of having to infer it.

**"The whole module" includes the module's test files' HELPERS, but not its
`test` blocks.** The scanner reads every `.mbt` file it finds — it excludes build
and vendored trees, not `_test.mbt` — and the abstract layer's universe filters
on the **function**, so a plain helper in a test file is analysed and a
`test "..." { }` block is not. For doubleML that is **129 of 220 files**. What says
how much of the output is about test code is the finding split: on the committed
doubleML artefact, **486 of the 2,541** findings in §5.2 (**19.1 %**) are in the
129 files named `*_test.mbt` — and every one of them is in a helper, not in a
test block.

The committed artefacts are the **no-count-cap** run, and re-running the recipe above with
this release's build reproduces all three of them **byte-identically** — traces
included.

The module version is part of the artefact's file name, so a new release of a
validation module means a new file and a new pin in `scripts/verify.mjs`. One
more trap: a run that starts while `moon fetch` is still extracting the module
measures a partial tree, so the numbers are re-measured after the fetch
settles.

`scripts/qa/` also carries the rest of the deep-QA tooling: `warn_census.mjs`
(warning triage), `metrics.mjs` (size/complexity plus line coverage from the
Cobertura report), `dup.mjs` (clone detection), `load.mjs` (peak memory and
parallel throughput), `depth_sweep.mjs` (the nesting-degradation curve),
`vendor_isolation.mjs` (a `--dir` scan must not ingest the vendored dependency
tree), `cli_resolver.mjs` (the built CLI has to be found under either name
the toolchain produces, and a harness that needs it must say **UNKNOWN** — exit
2 — when it is not there, instead of failing later on a missing output file),
`root_package.mjs` (the root package `moonx` resolves
has to be an executable, has to build for wasm, and has to accept a bare
coordinate), `host_requirements.mjs` (the published wasm's host imports have to
be covered by the toolchain's bundled core), `core_compat.mjs` (every
declaration this module uses has to be the same in every core a user may
have) and `verify_published.mjs` (install
the **published** version from a clean consumer and call its API — the check
that a green gate cannot give you, because the gate checks the commit and this
checks what the registry serves). `coverage_route.mjs` is the coverage gate: it
fails on an identifier the coverage reporter **reserves** (the reporter's lexer
is stricter than the compiler) and on a **stale trace tree** under the
repository, either of which makes `moon coverage analyze` fail outright. The
report of the last deep QA pass is
`docs/qa/REPORT_0_1_29.md` — it covers the 0.1.29 release candidate tree (the
published 0.1.28 plus the Phase-0 IFDS spike, the abstract layer's scope fix and the
deprecation migration), is dated 2026-11-19, and measures sixteen dimensions plus
the registry self-check and a peer scan. The 0.1.3 pass is kept as
`docs/qa/REPORT.md`: it is a record of that pass, not a claim about this
version — and it now also carries the **2026-12-02** ecosystem round
(§3.15–§3.17: the registry sweep, the `riantr/moonbit_openssh` module, and
the fixed regression set), because those measurements had nowhere else to go.

Two things deliberately **not** claimed. No production-load testing has been
done, and no head-to-head comparison against another analyzer **on the same
workload** has been run — the two analyzers were pointed at different modules,
so the numbers are not comparable. The comparison baseline in
`docs/design.md` §8 covers Frama-C / TrustInSoft Analyzer, Joern, CodeQL, SVF
and Soot as a **design** comparison, not as a measured head-to-head.

### The walk read a different tree on Linux than on Windows

**THE ANALYSER READ A DIFFERENT TREE ON EVERY PLATFORM, AND THE CI WAS RED FOR
TWO RELEASES BECAUSE OF IT.** `walk_dir` asked the toolchain for a directory's
entries with `include_hidden=false`, and the toolchain's own `dir.mbt` says
what that means: *"hidden files (**on Unix: file name starts with `.`, on
Windows: has the hidden attribute**)"*. A directory named `.ref` has no
hidden attribute on Windows, so **the walk read it there and never read it on
Linux** — and a module scanned on the two platforms was not the same scan.

**MEASURED, ON THE PROJECT'S OWN FIXTURE.** `byte_literal.mjs` builds a corpus
with a vendored copy at `.ref/dep/dep.mbt` and requires findings on **both**
sides of the scope split, so the split cannot be vacuous. On Windows: **21**
project findings and **3** dependency findings. In the CI, on Linux: **21**
project findings and **0** dependency findings — the vendored file was not read
at all. The CI's verdict was **FAIL (17 passed, 1 failure(s))**, and it was
red on the **v0.1.43** and the **v0.1.44** pushes. The local gate was green
throughout, **because the local gate runs on the platform where the walk
happened to do what the tool documents**.

**THE FIX IS TO ASK FOR THE HIDDEN ENTRIES AND LET THE ANALYSER'S OWN SKIP LIST
DECIDE.** The rule the analyser means to apply is already written down, in the
walk itself: `_build`, `.git`, `.mooncakes`, `.repos`, `target`,
`node_modules`, and whatever the project's `.gitignore` names. That list
already names the two dot-directories that must not be read, which is why it
exists at all — and **`.ref` is deliberately not in it**, because a copy of
somebody else's code under `.ref` is a file the analyser is *meant* to read
and label **"dependency"** (`scope.mbt`). Asking for the hidden entries makes
the walk the same walk everywhere.

**AND THE CHANGE IS OUTPUT-NEUTRAL FOR EVERY MEASUREMENT THIS REPOSITORY
HOLDS, AND THAT IS MEASURED, NOT ASSUMED.** This tree has no dot-directory
with a `.mbt` file in it that the skip list does not already exclude:
`.repos` (**14,134** files), `.mooncakes` (**362**) and `_build` are all named
in the list. The WorkBuddy corpus has none either but `.mooncakes`. The
README's live numbers, the self-scan, the peer scan, the acceptance record
and the corpus record are all unchanged by the fix — and the **68**-project
corpus was re-measured with the fixed analyser to say so.

**THE CI IS THE ONLY PLACE THIS COULD BE SEEN, AND THAT IS THE POINT.** A
local gate that runs on one platform cannot see a platform difference. This
one did not see it for two releases because the check that would have caught
it was green on the machine that ran it.

### The corpus the round measured, after the round

**THE CORPUS MOVED UNDER THE ROUND'S RECORD THREE TIMES, AND THE RECORD NOW SAYS SO.**
The WorkBuddy corpus is not in this repository — it is a directory on the machine
the round ran on — and `moonbit_Acunetix` was created in it on **2026-12-06
22:46**, after the round's sweep and after 0.1.43 was published at **21:56**;
`moonbit_BurpSuiteProfessional` was created in it on **2026-12-08 20:46**, two
days later; `moonbit_Checkmarx` arrived after that, and it is still growing —
it had **10** `.mbt` files when the record was first measured against it,
**11** when the last version of the record was measured, and **14** in the
snapshot. The round's census — **67** projects, **1,073** `.mbt` files, **65**
module manifests — is a census of the corpus **as it was**.
**AND THE CENSUS THE RECORD PUBLISHES IS A SNAPSHOT'S, NOT TODAY'S**: the
comparison was measured over a snapshot taken at one moment, because the corpus
grew *while* the two runs were reading it and two runs that read different
corpora measure different programs. The snapshot holds **70** projects,
**1,133** `.mbt` files and **68** module manifests; the corpus on this machine
holds **1,136** `.mbt` files today, and it will hold a different number
tomorrow. **That is what a corpus that is not in the repository does**, and the
fingerprint below is what tells a reader which corpus the record describes.
**`docs/qa/WORKBUDDY_CORPUS_ADDENDUM.md` is the record of those moves**, beside
the measurement it was made from, `docs/qa/WORKBUDDY_CORPUS_ADDENDUM.json`, and
`node scripts/qa/workbuddy_corpus_check.mjs` is what holds the two together.

**THE CENSUS IS A SNAPSHOT, SO IT IS DATED AND IT CARRIES A FINGERPRINT.** It
was taken at **2026-12-10T11:21:25Z** and its fingerprint is
**7661ec52cf7d1c1be9ff98f1ed3b56b434fac8d617339037a76f55d36e6f32af** — the
SHA-256 over the committed table of `project:.mbt` rows. A reader who walks their
own corpus computes the same hash over the same table and knows, in one
comparison, whether the corpus under the record is still the corpus. The check
makes that comparison itself when the corpus is present:
`node scripts/qa/workbuddy_corpus_check.mjs --corpus D:/src/WorkBuddy` — the
corpus is not there → **UNKNOWN** (exit 2); the corpus is there and it has moved
→ **FAIL** (exit 1), listing what arrived, what left and what changed; the
corpus is there and it has not moved → **pass** (exit 0).

**AND THE LENGTH-GUARD REPAIR IS DONE, AND IT WAS MEASURED ON THE SAME CORPUS
WITH THE SAME WALK AND TWO BINARIES.** The two runs read the **same** corpus —
the driver walks the corpus itself and refuses to write the comparison unless
the two runs read the same number of files in the same project — and the only
thing that differs between them is the analyser: the binary at **24127f9**,
before the repair, and the binary this tree builds now, with it. **The repair
took back 54 of the 1363 claims the before run made** — **42 INDEX-OOB** and
**12 TAINT-INDEX** — and made **none**. The steps are **280375** on both sides:
the repair changes what the analyser SAYS about a program, not how many steps
it takes to read one.

**AND WHERE THOSE 42 INDEX-OOB CLAIMS SAT: 28 from the class the open item
named, 9 from the shape the predicate could not reach, and 5 whose length lower
bound was already above 0.** The repair is not a rise in the length's lower
bound: it is the INDEX being provably below the length, because the relation
carries the MARGIN — how far below the length the value is at most — and a
margin of one already puts the index inside the array. So it reaches FURTHER
than the class the open item named, and it reaches NOTHING whose index may be
negative: **not one claim the repair took back was one whose index may be
negative**, because a bound on the length says nothing about the lower side of
an index. The one claim of the arrived projects the repair had to keep —
`moonbit_Checkmarx`'s `INDEX-OOB` at `cli.mbt:41`, where the index is an
`Int32` **parameter** with no lower bound and the guard bounds it from above
only — is exactly that shape, and it is right to keep it.

**AND ALL THREE PROJECTS THAT ARRIVED WERE ADJUDICATED, CLAIM BY CLAIM, AGAINST
THE SOURCE.** The adjudication is committed as data, in
`docs/qa/WORKBUDDY_ARRIVED_VERDICTS.json`, and the check re-counts it against
the claims the sweep made, so the counts are re-derived and not typed. The
projects that arrived now make **33** claims between them, and **14 of the 33**
are false positives. **Nine of the fourteen are gone, because the repair took
them back** — and the one claim the adjudication called TRUE that the repair
also took back (`TAINT-INDEX` at `cmd/burp/main.mbt:65`) was adjudicated
WRONG: the index there is the loop counter of `for i in 0..<count`, not something
the caller chooses, so the claim was a false positive and the adjudication was
wrong. The file follows the analyser. **The other five are the corpus's own
growth**: `moonbit_Checkmarx` went from 11 `.mbt` files to 14, and the claims
the new files make are adjudicated too — `body_end` in `interproc.mbt` is a
PRIVATE function whose only call passes the loop counter, and the analyser
cannot see that, so it seeds the parameter with the whole range of `Int32`.

**AND THE OPEN ITEM IS NOT CLOSED, AND WHAT IS LEFT IN IT IS NOT A FALSE
POSITIVE.** The round counted "**58 of the 201** `INDEX-OOB` claims" for the
one shape its example names; the first version of the corpus record counted
"**119 of the 205**"; the second counted "**121 of the 209**". MEASURED on the
corpus as it stands, the class the open item named — the claims whose evidence
says the length may be **0** while the index is not negative — holds **93 of
the 172** `INDEX-OOB` claims the corpus still carries, and the repair took back
**none** of them: a claim with no guard is not a claim about a program that
cannot reach the read, it is a claim about an array that really may be empty.
**16** are in the bucket whose length's lower bound is already above 0, and
**59** are claims whose index may be negative. **AND THE COUNT IS RE-DERIVED,
NOT TRANSCRIBED**: the claims are committed **with their evidence**, and
`scripts/qa/workbuddy_corpus_check.mjs` re-counts them on every run — so a
count that cannot be re-derived from a committed measurement is a number
nobody checked, and the round's "58 of the 201" was one.

**THE PROBE SOURCES ARE IN THE CHECK**, in
`scripts/qa/workbuddy_corpus_check.mjs`, and the check writes them out and
analyses them again. **The four derived shapes make NO claim, and the three
controls still do**: `p1_expr_guard`, `p2_while_guard`, `p3_for_range` and
`p6_guarded_length` — the last one the shape whose length's lower bound is
already above 0 — are silent, while `p4_control_out_of_bounds` (an index that
really is out of bounds), `p5_int32_operand` (the `INTEGER-OVERFLOW` shape) and
`p7_control_guarded_length` (the control for that shape) still make **2**,
**5** and **2**. The family is alive: a repair that silenced the family would
silence the controls too. The probe comparison is by **count, rule and line**,
not by count alone — **MEASURED on this tree**: the committed record carried the
lines **[11, 12]** for `p2_while_guard` while its own committed source produces
**[12, 13]**, and the count was **2** in both cases, so a count-only comparison
was green over a stale record.

### The corpus is not in the package

**THE REPORTS, THE SIDECARS, THE SUMMARIES AND THE RAW TRACES ALL LEAVE THE PACKAGE NOW, AND ALL OF THEM STAY IN THE REPOSITORY. The rule is one line — `/reports/` in `.gitignore` — and it is measured, not assumed.**

**WHY THE RULE MOVED.** The raw traces were the reason the corpus was excluded at
all: the 0.1.35 upload was refused for carrying **162,703,756** bytes unpacked and
an **80,863,997**-byte entry, and the raw traces are the biggest files in this
tree — **192,775,053** bytes of them, on disk. The **reports, the sidecars and the
summaries** were kept in the package on the grounds that they are "the artefacts a
reader uses" — **nine** files, **1,713,238** bytes unpacked, measured on the
committed corpus. That ground does not hold: the corpus is evidence **about** this
tree, the repository carries it, and a package a reader downloads does not need a
copy of the measurements of the project that shipped it.

**WHAT IT COSTS AND WHAT IT BUYS.** The package loses **nine** files and
**1,713,238** bytes unpacked. Nothing a reader needs is lost: the analyser, the
library API and the CLI are all still in it. And the package a release would
publish is **measured**, not remembered — `scripts/qa/package_envelope.mjs` prints
its own file count and byte total on every run.

**THE MECHANISM IS MEASURED, IN BOTH DIRECTIONS.** An ignore rule matches a file
**even when the file is tracked**, and the packer leaves every matched file out —
the nineteen raw traces were tracked *and* ignored at the same time, and the
registry's own copy of **0.1.38** carries none of them. `git ls-files --cached
--ignored --exclude-standard` is git's own answer to "which files are ignored",
it is what the envelope check measures, and it now lists **28** files under
`reports/` — the whole corpus — where it listed **19** before.

**AND THE FILES STAY TRACKED, BECAUSE AN IGNORE RULE DOES NOT UNTRACK ANYTHING.**
`git ls-files` still lists all **28** of them, the tree stays clean, and the
corpus is in the repository's history. **A corpus file that is NEW is committed
with `git add -f`** — a plain `git add` refuses it, because the rule that keeps
the corpus out of the package is the very rule that makes git ignore it — and when
one of them is missing from the index, the envelope check says **WHICH** ignore
rule matched it and prints the command that stages it.

**THE CHECK NOW ASKS BOTH HALVES.** `scripts/qa/package_envelope.mjs` says that
**no** report, sidecar or summary is packed, and that **every** one of them is
still tracked by git — the corpus leaves the package, it does not leave the
repository. Its falsifier proves both halves: **F3** puts a report back into the
package and the check goes red; **F8** takes the reports out of the index and the
check goes red and names the command; and **E1** takes the printed commands from
the check's own output and runs them against a replica of this tree that carries
both a trace and a report.

**THE OLDER RELEASE NOTES KEEP THEIR OWN RECORD.** The 0.1.35 section still says
that the artefacts stayed in the package, because that is what **0.1.35**
published, and rewriting a release's record would falsify it.

### The pre-release rehearsal

**THE FIRST QUESTION THE REST OF THE HARNESS CANNOT ASK: does the registry still
serve what the reports record?** Every other checker finds the artefact in
`reports/` and compares the README against IT — `node scripts/qa/readme_table.mjs`
does exactly that, and correctly. So the tree is internally consistent however old
the artefact is. Nothing compared the artefact against what `@latest` resolves to,
and the gap was not hypothetical: measured on **2026-11-26**, both corpora had
moved while every check stayed green.

**IT FOUND DRIFT, AND THE DRIFT WAS REPAIRED — TWICE. The committed artefacts were
regenerated with the same recipe against the corpus the registry serves, and every
published number was rewritten from the new artefacts. The first repair, on
2026-11-26, moved doubleML 0.164.66 → 0.164.68 and static-analysis 0.5.4 → 0.6.0:**

| corpus | the artefact that was | the artefact that is | what moved |
| --- | --- | --- | --- |
| `riantr/moonbit_doubleML` | 0.164.66 | **0.164.68** | statements 30,284 → 30,333; L2 3,326 → 3,356; findings 3,610 → 3,640 |
| `riantr/moonbit_static_analysis` | 0.5.4 | **0.6.0** | files 263 → 270; statements 17,843 → 18,336; events 673,492 → 676,331; sinks 291 → 293; findings 513 → 517 |

**AND THE REGISTRY MOVED AGAIN, AND THE SECOND REPAIR WAS 0.1.40. MEASURED
2026-12-03: `@latest` resolved to doubleML **0.164.71** — three releases past
0.164.68 — and static-analysis **0.6.1**, and the rehearsal printed what the
README would have to publish:**

| corpus | the committed artefact | `@latest` then | what moved, same recipe |
| --- | --- | --- | --- |
| `riantr/moonbit_doubleML` | 0.164.68 | **0.164.71** | nothing that the report shows: **220** files, **30,333** statements, **508,422** events, **3,356** L2 findings, **265** taint sinks — all identical |
| `riantr/moonbit_static_analysis` | 0.6.0 | **0.6.1** | functions 3,305 → **3,318**; statements 18,336 → **18,397**; unsupported 774 → **776**; events 676,331 → **677,028**; steps 137,326 → **137,437** |

**SO THE CORPUS WAS REGENERATED, AND THE REHEARSAL EXITS 0 AGAIN — AND THAT IS
THE POINT OF IT.** `reports/` now carries doubleML **0.164.71** and
static-analysis **0.6.1**; the README's live table names those versions, and
`node scripts/qa/release_rehearsal.mjs` re-runs the published recipe against
`@latest` and agrees with the committed artefacts. **AND NOTE WHAT doubleML DID
NOT DO: its version moved three times and not one number the report shows moved
with it.** A corpus version is not a change in what the analyser sees, and the
rehearsal says which of the two happened — that is the difference between a
version bump and real drift. The static-analysis module is the other case: its
version moved once and five counters moved with it, and that is what **0.1.40**
rewrote.

**AND THE CORPUS WAS REGENERATED A THIRD TIME, IN 0.1.43, AND NOT BECAUSE THE
REGISTRY MOVED.** The rehearsal's second question — does the committed fixture
artefact still reproduce? — is a question about the **ANALYSER**, and 0.1.43's
three repairs (the pattern test, the remainder's bound and the borrow
annotation) all changed what the analyser says. So the corpus was regenerated
with the published recipe over the **same** corpora — doubleML **0.164.71** and
static-analysis **0.6.1**, the versions it already named — and the numbers
moved because the analyser moved: doubleML statements **30,333 → 30,160**,
unmodelled **281 → 205**, L1 events **507,978 → 516,391**, L2 findings
**3,429 → 3,430**; static_analysis statements **18,397 → 18,354**, unmodelled
**776 → 725**, L1 events **677,003 → 675,959**, L2 findings **218 → 216**. **A
corpus version that did not move still needed regenerating, because the
artefact is what the analyser WROTE and not what the corpus contained.** The
fixture corpus is the control that makes this readable: it is a directory in
this repository, so it cannot move, and its counters did not move either — its
trace is **byte-identical**, sha256 `bce2f61b6e4e5df…`.

**REGENERATING `reports/` IS A RELEASE DECISION, NOT A QA ONE — it moves the
artefacts' file names, and `verify.mjs` pins them by name — so it is never done
by a QA pass. 0.1.40 did it because a corpus that names a version the registry
no longer serves is not evidence, and 0.1.43 did it because an artefact that the
shipped analyser no longer produces is not evidence either. 0.1.44 does
neither: no file under `src/` changed since 0.1.43, so the analyser it
publishes is the one 0.1.43 measured and the corpus it commits is the corpus
0.1.43 measured.**

**AND THE RECIPE WAS PROVED, NOT ASSUMED.** The recipe is RECONSTRUCTED from the
artefact, so a difference could have been the recipe rather than the corpus.
Measured on 2026-11-26: re-running **0.164.66** with the recipe the
then-committed artefact stated — `--funnel --trials 4 --slice
theta_hat@aggregate_coef_se` — reproduces THAT artefact **counter for counter**
(all **19** counters identical), and the report differs in **three lines** only:
the coordinate asked for, the pinning strategy, and the wall clock. The same
recipe on the static-analysis module of that day reproduces its artefact the same
way — the same **19** counters, and the module coordinate the only difference. So
the difference the rehearsal reports is the CORPUS and nothing else.

**AND NOW IT ASKS A SECOND QUESTION, BECAUSE THE FIRST ONE WAS NOT ENOUGH.** The question above is a **VERSION** question — *does the registry still serve what the reports record?* The **fixture** corpus cannot move: it is a directory in this repository. So for it the same recipe has to reproduce the committed artefact **exactly**, and any counter that differs is the **ANALYSER** that moved — which makes the committed artefact a report of what the analyser *used to* say.

**AND THAT SECOND QUESTION FOUND A STALE ARTEFACT, MEASURED 2026-12-03.** The blanket loop rule's repair removed one finding from the fixture corpus — taint sinks **8 → 7**, findings **29 → 28** — and the committed fixture artefact still carried the **pre-repair** run. So the **published** 0.1.41, which ships the repaired analyser, reported **28** findings over the fixture corpus while the committed artefact said **29**. **And every check in the harness was green**, because `readme_table.mjs` compares the README with the **ARTEFACT**, and the artefact was self-consistent. The corpus is evidence **about** this tree, so an artefact the shipped analyser does not reproduce is not evidence any more; it was regenerated, and the rehearsal now asks the second question on every run.

The fixture's recipe is **reconstructed from its artefact** the same way the registry corpora's is: the slice target from the report heading (`i@copy_prefix`) and the **source root** from the report's own acquisition table (`| Source root | … |`), because the fixture was analysed with `--dir` and not with a coordinate. MEASURED: the reconstructed recipe reproduces the committed artefact **counter for counter** — files **1**, functions **12**, statements **32**, trace events **604**, steps **156**, dead code **3**, unreachable **1**, infinite loop **1**, range variables **13**, L2 findings **15**, VCs **2 / 1 / 3**, slices **1** — so the recipe is not what the difference was.

`node scripts/qa/release_rehearsal.mjs` re-runs the **published recipe** against
`@latest` for every registry corpus that has a committed artefact, and compares the
result with the artefact. **The recipe is reconstructed from the artefact, not
hardcoded**: the level comes from its summary and the slice target is parsed from its
own report heading (`### backward slice on \`buf@render_reports\``). The one constant
is `--trials 4`, the documented release recipe in [§7.2](../docs/design.md) — and the
constant is stated because **comparing counts across different flags is the trap**: an
earlier round of this repository compared a `--trials 8` run against a `--trials 4`
artefact and read the difference as drift.

It exits **1** when a corpus moved **or when the analyser moved** — the committed artefact no longer reproduces and has to be regenerated —, **2** when the registry could not be reached
(UNKNOWN, not drift), and **0** when every corpus still resolves to its artefact's
version and the analyser still produces what the artefacts record. It does **not**
rewrite this file: a tool that edits its own press release
can hide the regression it exists to expose, so it PRINTS the rows to publish and a
human applies them.

```sh
node scripts/qa/release_rehearsal.mjs                     # every corpus
node scripts/qa/release_rehearsal.mjs --corpus static_analysis
node scripts/qa/release_rehearsal.mjs --corpus local       # the fixture corpus only -- no registry needed
```

**IT IS A MANUAL CI WORKFLOW, ON PURPOSE.**
`.github/workflows/release-rehearsal.yml` is `workflow_dispatch` only. A registry
moving is not the fault of the commit that happens to be pushed, and a job that fails
every push for a reason the pusher cannot fix is a job people learn to ignore. The
event this exists for is a **release**, so it is run before one — which is also the
reason it is not one of the local gate's steps.
### The QA round of 2026-12-15 — the interpolation holes are read as expression sites

One question, asked of the tree 0.1.47 shipped: **a declared interpolation hole is
a gap the analyser did not model — can the hole's text be read as an expression
site instead of being declared?**

#### What was repaired

`"v=\{xs[i]}"` arrived as one `TString` whose text still holds the hole. The
lexer now hands over each hole's body together with the source line it sits on
(`Tok.hole_bodies`, paired braces, quoted strings inside a hole skipped, a `$|`
hole carrying its chunk's line, a `#|` chunk carrying none). `parse_primary` reads
hole bodies as expressions: each body is lexed at its own line, parsed by a fresh
`P`, and accepted only if the sub-parser reaches EOF and the expression is one the
parser models (`hole_expr_modelled`). A token with modelled holes becomes
`ExprKind::EInterp(String, Array[Expr])`; a hole that is not modelled stays
declared. The new variant is a consumer-visible change to `pub(all) enum ExprKind`,
and the next version's release notes must name it.

**The value semantics did not change.** `EInterp` is still a literal string to the
abstract interpreter and to every walker: the holes are evaluated for their own
claims, and the string's value is not replaced by a fold and its taint is not
merged. The walkers that match on `ExprKind` — abstract values, interpreter, FFI,
memory, concurrency, IPC, contracts, claim counting and the IFDS spike — recurse
into the holes, so a claim inside a hole is made exactly as it would be if the
same subscript had been hoisted into a statement.

**THE EQUIVALENCE IS PINNED BY TESTS.** `src/app/interp_hole_wbtest.mbt` holds
nine tests and `src/app/interp_gap_test.mbt` four. The hoisted-fixture test
requires the same L1 and L2 claim keys (`kind|fn|evidence|line`) from `"\{xs[i]}"`
as from the same subscript written as a statement, and the corpus-shaped test
requires the OOB claim on the message's own line (`3,5`, equal to its hoisted
shape). Other tests pin that a hole the parser cannot model stays declared, that a
hole the parser never reads stays declared, that the lexer's hole bodies match the
holes a quoted literal declares, that a raw `#|` chunk has no bodies and a `$|`
hole on a later chunk claims the chunk's line, and that a hole body counts nested
braces while a quoted brace inside it does not close it.
`scripts/qa/byte_literal_falsify.mjs` still passes (**13 passed, 0 failure(s), 0
undecided**).

#### MEASURED, ON ONE VARIABLE: the corpus (70 projects, 1,431 files)

The baseline binary is the tree at `0d39102`; the new binary is this tree. Both
ran over the same corpus snapshot.

- **The declaration fell exactly as far as the reading went.** `string
  interpolation` declarations **5,205 → 850** (−4,355), and
  `unsupported_expressions` **10,228 → 5,873** (−4,355). Per project the
  unsupported delta equals the interpolation delta on **all 70** — **57**
  decreased, **13** unchanged, **0** rose — and `unsupported_expressions ==
  sum(shapes)` holds on **70/70**.
- **The claims moved by 20.** Findings **1,634 → 1,654** (+20): **24** gained,
  **4** lost; **64** of the 70 sidecars are byte-identical and **6** differ.
  Gained by rule: `BUDGET-EXCEEDED` **14**, `TAINT-INDEX` **5**, `INDEX-OOB`
  **4**, `INTEGER-OVERFLOW` **1**. Lost by rule: `BUDGET-EXCEEDED` **4** —
  budget attribution moved in the same functions, not a defect that appeared or
  vanished. By project: `KuiwanCodeSecurity` **+15** (4 `TAINT-INDEX`, 2
  `INDEX-OOB`, 9 `BUDGET-EXCEEDED`), `Valgrind` **+4** (1 `TAINT-INDEX` on
  `check.mbt:734`, 1 `INDEX-OOB` on `report.mbt:384`, 1 `INTEGER-OVERFLOW` on
  `heap.mbt:511`, 1 `BUDGET-EXCEEDED` on `report.mbt:371`),
  `BurpSuiteProfessional` **+1** (1 `INDEX-OOB` on `cmd/burp/main.mbt:160`),
  `CIG` **+2/−2**, `Intune` **+1/−1**, `PE-bear` **+1/−1**.
- **The 46 subscript holes, listed site by site.** Of the **46** interpolation
  holes that hold a paired subscript, the baseline binary had a claim on **0**
  and this tree has a claim on **7** holes sitting on **5** lines in **4**
  projects: `BurpSuiteProfessional` `cmd/burp/main.mbt:160` (`words[0]`,
  `INDEX-OOB`), `KuiwanCodeSecurity` `scan/main.mbt:76` and
  `scan-daemon/main.mbt:22` (`args[i]`, 2 `TAINT-INDEX` + 1 `INDEX-OOB` each),
  `Valgrind` `check.mbt:734` (`shadow_name(self.shadow[addr])`,
  `TAINT-INDEX`) and `report.mbt:384` (`counts[i]`, `INDEX-OOB`). The remaining
  **39** holes still make no claim; the measurement reports claims only, so this
  says no claim fires there, not that every one of the 39 sites is safe.

#### THE 850 HOLES THAT STAY DECLARED, CLASSIFIED

A probe that prints every string token with its hole count and how many holes
were read (over the same corpus) splits the **850** into two disjoint parts:

- **825 holes** sit in **596 tokens the parser never read** — **187** holes / 141
  tokens are inside top-level function bodies whose header has a `raise` clause
  (`parse_fn_head` does not accept that clause, so the body is skipped), and the
  other **638** holes / 455 tokens are inside constructs the parser does not
  model yet (struct-literal fields and values **194**, `catch` handlers, `match`
  expression arms, `async test` blocks, closure fields).
- **25 holes** sit in **24 tokens the parser did read**: **22** are behind an
  inner unescaped `"` that truncates the token, **2** are a call body with a
  labelled argument (`to_string(radix=16)`), and **1** is an `if`-expression body.

A per-file scan (each file alone, summed) reproduces the project table exactly:
**850** remaining, **0** mismatch, against **5,213** raw `\{` in the corpus, in
**194** files.

**CORRECTED BY THE NEXT ROUND, MEASURED.** The **187** holes / **141** tokens
attributed above to `raise` headers were an over-count: a typed
`-> T raise E` header never skipped its body (it parsed, with `raise E`
swallowed into the return type), and only the bare `fn ... raise {` headers
with no `->` skipped — **7** functions in **4** projects, hiding **59**
interpolation holes. The next round consumes the clause and reads those **59**
back, leaving the residual at **791**, not 850 − 187 = **663**.

#### A DEFECT FOUND BY THE INVARIANT AND FIXED

The first version tracked read holes per token with a boolean and could take the
same token's holes back twice: a match guard such as `if code >= 400 => call(...)`
made the parser read the arm body once as an arrow lambda and once more from the
`=>`, so `unsupported_expressions` was **137** where the shapes summed to **139**
on `moonbit_WireShark`. The doc comment that said "a token is parsed at most
once" was falsified by that measurement. `P` now keeps `interp_read_at :
Array[Int32]` — holes taken back at most once per token — and the take-back is
clamped to the declared count, so `unsupported_expressions == sum(shapes)` holds
on 70/70. The regression has its own test: *a match guard that re-reads its arm
body takes the holes back once*.

#### THE SELF-SCAN AND THE REGISTER

On this tree: **86 files, 1,501 functions, 11,662 statements, 867,225 events,
175,387 steps, 128 L2 findings, 256 findings, 0 dead, 2 infinite-loop, 28 taint
sinks**, and `unsupported_expressions` **521** (arrow lambda 6, catch handler 19,
if-expression 293, match-expression 192, string interpolation 5, unmodelled
expression 6; sums to 521). Against the pre-round tree measured with the same new
binary, the source change adds **1** file, **22** functions, **193** statements,
**2** findings and **1** sink. The new test file alone carries **17** functions,
**102** statements and **3** of the **4** added declarations; the fourth is an
`if`-expression in the edited source. The two new findings are `TAINT-INDEX` on
`p.interp_read_at[at]` in `parse_primary` — the register's headline **198 → 199**
— and `BUDGET-EXCEEDED` on the new `hole_bodies_in` in `lexer.mbt` (a warning, not
L2). `moon test src/app` reads **498** passed on native, wasm and js;
`node scripts/qa/selfscan_register.mjs` passes **171** checks, 0 failures; the
self-scan row's five runs read **1,957 ms** to **2,662 ms** with identical counts.

#### THE ECOSYSTEM BASELINE MOVED BY THE DECLARATION'S OWN COUNT

On the same fetched trees, the base binary (`0d39102`) reproduces the old
baseline exactly, so the difference is the analyser's:

| target | `unsupported_expressions` | `string interpolation` left | read back | steps | events | findings |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `moonbitlang/x@0.5.9` | 1,068 → 946 | 46 of 168 | 122 | 75,333 → 75,357 (+24) | 632,443 → 632,819 (+376) | 296 = 296 |
| `moonbitlang/async@0.22.11` | 2,089 → 1,861 | 464 of 692 | 228 | 18,261 → 18,267 (+6) | 191,964 → 192,071 (+107) | 181 = 181 |
| `moonbitlang/lexer@0.4.5` | 103 → 86 | 12 of 29 | 17 | 1,962 → 1,962 (0) | 11,150 → 11,152 (+2) | 4 = 4 |

In each target the unsupported delta equals the holes read back, the findings
count and the findings sidecar's SHA-256 are unchanged, and
`unsupported_expressions == sum(shapes)` holds. The baseline was rewritten as a
deliberate act (`--write-baseline`; **three counters per target and the date**),
and `ecosystem_regression_falsify.mjs` passes **16** assertions, 0 failures.

#### WHAT THIS ROUND DOES NOT CLOSE

A function header with a `raise` clause still hides its whole body from the
parser (**187** holes / 141 tokens — **corrected by the next round**: only the
7 bare `raise` functions skipped, hiding **59** holes, and the next round
consumes the clause and reads them back, leaving **791**); **22** holes are
behind an unescaped inner quote; a labelled-argument call body and an
`if`-expression body stay declared; and a hole inside a construct the parser
does not model — most of why the **638** remain — stays declared with the
construct. Each count is listed in `docs/qa/STATUS_2026-12-13.md` §13. No
version bump was made in this round; the tagged `v0.1.47` is unchanged.

### The QA round of 2026-12-15, third pass — `try` is an expression, and its handlers are counted

One question, asked of the tree the previous round left: **how much of the code
after a `try` keyword was invisible because the parser read `try` as a name?**

#### What was measured first, and what it falsified

A recursive scan of the 70-project corpus snapshot found **322** occurrences of
`try`: **78** `try {`, **149** `let ... = try ...`, **61** statement-initial
`try`, and **34** in other expression positions (about **244** expression-form
uses). A second scan found `noraise` on **90 lines in 7 projects**: **88** are
handler tails `} noraise { ... }`, **1** is a function-header clause
(`Acunetix cmd/scan/main.mbt:173`, `) -> Bool noraise {`), and **1** is a
string literal (`VisualExpert lexer.mbt:262`).

The first parser version read only `try e catch { ... }`. Two measurements
pushed it further: `try (e : T) catch` left the `)` behind and split PE-bear
into extra statements until the parenthesised type ascription was consumed;
and leaving `noraise { ... }` unconsumed turned the tail into a garbage
statement (in the final recount EDR `unsupported_statements` falls by **24**
and QiAnXin by **57**; before the tail was consumed their
`unsupported_expressions` rose instead of falling).

#### What was repaired

- `parse_primary` reads a `try` expression: `try e catch { ... }` has the value
  of `e` (exceptions are not modelled; the same rule as postfix `e catch {
  ... }`), and `e` is read as an expression of its own. A block-form `try { ...
  } catch { ... }` in expression position stays a declared gap: one
  `unmodelled expression` plus the handler counts, never silently dropped.
- `try_catch_tail` and `noraise_tail` consume `catch` and `noraise` clauses
  after a `try` (allowing the keyword on the next line); each skipped handler
  body is declared in the new shape `noraise handler` (a `catch` handler
  already has its own shape) and is not read.
- `(e : T)` in parentheses is a type ascription whose value is `e`; the type is
  consumed and discarded.
- `collect_type` stops a return type at a top-level `noraise` as well as
  `raise`, and `parse_fn_head` consumes a header `noraise` clause.
- `parse_stmt` keeps the statement form `try { ... } catch { ... }` as `STry`
  and consumes an optional `noraise { ... }` tail (counted as `noraise
  handler`); a statement-level `try e catch { ... }` is one expression
  statement, not an empty `STry` followed by `e`.

`src/app/try_catch_wbtest.mbt` holds **11** tests (5 helpers; 16 functions in
the file) pinning the let/argument/statement/return/multiline forms, the `(e :
T)` ascription, the `noraise` handler, the expression-position block-form gap
and the unchanged statement-form `STry`, with L2 out-of-bounds line pins.
`src/app/fn_raise_wbtest.mbt` gains a seventh test for `-> Bool noraise`.
`moon test src/app` reads **516 passed, 0 failed** on native, wasm and js
(504 → 516). `src/app/pkg.generated.mbti` is byte-identical.

#### MEASURED, ON ONE VARIABLE: the corpus (70 projects)

The baseline binary is the tree at `3a9732f` (round 3's source; the citation
commit that follows changes only docs); the new binary is this tree. Both ran
over the same corpus snapshot. **21 of the 70 projects moved**; the other 49
are identical on every counter.

| project | statements | unsup stmts | unsup expr | shapes moved | events | steps | findings |
| --- | ---: | ---: | ---: | --- | ---: | ---: | --- |
| `moonbit_Acunetix` | −28 | −54 | −49 | catch 58→63, unmodelled 54→0 | +2,726 | +1,932 | +5 |
| `moonbit_BurpSuiteProfessional` | 0 | −3 | 0 | — | 0 | 0 | 0 |
| `moonbit_CFFExplorer` | 0 | −2 | 0 | — | 0 | 0 | 0 |
| `moonbit_CIG` | 0 | −3 | 0 | — | 0 | 0 | 0 |
| `moonbit_CheatEngine` | −7 | −11 | −11 | unmodelled 12→1 | +32 | −12 | 0 |
| `moonbit_ControlFlowGuard` | +9 | −26 | −25 | arrow lambda 32→33, unmodelled 26→0 | +514 | −2 | 0 |
| `moonbit_EDR` | −7 | −24 | +7 | catch 20→23, noraise 0→23, unmodelled 24→5 | +62 | −7 | 0 |
| `moonbit_EvolvedValueAnalysis` | 0 | −1 | −1 | unmodelled 39→38 | +2,088 | +136 | 0 |
| `moonbit_Intune` | −2 | −3 | +1 | noraise 0→3, unmodelled 3→1 | +5 | −7 | +1/−1 |
| `moonbit_KuiwanCodeSecurity` | 0 | −12 | −2 | unmodelled 152→150 | 0 | 0 | 0 |
| `moonbit_PE-bear` | −221 | −104 | −104 | catch 29→32, if 61→63, interpolation 20→12, unmodelled 105→4 | −7,605 | −237 | +5/−2 |
| `moonbit_PlatformIO` | −10 | −11 | −8 | catch 12→15, unmodelled 13→2 | +30 | −8 | 0 |
| `moonbit_ProcMon` | 0 | −1 | −1 | unmodelled 8→7 | +2 | 0 | 0 |
| `moonbit_QiAnXin` | −18 | −57 | +3 | catch 48→51, noraise 0→54, interpolation 93→91, unmodelled 59→7 | +146 | −17 | 0 |
| `moonbit_SafeStack` | −4 | −4 | 0 | noraise 0→4, unmodelled 4→0 | 0 | 0 | 0 |
| `moonbit_Scudo` | −1 | −1 | 0 | noraise 0→1, unmodelled 8→7 | 0 | 0 | 0 |
| `moonbit_ShadowCallStack` | 0 | −2 | 0 | — | 0 | 0 | 0 |
| `moonbit_Topsec` | 0 | −1 | 0 | — | 0 | 0 | 0 |
| `moonbit_WireShark` | −3 | −2 | −2 | unmodelled 3→1 | +6 | −2 | 0 |
| `moonbit_XFG` | 0 | 0 | +2 | catch 0→1, unmodelled 0→1 | 0 | 0 | 0 |
| `moonbit_checksec` | 0 | −2 | 0 | — | 0 | 0 | 0 |
| `moonbit_pydbg` | −1 | −1 | −1 | unmodelled 4→3 | 0 | 0 | 0 |

Totals: files **1,138** and functions **11,501** unchanged; statements **77,150 →
76,857** (−293; 1 project up, 11 down), `unsupported_statements` **870 → 545**
(−325; no project rose), `unsupported_expressions` **5,821 → 5,630** (−191; 4
up, 10 down), findings **1,655 → 1,663** (+8; 2 projects up, 0 down), abstract
findings **1,061 → 1,065** (+4), dead **0**, unreachable **1**, infinite-loop
**8**, taint sinks **324 → 325** (+1), trace events **3,555,854 → 3,553,860**
(−1,994), steps **662,418 → 664,194** (+1,776). Shapes: arrow lambda **301 →
302**, catch handler **590 → 608** (+18), if-expression **1,591 → 1,593**
(+2), match-expression **1,692** unchanged, `noraise handler` **0 → 85**,
string interpolation **791 → 781** (−10), unmodelled expression **856 → 569**
(−287); `unsupported_expressions == sum(shapes)` holds **70/70** on both
sides. The four rises in `unsupported_expressions` are the handlers the old
reading swallowed or did not declare: EDR, Intune and QiAnXin turn an
unsupported tail statement into counted catch/noraise handlers, and XFG's
match-arm `try { ... } catch { ... }` is now one declared gap (one unmodelled
expression and one catch handler).

Findings sidecars: **67 identical, 3 different**. Acunetix gains **5** (base
1 → 6): four at `cmd/scan/main.mbt:96` in `parse_int_arg` — the inner
`args[i + 1]` of `let v = try @string.parse_int(args[i + 1]) catch { ... }`
was invisible before (two `TAINT-INDEX`, one `INTEGER-OVERFLOW`, one
`INDEX-OOB`) — plus one `BUDGET-EXCEEDED` at `cmd/scan/main.mbt:143` in
`parse_args`. PE-bear gains **5** and loses **2** (base 67 → 70): the gains
are three `BUDGET-EXCEEDED` rows in `parse_dir` (`resources/resources.mbt:185`,
`188`, `228`), one `BUDGET-EXCEEDED` in `sections/sections.mbt:117` (`parse`),
and one `INTEGER-OVERFLOW` at `resources/resources.mbt:212`; the two lost rows
are `BUDGET-EXCEEDED` at `sections/sections.mbt:121` and
`resources/resources.mbt:184`, in the same two functions — the changed
statement model moves where the step budget lands inside them. Intune gains
**1** and loses **1** (base 3 → 3): `BUDGET-EXCEEDED` moves from
`rbac.mbt:63` (`check_permission`) to `rbac.mbt:44` (`has_permission`), same
rule and same `unknown` verdict.

The **88** handler-form `noraise` lines in the corpus: **85** are counted as
`noraise handler` (EDR 23, Intune 3, QiAnXin 54, SafeStack 4, Scudo 1); the
other three sit inside `run_forever() <| ((req, conn) => { ... })` callbacks
(QiAnXin `cmd/persist/main.mbt:135`, `persist/net.mbt:178`,
`persist/persist_test.mbt:207`), whose bodies the parser already leaves
unmodelled. The Acunetix header `noraise` is consumed as a clause, not a
handler.

#### THE SELF-SCAN AND THE REGISTER

On this tree: **88 files, 1,529 functions, 11,864 statements, 876,335 events,
176,820 steps, 128 L2 findings, 256 findings, 0 dead, 0 unreachable, 2
infinite-loop, 28 taint sinks, 545 range_vars**, `unsupported_statements` **4**
(unmodelled expression 4), and `unsupported_expressions` **522** (arrow lambda
6, catch handler 19, if-expression 294, match-expression 192, string
interpolation 5, unmodelled expression 6; sums to 522); VCs **2 / 1 / 3**. The
source attribution: `src/app/try_catch_wbtest.mbt` scanned alone carries **1
file, 16 functions, 104 statements, 76 events, 19 steps**;
`src/app/fn_raise_wbtest.mbt` grows **+1 function, +7 statements** (now 10
functions, 50 statements, 68 events, 10 steps); `src/app/parser.mbt` scanned
alone moves **+2 functions, +42 statements, +48 events, +14 steps** (now 87
functions, 1,551 statements, 56,507 events, 12,207 steps, L2 10 unchanged).
The three parts sum exactly to the whole-tree functions (+19) and statements
(+153); the whole-tree events moved +300 leaving the same **176** unattributed
events as the previous round, and steps moved +68 leaving 35 unattributed.
The six self-scan runs read **1,795 ms** to **1,848 ms** (1,809 / 1,830 /
1,809 / 1,848 / 1,795 / 1,825 ms) with identical counts;
`node scripts/qa/selfscan_register.mjs` passes **171** checks, 0 failures.

#### THE ECOSYSTEM MOVED WITH THE PARSER, AND THE BASELINE WAS REWRITTEN

`ecosystem_regression.mjs` on the same pinned trees differs from the old
baseline on two targets and not the third: `moonbitlang/x@0.5.9` statements
**10,667 → 10,536** (−131), unsupported statements **343 → 233** (−110),
unsupported expressions **946 → 991** (+45), events **632,819 → 632,942**,
steps **75,357 → 75,373**; `moonbitlang/async@0.22.11` functions **1,712 →
1,717** (+5), statements **7,764 → 7,713** (−51), unsupported statements
**943 → 893** (−50), unsupported expressions **1,861 → 1,862** (+1), events
**192,071 → 193,395**, steps **18,267 → 18,400**; `moonbitlang/lexer@0.4.5`
is unchanged. The findings sidecars are byte-identical on all three (x 296
rows, async 181, lexer 4). The new parser reads the `try` / `noraise` forms in
those trees (`x` declares 95 `noraise handler` shapes, `async` 40), so the
baseline was rewritten deliberately with `--write-baseline` on the same
pinned versions (`measured_on` 2026-12-14), after which
`ecosystem_regression.mjs` reads **PASS (3 comparisons, 0 differences)** and
`ecosystem_regression_falsify.mjs` **PASS (16 assertions, 0 failures)**.

#### WHAT THIS ROUND DOES NOT CLOSE

Exception flow is not modelled: the handlers are counted and skipped, not read.
Three `noraise` handlers inside `run_forever() <| ((req, conn) => { ... })`
callbacks stay uncounted because the callback body is already inside an
unmodelled tail. The statement form `try { ... } catch { ... }` keeps its
legacy rule that the `catch` handler is skipped without a shape count, while
its `noraise` tail is counted. Block-form `try` in expression position remains
a declared gap (`unmodelled expression`); only the `try e` form has an inner
expression value. Each count is listed in `docs/qa/STATUS_2026-12-13.md` §15.
No version bump was made in this round; the tagged `v0.1.47` is unchanged, and
the next release's notes must name the `ExprKind::EInterp` variant.

### The QA round of 2026-12-15, seventh pass — the `UL` suffix and hex `_` separators belong to the literal

One question, asked of the tree 0.1.48 shipped: **MoonBit spells the type of an
integer literal in the literal itself (`15L` Int64, `15U` UInt, `0UL` UInt64)
and lets a hex literal carry `_` separators — where did the lexer stop short of
the language it reads?**

#### What was measured first

MEASURED with the toolchain (`moon 0.1.20261207`, `454d7df 2026-12-07`,
`moonc v1.0.0-rc2+ca74ebe6d`, 2026-12-04): `15L`, `15U`, `0UL` and
`0xFFFF_FFFF_FFFF_FFFFUL` are accepted, while lowercase `15l`, `15u` and `0ul`
are rejected. The lexer's `take_int_suffix` took only ONE character of suffix,
so `0UL` became the number `0U` and the identifier `L`; its hex scan did not
accept `_`, so every hex literal with a separator split at the first `_`; and
`int_literal_type` tested only the last character, so even a whole `0UL` token
would have been read as an `Int64`. The rest of the expression was left behind
as statements of its own and counted as an `unmodelled expression` gap.

On the 70-project corpus snapshot (1,138 files) the source holds **767** `UL`
literals in **83 files** across **16 projects**: **595** decimal (582 plain, 13
with `_`) and **172** hexadecimal (109 plain, 63 with `_`); all 767 are
uppercase `UL` (an earlier decimal-only text probe reported 595 because its
pattern stopped at the `x` of a hex literal). A probe over the tree
(`_build/qa/r8_ul_probes`) reads `let x = 0UL` as 2 statements, 1
`unmodelled expression` statement gap and 1 expression gap, while `15L` and
`15U` already read as one token.

#### What was repaired

- `src/app/lexer.mbt`: `take_int_suffix` accepts the two-character `UL` suffix
  in one step (`i + 2`, `col + 2`); the single-character `L` / `l` / `u` / `U`
  path is unchanged; and the hex-digit scan accepts `_` separators.
- `src/app/parser.mbt`: `int_literal_type` checks the two-character `UL` BEFORE
  the last-character tests and returns `Some("UInt64")`; `15L` still names
  `Int64` and `15U` `UInt`; `parse_primary` seeds a suffixed literal as
  `EUnknown("<type> literal")` as before. The doc comments of `take_int_suffix`,
  `int_literal_type` and `parse_primary` now carry the toolchain measurement
  above (the old comment said `15u` was accepted; the toolchain rejects it).
- `src/app/uint64_literal_wbtest.mbt` (new, 5 tests): one token for `0UL`,
  `1_000UL`, `0xFFFF_FFFF_FFFF_FFFFUL` and a `0UL..5UL` range; `UInt64 literal`
  for the three spellings with `15L` → `Int64 literal` and `15U` → `UInt
  literal` as negative controls; a condition `n == 0xFFFF_FFFF_FFFF_FFFFUL`
  leaves 0 gaps; a match with `0UL` / `1UL` patterns counts 2 literal arms and
  0 bindings; a `for i in 0UL..<10UL` range is one `ERange` with both ends read
  as `UInt64 literal`.
- `src/app/pkg.generated.mbti` does not change: no public signature moves.
  `moon test src/app` reads **566 passed, 0 failed** on native, wasm and js
  (561 → 566).

#### MEASURED, ON ONE VARIABLE: the corpus (70 projects)

The baseline binary is the round-7 binary (`_build/qa/selfR7/cli.exe`, SHA-256
prefix `209338C5FD2049DB`), whose source is the 0.1.48 tree (the release commit
changed only `README.md` and `moon.mod`); the new binary is this tree
(`F4AA6E26B8D892FF`). Both ran over the same corpus snapshot. **16 of the 70
projects** lowered their `unsupported_expressions` — the other 54 are
unchanged on every counter — and **6 projects' findings sidecars differ**, the
other 64 identical:

| project | statements | unsup expr | events | steps | findings |
| --- | ---: | ---: | ---: | ---: | --- |
| `moonbit_ASLR` | −11 | −59 | +17,283 | +3,015 | 6 → 7 (+1) |
| `moonbit_CFFExplorer` | +3 | −10 | 0 | 0 | 0 |
| `moonbit_CIG` | 0 | −1 | +168 | 0 | 0 |
| `moonbit_KuiwanCodeSecurity` | 0 | −2 | 0 | 0 | 0 |
| `moonbit_MicrosoftDefender` | −2 | −9 | +1 | 0 | 2 → 3 (+1) |
| `moonbit_ProcMon` | 0 | −6 | 0 | 0 | 0 |
| `moonbit_SeccompBPF` | −8 | −23 | +464 | −2,336 | 37 → 36 (−1) |
| `moonbit_ShadowCallStack` | 0 | −10 | +10 | 0 | 7 → 9 (+2) |
| `moonbit_StackCanary` | −6 | −10 | +576 | −514 | 9 → 10 (+1) |
| `moonbit_SymantecDLP` | 0 | −2 | +82 | 0 | 0 |
| `moonbit_Topsec` | 0 | −3 | 0 | 0 | 0 |
| `moonbit_Tracee` | 0 | −1 | 0 | 0 | 0 |
| `moonbit_WriteProcessMemory_DebugActiveProcess` | 0 | −10 | 0 | 0 | 0 |
| `moonbit_checksec` | +1 | −5 | 0 | +1 | 0 |
| `moonbit_pefile` | −56 | −30 | +1,776 | +166 | 36 → 38 (+2) |
| `moonbit_x64dbg` | −2 | −29 | +93 | −32 | 0 |

Totals: files **1,138** and functions **11,501** are unchanged; statements
**79,286 → 79,205** (−81; 2 up, 6 down, 62 same) and `unsupported_statements`
**557 → 343** (−214; 0 up, 16 down, 54 same); `unsupported_expressions`
**1,313 → 1,103** (−210; 0 up, 16 down, 54 same); findings **1,871 → 1,877**
(+6; 5 up, 1 down, 64 same); abstract findings **1,227 → 1,230** (+3); dead
**0**, unreachable **1**, infinite-loop **7** unchanged; taint sinks **342 →
345** (+3); trace events **3,670,618 → 3,691,071** (+20,453; 9 up, 0 down, 61
same); steps **715,766 → 716,066** (+300; 3 up, 3 down, 64 same).

Shapes: `unmodelled expression` **582 → 368** (−214) and `arrow lambda`
**216 → 220** (+4); `catch handler` 35, `noraise handler` 12 and `string
interpolation` 468 are unchanged. Sum **1,313 → 1,103** =
`unsupported_expressions`, and `unsupported_expressions == sum(shapes)` holds
**70/70** on both sides. Statement shapes: unmodelled expression **547 → 333**
(−214), enum 1, struct 5, for-header 4 (sum **557 → 343**).

- **The 214 removed `unmodelled expression` gaps, attributed line by line.**
  A probe that prints every expression gap was run with both binaries
  (`_build/qa/r8_gaps.txt` over the corpus for the baseline and
  `_build/qa/r8_gaps_new.txt` for this tree); the only removed rows are **214
  `unmodelled expression`** and no unmodelled row was added. **183** come from
  the `UL` suffix — **121** decimal, **41** plain hex, **21** underscore hex —
  and **31** from the hex `_` separator without a `UL` suffix (`moonbit_checksec`
  5, `moonbit_pefile` 26). Of the 214 lines, 178 hold the literal on the gap's
  own line, 27 hold a hex-`_` literal without `UL`, and 9 are the `}` or
  `} else {` continuation of a statement whose literal sits on an earlier line
  (5 resolve to `UL` — ASLR 3, CFFExplorer 2 — and 4 to hex `_` in
  `moonbit_pefile` `resource.mbt`:136,138,152,182).
- **The 4 added `arrow lambda` shapes are exposed, not new code.** All four are
  in `moonbit_ShadowCallStack` `scs_test.mbt:90,99,127,215`:
  `s.call(11UL, () => 40 + 2)` and its siblings. The old binary swallowed the
  second argument inside the split literal's unmodelled tail; the new one
  reaches the `() =>` and counts it as `arrow lambda` (still a declared gap).
  `moonbit_ShadowCallStack` therefore reads `unmodelled expression` **16 → 2**
  and `arrow lambda` **24 → 28**, `unsupported_expressions` −10 net.
- **The match inventory moved in two places.** `moonbit_CFFExplorer` arms
  **518 → 520** (+2), bindings **358 → 360** (+2), expressions **159 → 160**
  (+1), constructor shapes **411 → 413**: the `match` at `pe/parse.mbt:664`
  (`Ok(v) => v`, `Err(err) => return Err(err)`) sat behind the
  `0x8000000000000000UL` / `0xffffUL` / `0xffffffffUL` gaps and is now reached.
  `moonbit_pefile` keeps its arms and shapes but bindings go **88 → 85** (−3):
  three patterns held underscore hex literals inside a constructor and the old
  lexer counted the stray `_3344`, `_FFF0` and `_0000UL` identifiers as
  bindings (`pefile_test.mbt:292,299`, `pefile_wbtest.mbt:52`); as one literal
  token each binds nothing.
- **The statement column** counts *understood* statements (`parsed_stmts`); a
  statement that used to be split around an unsupported literal, or absorbed
  into one, moves with the repair. Six projects drop (ASLR −11, Defender −2,
  SeccompBPF −8, StackCanary −6, pefile −56, x64dbg −2) and two rise
  (CFFExplorer +3, checksec +1), net −81.

Findings sidecars: **64 identical, 6 different**. Gained rows by rule:
`TAINT-INDEX` **4**, `BUDGET-EXCEEDED` **2**, `INTEGER-OVERFLOW` **2**,
`UNREACHABLE` **1** (**9** rows); lost: `BUDGET-EXCEEDED` **2**,
`INTEGER-OVERFLOW` **1** (**3** rows). Net **+6** = 9 − 3.

- **`moonbit_ASLR` +1** (6 → 7): `BUDGET-EXCEEDED` (dynamic, unknown) on
  `cmd_verify` `cmd/main/main.mbt:265`, `function step budget max_steps=2000`.
  More statements are modelled and executed now (project steps +3,015), so
  the function reaches its 2,000-step budget.
- **`moonbit_MicrosoftDefender` +1** (2 → 3): `TAINT-INDEX` (L2-abstract,
  certain, `digits[top]`) on `hex64` `utils.mbt:83`. `0UL` and `16UL` are read
  now, so parameter `n`'s unknown value flows through `idx = (x % 16UL).to_int()`
  into `digits[idx]`.
- **`moonbit_SeccompBPF` −1** (37 → 36): +1 `BUDGET-EXCEEDED` on `restrict_domain`
  `rules.mbt:466`; −2 `BUDGET-EXCEEDED` on `find_min_with_masks` `rules.mbt:406`
  and `bit_is_set` `rules.mbt:390`. `0UL` / `1UL` in those two helpers are read
  now; project steps fall **−2,336** and the budget cross moves from the two
  helpers to their caller.
- **`moonbit_ShadowCallStack` +2** (7 → 9): `TAINT-INDEX` (dynamic+symbolic,
  unknown) on `ShadowStack::unsafe_flip_token` `core.mbt:315`
  (`self.tokens[depth] = -1 (synthesized input)`) and `unsafe_flip_tag`
  `core.mbt:327` (`self.tags[depth] = -1 (synthesized input)`). The `^ 1UL`
  assignment is a modelled statement now, so the array write's index is
  analysed for the first time; taint sinks **+2**.
- **`moonbit_StackCanary` +1** (9 → 10): `TAINT-INDEX` (dynamic+symbolic,
  unknown, `digits[nibble] = ? (synthesized input; array length 16 as
  modelled)`) on `hex_word` `canary.mbt:84`. The `& 0xFUL` mask is read now,
  so the unknown `word` reaches the nibble index; taint sinks **+1**.
- **`moonbit_pefile` +2** (36 → 38, +3 / −1): +1 `UNREACHABLE` (L2-abstract,
  certain, `else-branch is unreachable for the abstract input set`,
  `(((base < 0) || (delta < 0)) || (base > (max_int_value - delta)))`) and +1
  `INTEGER-OVERFLOW` (L2-EVA, `result [-2148466688,-983041] vs type
  [-2147483648,2147483647]`) both on `add_offset` `reader.mbt:23`; −1
  `INTEGER-OVERFLOW` on `add_offset` `reader.mbt:29` (old `result
  [0,4294967294]`); +1 `INTEGER-OVERFLOW` on `walk_resource_entry`
  `resource.mbt:146` (`result [-2147483647,2147483648]`). The root is
  `reader.mbt:4` `let max_int_value : Int32 = 0x7FFF_FFFF`: the old lexer split
  it at `_` and read `0x7FFF` (32767); it is now `0x7FFFFFFF`, and the
  `0x8000_0000` / `0x7FFF_FFFF` masks in the resource walk parse too, moving the
  ranges and the abstract branch condition.

#### THE SELF-SCAN AND THE REGISTER

On this tree: **92 files, 1,628 functions, 13,647 statements, 1,003,433
events, 269,837 steps, 137 L2 findings, 327 findings, 0 dead, 0 unreachable,
2 infinite-loop, 31 taint sinks, 588 range_vars**, `unsupported_statements`
**4** (unmodelled expression 4), `unsupported_expressions` **10** (string
interpolation 4, unmodelled expression 6; sums to 10; catch handler 0,
`noraise handler` 0, arrow lambda 0, `if-expression` 0); `match_inventory`:
statements **674**, expressions **266**, arms **3,113**, guards 0, alternatives
119, bindings **2,424**; VCs **2 / 1 / 3**. The six self-scan runs read
**2,404 ms** to **3,056 ms** (3,056 / 2,886 / 2,456 / 2,483 / 2,404 / 2,552 ms)
with identical counts.

**The difference is the round's own source, and both binaries agree on this
tree.** The previous binary on this same tree reads every count above
identically (the tree holds no `UL` literal in code; the new test file's
literals are inside its test strings), so the move from the previous row (91
files, 13,590 statements, 1,002,604 events, 269,369 steps, 135 L2, 325
findings) is new source only: **+1 file, +8 functions, +57 statements** —
**54** statements and **8** functions in `src/app/uint64_literal_wbtest.mbt`
scanned alone (1 file, 8 functions, 54 statements, 36 events, 12 steps, 0
findings, match inventory statements 4, expressions 2, arms 16, bindings 7 —
exactly the whole-tree inventory delta) plus **3** statements in the edited
`lexer.mbt` (2: the new `if` and its `return`) and `parser.mbt` (1: the new
`if`); **+829 events, +468 steps, +2 findings and +2 L2**, the two findings
being the two new `INTEGER-OVERFLOW` claims in `lexer.mbt take_int_suffix`
(`i + 1` in the look-ahead and the returned `(i + 2, col + 2)` pair; the old
single-character offset is the third claim). Sinks 31 and range_vars 588 are
unchanged.

`node scripts/qa/selfscan_register.mjs`: **PASS (219 passed, 0 failure(s))**.
The register is **270** claims (was 268): the move **268 → 270 (+2)** is
`INTEGER-OVERFLOW` only, both on `lexer.mbt take_int_suffix` (**1 → 3**);
the other families are unchanged (`BUDGET-EXCEEDED` 138, `INTEGER-OVERFLOW` 64,
`TAINT-INDEX` 36, `INDEX-OOB` 26, `INVALID-CAST` 3, `TAINT-INDEX-RANGE` 2,
`DIVISION-BY-ZERO` 1). `selfscan_register_falsify.mjs` passes **11**
assertions, 0 failures.

#### ECOSYSTEM

`ecosystem_regression.mjs` on the same pinned trees: only
`moonbitlang/x@0.5.9` moves; `moonbitlang/async@0.22.11` and
`moonbitlang/lexer@0.4.5` agree with the baseline.

- `moonbitlang/x@0.5.9`: statements **10,632 → 10,618** (−14),
  `unsupported_statements` **235 → 199** (−36), `unsupported_expressions`
  **540 → 504** (−36; shapes now arrow lambda 313, catch handler 2,
  `if-expression` 1, string interpolation 32, unmodelled expression **192 →
  156**), events **644,770 → 644,882** (+112), steps **79,093** unchanged,
  taint sinks 58 and range_vars 222 unchanged, abstract findings 214 and
  findings **306** unchanged (sidecar byte-identical, SHA-256 `09544f7a…`).
  A probe diff over the same tree (`_build/qa/xprobe_old.txt` vs
  `_build/qa/xprobe_new.txt`) removes **36** `unmodelled expression` gaps and
  adds none outside the probe's interpolation accounting: all 36 sit on a
  line with a `UL` literal — 23 decimal, 11 plain hex, and 2 continuation
  lines (`time/internal/tzif/parse.mbt:66` after `6UL` at :62;
  `crypto/sha512.mbt:70` after the `UL` table at :64-69). The tree holds
  **146** `UL` literals (29 decimal, 115 plain hex, 2 underscore hex).

The baseline was rewritten deliberately with `--write-baseline` on the same
pinned versions (`measured_on` 2026-12-15, toolchain `moon 0.1.20261207
(454d7df 2026-12-07)`), after which `ecosystem_regression.mjs` reads **PASS
(3 comparisons, 0 differences)** and `ecosystem_regression_falsify.mjs`
**PASS (16 assertions, 0 failures)**.

#### WHAT THIS ROUND DOES NOT CLOSE

Lowercase `ul` stays unaccepted (the toolchain rejects `0ul` too); the lexer's
lenient single-character `l` / `u` suffix paths still accept `15l` / `15u`
even though the toolchain rejects them — the comments now record that
measurement, the behaviour was not changed in this round. A suffixed integer
stays an `EUnknown("<type> literal")` seed: the abstract domain has no 64-bit
interval, so `0UL` carries no range and no constant fold. The corpus still
holds **368** `unmodelled expression` gaps, **220** `arrow lambda`, **35**
`catch handler`, **12** `noraise handler` and **468** `string interpolation`
shapes, and **343** unsupported statements (333 unmodelled expression, 5
struct, 4 for-header, 1 enum). Each count is listed in
`docs/qa/STATUS_2026-12-13.md` §19. No version bump was made in this round;
the tagged `v0.1.48` is unchanged, and no public interface changed (so the
next release's notes carry no new `ExprKind` variant from this pass).

### The QA round of 2026-12-16, ninth pass — the causalnex QA: a may-claim is not a certain claim

The round before left the tree with `|>` read as a call. This round answers a
QA of `D:/src/MiniMax/Projects/MoonBit/moonbit_causalnex` run with this tool:
**seven** suggestions, each measured on that module before anything was
changed.

#### What was measured first

Baseline = round-9 binary (`_build/qa/selfR9/cli.exe`, prefix
`11B9DFB5E851CAF6`) on `moonbit_causalnex@0.1.1` with
`analyze --dir ... --out ... --level 2 --counterexamples`: **114 files,
1,975 functions, 13,961 statements, 1,454,130 trace events, 215,521 steps,
312 abstract findings, 472 findings** (error 364 / warning 104 / info 4;
certain 341 / unknown 131). **160** of the 472 are execution findings; 312
are not claims about an input. Rule|verdict:
`BUDGET-EXCEEDED` 72 unknown, `INFINITE-LOOP` 1 certain, `TAINT-INDEX` 96
certain + 59 unknown, `TAINT-INDEX-RANGE` 7 certain, `RANGE-VIOLATION` 23
certain, `UNSUPPORTED` 4 certain, `INTEGER-OVERFLOW` 71, `INDEX-OOB` 126,
`DIVISION-BY-ZERO` 12, `INVALID-CAST` 1.

- **The one `INFINITE-LOOP`** (`src/datagen/core.mbt:477` `sample_poisson`, the
  only one) was `certain` although the `for c in count` loop
  (`count = @util.zeros_int(n)` -> `?`) ran zero times in the model: the exit
  `max_seen >= max_count` was never reached, the outer loop reached the
  64-iteration cap, and the cap was read as a fact about the program.
- **75 L2-abstract `TAINT-INDEX` rows** carried verdict `certain` from a layer
  whose own message is "may reach": the abstract layer is a may-analysis and
  its claims shared the verdict of a witnessed defect. `TAINT-INDEX` was 155
  rows (96 certain + 59 unknown).
- **4 `DIVISION-BY-ZERO` are loops whose bound is zero when the divisor is
  zero**: `src/datagen/wrappers.mbt:387,414,415`
  (`generate_inter_structure_with_rng`, `n_rows = p * num_nodes`) and
  `src/notears/notears.mbt:281` (`lasso_matrix`, `d2 = d * d`). The widening
  forgot that the loop bound carries the divisor as a factor. The remaining
  12 -> 6 include `src/datagen/kernel.mbt:525,526` (`array_split`), which the
  call-site premise pass now removes too; the six left are in `*_test.mbt`.
- **27 of the 472 are test-helper noise**: 23 `RANGE-VIOLATION` ("assertion
  may fail on some inputs") and 4 `UNSUPPORTED` all sit in `*_test.mbt`
  assertion helpers (`assert_close`, `assert_...`).
- **L3 read as zeros**: the console printed `vcs_proved=0 / vcs_failed=0 /
  vcs_unknown=0` where the analyser had not run at all (0 contracts), and the
  summary JSON had no `contracts_found` or `vcs_status`.
- **§5.12 did not close**: 126 minimised + 34 unreproduced + 309 not claims
  about an input = 469, three short of 472 (the QA report read 473 and 470 —
  the same three-row gap, a site carrying two rows with different messages
  counted once in the partition and twice in the findings sidecar). 132 of the
  160 execution findings are `unknown` or the budget report, all of them
  minimised: 723 inputs tried for 126 counterexamples. A minimal input could
  contain `?` without a word of explanation.
- **The console had no findings total and no severity counts** (`findings`
  was not a console line at all), and §2.1's packages table titled a column
  "Findings" whose cell is the count of finding OBSERVATIONS before
  de-duplication (thousands, where the family table says 472).

#### What was repaired

- `src/app/interp.mbt` (S1): `Interp` carries `unmodelled_skips`;
  `is_numeric_value`; a `for ... in` whose range bound or iterable is not
  modelled pushes a `TraceEvent::new(EvUnsupported, ..., "for-in", ...,
  "unmodelled range bound: loop body not executed; ..."` (or "unmodelled
  iterable: ...") and bumps the counter; `SWhile`'s iteration-cap finding is
  `Finding::undecided` ("loop reached the iteration cap, but part of its body
  was not modelled so it may terminate", evidence "iterations=64; unmodelled
  loop body skipped") when a skip happened since the loop was entered --
  otherwise the `certain` finding is unchanged.
- `src/app/abs.mbt` + `src/app/scope.mbt` (S2, S4): the five L2 may-claim
  sources (`FTaintIndex` at `EIndex`, `FTaintAlloc` at `ECall`, negative
  allocation size, `abort`/`panic`/`fail`, `require`/`assert_true`) use
  `add_undecided_finding` (verdict `unknown`) -- severity is unchanged for the
  error families, and `FUnsupported` undecided is `warning` where it was
  `info`. `is_test_helper_file` (`_test.mbt` / `_wbtest.mbt`, backslashes
  normalised) excludes those two sources when the file is a test helper (S4);
  other finding kinds in test files stay.
- `src/app/abs.mbt` (S2, path sensitivity): **call-site premise summaries**.
  `ECall` records each argument's abstract value in a shared
  `AbsContext.premises` table keyed by `callee#index`; `join_premise` joins
  (hulls, never intersects) the intervals seen at every call site;
  `premise_seed` intersects the hull with the parameter's standalone seed; a
  second pass re-analyses a **private** function (`is_exported_func` reads the
  declaration line; a function whose name is shared with another function of
  the module is skipped because the table is keyed by bare name) on the
  narrowed seed, dropping its first-pass findings first
  (`drop_function_findings`). Early returns on a length alias bound the array:
  `refine_length_aliases` propagates a raised lower bound through
  `record_length_bound` (`if n == 0 { return }` then `x[0]`), and it runs only
  when the comparison actually raises the lower bound (an unconditional
  propagation invented `len(cyc) >= 1` out of `i >= 0`). `refine_into` handles
  `OpNe` at an interval end (`if n == 0 { return }`), and `OpDiv` uses
  `[al/bh, ah/bl]` when the dividend is non-negative and the divisor's lower
  bound is positive (the old formula flipped the interval for
  `n[2,max] / d[1,max]`, losing the premise).
- `src/app/relation.mbt` + `src/app/abs.mbt` (S3): `@prod:` and `@nonzero:`
  relations. `SLet`/`SAssign`/`SAssignOp` record the product of purely-name
  factors (`collect_prod_factors`, `prod_is_pure_names`,
  `record_product_fact`) and drop facts about the assigned name;
  `abs_join_state` prunes and `abs_widen` drops product/nonzero keys whose
  cell values differ; `SFor` (`for i = init; i < bound; i = i + k`, `init >= 0`,
  `k` a positive literal) and `SForIn` (`for i in start..<b`, `start >= 0`)
  inject `@nonzero` for the bound name and every factor of its product
  (`inject_for_nonzero`, `inject_range_nonzero`, `for_step_increases`,
  `step_rhs_adds_binder`, `is_positive_int_literal`); `abs_binop` takes its
  two operand expressions and skips `eva_check_divzero` for `/` and `%` when
  the divisor is a name with `is_known_nonzero`.
- `src/app/value.mbt` (S3, counterexamples): `array_candidates` tries
  **`[-1, 0, 1, 5]`** for an integer array (the negative index comes first, so
  a minimal input for a guarded or unguarded index is `indices = [-1, 0, 1]`
  rather than a value that cannot show the negative-index defect), and a
  nested array synthesises its candidate elements recursively from the inner
  type (dropping empty inner arrays). `array_element_type` reads the inner
  type.
- `src/app/minimize.mbt` + `src/app/report.mbt` +
  `scripts/qa/counterexample_report.mjs`, `counterexamples.mjs`,
  `selfscan_register.mjs` (S6): `requested` is the number of dynamic rows
  (`unique_findings_exact`, deduplicated by family, place, function AND
  message, the way the findings sidecar is); a row whose verdict is `unknown`
  or whose kind is `FBudget` is not attempted (counted apart as
  `not_minimised = requested - minimised - without - skipped`); §5.12 states
  the not-minimised count and adds the `?` note; the check scripts assert
  `minimised + without + notMinimised + skipped == requested` and
  `requested + notInput == findings.length`, and a zero-without report is
  read as the empty list it is. The now-unused private `site_key` is deleted.
- `src/command/command.mbt` (S5, S7): `l3_status_of` (`not_run`, `failed`,
  `unknown`, `skipped_no_contracts`, `proved`, `no_verification_conditions`);
  the summary JSON gains `contracts_found` and `vcs_status` (renamed from the
  draft's `contracts` / `l3_status`), `findings_error`, `findings_warning`,
  `findings_info`, `findings_certain`, `findings_unknown`, `findings_dynamic`,
  `findings_abstract`, `findings_budget`, `cfg_functions`, `cfg_universe`,
  `unsupported_functions`, a `families` object (`total` / `certain` /
  `unknown` per rule) and a `counterexamples` object (`requested`,
  `reproduced`, `unreproduced`, `not_minimised`, `not_input`, `skipped`,
  `tried`); the console prints `findings`, the severity and verdict
  distributions, one `family\t<CODE>\ttotal=<n>\tcertain=<c>\tunknown=<u>`
  line per family, `cfg_functions\t<covered>/<universe>`,
  `unsupported_statements` / `unsupported_expressions` /
  `unsupported_functions`, the counterexample counts, `contracts_found` and
  `vcs_status`; `--contracts-template` writes
  `<out>/<stem>_contracts_template.txt` (a `#`-headed `//@ requires true` /
  `//@ ensures true` block per function, ranked by error-finding count, at
  most 20, skipping functions that already carry a `//@` contract);
  `--max-cfg-functions 0` means every function; the findings JSONL gains
  `"entry": "executed" | "standalone_synthesized"` and the counterexamples
  JSONL gains `"unknown_args"`; `report.mbt` §2.1 renames the column
  `Finding observations` and its note says the column counts observations
  before de-duplication; §5.12 gains a two-column `Reconciliation` table
  (findings in the report, execution findings requested, not claims about an
  input, minimised, unreproduced, not minimised, skipped, with two `Check`
  rows) so the partition adds up in the report itself.
- `src/app/cfg.mbt`: `functions_with_unsupported` counts the functions whose
  body contains an `SUnsupported` statement or an `EUnknown` expression
  (610 on causalnex, against 16 unsupported statements and 37 unsupported
  expressions).
- `src/app/report.mbt` (§5.10 bound, found by the gate): `undecided_section`
  takes `cap~` (default 300) and bounds its table the way every other
  findings table is bounded: the count line stays the whole set, a marker
  row `(truncated: showing the first N of M claims)` and a note say the
  `_findings.jsonl` sidecar holds the rest. S2 turned the L2 may-claims
  `unknown`, and listing every undecided claim unbounded took the doubleML
  module report from **410,818 B** (round-9 binary) to **734,240 B**, 323,743
  B of it §5.10 alone, over the 512 KB A12 ceiling. After the bound:
  **445,944 B**, and the full run **933,275 -> 603,824 B**; `e2e.mjs` 70/70.
- `scripts/qa/counterexample_report.mjs` + `counterexamples.mjs` (published
  compatibility, found by the gate): `parseProseCounts` reads an absent
  "findings were not minimised" sentence as `null` -- an artefact from before
  the not-minimised accounting -- and the checker validates such an artefact
  against its own contract (site counts, `notMinimised` 0, the row-sum check
  skipped), so the published 0.1.48 report passes 17 checks and the new
  report 19; `published_items.mjs --registry-only` PASS (16 passed).
- `src/app/qa_round10_wbtest.mbt` (new, **14** tests): S1 two, S2 three (two
  of them the follow-up: an early return on a length alias bounds the array,
  and a private callee narrows to its call-site premise), S3 five (the
  follow-up adds a guard on `row.length()` that observes the read inside),
  S4 two, S6 two. `verdict_wbtest.mbt`'s "certain" pin uses a certain division
  by zero now (`x / (2 - 2)`), and the file gains one wbtest for the §5.10
  bound.
- `src/app/selfscan_guards_wbtest.mbt`: the register headline is **276**
  claims (was 269), `BUDGET-EXCEEDED` **145** (was 137), rows 106 (was 104):
  `cfg.mbt expr_has_unknown` adds 5 `BUDGET-EXCEEDED` claims, `value.mbt
  array_candidates` adds 1, and `abs.mbt sat_inc`'s `INTEGER-OVERFLOW` row is
  gone; the narrative paragraph records the move.
- `src/app/pkg.generated.mbti` gains `functions_with_unsupported` (`moon info`
  run); the `AbsContext` row also lists `premises`. `moon test src/app` reads
  **592 passed, 0 failed** on native, wasm and js (**577 -> 592**); `moon
  check` warnings **105 / 105 / 117**, 0 errors (unchanged).
- Measurement binary `_build/native/debug/build/src/cli/cli.exe`, SHA-256
  `21F3C68F2EB3A76ECEB503EFF740BEB85B191D862571FB4D56396D687FDCF5E6`
  (2,483,712 bytes).

#### MEASURED, ON ONE VARIABLE: causalnex, after

Same command, same tree, the round-10 binary against the round-9 binary:

| what | before | after |
| --- | ---: | ---: |
| findings | 472 | 409 (-63) |
| of which abstract (L2) | 312 | 249 (-63) |
| error / warning / info | 364 / 104 / 4 | 327 / 82 / 0 |
| certain / unknown | 341 / 131 | 209 / 200 |
| trace events | 1,454,130 | 1,500,841 (+46,711) |
| steps | 215,521 | 215,697 (+176) |
| files / functions / statements | 114 / 1,975 / 13,961 | unchanged |
| `contracts_found` / `vcs_status` | (absent) | 0 / `not_run` at level 2; 0 / `skipped_no_contracts` at level 3 |
| `cfg_functions` / unsupported statements / expressions / functions | not printed | 600 / 1,427; 16 / 37 / 610 |

Rule|verdict after: `BUDGET-EXCEEDED` 71 unknown, `INFINITE-LOOP` 1 unknown,
`TAINT-INDEX` 23 certain + 128 unknown, `TAINT-INDEX-RANGE` 9 certain
(warning), `INTEGER-OVERFLOW` 64 certain, `INDEX-OOB` 106 certain,
`DIVISION-BY-ZERO` 6 certain, `INVALID-CAST` 1 certain (warning).

- **S1**: `INFINITE-LOOP` `src/datagen/core.mbt:477` certain -> unknown, the
  message "loop reached the iteration cap, but part of its body was not
  modelled so it may terminate"; the `for-in` skip events account for the
  trace-event rise.
- **S2**: 75 L2-abstract `TAINT-INDEX` rows certain -> unknown (`TAINT-INDEX`
  certain 96 -> 23; unknown 59 -> 128; 151 rows in total). The path-sensitive
  part removes the `gp_index` false claims (`x[0]` after `if n == 0 { return }`
  is no longer `INDEX-OOB`), and the guarded read in `select_columns`
  (`ix >= 0 && ix < row.length()`) is a **warning** `TAINT-INDEX-RANGE` whose
  message says the observed index was inside the array, not an error; the
  counterexample for it is `data=[[0]]`, `indices=[-1, 0, 1]`. The
  `array_split` `DIVISION-BY-ZERO` at `kernel.mbt:525,526` is gone too (the
  call-site premise gives `n_splits >= 1`); the sound `OpDiv` interval adds
  four interval may-claims (`gp_index:363`, `array_split:530,532,536`
  `INTEGER-OVERFLOW`), because it no longer assumes the divisor's lower bound
  equals its upper bound.
- **S3**: 4 `DIVISION-BY-ZERO` gone (`wrappers.mbt:387,414,415`,
  `notears.mbt:281`); 12 -> 6, and all six left are in `*_test.mbt`.
- **S4**: 27 rows gone -- 23 `RANGE-VIOLATION` and 4 `UNSUPPORTED`, all in
  `*_test.mbt`; `RANGE-VIOLATION` 23 -> 0 and `UNSUPPORTED` 4 -> 0.
- **S6**: §5.12 reads **28** minimised of **160** execution findings, **4**
  unreproduced, **128** not minimised, **249** not claims about an input,
  **0** left out by the limit, **155** inputs tried. 28 + 4 + 128 + 0 = 160;
  160 + 249 = 409; the sidecar has 28 rows, and four of them carry
  `unknown_args` where an argument is `?`.
- **S5 / S7**: the summary carries `contracts_found: 0`, `vcs_status:
  "not_run"` at level 2 (`skipped_no_contracts` at level 3), `findings_error:
  327`, `findings_warning: 82`, `findings_info: 0`, `findings_certain: 209`,
  `findings_unknown: 200`, `findings_dynamic: 160`, `findings_abstract: 249`,
  `findings_budget: 71`, `cfg_functions: 600`, `cfg_universe: 1427`,
  `unsupported_functions: 610`, a `families` object with each rule's
  `total` / `certain` / `unknown`, and `counterexamples: {requested: 160,
  reproduced: 28, unreproduced: 4, not_minimised: 128, not_input: 249,
  skipped: 0, tried: 155}`; the console prints them plus one
  `family` line per rule, the three unsupported counts and `cfg_functions`;
  §2.1's column is `Finding observations` with its note; §5.12 carries the
  reconciliation table. `--contracts-template` wrote a template file with
  both `//@ requires` and `//@ ensures` for the top 20 error-bearing
  functions.

#### Self-scan and register

New tree + new binary (`_build/qa/r10_v4_self2/*_summary.json`, level 3):
**94 files, 1,693 functions, 14,396 statements, 1,137,282 trace events,
285,124 steps, L2 136, findings 333, dead 0, unreachable 0, infinite-loop 2,
taint sinks 31, range_vars 615**, VCs **2 / 1 / 3**, `unsupported_statements`
**4** (unmodelled expression 4), `unsupported_expressions` **12** (string
interpolation 4, unmodelled expression 8), `unsupported_functions` **323**,
`cfg_functions` **600 / 1,101**; findings error 171 / warning 160 / info 2,
certain 143 / unknown 190, `contracts_found` 4, `vcs_status` `failed`. Six
runs read **5,413 / 2,489 / 3,670 / 2,494 / 2,511 / 4,251 ms** -> range
**2,489-5,413 ms**, min **2,489 ms**, identical counts on all six (the clock
is the noisy cell, not a count).

The move from the previous row (93 files, 13,761 statements, 1,012,245
events, 271,476 steps, 137 L2, 326 findings) is the round's own source:
**+1 file, +50 functions, +635 statements**, events **+125,037** (the skipped
`for-in` bodies now record one `EvUnsupported` event each, and the new code
is read and run), steps **+13,648**, range_vars **591 -> 615** (+24),
findings **326 -> 333** (+7: two step-budget claims from `relation.mbt` and
the new `cfg.mbt` / `value.mbt` helpers' `BUDGET-EXCEEDED` claims against the
removed `abs.mbt sat_inc` overflow), L2 **137 -> 136**.

`node scripts/qa/selfscan_register.mjs`: **PASS (221 passed, 0 failure(s))**;
register **276** claims (was 269; `BUDGET-EXCEEDED` 137 -> 145, the removed
`abs.mbt sat_inc` `INTEGER-OVERFLOW` row and the new `cfg.mbt` /
`value.mbt` rows), **106** rows (was 104). `selfscan_register_falsify.mjs`:
**PASS (11 passed, 0 failures)**. `counterexamples.mjs`: **PASS (50 passed,
0 failure(s))**; `counterexamples_falsify.mjs`: **PASS (17 passed, 0
failures)**.

#### Corpus measurement, single variable (70 projects)

Baseline = round-9 binary (`_build/qa/selfR9/cli.exe`, prefix
`11B9DFB5E851CAF6`); new = the final this-tree binary, same snapshot
`corpus-snap-2026-12-12`, same `--funnel` command. The final recount
(`_build/qa/round10_v4_final.txt`) was measured after the follow-up changes.

- files **1,138**, functions **11,501**, statements **79,192**,
  `unsupported_statements` **255**, `unsupported_expressions` **1,015**
  unchanged on all 70 projects.
- findings **1,878 -> 1,797** (-81; 23 projects differ, 47 same); abstract
  findings **1,231 -> 1,151** (-80); dead 0, unreachable 1, infinite-loop 7,
  taint sinks 345 unchanged.
- trace events **3,692,141 -> 3,716,755** (+24,614; 66 up, 4 same); steps
  **716,065 -> 715,361** (-704; 4 projects differ). The counterexample
  candidate change also moves the L1 dynamic layer on five projects (the
  negative integer candidate is tried; `moonbit_WireShark` accounts for the
  -700 steps).
- Against the round-10 draft (before the follow-up changes: findings 1,865,
  abstract 1,218, events 3,724,267, steps 716,061) the follow-up removes a
  net **68** findings in 23 projects and adds one (`moonbit_Valgrind`
  40 -> 41), with **-7,512** events on five projects and **-700** steps on
  one. The losses are the call-site premise and early-return refinements
  (23 projects, net -68); the 47 other projects read the same findings as
  the draft.

#### Ecosystem baseline rewrite

`ecosystem_regression.mjs --write-baseline` on the same pinned versions
(`measured_on` 2026-12-16, toolchain `moon 0.1.20261207 (454d7df 2026-12-07)`),
then `ecosystem_regression.mjs` **PASS (3 comparisons, 0 differences)** and
`ecosystem_regression_falsify.mjs` **PASS (16 assertions, 0 failures)**.

- `moonbitlang/x@0.5.9`: findings **306 -> 295** (-11: `RANGE-VIOLATION`
  6 -> 2, `INTEGER-OVERFLOW` 55 -> 48), abstract findings 214 -> 203, error
  260 / warning 33 / info 2, events **643,858 -> 643,696** (-162), steps
  **78,837 -> 78,778** (-59), range_vars **222 -> 220**; `TAINT-INDEX` 76,
  `TAINT-ALLOC` 24 and `INDEX-OOB` 103 unchanged in count.
- `moonbitlang/async@0.22.11`: findings **197 -> 173** (-24: `RANGE-VIOLATION`
  16 -> 8, `INDEX-OOB` 14 -> 8, `INTEGER-OVERFLOW` 33 -> 26, `TAINT-ALLOC`
  36 -> 35, `TAINT-INDEX` 31 -> 29), abstract 104 -> 81, error 111 / warning
  58 / info 4, events **273,631 -> 274,312** (+681), steps **26,354 ->
  26,200** (-154), range_vars 98 -> 96, taint sinks 34 -> 33.
- `moonbitlang/lexer@0.4.5`: findings **4 -> 3** (`RANGE-VIOLATION` 1 -> 0),
  abstract 3 -> 2, error 2 / warning 0 / info 1, events **11,156 -> 11,161**
  (+5), steps 2,113 and range_vars 7 unchanged.

#### WHAT THIS ROUND DOES NOT CLOSE

Caller linkage (a tainted parameter that every call site passes a legal
value for, e.g. `drop_program_path` called only with `count = 1`) is not
implemented: the L2 claims are still per-function may-claims, now with the
`unknown` verdict. The call-site premise pass narrows only a **private**
function whose name is unique in the module and whose call sites are direct
`ECall`s — a method call, a callback or a test block is not sampled — and a
shared name is never narrowed. `TAINT-INDEX` stays an error family -- the
fail-closed policy is unchanged -- so an undecided index still reads as an
error with `verdict: unknown`. `--contracts-template` writes starting
contracts only; it does not generate VCs automatically, and a contract-less
module at L3 reads `contracts_found: 0` / `vcs_status: skipped_no_contracts`.
The six `DIVISION-BY-ZERO` left in `*_test.mbt` stay because S4 filters only
the two assertion-helper sources. `array_split` no longer divides-by-zero at
`kernel.mbt:525,526`, but its `chunk.push(data[j])` still carries a
`TAINT-INDEX unknown` and an `INDEX-OOB certain` (`j` `[0,2147483646]` against
length `[0,2147483647]`), and the four `INTEGER-OVERFLOW` may-claims the
sound `OpDiv` interval adds at `gp_index:363` and `array_split:530,532,536`
stay because the correlation `n_splits = n / max_chunk_size + 1` is not
modelled. S4 is a file-suffix filter: other families in test files are still
reported. S1 records the skipped `for-in` body but does not model it; the
iteration cap stays 64. S6 minimises each minimisable row on its own (no
grouping by site) and does not bundle `not_minimised` into the
`MinimizeResult` struct (it is derived: `requested - minimised - without -
skipped`, so the published struct does not change). The self-scan still reads
`vcs_status: failed` (1 failed VC: `get_negative` index-bounds in the fixture;
`contracts_found` 4); that is the fixture's deliberate failure, now visible in
the console instead of three zeros. No version bump was made in this round;
`v0.1.48` stays tagged; the generated interface gains
`functions_with_unsupported` and `AbsContext.premises`. Every count is in
`docs/qa/STATUS_2026-12-13.md` §21.

### The QA round of 2026-12-15, eighth pass — the pipe operator is a call

One question, asked of the tree 0.1.48 shipped: **MoonBit spells a pipeline as
`x |> f` — where did the parser stop short of the language it reads?**

#### What was measured first

MEASURED with the toolchain (`moon 0.1.20261207`, `454d7df 2026-12-07`,
`moonc v1.0.0-rc2+ca74ebe6d`, 2026-12-04): `1 |> twice` is `2`; `1 |> twice |>
twice` is `4` (left-associative); `1 + 2 |> twice` is `6` (`(1 + 2) |> twice`,
the pipe binds below every binary operator); `1 |> mix(5)` is `15` (the piped
value is the FIRST argument); `1 |> (twice)` compiles and is `2`; `1 |> twice
== 2` and `1 |> twice + 1` are both rejected — `Error: [4101] ... Unsupported
expression after the pipe operator.`; `1 |> twice(2)` is read as `twice(1, 2)`
and fails on arity (`[4080]`); `1 |> @builtin.ignore` is syntactically
accepted (it fails only on the missing import of `builtin`), so a qualified
name can sit after the pipe even though the parser does not model that shape
here.

The lexer already produced `|>` as one `TOp` token (`lexer.mbt:447`); the
parser had no rule for it, so the statement level's tail swallow folded the
whole statement into one `unmodelled expression` gap, and the value that
crossed the pipe was never evaluated and the call after it never seen.

On the 70-project corpus snapshot (1,138 files) the source holds **102** `|>`
operators in **23 files** across **5 projects**: `moonbit_EvolvedValueAnalysis`
37, `moonbit_ThreadSanitizer` 35, `moonbit_AddressSanitizer` 22,
`moonbit_Falco` 6, `moonbit_ApplicationVerifier` 2. **89** sit on the same line
as both operands, **13** start a line (a multi-line call whose closing `)` ends
the line before `|>`, all in `ThreadSanitizer`: `sync.mbt:106,274,380,502,590,651`,
`thread.mbt:112,137,343`, `channel.mbt:62`, `deadlock.mbt:37`,
`memory.mbt:181`, `replay.mbt:222`), and **0** end a line. Every right-hand
side is a plain function name: `ignore` 96, `map_optional_bool_to_json` 2,
`map_bool_to_json` 2, `and_unknown_to_json` 1, `or_unknown_to_json` 1.

#### What was repaired

- `src/app/parser.mbt`, `parse_expr` (at `min_prec == 0` only): a `|>` is read
  as a call — `left |> f` becomes `ECall(f, [left])`, `left |> f(a)` becomes
  `ECall(f, [left, a])` (the toolchain's argument order), the right-hand side
  is one `parse_unary`, and the loop's `continue` makes a chain
  left-associative. An operand that is neither a name nor a call is declared:
  `note_unsupported_expression("unmodelled expression")` and
  `EUnknown("pipe")` (the toolchain rejects such operands; a qualified
  `@pkg.f` parses as a field and is declared the same way). A newline
  continues the expression when the next line starts with `|>`
  (`P::next_line_starts_with_pipe`, the same 64-token look-ahead as
  `next_line_starts_with_dot`), and `swallow_expr_tail`'s continuation check
  became `dot || pipe` so an unmodelled tail stays one statement. The doc
  comment's unruled-operator list is now `as`, `..`.
- `src/app/pipe_operator_wbtest.mbt` (new, **11** tests, 3 helpers; 14
  functions, 92 statements): the simple call, the call with arguments and its
  argument order, a two-link chain, the precedence over `+`, a multi-line call
  followed by a line-start `|>`, a pipe inside an interpolation hole, a pipe
  in a `match` arm body and in a guard (0 gaps, arm and guard rendered as
  calls), `x |> (twice)`, the negative controls `a | b` and `a || b` (still
  `EBin`), the declared gap for `x |> @builtin.ignore` (1 unmodelled
  expression, 0 statement gap, no parse issues), and `let x = v as Int\n |>
  ignore` (a tail continuing on a `|>` line still ends as 2 statements, 1
  statement gap and 1 expression gap).
- `src/app/qoder_round_wbtest.mbt` F5 and `src/app/repair_test.mbt` pin the
  unmodelled-tail property with `as` now (`|>` is a call), and the comments
  say so.
- `src/app/selfscan_guards_wbtest.mbt`: the register headline is **269**
  claims (was 270) and `BUDGET-EXCEEDED` **137** (was 138). The one removed row
  is `parser.mbt P::swallow_expr_tail`: with the new `&& (dot || pipe)`
  condition the abstract interpreter folds the `||` of two unknown guards to
  `false`, the branch is not taken and the loop no longer exhausts its
  2,000-step budget, so the claim the old source produced is gone; the new
  source (`P::next_line_starts_with_pipe`, the new file) adds no claim. The
  narrative section at the top of the file records this.
- `src/app/pkg.generated.mbti` does not change: no public signature moves
  (`moon info` run). `moon test src/app` reads **577 passed, 0 failed** on
  native, wasm and js (**566 → 577**); `moon check` warnings are unchanged
  (105 / 105 / 117, 0 errors).
- The binary that made the measurements below is `_build/qa/selfR9/cli.exe`,
  SHA-256 prefix `11B9DFB5E851CAF6` (full
  `11B9DFB5E851CAF6D92C38C76732ED72D5A29A7066962CE4F53C6FB9AE019E02`). **The
  same source relinks to a different hash**: rebuilding after a touch of
  `parser.mbt` produced different hashes on each relink (observed prefixes
  `11B9DFB5`, `7483F2B0`, `04CFCD6A`, `526C83D6`, `500F8251`, `0ED86569`),
  always at 2,412,544 bytes, while a no-op rebuild keeps the file. The
  published hash names the binary that was measured, not a reproducible
  property of the source tree.

#### MEASURED, ON ONE VARIABLE: the corpus (70 projects)

The baseline binary is the round-8 binary (`_build/qa/selfR8/cli.exe`, SHA-256
prefix `F4AA6E26B8D892FF`), built from the 0.1.48 tree with the `UL`/hex-`_`
fix; the new binary is this tree (`11B9DFB5E851CAF6`). Both ran over the same
corpus snapshot `corpus-snap-2026-12-12`. **5 of the 70 projects** lowered
`unsupported_expressions` (the other 65 unchanged on every counter), and **2
findings sidecars differ**, the other 68 identical:

| project | statements | unsup stmts | unsup expr | events | steps | findings |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `moonbit_AddressSanitizer` | 0 | −22 | −22 | +42 | 0 | 0 |
| `moonbit_ApplicationVerifier` | 0 | −2 | −2 | 0 | 0 | 12 → 13 (+1) |
| `moonbit_EvolvedValueAnalysis` | 0 | −37 | −37 | +462 | 0 | 0 |
| `moonbit_Falco` | 0 | −1 | −1 | +523 | 0 | 12 → 12 (0; +2 / −2) |
| `moonbit_ThreadSanitizer` | −13 | −26 | −26 | +43 | −1 | 0 |

Totals: files **1,138** and functions **11,501** unchanged; statements
**79,205 → 79,192** (−13; 0 up, 1 down, 69 same); `unsupported_statements`
**343 → 255** (−88; 0 up, 5 down, 65 same); `unsupported_expressions`
**1,103 → 1,015** (−88; 0 up, 5 down, 65 same); findings **1,877 → 1,878**
(+1); abstract findings **1,230 → 1,231** (+1); dead **0**, unreachable **1**,
infinite-loop **7** and taint sinks **345** unchanged; trace events **3,690,071
→ 3,692,141** (+1,070; 4 up, 0 down, 66 same); steps **716,066 → 716,065** (−1;
0 up, 1 down, 69 same).

Shapes: `unmodelled expression` **368 → 280** (−88); `arrow lambda` 220,
`catch handler` 35, `noraise handler` 12, `string interpolation` 468 unchanged.
Sum **1,015** = `unsupported_expressions`, and `unsupported_expressions ==
sum(shapes)` holds **70/70** on both sides. Statement shapes: unmodelled
expression **333 → 245** (−88), enum 1, struct 5, for-header 4 (sum **255**).

- **The 88 removed `unmodelled expression` gaps, attributed line by line.** A
  probe that prints every expression gap was run with both binaries
  (`_build/qa/r8_gaps_new.txt` for the baseline and `_build/qa/r9_gaps_new.txt`
  for this tree): **removed 88, added 0**, all `unmodelled expression`, and
  every removed row lies within 2 lines of a `|>` (0 outside). By project:
  `EvolvedValueAnalysis` 37, `ThreadSanitizer` 26, `AddressSanitizer` 22,
  `ApplicationVerifier` 2, `Falco` 1.
- **The 102 pipe sites are fully accounted for: 88 removed gaps + 14 the old
  parser never counted.** 9 in `ThreadSanitizer` sit inside arrow-lambda block
  bodies the parser skips whole (7 in `mbtsan_test.mbt:166,170,344,349,390,394,430`,
  whose tests use `t => { ... }`; 2 in `cmd/demo/main.mbt:106,112` in spawn
  closures) and 5 in `Falco` are `match` arm expression bodies
  (`expr.mbt:109,111,119,121,143`): the arm reader calls `parse_expr` and
  clamps the cursor to the arm body's end, so the tokens after `|>` were
  silently dropped with no gap row. The 6th Falco pipe (`expr.mbt:160`, inside
  a block arm) is the project's one removed gap.
- **The statement column moves only in `ThreadSanitizer`, and only by the 13
  line-start pipes.** Each `|>` on a line of its own used to be a statement of
  its own (`parse_stmt` read the `|>` as an unknown expression and swallowed
  the rest as an `unmodelled expression` tail), and it is the continuation of
  the statement above now: −1 per site, net −13; the 13 same-line pipes in
  `ThreadSanitizer` were already one statement. The 9 skipped `ThreadSanitizer`
  pipes and the 5 silent `Falco` arm-expression pipes change nothing.
- **In `ThreadSanitizer` the old gaps came in pairs.** Each pipe that the old
  parser read also added one statement-level `note_unsupported` (the gap
  above), so its 26 removed expression gaps = 13 from the line-start pipe
  statements + 13 same-line pipes whose tail swallow closed their statement's
  call; `unsupported_statements` falls by the same 26.

Findings sidecars: **68 identical, 2 different**. Gained rows by rule:
`BUDGET-EXCEEDED` **2**, `INTEGER-OVERFLOW` **1** (**3** rows); lost:
`BUDGET-EXCEEDED` **2** (**2** rows). Net **+1** = 3 − 2.

- **`moonbit_ApplicationVerifier` +1** (12 → 13): `INTEGER-OVERFLOW` (L2-EVA,
  certain, `result [-2147483648,4294967293] vs type
  [-2147483648,2147483647]`) on `Arena::fill` `heap.mbt:241` — the line is
  `self.raw_write(start + i, value) |> ignore` inside `for i in 0..<length`.
  The call is modelled now, so `start + i` is evaluated for the first time and
  enters the range analysis; `abstract_findings` +1.
- **`moonbit_Falco` net 0** (12 → 12, +2 / −2): +1 `BUDGET-EXCEEDED` on
  `eval_expr` `expr.mbt:116` and +1 on `expr.mbt:117`; −1 `BUDGET-EXCEEDED` on
  `eval_bool_operand` `expr.mbt:232` and −1 on `expr.mbt:237`. The five
  arm-expression pipes (the `And`/`Or`/`Compare` arms) are modelled now and
  their calls are entered, so the step budget is reached in `eval_expr`
  instead of in `eval_bool_operand`; project events +523.

#### THE SELF-SCAN AND THE REGISTER

On this tree: **93 files, 1,643 functions, 13,761 statements, 1,012,245
events, 271,476 steps, 137 L2 findings, 326 findings, 0 dead, 0 unreachable,
2 infinite-loop, 31 taint sinks, 591 range_vars**, `unsupported_statements`
**4** (unmodelled expression 4), `unsupported_expressions` **10** (string
interpolation 4, unmodelled expression 6; sums to 10; catch handler 0,
`noraise handler` 0, arrow lambda 0, `if-expression` 0); `match_inventory`:
statements **685**, expressions **274**, arms **3,153**, guards 0, alternatives
119, bindings **2,447**; VCs **2 / 1 / 3**. The six self-scan runs read **4,141
ms** to **5,685 ms** (4,141 / 5,685 / 4,202 / 4,245 / 4,395 / 4,388 ms) with
identical counts.

**The difference is the round's own source, and both binaries agree on this
tree.** The previous binary (`_build/qa/selfR8/cli.exe`) on this same tree
reads every count above identically (the tree holds no `|>` operator in its own
code; the new test file's pipes sit inside its test strings), so the move from
the previous row (92 files, 13,647 statements, 1,003,433 events, 269,837 steps,
137 L2, 327 findings) is new source only: **+1 file, +15 functions, +114
statements** — **92 statements and 14 functions** and a match inventory of 11
statements, 7 expressions, 37 arms, 20 bindings in
`src/app/pipe_operator_wbtest.mbt` scanned alone (1 file, 14 functions, 92
statements, 81 events, 13 steps, 0 findings) plus **22 statements, 1 function
(`P::next_line_starts_with_pipe`), 1 expression, 3 arms, 3 bindings, range_vars
59 → 62 and findings 28 → 27** in `src/app/parser.mbt` scanned alone (**1,580 →
1,602** statements, 90 → 91 functions); **+8,812 events, +1,639 steps, −1
finding** (the `swallow_expr_tail` budget claim), L2 **137** unchanged; sinks
31 unchanged.

`node scripts/qa/selfscan_register.mjs`: **PASS (217 passed, 0 failure(s))**.
The register is **269** claims (was 270; `BUDGET-EXCEEDED` 138 → 137, the other
families unchanged: `INTEGER-OVERFLOW` 64, `TAINT-INDEX` 36, `INDEX-OOB` 26,
`INVALID-CAST` 3, `TAINT-INDEX-RANGE` 2, `DIVISION-BY-ZERO` 1), **104** rows.
`selfscan_register_falsify.mjs` passes **11** assertions, 0 failures.

#### ECOSYSTEM

`ecosystem_regression.mjs` on the same pinned trees: all three move, each
attributed by a per-file statement probe (`_build/qa/r9_stmt_x_diff.txt`,
`r9_stmt_async_diff.txt`, `r9_stmt_lexer_diff.txt`) and a gap-row diff
(`_build/qa/eco_old_gaps.txt` vs `eco_new_gaps.txt`).

- `moonbitlang/x@0.5.9`: statements **10,618 → 10,616** (−2),
  `unsupported_statements` **199 → 196** (−3), `unsupported_expressions`
  **504 → 506** (+2; shapes now arrow lambda 314, catch handler 2,
  `if-expression` 1, string interpolation 32, unmodelled expression 157),
  events **644,882 → 643,858** (−1,024), steps **79,093 → 78,837** (−256),
  findings 306, abstract 214, sinks 58 and range_vars 222 unchanged (sidecar
  byte-identical). The tree holds 5 code pipe sites: `crypto/simd.mbt:148,149`
  (a three-statement chain becomes one statement, −2 statements; −2 statement
  gaps; the first right-hand side is `@v128.v128_xor(vector_mask)` — a method,
  declared gap at :148 — the second is `value => { ... }` — arrow lambda gap
  at :149 plus a pipe gap at :149: the two old unmodelled rows become
  unmodelled :148, arrow lambda :149, unmodelled :149, +1 gap),
  `crypto/utils.mbt:54` (`... |> Int32::unsafe_to_char` inside a call
  argument: the old reader hit `|>` and skipped to the closing `)` silently,
  the new one declares 1 gap, +1), `stack/deprecated.mbt:48` (`|> @list.from_iter()`:
  the same single gap row at :48, one fewer statement gap), and
  `path/posix/path.mbt:222` (inside a `{ ... }` block that `parse_primary`
  skips whole as a struct literal, unchanged in both binaries).
- `moonbitlang/async@0.22.11`: statements **7,786 → 7,776** (−10),
  `unsupported_statements` **894 → 877** (−17), `unsupported_expressions`
  **1,518 → 1,504** (−14; shapes now arrow lambda 312, catch handler 1,
  `if-expression` 1, string interpolation 450, unmodelled expression 740),
  events **273,255 → 273,631** (+376), steps **26,317 → 26,354** (+37),
  findings 197, abstract 104, sinks 34 and range_vars 98 unchanged (sidecar
  byte-identical). The 10 removed statements are in 5 files: 6 line-start
  pipes in ordinary statements become continuations (`run_test.mbt:142,144,148`
  −3; `fs/utils.mbt:26` −1; `internal/event_loop/process.mbt:51` −1;
  `socket/udp.mbt:568` −1) and 2 line-start pipes in `try` statements
  (`shell/pipeline_test.mbt:162,171`) lose 2 statements each (−4): there the
  old parse read three statements (`...output()`, `|> ignore`, `catch {...}
  noraise {...}`) where the new one reads one. The 14 removed expression gaps
  are 10 unmodelled — the line-start pipes in `run_test.mbt:142,144,148`,
  `pipeline_test.mbt:162,171`, `socket/udp.mbt:568`,
  `internal/event_loop/process.mbt:51` (7 rows) plus same-line pipes in
  `io/writer_test.mbt:97`, `internal/event_loop/fs.mbt:327,338` (3 rows) — and
  **4 catch handler** gaps (`shell/glob_test.mbt:182,193`,
  `shell/lines_test.mbt:50,62`). In `try e |> ignore catch { ... }` the pipe's
  right-hand side is read by `parse_postfix`, which reads the `catch` /
  `noraise` clauses as arms (`ECatch`, no gap); because that right-hand side
  is an `ECatch` and not a name or a call, the pipe declares one unmodelled
  expression row at the end of the handler block — the same row the old
  tail-swallow produced at that line. `fs/utils.mbt:26` keeps its row at the
  same line for the same reason (its right-hand side is a qualified name,
  `FileKind::from_fd_util_file_kind`, read as a field). The other line-start
  pipes in the tree (`examples/http_file_server/main.mbt:97,105`,
  `group_defer_test.mbt:120`, `process/cancel_test.mbt:164,185`,
  `process/redirect_test.mbt:29,37`, `protect_from_cancel_test.mbt:107,173,210`)
  sit inside arrow-lambda block bodies the parser skips whole, so they move
  nothing.
- `moonbitlang/lexer@0.4.5`: statements 437, `unsupported_statements` 75,
  events 11,156, steps 2,113 unchanged; `unsupported_expressions` **75 → 77**
  (+2; unmodelled expression **65 → 67**), findings 4, sinks 1 and range_vars 7
  unchanged (sidecar byte-identical). Both new gaps are global `let`
  initialisers whose `[...] |> @hashmap.from_array()` / `|> @hashset.from_array()`
  sits on the continuation line (`keywords.mbt:62,70`): the old parser stopped
  at the newline and the top-level loop skipped the pipe tokens silently, the
  new one reads the continuation and declares the pipe's right-hand side (a
  method) as 1 gap each.

The baseline was rewritten deliberately with `--write-baseline` on the same
pinned versions (`measured_on` 2026-12-15, toolchain `moon 0.1.20261207
(454d7df 2026-12-07)`), after which `ecosystem_regression.mjs` reads **PASS
(3 comparisons, 0 differences)** and `ecosystem_regression_falsify.mjs`
**PASS (16 assertions, 0 failures)**.

#### WHAT THIS ROUND DOES NOT CLOSE

A pipe whose right-hand side is a qualified name or method (`x |> @pkg.f`,
`x |> @list.from_iter()`, `x |> Int32::unsafe_to_char`) is **not** modelled:
the parser reads the right-hand side with `parse_unary`, and a field/method is
not a name or a call, so it stays a declared `unmodelled expression` gap with
an `EUnknown("pipe")` value (the toolchain accepts `1 |> @builtin.ignore`
syntactically; the semantics of those shapes were not measured). A line that
ENDS with `|>` (the operator at the end of a line, operand on the next) is not
treated as a continuation; the corpus has 0 such sites. `|>` inside a construct
the parser already declines to read (arrow-lambda block bodies, struct-literal
blocks) stays unread with the rest of that construct. The corpus still holds
**280** `unmodelled expression` gaps, **220** `arrow lambda`, **35** `catch
handler`, **12** `noraise handler` and **468** `string interpolation` shapes,
and **255** unsupported statements (245 unmodelled expression, 5 struct, 4
for-header, 1 enum). Each count is listed in
`docs/qa/STATUS_2026-12-13.md` §20. No version bump was made in this round;
the tagged `v0.1.48` is unchanged, and no public interface changed (so the
next release's notes carry no new `ExprKind` variant from this pass).

### The QA round of 2026-12-15, sixth pass — the catch handler block is read as arms

One question, asked of the tree the previous round left: **when `catch` or
`noraise` carries a handler block (`e catch { err => ... }`,
`e noraise { b => ... }`), the parser declared one `catch handler` /
`noraise handler` shape and skipped the whole block — how much code was
under that gap, what do the handler arms hold, and does the analysis read
them?**

#### What was measured first, and what it falsified

On the 70-project corpus snapshot, the previous binary declares **615**
`catch handler` shapes and **85** `noraise handler` shapes across **43**
projects; the 27 projects with neither are unchanged on every counter. The
largest are `moonbit_KuiwanCodeSecurity` 139 `catch`, `moonbit_QiAnXin` 51
`catch` + 54 `noraise`, `moonbit_Acunetix` 65, `moonbit_EDR` 23 + 23,
`moonbit_MicrosoftPurviewInformationProtection` 40, `moonbit_ProcMon` 33,
`moonbit_PE-bear` 32, `moonbit_pefile` 24,
`moonbit_BurpSuiteProfessional` 23 and `moonbit_pydbg` 19 — the top five
carry **395** of the 700 (56.4 %) and the top ten **526** (75.1 %). A raw
text scan of the same snapshot (`_build/qa/scan_catch.mjs`) finds **699**
`catch` occurrences followed by a block (697 with `=>` arms, 2 without)
and **89** `noraise` blocks (88 with arms, 1 without), besides 13 `catch`
and 1 `noraise` without a block or unclosed; the binary declares 615
because the old parser never reaches blocks nested inside regions it
already skips, and a statement-form `STry` skips its `catch` without a
shape count. What the handler bodies hold is what the gap hid: pattern
arms whose bodies are blocks carrying statements, calls and checks — for
example Kuiwan's
`@taint.TaintSpecError(message~) => { caught = true; assert_true(message.contains("not valid")) } _ => ()`
and `@orchestrator.ScanError(message~) => { println("error: \{message}") @env.exit(2) } e => ...`.

#### What was repaired

- `ExprKind::ECatch(Expr, Array[MatchArm], Array[MatchArm])`
  (`src/app/model.mbt`; rendered `"<base> catch { ... }"`, with
  `" noraise { ... }"` appended when the `noraise` list is non-empty).
  `parse_match_arms` is a wrapper over a shared
  `parse_arm_block(open, end, true)` (`src/app/parser.mbt`); the shared
  helper counts the `match_inventory` only when its `count_inventory`
  flag is set, so handler arms never enter the `match` inventory. A new
  `parse_handler_arms(open, end)` reads a handler block: with no top-level
  `=>` it is `parse_block`'d into one arm with no bindings (or empty
  arms), otherwise `parse_arm_block(..., false)`; `parse_postfix` (with
  `next_line_starts_with_catch()` swallowing a line break before
  `catch`) bumps `catch`, skips newlines, finds the block end, calls
  `parse_handler_arms`, notes a `catch handler` gap when the block is
  missing or unclosed, reads an optional `noraise` the same way and
  builds the ECatch. The old `catch_clauses()` / `try_catch_tail` /
  `noraise_tail` stay as the fallback for the block-form `try`
  expression, the statement `STry` and the swallow tail.
- Arm guards: a new `P` field `mut stop_arrow_at : Int32` (initial −1)
  stops `parse_postfix` from reading an arm guard's closing `=>` as an
  arrow lambda, and `parse_arm_block` saves, sets to the arm's arrow and
  restores it around the guard. This removes the phantom `arrow lambda`
  shape one per guarded arm, and the double-parsed guard body (an `if`
  inside a guard was counted both as guard and as statement).
- L2 (`src/app/abs.mbt`): `abs_eval` evaluates the base first; `catch`
  arms start from the state and value before the handler
  (`st_before` / `eva_before`) with bindings `ATop` and guard refinement,
  `abs_block_value` runs the arm, an arm that diverges or aborts
  contributes neither state nor value; `noraise` arms start from the
  base's state and value, a single binding takes the base cell and the
  others are `ATop`; the reaching arms join (`abs_join_val` +
  `srcs_union`); when no arm reaches the join, `eva_before` is restored
  and `ATop` returned. `expr_diverges` / `expr_ends_the_program` cover
  ECatch: base not diverging → false; empty catch arms → true; otherwise
  only when every arm diverges or aborts.
- Interpreter (`src/app/interp.mbt`): the base is evaluated first;
  `catch` arms run in order with bindings `VUnknown`, guards evaluated
  and the arm value read (`eval_arm_value`); a normal end takes
  `all_same` / taint merge, a signal parks `p.pending`, sets `stopped`
  and breaks; `noraise` arms bind a single binding to the base value;
  at the end `stopped` → `clean(VUnknown)`, `all_same` →
  `Val::new(first_val, taint)`, otherwise `VUnknown` with the union of
  taints.
- Every walker that already walked expressions sees the handler arms:
  `analyze.mbt` (`index_expr_stmts`, `count_expr_calls`), `cfg.mbt`
  (`expr_has_break_or_return`, `expr_has_gap`), `conc.mbt`
  (`conc_expr_sub_stmts`, `conc_find_spawns_in_expr`,
  `conc_collect_calls_in`, `conc_param_cells_in_expr`), `contract.mbt`
  (`contract_collect_arms`; `subst` / `collect_expr_vcs` stay opaque),
  `ffi.mbt` (`expr_mentions`, `expr_ffi_calls`, `ffi_collect_arm_bodies`),
  `ipc.mbt` (`ipc_find_peek`, `ipc_find_io_call`, `ipc_collect_arm_bodies`,
  `ipc_exprs_in`, `ipc_expr_mentions`), `lockstep.mbt`, `memory.mbt`,
  `ifds_spike_wbtest.mbt` (`spike_taint_of`, `spike_scan_expr`). CFG does
  not turn an ECatch into branch nodes, `stmt_always_exits` is unchanged,
  and `eva` / `relation` / `report` keep their conservative defaults.
- Tests: `src/app/catch_handler_wbtest.mbt` holds **14** tests (**5**
  helpers; 19 functions in the file) pinning the AST shape, a multi-arm
  handler with a guard and a block body, a next-line `catch`, an empty
  handler block, the `noraise` tail, L2 claims inside a handler arm, a
  returning arm not joined, the positive join control, the `noraise`
  single-binding identity, a constant `noraise` arm still joining, and
  the dynamic agree / differ / return / identity cases.
  `src/app/try_catch_wbtest.mbt`'s helper reads `ECatch` and its six
  tests expect 0 gap; `parser_test.mbt`, `match_expr_wbtest.mbt` and
  `if_expr_wbtest.mbt` update the old expectation that a handler is a
  gap. `moon test src/app` reads **561 passed, 0 failed** on native,
  wasm and js (547 → 561). `src/app/pkg.generated.mbti` gains one line:
  `ECatch(Expr, Array<MatchArm>, Array<MatchArm>)`.

#### MEASURED, ON ONE VARIABLE: the corpus (70 projects)

The baseline binary is the round-6 tree (archived `cli-ca31a8a9-base.exe`,
hash prefix `CA31A8A91BFA`); the new binary is this tree (`209338C5FD2049DB`).
Both ran over the same corpus snapshot. **43 of the 70 projects** lowered
their unsupported-expression count — the 27 that did not are the 27 with
no `catch` / `noraise` handler block — and **9 projects' findings sidecars
moved** (6 changed their row count: 4 up, 2 down; 3 changed rows at the
same count), the other 61 are identical:

| project | statements | unsup expr | events | steps | findings |
| --- | ---: | ---: | ---: | ---: | --- |
| `moonbit_MicrosoftPurviewInformationProtection` | 0 | −54 | −5,978 | +51 | 38 → 41 (+7 / −4) |
| `moonbit_Checkmarx` | +2 | −11 | +9 | +2 | 59 → 60 (+2 / −1) |
| `moonbit_pefile` | +37 | −34 | +381 | +360 | 35 → 36 (+5 / −4) |
| `moonbit_ZeroPath` | 0 | −1 | −84 | +5 | 26 → 27 (+4 / −3) |
| `moonbit_Acunetix` | +1 | −75 | −109 | +98 | 7 → 7 (+1 / −1) |
| `moonbit_KuiwanCodeSecurity` | +60 | −160 | −4,068 | −2,252 | 192 → 192 (+6 / −6) |
| `moonbit_PE-bear` | +12 | −29 | +82 | +29 | 71 → 71 (+1 / −1) |
| `moonbit_BurpSuiteProfessional` | +31 | −35 | −5,175 | −672 | 11 → 10 (−1) |
| `moonbit_WireShark` | 0 | −16 | +4,350 | +4 | 215 → 214 (−1) |

Totals: files **1,138** and functions **11,501** are unchanged; statements
**79,021 → 79,286** (+265; 20 up, 1 down, 49 same) and
`unsupported_statements` **557** unchanged on every project;
`unsupported_expressions` **2,184 → 1,313** (−871; 43 down, 0 up, 27
same); findings **1,867 → 1,871** (+4; 4 up, 2 down, 64 same); abstract
findings **1,226 → 1,227** (+1); dead **0**, unreachable **1**,
infinite-loop **8 → 7** (−1); taint sinks **342** unchanged; trace events
**3,681,416 → 3,670,618** (−10,798; 18 up, 14 down, 38 same); steps
**717,864 → 715,766** (−2,098; 28 up, 8 down, 34 same).

Shapes: `catch handler` **615 → 35** and `noraise handler` **85 → 12**;
the arrow lambda **330 → 216** (−114), string interpolation **573 → 468**
(−105) and unmodelled expression **581 → 582** (+1) move with them; sum
**2,184 → 1,313** = `unsupported_expressions`, and
`unsupported_expressions == sum(shapes)` holds **70/70** on both sides
(invariant bad 0/0). Statement shapes are unchanged: unmodelled
expression 547, enum 1, struct 5, for-header 4 (sum 557).

- The **35** remaining `catch handler` shapes are block-form `try`
  expressions in expression position — 34 of them across
  `moonbit_AppContainer` 1, `moonbit_BurpSuiteProfessional` 3,
  `moonbit_CFFExplorer` 2, `moonbit_CIG` 3, `moonbit_EDR` 5,
  `moonbit_Intune` 1, `moonbit_KuiwanCodeSecurity` 10,
  `moonbit_PE-bear` 3, `moonbit_QiAnXin` 1, `moonbit_ShadowCallStack` 2,
  `moonbit_Topsec` 1 and `moonbit_checksec` 2 — plus one match-arm body
  (`moonbit_XFG` `builder.mbt:28`, `None =>` followed by `try { ... } catch`).
  The **12** remaining `noraise handler` shapes are 7 in block-form `try`
  expressions (`moonbit_EDR` 5, `moonbit_Intune` 1, `moonbit_QiAnXin` 1)
  and 5 statement-level `STry` tails (`moonbit_Intune` 2,
  `moonbit_QiAnXin` 3), which the statement form has always skipped
  without a shape count.
- The **arrow lambda −114** is the guard fix: the old parser read each
  guarded arm's closing `=>` as an arrow lambda. The match inventory
  counts **118** guards; per project the arrow drop equals the guard
  count except `moonbit_Ghidra` (4 guards, drop 0 — those 4 are `;`-separated
  same-line arms where the previous arm's `if` body is taken for a guard
  whose expression stops at `{` before the `=>`), and 114 = 118 − 4. A
  minimal probe (`_build/qa/probe_guard_1`) reads `{"arrow lambda":1}` with
  the old binary and none with the new one.
- The **statements +265** are handler arm block bodies, which `parse_block`
  now reads (20 projects up); the single drop is `moonbit_ProcMon` **−2**
  (`engine/engine.mbt:134`), where the guard body of an arm is an `if`
  expression that the old parser counted twice — a probe
  (`_build/qa/probe_guard_2`) reads 5 statements before and 3 after.
- The **string interpolation −105** is the `\{...}` holes inside handler
  bodies, now read: `moonbit_KuiwanCodeSecurity` 28,
  `moonbit_QiAnXin` 23, `moonbit_BurpSuiteProfessional` 15,
  `moonbit_Checkmarx` 7, `moonbit_pefile` 7, `moonbit_CheatEngine` 6,
  `moonbit_MicrosoftPurviewInformationProtection` 4,
  `moonbit_DependencyWalker` 3, `moonbit_EDR` 3, `moonbit_checksec` 3,
  `moonbit_AppContainer` 2, `moonbit_ExploitProtection` 2,
  `moonbit_Tetragon` 2 (sum 105).
- The **unmodelled expression +1** is `moonbit_AppContainer` 1 → 2:
  `container.mbt:379`, a nested `let _rollback : String? = try { ... } catch { ... }`
  inside an outer catch handler that is now reached, and is itself a
  block-form `try` expression (declared `unmodelled expression` gap plus
  `catch handler`). A probe over `container.mbt` (`_build/qa/probe_ac_1`)
  reads `{"catch handler":4,"string interpolation":6}` with the old
  binary and `{"catch handler":1,"string interpolation":6,"unmodelled expression":1}`
  with the new one.

Findings sidecars: **61 identical, 9 different**. By method (base → now):
L2-abstract **292 → 293** (+1, `RANGE-VIOLATION`), dynamic **276 → 279**
(+3), and L2-EVA **934**, dynamic+symbolic **342**, L2-FFI **19**, static
**2**, L2-IPC **2** are unchanged. Rows by rule: gained `BUDGET-EXCEEDED`
**30** (dynamic) and `RANGE-VIOLATION` **1** (L2-abstract), **31** rows;
lost `BUDGET-EXCEEDED` **26** (dynamic) and `INFINITE-LOOP` **1**
(dynamic), **27** rows. Net **+4** = 31 − 27. Verdicts: gained unknown 30
and certain 1; lost unknown 26 and certain 1.

- **MicrosoftPurviewInformationProtection +3** (38 → 41): all budget rows
  in `engine/crypto.mbt` — 7 `BUDGET-EXCEEDED` gained (`gf_mul`
  `:240,:241,:249`, `aes_block` `:220,:223,:224`, `inc32` `:283`) and 4
  lost (`inc32` `:280,:284,:285`, `gctr` `:304`).
- **Checkmarx +1** (59 → 60): 2 `BUDGET-EXCEEDED` gained (`scan.mbt:14`
  `ascii_lower`, `interproc.mbt:118` `body_end`) and 1 lost
  (`scan.mbt:17` `ascii_lower`).
- **pefile +1** (35 → 36): 5 `BUDGET-EXCEEDED` gained (`headers.mbt:335,362`
  `parse_sections`, `layout.mbt:4` `u32_to_i64`, `directories.mbt:123`
  `parse_exports`, `directories_misc.mbt:133` `parse_debug`) and 4 lost
  (`headers.mbt:25,29,30` `long_section_name`, `directories_misc.mbt:122`
  `parse_debug`).
- **ZeroPath +1** (26 → 27): 4 `BUDGET-EXCEEDED` gained (`payloads.mbt:80`
  `jfirst`, `:669` `cdx_push_component`, `:704,:708` `cdx_collect_components`)
  and 3 lost (`:705,:709,:715` `cdx_collect_components`).
- **KuiwanCodeSecurity 0** (192 → 192, +6 / −6): 5 `BUDGET-EXCEEDED`
  gained in `sast-mbt/grammars/mcil/src/frontc/cabs2cil.mbt`
  (`conv_exp_impl` `:1095,:1382,:1386,:1410`, `eval_const_int64` `:862`),
  6 `BUDGET-EXCEEDED` lost (`cabs2cil.mbt` `conv_unop` `:419`,
  `conv_decl_type` `:599,:604,:614`, `eval_const_int64` `:824`, and
  `p0-spike/moonbit-grammar/probe/main.mbt:52` `run`), plus **1**
  `RANGE-VIOLATION` (L2-abstract, certain):
  `sast-mbt/libs/taint/taint_spec_test.mbt:34` `expect_spec_error` —
  `assert_true(message.contains(want))` sits in the
  `@taint.TaintSpecError(message~) => { caught = true; assert_true(message.contains("not valid")) }`
  arm, and was invisible until the handler body was read.
- **PE-bear 0** (71 → 71, +1 / −1): one `BUDGET-EXCEEDED` moved
  `resources/resources.mbt:187` → `:186` in `parse_dir`.
- **Acunetix 0** (7 → 7, +1 / −1): one `BUDGET-EXCEEDED` moved
  `cmd/scan/main.mbt:143` → `:127` in `parse_args`.
- **BurpSuiteProfessional −1** (11 → 10): the `INFINITE-LOOP` at
  `cmd/burp/main.mbt:210` `auto_export` (dynamic, certain,
  `iterations=64`) is gone. The catch handler before the loop
  (`:202–207`, `err => { println(...); return }`) now runs in the dynamic
  layer and returns, so the loop is not entered; a probe over that module
  (`_build/qa/probe_loop_2`) reads 4 findings with the old binary and 3
  with the new one, the same three lines remaining.
- **WireShark −1** (215 → 214): budget rows in `src/filter/expr.mbt`
  moved — 5 `BUDGET-EXCEEDED` gained (`parse_not` `:288` depth,
  `parse_primary` `:301,:303`, `parse_or` `:255`, `parse_and` `:279`) and
  6 lost (`parse_not` `:290` depth and step, `parse_primary` `:309`,
  `parse_or` `:258`, `parse_and` `:277`, `parse_term` `:317`).

**The trace events fell by 10,798 and every kind of that fall is attributed**
(`_build/qa/round7_trace_attr.txt`, 32 projects differ). By kind: `enter`
+896, `return` +550, `abort` +58, `budget` 0, `index` −1,367, `loop`
−1,498, `cond` −1,888, `call` −2,369, `def` −5,180 (sum −10,798). The
mechanism: the handler arms enter the dynamic stream, an arm that
`return`s ends the function where the old binary explored the rest of it,
and the arms' own `def`/`call`/`index` checks move the rest. Function
examples: BurpSuite `auto_export` 4,672 → 56 (−4,616: `call` −2,048,
`def` −1,552, `cond` −512, `loop` −512), `flag` 453 → 210; Kuiwan `run`
4,356 → 111 (−4,245) and `read_line` 644 → 965 (+321, `return` +321);
Purview `aes_block` 143,509 → 140,348 and `inc32` 105,027 → 102,838;
AppContainer `AppContainer::stop_all` 523 → 651 (+128). Largest project
drops: MicrosoftPurview −5,978, BurpSuite −5,175, Kuiwan −4,068,
DependencyWalker −216, CheatEngine −140, PlatformIO −113, Acunetix −109,
ZeroPath −84, QiAnXin −76, WDAC −63; largest gains: WireShark +4,350,
pefile +381, AppContainer +214, WindowsSandbox +119, PE-bear +82,
ProcMon +45, dmalloc +40, TCPDump +32.

#### THE SELF-SCAN AND THE REGISTER

On this tree: **91 files, 1,620 functions, 13,590 statements, 1,002,604
events, 269,369 steps, 135 L2 findings, 325 findings, 0 dead, 0
unreachable, 2 infinite-loop, 31 taint sinks, 588 range_vars**,
`unsupported_statements` **4** (unmodelled expression 4),
`unsupported_expressions` **10** (string interpolation 4, unmodelled
expression 6; sums to 10; catch handler 0, `noraise handler` 0, arrow
lambda 0, `if-expression` 0); `match_inventory`: statements **670**,
expressions **264**, arms **3,097**, guards 0, alternatives 119, bindings
**2,417**; VCs **2 / 1 / 3**. The six self-scan runs read **2,215 ms** to
**2,270 ms** (2,215 / 2,224 / 2,270 / 2,259 / 2,246 / 2,229 ms) with
identical counts.

**The difference between the two binaries on this same tree is measured,
and its 19 gone gaps and 9 added statements are accounted for.** The
round-6 binary on this tree reads **91 files, 1,620 functions, 13,581
statements, 29 unsupported expressions (catch handler 19, string
interpolation 4, unmodelled expression 6), 325 findings, 135 L2,
1,031,668 events, 271,239 steps, 31 sinks and 588 range_vars**, with the
same `match_inventory` and VCs 2 / 1 / 3. This binary on the same tree
reads the row above: statements **13,581 → 13,590** (+9), unsupported
expressions **29 → 10** (−19, all `catch handler`), findings 325 → 325,
L2 135 → 135, events **1,031,668 → 1,002,604** (−29,064), steps
**271,239 → 269,369** (−1,870), sinks 31, range_vars 588. The +9
statements are the statements of handler arm block bodies, which the old
binary skipped with the block — the same 19 declarations account for the
19 gone gaps. The round-6 published row (90 files, 13,115 statements,
1,042,992 events, 270,882 steps, 133 L2, 321 findings, 31 sinks, 585
range_vars, 29 unsupported expressions) to this row is therefore two
steps: the new source (under the round-6 binary: 90 → 91 files, 13,115 →
13,581 statements (+466), findings 321 → 325 (+4), L2 133 → 135 (+2),
events −11,324, steps +357, range_vars 585 → 588 (+3), the same 29
unsupported expressions) and the parser change (the same tree above).

`node scripts/qa/selfscan_register.mjs`: **PASS (219 passed, 0 failure(s))**.
The register is **268** claims (**105** rows, was 264 / 106): all **138**
`BUDGET-EXCEEDED` claims are COVERAGE claims; the other families are
`INTEGER-OVERFLOW` 62, `TAINT-INDEX` 36, `INDEX-OOB` 26, `INVALID-CAST` 3,
`TAINT-INDEX-RANGE` 2, `DIVISION-BY-ZERO` 1. The move 264 → 268 (+4) is
two families: `INTEGER-OVERFLOW` +2 (the three of `parser.mbt
P::parse_match_arms` are `P::parse_arm_block`'s now, and the new
`P::parse_handler_arms` adds two of its own) and `BUDGET-EXCEEDED` +2
(`interp.mbt eval` 3 → 4, `ifds_spike_wbtest.mbt spike_taint_of` 2 → 5
and `spike_scan_expr` 1 → 3, `try_catch_wbtest.mbt trycatch_expr_code`
0 → 1; `memory.mbt mem_collect_names` 6 → 5, `spike_union` 2 → 0,
`spike_value_taint` 1 → 0, `spike_container_kind` 1 → 0).
`selfscan_register_falsify.mjs` passes **11** assertions, 0 failures.

#### ECOSYSTEM

`ecosystem_regression.mjs` on the same pinned trees:

- `moonbitlang/x@0.5.9`: statements **10,607 → 10,632** (+25),
  `unsupported_statements` **233 → 235** (+2), `unsupported_expressions`
  **778 → 540** (−238; shapes now arrow lambda 313, catch handler 2,
  `if-expression` 1, string interpolation 32, unmodelled expression 192;
  `noraise handler` 0), events **644,590 → 644,770** (+180), steps
  **79,066 → 79,093** (+27), taint sinks **58** and range_vars **222**
  unchanged, abstract findings **211 → 214** (+3), findings **303 → 306**
  (+3): `RANGE-VIOLATION` ×3, all in `jwt/jwt_wbtest.mbt` 0 → 3; sidecar
  SHA-256 `2d4f3e49…` → `09544f7a…`.
- `moonbitlang/async@0.22.11`: statements **7,734 → 7,786** (+52),
  `unsupported_statements` **893 → 894** (+1), `unsupported_kinds`
  144 → 145, `unsupported_expressions` **1,675 → 1,518** (−157; shapes now
  arrow lambda 312, catch handler 5, `if-expression` 1, string
  interpolation 450, unmodelled expression 750; `noraise handler` 0),
  events **272,827 → 273,255** (+428), steps **26,219 → 26,317** (+98),
  taint sinks **34** unchanged, range_vars **97 → 98** (+1), abstract
  findings **102 → 104** (+2), findings **195 → 197** (+2): `UNSUPPORTED`
  ×2, both in `src/internal/test_util/test_util.mbt` 0 → 2; sidecar
  SHA-256 `daaf83d0…` → `b9e1ef75…`.
- `moonbitlang/lexer@0.4.5`: statements **437**, `unsupported_statements`
  **75**, events **11,156**, steps **2,113**, taint sinks **1**,
  range_vars **7**, abstract findings **3** and findings **4** unchanged;
  `unsupported_expressions` **76 → 75** (−1; shapes now arrow lambda 3,
  string interpolation 7, unmodelled expression 65); sidecar
  byte-identical `05ca1f32…`.

The baseline was rewritten deliberately with `--write-baseline` on the same
pinned versions (`measured_on` 2026-12-15, toolchain
`moon 0.1.20261207 (454d7df 2026-12-07)`), after which
`ecosystem_regression.mjs` reads **PASS (3 comparisons, 0 differences)** and
`ecosystem_regression_falsify.mjs` **PASS (16 assertions, 0 failures)**.

#### WHAT THIS ROUND DOES NOT CLOSE

Exception flow is still not modelled as control flow: CFG does not branch
on an ECatch, `stmt_always_exits` is unchanged, and `eva` / `relation` /
`report` keep their conservative defaults for it; `contract`'s `subst` and
`collect_expr_vcs` treat it as opaque. Assignments to a local env inside a
handler arm are not propagated out through the expression value, and no
`EvCond` event is emitted. A block-form `try { ... } catch { ... }` in
expression position remains a declared gap: **35** `catch handler` and
**12** `noraise handler` shapes remain on the corpus, the `catch` ones
being 34 block-form `try` expressions plus one match-arm body
(`moonbit_XFG` `builder.mbt:28`), the `noraise` ones 7 in block-form `try`
expressions and 5 statement-level `STry` tails; the statement-form `STry`
still skips its `catch` handler without a shape count. The guard reader
still takes 4 `;`-separated same-line arms in `moonbit_Ghidra` for guards.
Each count is listed in `docs/qa/STATUS_2026-12-13.md` §18. No version
bump was made in this round; the tagged `v0.1.47` is unchanged, and the
next release's notes must name `ExprKind::EInterp`, `ExprKind::EMatch`,
`ExprKind::EIf` and the new `ExprKind::ECatch`.

### The QA round of 2026-12-15, fifth pass — `if` in expression position is an expression site

One question, asked of the tree the previous round left: **when an `if` sits in
expression position (`let x = if ... { ... } else { ... }`, an argument, an arm
value), the parser declared one `if-expression` gap and skipped the block — how
much code was under that gap, what do the branches hold, and does the analysis
read them?**

#### What was measured first, and what it falsified

On the 70-project corpus snapshot, the previous binary declares **1,698**
`if-expression` shapes across **66** projects; the four projects with none
(`moonbit_AppContainer`, `moonbit_JobObject`, `moonbit_SafeStack`,
`moonbit_StackCanary`) are unchanged on every counter. The largest are
`moonbit_KuiwanCodeSecurity` 184, `moonbit_IDA` 119, `moonbit_WireShark` 84,
`moonbit_Ghidra` 79, `moonbit_EvolvedValueAnalysis` 66, `moonbit_QiAnXin` 66,
`moonbit_PE-bear` 63, `moonbit_ProcMon` 55, `moonbit_Themida` 55 and
`moonbit_TCPDump` 53 — the top five carry **532** (31.3 %) and the top ten
**824** (48.5 %). Unlike the expression-`match` round, the statements inside the
`if` blocks were already in the statement stream: all **79,021** statements are
identical in all **70** projects before and after (`up=0 down=0 same=70`). What
was missing was the expression value and the data flow through the branches.

#### What was repaired

- `ExprKind::EIf(Expr, Array[Stmt], Array[Stmt])` (`src/app/model.mbt`,
  rendered `if <condition> { ... } else { ... }`). `parse_primary`'s `if`
  branch calls `parse_if_expr(p)` (`src/app/parser.mbt`): the condition is
  parsed with `parse_expr(..., 0)`, then `catch_clauses()`,
  `swallow_expr_tail(true)`; the then-block is required and a missing `{` falls
  back (`p.i = before_block`) to
  `note_unsupported_expression("if-expression")` + `EUnknown("if-expression")`;
  an `else if` is a nested `SExpr(EIf)` in the else body; a missing `else`
  leaves the else body empty and rewinds to `after_then`, so the next line is
  not swallowed.
- L2 (`src/app/abs.mbt`): `abs_eval` evaluates the condition, refines it true
  and false (`bool_of_abs`, `refine_cond`, `eva_refine_cond`), runs
  `abs_block_value` on the two branch states and joins the branch values
  (`abs_join_val` + `srcs_union`); a branch that diverges or aborts
  (`expr_diverges`, `expr_ends_the_program`, `branch_aborts`) contributes
  neither state nor value; no `FUnreachable` is emitted from an expression
  `if`. Assignments to an env inside a branch are not propagated out through
  the expression value.
- Interpreter (`src/app/interp.mbt`): a known-boolean condition runs only the
  taken branch; an unknown condition runs both and takes the common `repr` or
  `VUnknown` with the union of taints; a `return`/`break`/`continue`/budget
  signal inside a branch is parked in `Interp::pending` and unwound by the
  enclosing `exec_block`, so a branch's `return` ends the function and does not
  hang; no `EvCond` event is emitted.
- Every walker that already walked expressions sees the branches:
  `analyze.mbt` (`index_expr_stmts`, `count_expr_calls`), `cfg.mbt`
  (`expr_has_break_or_return`, `expr_has_gap`), `conc.mbt`, `contract.mbt`
  (`contract_collect_arms`; `subst` / `collect_expr_vcs` stay opaque),
  `ffi.mbt` (`expr_mentions`, `expr_ffi_calls`, `ffi_collect_arm_bodies`
  feeding the existing per-body base-copy/merge loop), `ipc.mbt`,
  `lockstep.mbt`, `memory.mbt`, `ifds_spike_wbtest.mbt`. CFG does not turn an
  `if` expression into branch nodes, `stmt_always_exits` is unchanged, and
  `eva`/`relation`/`report` keep their conservative defaults.
- Tests: `src/app/if_expr_wbtest.mbt` holds **16** tests (**7** helpers; 23
  functions in the file) pinning the AST shape, the statement-`if` contrast,
  `else if` nesting, no-`else`, L2 indices and claims inside branches, equal
  and interval branch joins, a returning branch not joined, the positive
  control, `catch` in the condition, the missing-block fallback, call
  counting, `break` in a branch, dynamic `return`/agreeing/differing branches,
  and the per-branch FFI move. `src/app/match_expr_wbtest.mbt`'s subject-`if`
  test now expects 0 `if-expression` shapes; `src/app/interp_gap_test.mbt`
  and `src/app/interp_hole_wbtest.mbt` replace an `if`-expression fixture that
  is no longer a gap with an arrow lambda (`ok => 1`), which still is.
  `moon test src/app` reads **547 passed, 0 failed** on native, wasm and js
  (531 → 547). `src/app/pkg.generated.mbti` gains one line:
  `EIf(Expr, Array<Stmt>, Array<Stmt>)`.

#### MEASURED, ON ONE VARIABLE: the corpus (70 projects)

The baseline binary is the round-5 tree (archived `cli-a52a46de-base.exe`,
hash prefix `A52A46DE1B2D`); the new binary is this tree (`CA31A8A91BFA`). Both
ran over the same corpus snapshot. **66 of the 70 projects** lowered their
unsupported-expression count — the four that did not are the four with no
`if-expression` at all. **33 projects' findings sidecars moved** (30 changed
their row count: 28 up, 2 down; 3 changed rows at the same count), the other 37
are identical:

| project | statements | unsup expr | events | steps | findings |
| --- | ---: | ---: | ---: | ---: | --- |
| `moonbit_WireShark` | 0 | −84 | −7,493 | +64 | 199 → 215 (+19 / −3) |
| `moonbit_VisualExpert` | 0 | −23 | +47 | +14 | 26 → 39 (+13 / −0) |
| `moonbit_Themida` | 0 | −55 | −25,227 | +1,236 | 97 → 109 (+12 / −0) |
| `moonbit_CFFExplorer` | 0 | −31 | +99 | +76 | 106 → 114 (+9 / −1) |
| `moonbit_KuiwanCodeSecurity` | 0 | −184 | +12,463 | +2,174 | 185 → 192 (+34 / −27) |
| `moonbit_TCPDump` | 0 | −53 | −6,191 | −1,640 | 56 → 63 (+9 / −2) |
| `moonbit_Checkmarx` | 0 | −25 | +634 | +79 | 53 → 59 (+6 / −0) |
| `moonbit_AddressSanitizer` | 0 | −12 | +4,301 | +710 | 52 → 57 (+5 / −0) |
| `moonbit_CIG` | 0 | −31 | −5,619 | +80 | 9 → 14 (+8 / −3) |
| `moonbit_Scudo` | 0 | −6 | +4 | +130 | 21 → 26 (+5 / −0) |
| `moonbit_IDA` | 0 | −119 | +113 | +152 | 41 → 45 (+6 / −2) |
| `moonbit_pefile` | 0 | −34 | −4,275 | +1,268 | 31 → 35 (+8 / −4) |
| `moonbit_PE-bear` | 0 | −63 | −2,585 | +370 | 68 → 71 (+5 / −2) |
| `moonbit_PIE` | 0 | −13 | +10,210 | +4,065 | 66 → 69 (+4 / −1) |
| `moonbit_Valgrind` | 0 | −14 | +20 | +12 | 38 → 41 (+3 / −0) |
| `moonbit_Falco` | 0 | −14 | +72 | +15 | 10 → 12 (+2 / −0) |
| `moonbit_SeccompBPF` | 0 | −29 | −17,642 | +122 | 35 → 37 (+8 / −6) |
| `moonbit_ShadowCallStack` | 0 | −2 | +6 | +4 | 5 → 7 (+2 / −0) |
| `moonbit_Tracee` | 0 | −20 | +80 | +17 | 4 → 6 (+2 / −0) |
| `moonbit_Acunetix` | 0 | −10 | +39 | +18 | 6 → 7 (+1 / −0) |
| `moonbit_CallerCheck` | 0 | −6 | +3 | +9 | 2 → 3 (+1 / −0) |
| `moonbit_CheatEngine` | 0 | −50 | +164 | +62 | 16 → 17 (+1 / −0) |
| `moonbit_checksec` | 0 | −33 | +28 | +35 | 67 → 68 (+1 / −0) |
| `moonbit_CrowdStrike` | 0 | −21 | +50 | +38 | 1 → 2 (+2 / −1) |
| `moonbit_MicrosoftDefender` | 0 | −20 | 0 | +36 | 1 → 2 (+2 / −1) |
| `moonbit_MicrosoftPurviewInformationProtection` | 0 | −15 | +14,302 | +1,772 | 37 → 38 (+7 / −6) |
| `moonbit_SymantecDLP` | 0 | −9 | +187 | +30 | 5 → 6 (+1 / −0) |
| `moonbit_Tetragon` | 0 | −2 | +6 | +7 | 5 → 6 (+1 / −0) |
| `moonbit_EvolvedValueAnalysis` | 0 | −66 | −2,431 | +168 | 24 → 24 (+6 / −6) |
| `moonbit_SMAP` | 0 | −2 | −1,388 | +851 | 22 → 22 (+3 / −3) |
| `moonbit_winappdbg` | 0 | −34 | +3,783 | +1,136 | 20 → 20 (+1 / −1) |
| `moonbit_DependencyWalker` | 0 | −39 | −4,129 | −1,423 | 35 → 34 (+0 / −1) |
| `moonbit_ZeroPath` | 0 | −30 | −5,938 | +44 | 27 → 26 (+3 / −4) |

Totals: files **1,138**, functions **11,501**, statements **79,021** and
`unsupported_statements` **557** are unchanged on every project;
`unsupported_expressions` **3,882 → 2,184** (−1,698; 66 down, 0 up, 4 same);
findings **1,751 → 1,867** (+116; 28 up, 2 down, 40 same); abstract findings
**1,135 → 1,226** (+91); dead **0**, unreachable **1**, infinite-loop **8**;
taint sinks **324 → 342** (+18; 10 up, 0 down); trace events **3,718,037 →
3,681,416** (−36,621; 48 up, 14 down, 8 same); steps **703,791 → 717,864**
(+14,073; 59 up, 4 down, 7 same).

Shapes: `if-expression` **1,698 → 0**; arrow lambda **330**, catch handler
**615**, `noraise handler` **85**, string interpolation **573** and unmodelled
expression **581** are unchanged; sum **3,882 → 2,184** =
`unsupported_expressions`, and `unsupported_expressions == sum(shapes)` holds
**70/70** on both sides (invariant bad 0/0). Statement shapes are unchanged:
unmodelled expression 547, enum 1, struct 5, for-header 4 (sum 557).

Findings sidecars: **37 identical, 33 different**. By method (base → now):
L2-EVA **868 → 934** (+66: `INTEGER-OVERFLOW` +50, `INDEX-OOB` +15,
`DIVISION-BY-ZERO` +1), L2-abstract **267 → 292** (+25: `TAINT-INDEX` +19,
`TAINT-ALLOC` +4, `RANGE-VIOLATION` +2), L2-IPC **1 → 2** (+1,
`IPC-VIEW-STALE`), L2-FFI **19 → 19**, dynamic+symbolic **324 → 342** (+18:
`TAINT-INDEX` +14, `TAINT-ALLOC` +2, `TAINT-INDEX-RANGE` +2), dynamic **270 →
276** (+6, `BUDGET-EXCEEDED`), static **2 → 2**. Rows by rule: gained
`BUDGET-EXCEEDED` **73**, `INTEGER-OVERFLOW` **51**, `TAINT-INDEX` **34**,
`INDEX-OOB` **19**, `TAINT-ALLOC` **6**, `RANGE-VIOLATION` **2**,
`TAINT-INDEX-RANGE` **2**, `IPC-VIEW-STALE` **1**, `DIVISION-BY-ZERO` **1**,
`FFI-ADDRESS-UNKNOWN` **1** (**190** rows); lost `BUDGET-EXCEEDED` **67**,
`INDEX-OOB` **4**, `INTEGER-OVERFLOW` **1**, `TAINT-INDEX` **1**,
`FFI-ADDRESS-UNKNOWN` **1** (**74** rows). Net **+116** = 190 − 74. Verdicts:
dynamic+symbolic certain **78 → 85**, unknown **246 → 257**; dynamic unknown
**268 → 274**.

- **WireShark +19 / −3** (199 → 215): **12** `INTEGER-OVERFLOW`
  (`src/app/state.mbt:218,234`, `src/decode/link.mbt:348,350`,
  `src/decode/context.mbt:96`, `src/decode/transport.mbt:130,132,166`,
  `src/decode/application.mbt:163,452,454,456`), **2** `TAINT-ALLOC`
  (`src/store/store.mbt:75` `CaptureStore::new`), **1** `TAINT-INDEX` and
  **1** `INDEX-OOB` (`src/app/state.mbt:221` `render_packet_list` on
  `packets[?]`); **3** `BUDGET-EXCEEDED` gained and **3** lost
  (`main.mbt:368` ↔ `:391`, `bytes.mbt` `hex2` `:77,:73` ↔ `:75,:72`).
- **VisualExpert +13 / −0** (26 → 39): **8** `TAINT-INDEX` and **5**
  `INDEX-OOB` in `scanner.mbt` — `span_of` (`:150,152,155,157`) and
  `add_members` (`:208`) — indices read inside `if` branches.
- **Themida +12 / −0** (97 → 109): **8** `TAINT-INDEX` (`src/vm/vm.mbt`
  `run` on `regs[top]` at `:118,122,150,157`, …; `src/vm/encode.mbt:65`
  `encode_word`; `themida_test.mbt:54` `flip`), **1** `TAINT-ALLOC`
  (`src/vm/vm.mbt:61`), **1** `INDEX-OOB` and **1** `DIVISION-BY-ZERO`
  (`themida_test.mbt:53,54`), and **1** `BUDGET-EXCEEDED`
  (`src/crypto/hmac.mbt:14`).
- **CFFExplorer +9 / −1** (106 → 114): `pe/report.mbt:207` `render_hexdump`
  gains `TAINT-ALLOC` and `RANGE-VIOLATION` on `Array.make(?)`; **7**
  `INTEGER-OVERFLOW`: `pe/json.mbt:70,97,101` (`render`),
  `pe/parse.mbt:470,474` (`parse_optional_header`), `pe/report.mbt:204`
  (`[0,4294967294]`) and `:209` — the last replaces the old evidence
  `[0,2148483647]` at the same line with `[0,4294967293]`; the one lost row
  is that old `INTEGER-OVERFLOW` at `:209`.
- **KuiwanCodeSecurity +34 / −27** (185 → 192): **31** `BUDGET-EXCEEDED`
  gained and **27** lost across `sast-mbt/grammars/mcil/src/` — `cil/check.mbt`,
  `cil/printer.mbt`, `cil/expcompare.mbt`, `frontc/parser.mbt`,
  `frontc/cabs2cil.mbt` — the same functions' budget rows shifting; plus
  `TAINT-INDEX` and `INDEX-OOB` at `cil/cfg.mbt:183` and one
  `IPC-VIEW-STALE` at `frontc/lexer.mbt:783`.
- **TCPDump +9 / −2** (56 → 63): `src/platform/platform.mbt:345`
  `capture_next` gains **2** `TAINT-ALLOC` and **1** `RANGE-VIOLATION`;
  **4** `INTEGER-OVERFLOW`: `src/decode/decode.mbt:406,441,451`
  (`decode_transport`) and `src/platform/platform.mbt:344`; the
  `INDEX-OOB` at `platform.mbt:362` changes its length bound `[0,64]` →
  `[0,2147483647]`; one `BUDGET-EXCEEDED` moves (`util.mbt:349` → `:708`).
- **Checkmarx +6 / −0** (53 → 59): `flow.mbt:315,317` `brace_block_end` —
  **3** `TAINT-INDEX`, **1** `TAINT-INDEX-RANGE` and **2** `INDEX-OOB`.
- **AddressSanitizer +5 / −0** (52 → 57): **2** `TAINT-INDEX` (`access.mbt:29`
  `Session::check_range`, `session.mbt:213` `Session::origin`) and **3**
  `INDEX-OOB` (`leaks.mbt:173,175,177` `Session::check_leaks`).
- **CIG +8 / −3** (9 → 14): `src/utc.mbt:19-24` `civil_from_days` gains **5**
  `INTEGER-OVERFLOW`; **3** `BUDGET-EXCEEDED` moved (`collect`
  `collector.mbt:56` ↔ `:72`, `fmt` `dashboard.mbt:243` ↔ `:246`,
  `chart_color` `dashboard.mbt:387`, lost `series_name` `dashboard.mbt:299`).
- **Scudo +5 / −0** (21 → 26): **5** `INTEGER-OVERFLOW` in
  `src/sizeclass.mbt:13,15,16,18,20` `SizeClassTable::new`.
- **IDA +6 / −2** (41 → 45): `disasm.mbt:72` `reg_name` changes rule
  `TAINT-INDEX` → `TAINT-INDEX-RANGE`; gains `TAINT-INDEX` ×2 at
  `disasm.mbt:465` `DState::group`; **3** `BUDGET-EXCEEDED` gained
  (`analysis.mbt:492`, `util.mbt:7` `hex_byte`, `util.mbt:116` `bytes_str`)
  and **1** lost (`analysis.mbt:461` `find_strings_and_data`).
- **pefile +8 / −4** (31 → 35): **4** `INTEGER-OVERFLOW`
  (`headers.mbt:198,200` `parse_optional_header`, `:285,297`
  `parse_directory_records`); **4** `BUDGET-EXCEEDED` moved
  (`long_section_name` `headers.mbt:25,29,30`, `parse_debug :122` ↔ `:148`,
  lost `parse_sections` `:339,347,360`).
- **PE-bear +5 / −2** (68 → 71): **3** `INTEGER-OVERFLOW`
  (`headers/headers.mbt:308,328,330` `parse_optional`); **2**
  `BUDGET-EXCEEDED` moved (`hexview.mbt:56` ↔ `:58`, `resources.mbt:187` ↔
  `:183`).
- **PIE +4 / −1** (66 → 69): **3** `BUDGET-EXCEEDED` (`eval.mbt:76,77`,
  `types.mbt:180`) and **1** `INDEX-OOB` (`builtins.mbt:166` `bi_range`),
  losing one at `eval.mbt:224`.
- **Valgrind +3 / −0**: `check.mbt:222,239` `Heap::finish_access` and
  `:728` `Heap::inspect_addr` gain `TAINT-INDEX`.
- **Falco / Tracee / checksec / CallerCheck / SymantecDLP / Tetragon /
  Acunetix / CheatEngine / ShadowCallStack** are single-rule moves: `Falco`
  `event.mbt:390,393` and `Tracee` `event.mbt:661,664` gain
  `INTEGER-OVERFLOW` in `days_from_civil`; `checksec`
  `lib/elf/reader.mbt:116` `read_cstring`, `CallerCheck` `rules.mbt:36`
  `parse_rule`, `SymantecDLP` `policy.mbt:85` `risk_score`, `CheatEngine`
  `src/scan/scanner.mbt:161` `read_chunks`, `Acunetix`
  `crawl/crawler.mbt:35` `crawl` gain `INTEGER-OVERFLOW` / `INDEX-OOB`;
  `ShadowCallStack` `core.mbt:153,189` gains **2** `TAINT-INDEX`; `Tetragon`
  `source/source.mbt:78` `SourceState::next` gains `TAINT-INDEX`.
- **CrowdStrike +2 / −1, MicrosoftDefender +2 / −1, MicrosoftPurview +7 / −6**
  are the same-site evidence changes: `stats/stats.mbt:16` `top_n` (CrowdStrike)
  and `stats.mbt:125` `top_rules` (MicrosoftDefender) keep `INDEX-OOB` and gain
  `TAINT-INDEX` with the index bound `[0,1000000]` → `[0,2147483646]`;
  MicrosoftPurview `engine/crypto.mbt` gains **3** `INTEGER-OVERFLOW` and
  **1** `TAINT-INDEX` in `gctr` (`:305,307,309`), with `INDEX-OOB` at `:307`
  changing `[0,1000000]` → `[0,2147483646]`; its **5** lost rows are
  `BUDGET-EXCEEDED` shifts (`aes_block`, `gctr`, `inc32`).
- **The 3 sidecars that changed at the same row count** are row shifts, not
  rule changes: `EvolvedValueAnalysis` (+6 / −6, all `BUDGET-EXCEEDED` in
  `pure_eval`, `truth`, `eval_c`), `SMAP` (+3 / −3, all `BUDGET-EXCEEDED` in
  `insert`, `height`, `mk` ↔ `rotate_left`, `height`, `remove`) and `winappdbg`
  (+1 / −1: the `FFI-ADDRESS-UNKNOWN` at `session.mbt:188`
  `set_kill_on_exit` now reads `c_debug_set_kill_on_exit(if kill { ... })`
  where it read `(if-expression)`).
- **DependencyWalker −1** (`parse_dw.mbt:69` `tokenize_line`) and
  **ZeroPath −1** (`payloads.mbt` `collect_ticket_json` / `json_unwrap` /
  `collect_sca_json`, +3 / −4) are `BUDGET-EXCEEDED` rows moving within their
  functions; no rule was withdrawn on either.

**The trace events fell by 36,621 and every kind of that fall is attributed**
(`_build/qa/round6_trace_attr.txt`, 62 projects differ). By kind: `def`
−22,998, `enter` −9,935, `call` −7,830, `cond` −4,842, `index` **+7,696**,
`loop` +576, `return` +486, `unsupported` +196, `alloc` +12, `abort` +10,
`budget` +8 (sum −36,621). The mechanism: a branch body is now in the AST and
the statement index, so the dynamic layer executes it — and once the `if`
result is concrete, the downstream `SIf`/loops take one branch instead of
exploring both, so `def`/`enter`/`call`/`cond` fall while `index` checks on
branch code rise. Function-level examples: ASLR `Builder::bump_down`
1,916 → 164 and `align_down` 831 → 75; CIG `legend_html` 3,475 → 858,
`html_escape` 1,788 → 483, `series_name` 1,292 → 239, `tokenize_line`
(DependencyWalker) 3,044 → 839; on the other side AddressSanitizer
`Session::check_range` 876 → 5,108 (+4,232: `def` +2,434, `call` +1,542,
`index` +128, `cond` +128). The largest project drops are Themida −25,227,
SeccompBPF −17,642, WireShark −7,493, Ghidra −7,286, TCPDump −6,191,
ZeroPath −5,938, CIG −5,619, pefile −4,275, DependencyWalker −4,129,
PE-bear −2,585, EvolvedValueAnalysis −2,431, Sentinel −1,986, ASLR −1,916,
SMAP −1,388; the largest gains are MicrosoftPurview +14,302, Kuiwan +12,463,
PIE +10,210, QiAnXin +7,378, AddressSanitizer +4,301, winappdbg +3,783.

#### THE SELF-SCAN AND THE REGISTER

On this tree: **90 files, 1,598 functions, 13,115 statements, 1,042,992 events,
270,882 steps, 133 L2 findings, 321 findings, 0 dead, 0 unreachable, 2
infinite-loop, 31 taint sinks, 585 range_vars**, `unsupported_statements`
**4** (unmodelled expression 4), `unsupported_expressions` **29** (catch
handler 19, string interpolation 4, unmodelled expression 6; sums to 29;
`if-expression` 0 and arrow lambda 0); `match_inventory`: statements **602**,
expressions **249**, arms **2,898**, guards 0, bindings **2,234**; VCs
**2 / 1 / 3**. The six self-scan runs read **4,153 ms** to **4,988 ms**
(4,693 / 4,988 / 4,707 / 4,240 / 4,174 / 4,153 ms) with identical counts.

**The difference between the two binaries on this same tree is measured, and
its 10 statements are a correction rather than a loss.** The round-5 binary on
this tree reads **13,125** statements, **412** unsupported expressions (arrow
lambda 6, catch handler 19, `if-expression` 376, string interpolation 5,
unmodelled expression 6), **300** findings, **127** L2, **1,021,070** events,
**256,752** steps, **28** sinks and **570** range_vars. The round-6 binary on
the same tree reads **13,115** statements, **29** unsupported expressions
(catch handler 19, string interpolation 4, unmodelled expression 6),
**321** findings, **133** L2, **1,042,992** events, **270,882** steps, **31**
sinks and **585** range_vars. The whole −10 statements lie in
`src/app/abs.mbt` (`refine_into`, 841 → 831): the old binary reads the arm
`(EInt(c), EMethod(recv, m, _)) => if m == "length" { match recv.kind { ... } }`
out of step — a minimal probe of that shape is read by the old binary as one
arrow lambda plus one `if-expression` with the match statements placed in the
wrong block — and the new binary reads it as one `if` expression; no other
file moves a statement. The old tree's own self-scan (89 files, 12,869
statements, 987,940 events, 253,943 steps, 127 L2, 302 findings, 28 sinks,
411 unsupported expressions) to this row is therefore two steps: the new
source (90 files, +256 statements under the old binary from 12,869 to 13,125;
−2 findings, events +33,130) and the parser change (the same tree reads 13,125 →
13,115 statements, 412 → 29 unsupported expressions, +21 findings, +6 L2,
+21,922 events, +14,130 steps, +3 sinks, +15 range_vars). The string
interpolation declaration falls 5 → 4 in
`src/app/interp_hole_wbtest.mbt`: the hole body `if ok { "PASS" } else { "FAIL" }`
is now modelled and read, where the old binary left it as a declared hole.

`node scripts/qa/selfscan_register.mjs`: **PASS (221 passed, 0 failure(s))**.
The register is **264** claims (**106** rows, was 245 / 97): all **136**
`BUDGET-EXCEEDED` claims are COVERAGE claims; the other families are
`INTEGER-OVERFLOW` 60, `TAINT-INDEX` 36, `INDEX-OOB` 26, `INVALID-CAST` 3,
`TAINT-INDEX-RANGE` 2, `DIVISION-BY-ZERO` 1. The move **245 → 264** is
+19 = **16** new claims on the round's functions and existing walkers
(`conc.mbt conc_last_part` 1, `ffi.mbt ffi_is_length_preserving_constructor`
1, `ifds_spike_wbtest.mbt spike_union` 2, `spike_value_taint` 1,
`spike_container_kind` 1, `ipc.mbt ipc_is_reader_op` 1, `ipc_is_peek_op` 1,
`parser.mbt render_tokens` 4, `P::last_tok` 1, `P::arm_pattern` 1,
`eva.mbt eva_check_uninit_read` 1, `report.mbt name_list` 1) + **15** more
on ten existing rows (`abs.mbt refine_into` 1 → 3, `rel_upper` 1 → 3,
`contract.mbt prove_expr` 1 → 4, `eva.mbt eva_refine_cond` 1 → 2,
`interp.mbt run_function` 1 → 2, `lockstep.mbt lockstep_collect_arms`
3 → 4, `memory.mbt mem_collect_names` 4 → 6, `parser.mbt P::arm_pattern`
`TAINT-INDEX` 1 → 2, `pkgscope.mbt pkg_targets_map` 9 → 10, `value.mbt
synthesize` 1 → 2) − **12** fewer on eight rows (`contract.mbt eval_tri`
3 → 1, `ifds_spike_wbtest.mbt spike_scan_expr` 3 → 1, `spike_taint_of`
4 → 2, `interp.mbt eval` 5 → 3, `ipc.mbt ipc_find_io_call` 3 → 2,
`ipc_find_peek` 3 → 2, `interp.mbt unique_reads` 1 → 0,
`relation.mbt length_bounds_of` 1 → 0). `selfscan_register_falsify.mjs`
passes **11** assertions, 0 failures.

#### ECOSYSTEM

`ecosystem_regression.mjs` on the same pinned trees:

- `moonbitlang/x@0.5.9`: statements **10,607** unchanged,
  `unsupported_statements` **233** unchanged, `unsupported_expressions`
  **912 → 778** (−134; shapes now arrow lambda 325, catch handler 123,
  `if-expression` 1, `noraise handler` 95, string interpolation 44, unmodelled
  expression 190), events **635,317 → 644,590** (+9,273), steps **75,782 →
  79,066** (+3,284), taint sinks **55 → 58**, range_vars **218 → 222**,
  abstract findings **211** unchanged, findings **299 → 303** (+4): gained
  `TAINT-INDEX-RANGE` ×3 (`bcrypt/bcrypt.mbt:241` `timing_safe_equal`,
  `codec/base64/decode_v128.mbt:140,142` `decode_v128`) and
  `BUDGET-EXCEEDED` ×2 (`json5/util.mbt:21,23` `offset_to_position`), with
  `bcrypt/blowfish.mbt` 9 → 8 and `codec/base64/decode_v128.mbt` 2 → 4
  (`TAINT-ALLOC` at `:147`); sidecar SHA-256 `6e4320a1…` → `2d4f3e49…`.
- `moonbitlang/async@0.22.11`: statements **7,734** unchanged,
  `unsupported_statements` **893** unchanged, `unsupported_expressions`
  **1,797 → 1,675** (−122; shapes now arrow lambda 331, catch handler 90,
  `if-expression` 1, `noraise handler` 40, string interpolation 463,
  unmodelled expression 750), events **223,144 → 272,827** (+49,683), steps
  **23,096 → 26,219** (+3,123), taint sinks **32 → 34**, range_vars **94 →
  97**, abstract findings **90 → 102** (+12), findings **181 → 195** (+14):
  `src/internal/io_buffer/read_buffer.mbt` 0 → 3
  (`Buffer::enlarge_to` `TAINT-ALLOC` `:51`, `RANGE-VIOLATION` `:51`,
  `INTEGER-OVERFLOW` `:50`) and `src/shell/glob.mbt` 21 → 32
  (`parse_class` `:314–333`, `compare_code_units` `:529,530`, `expand`
  `:578–648`); sidecar SHA-256 `b8accd76…` → `daaf83d0…`.
- `moonbitlang/lexer@0.4.5`: statements **437** unchanged,
  `unsupported_statements` **75** unchanged, `unsupported_expressions`
  **78 → 76** (−2; shapes now arrow lambda 4, string interpolation 7,
  unmodelled expression 65), events **11,156** unchanged, steps **2,110 →
  2,113** (+3), findings **4 unchanged, sidecar byte-identical**.

The baseline was rewritten deliberately with `--write-baseline` on the same
pinned versions (`measured_on` 2026-12-14, toolchain
`moon 0.1.20261207 (454d7df 2026-12-07)`), after which
`ecosystem_regression.mjs` reads **PASS (3 comparisons, 0 differences)** and
`ecosystem_regression_falsify.mjs` **PASS (16 assertions, 0 failures)**.

#### WHAT THIS ROUND DOES NOT CLOSE

CFG does not branch on an `EIf`: it sees the branch bodies for `break`/`return`
and gaps, not as separate nodes, so no `unreachable`/dead-code claim is made
about an `if` branch. `eva` and `relation` keep their conservative defaults for
`EIf`; `contract`'s `subst` and `collect_expr_vcs` treat it as opaque.
Assignments to a local env inside an `EIf` branch are not propagated out
through the expression value, and an expression `if` does not emit
`FUnreachable`; its condition does not produce an `EvCond` event. An `if`
without `{` stays a declared `if-expression` gap (`moonbitlang/x` and
`moonbitlang/async` each still declare 1 in the ecosystem set). Each count is
listed in `docs/qa/STATUS_2026-12-13.md` §17. No version bump was made in this
round; the tagged `v0.1.47` is unchanged, and the next release's notes must
name `ExprKind::EInterp`, `ExprKind::EMatch` and the new `ExprKind::EIf`.

### The QA round of 2026-12-15, fourth pass — `match` in expression position is an expression site

One question, asked of the tree the previous round left: **when a `match` sits
in expression position (`let x = match ...`, an argument, an arm value), the
parser declared one `match-expression` gap and skipped the whole block — how
much code was under that gap, and what do the arms hold?**

#### What was measured first, and what it falsified

On the 70-project corpus snapshot, the previous binary declares **1,692**
`match-expression` shapes across **63** projects. The inventory's
expression-position match count on the same snapshot is **1,692** as well, so
the declared gap was the whole DECLARED expression-match population — and
those blocks carry **16,909 arms**, **8,233 pattern bindings** and **115
guards**, none of which any layer read while the expression was
`EUnknown("match-expression")`. The first attempt counted those arms by
scanning tokens (`P::count_match_arms`) without parsing them.

Reading the arms with the existing `parse_match_arms` falsified "the declared
count is the whole population": the discarded arm bodies hold **104 more
expression matches**, **54 statement matches**, **361 more arms**, **3 more
guards** and **166 more bindings** (inventory over the same snapshot:
expressions **1,692 → 1,796**, statements **4,090 → 4,144**, arms **16,909 →
17,270**, bindings **8,233 → 8,399**). The undeclared matches live inside
them.

#### What was repaired

- `ExprKind` gains `EMatch(Expr, Array[MatchArm])` (`src/app/model.mbt`),
  rendered `match <subject> { ... }`. `parse_primary`'s `match` branch calls
  `parse_match_expr(p)` (`src/app/parser.mbt`): the subject is parsed with
  `parse_expr(..., 0)`, then `catch_clauses()` (so `match (x catch { ... })`
  parses), `swallow_expr_tail(true)` notes an `unmodelled expression` if a
  tail is swallowed, then the block is located (`match_block_end(open) >= 0`)
  and `parse_match_arms(open, end)` reads the arms. A block without arrows
  falls back to `skip_match_block(match_at)` and declares one
  `match-expression` gap with `EUnknown("match-expression")`; the next
  statement is parsed as its own statement. `P::scan_match_arms` and
  `P::count_match_arms` are deleted — reading the arms replaces scanning for
  them.
- L2 (`src/app/abs.mbt`): `abs_eval` evaluates the subject, snapshots the
  state and joins each arm's result (`abs_join_val` + `srcs_union`); an arm
  whose body diverges or aborts contributes neither state nor value;
  `abs_block_value` gives an arm block its value (last `SExpr`, a nested
  block, or `ATop`; the step budget still adds a `BUDGET` undecided finding).
  `expr_diverges` and `expr_ends_the_program` see a match whose subject — or
  every arm — diverges.
- Interpreter (`src/app/interp.mbt`): evaluates the subject and each arm's
  body; the value is taken when every normal arm yields the same `repr`, and
  is `VUnknown` with the union of taints otherwise. A `return`/`break`/
  `continue`/budget signal inside an arm is parked in `Interp::pending` and
  unwound by the enclosing `exec_block`, so an arm's `return 7` ends the
  function and does not hang.
- Every walker that already walked expressions now sees the arms — the
  subject and guards where it only inspects an expression, and the arm
  statement bodies through each module's own arm-body helper so a collector
  does not descend twice: `analyze.mbt` (indexing, call count), `cfg.mbt`
  (`has_break_or_return`, `has_gap`), `conc.mbt`, `ffi.mbt`, `ipc.mbt`,
  `memory.mbt`, `contract.mbt`, `lockstep.mbt`, `ifds_spike_wbtest.mbt`. CFG
  does not turn a match expression into branch nodes, `stmt_always_exits` is
  unchanged, and `eva`/`relation`/`report` keep their conservative defaults.
- FFI move tracking is **per arm** (`ffi_visit_stmt`): each arm starts from
  the state the match was entered with and its moves/frees are merged after,
  because only one arm executes. MEASURED on `moonbitlang/async@0.22.11`,
  where `read_via_event_bus_windows` passes `buf` `#owned` in two sibling
  arms: a sequential walk reported a false `FFI-USE-AFTER-MOVE` on the second
  arm (`io_windows.mbt:162`, `:234`); with the per-arm state the two rows are
  gone.

`src/app/match_expr_wbtest.mbt` holds **15** tests (7 helpers; 22 functions in
the file) pinning the AST shape, L2 out-of-bounds and taint indices in arm
expressions and blocks, interpolation holes in arms, equal-arm join, a
returning arm not joined, the positive control, `catch` in the subject, an
`if`-block subject, the no-arrow fallback, call counting, `break` in an arm,
dynamic `return`/agreeing/differing arms, and the per-arm FFI move.
`src/app/parser_test.mbt` updates its two `match-expression` assertions.
`moon test src/app` reads **531 passed, 0 failed** on native, wasm and js
(516 → 531). `src/app/pkg.generated.mbti` gains one line:
`EMatch(Expr, Array<MatchArm>)`.

#### MEASURED, ON ONE VARIABLE: the corpus (70 projects)

The baseline binary is the round-4 tree (archived `cli-700dd0da-base.exe`,
hash prefix `700DD0DA8E83`); the new binary is this tree (`A52A46DE1B2D`).
Both ran over the same corpus snapshot. **49 of the 70 projects moved** on at
least one counter; the other 21 are identical on every counter. The 23
projects whose findings sidecar moved:

| project | statements | unsup expr | events | steps | findings |
| --- | ---: | ---: | ---: | ---: | --- |
| `moonbit_CFFExplorer` | +173 | −153 | +3,332 | +441 | +41 / −0 |
| `moonbit_CIG` | 0 | −8 | −3 | +8 | +1 / −1 |
| `moonbit_CallerCheck` | +5 | −8 | +19,596 | +3,982 | +2 / −0 |
| `moonbit_CheatEngine` | +100 | −103 | +258 | +27 | +8 / −2 |
| `moonbit_Checkmarx` | +25 | −13 | −55,979 | +176 | +5 / −4 |
| `moonbit_DependencyWalker` | +17 | −36 | +1,524 | +182 | +1 / −1 |
| `moonbit_EvolvedValueAnalysis` | +104 | −33 | +49,838 | +7,094 | +7 / −5 |
| `moonbit_Falco` | +56 | −40 | −1,269 | −289 | +6 / −2 |
| `moonbit_Ghidra` | +7 | −28 | +3,447 | +57 | +2 / −2 |
| `moonbit_IDA` | +18 | −10 | +6,521 | +919 | +2 / −3 |
| `moonbit_Intune` | +11 | −13 | +130 | +183 | +1 / −1 |
| `moonbit_KuiwanCodeSecurity` | +449 | −197 | +2,686 | +13,973 | +47 / −42 |
| `moonbit_MicrosoftPurviewInformationProtection` | +33 | −36 | +77,367 | +5,076 | +7 / −2 |
| `moonbit_PE-bear` | +17 | −32 | −7,442 | −5,786 | +1 / −3 |
| `moonbit_PIE` | +84 | −64 | +35,500 | +3,630 | +20 / −3 |
| `moonbit_RELRO` | +10 | −17 | −1,383 | +12 | +0 / −1 |
| `moonbit_SMAP` | 0 | −9 | +3,940 | +3,550 | +7 / −5 |
| `moonbit_SeccompBPF` | +133 | 0 | +26,809 | +5,991 | +6 / −4 |
| `moonbit_TCPDump` | +66 | −84 | −1,390 | −198 | +3 / −2 |
| `moonbit_Tracee` | +34 | −43 | −2,284 | −1,062 | +2 / −1 |
| `moonbit_VisualExpert` | +9 | −19 | −16 | +10 | +1 / −0 |
| `moonbit_pefile` | +20 | −17 | +321 | +91 | +4 / −4 |
| `moonbit_x64dbg` | +39 | −12 | +326 | +16 | +2 / −0 |

Totals: files **1,138** and functions **11,501** unchanged; statements **76,857
→ 79,021** (+2,164; 49 projects up, none down), `unsupported_statements` **545
→ 557** (+12), `unsupported_expressions` **5,630 → 3,882** (−1,748; none up,
62 down), findings **1,663 → 1,751** (+88), abstract findings **1,065 →
1,135** (+70), dead **0**, unreachable **1**, infinite-loop **8**, taint sinks
**325 → 324** (−1), trace events **3,553,860 → 3,718,037** (+164,177), steps
**664,194 → 703,791** (+39,597).

Shapes: arrow lambda **302 → 330**, catch handler **608 → 615**,
if-expression **1,593 → 1,698**, `match-expression` **1,692 → 0**,
`noraise handler` **85 → 85**, string interpolation **781 → 573** (−208),
unmodelled expression **569 → 581** (+12); `unsupported_expressions ==
sum(shapes)` holds **70/70** on both sides and invariant bad is 0 on both
sides. The rises are the arm bodies: **105** `if`-expressions, **28** arrow
lambdas, **7** catch handlers and **12** unmodelled expressions inside blocks
that were never parsed. String interpolation falls **208** because a `\{...}`
hole inside a match-expression was counted as a declared hole before and is
now inside a modelled arm, where `read_hole_exprs` reads it. The **12** new
unsupported statements are unmodelled expressions inside those arm bodies.

Findings sidecars: **47 identical, 23 different**. Rows by rule: gained
`BUDGET-EXCEEDED` **102**, `INTEGER-OVERFLOW` **46**, `INDEX-OOB` **23**,
`TAINT-INDEX` **4**, `IPC-VIEW-STALE` **1** (176 rows); lost
`BUDGET-EXCEEDED` **84**, `TAINT-INDEX` **2**, `INTEGER-OVERFLOW` **1**,
`TAINT-ALLOC` **1** (88 rows). Net **+88** = abstract **+70** (45 + 23 + 2 + 1
− 1) + `BUDGET-EXCEEDED` **+18** (102 − 84).

- **CFFExplorer +41 / −0** (65 → 106): all **41** are `INTEGER-OVERFLOW` in
  three functions of `pe/parse.mbt` — `parse_optional_header` (lines
  322–529), `parse_resource_dir` (936–983) and `read_res_string` (1047) —
  where the bound now includes an arm value that was `?` while the match
  expression was unmodelled.
- **PIE +20 / −3** (49 → 66): **17** `INDEX-OOB` in `builtins.mbt`
  (`bi_head` … `bi_not`) are the abstract part; **3** `BUDGET-EXCEEDED` moved
  up and **3** down in `eval.mbt` and `parser.mbt`.
- **CheatEngine +8 / −2** (10 → 16): `Engine::dispatch` gains **5**
  `INDEX-OOB` (`src/engine/engine.mbt:236,402,468,524,648`) and
  `read_int_bytes` gains **2** `INTEGER-OVERFLOW` and **1** `TAINT-INDEX` at
  `src/model/value.mbt:24,26`. Its old `INTEGER-OVERFLOW` and `TAINT-INDEX`
  at the same lines are the two lost rows: the index
  `let idx = match e { Little => i; Big => n - 1 - i }` was `?` and is now
  the joined interval, so the evidence changes
  (`b[(off + idx)] = ?` → `= -1 (synthesized input)`) rather than the site.
- **Falco +6 / −2** (6 → 10): `lookup_path` (`event.mbt:211-212`) gains **2**
  `TAINT-INDEX`, **1** `INDEX-OOB` and **1** `INTEGER-OVERFLOW` inside its
  arm; `eval_bool_operand` gains **2** `BUDGET-EXCEEDED` and loses **2**.
- **Tracee +2 / −1** (3 → 4): the gained `IPC-VIEW-STALE` at
  `filter.mbt:494` (`Parser::parse_compare`, field at `:476`) is the subject
  field of a match expression that is now tracked; `eval_filter` gains one
  `BUDGET-EXCEEDED` and loses one.
- **PE-bear +1 / −3** (70 → 68): gains one `BUDGET-EXCEEDED`
  (`resources/resources.mbt:183`), loses two (`:185`, `:228`) and one
  `TAINT-ALLOC` at `exports/exports.mbt:107`, where `n_funcs` is a match
  result and `Array.make(?, ...)` becomes `Array.make(n_funcs, ...)`.
- **RELRO +0 / −1** (6 → 5): `RelroImage::read_slot` binds
  `let si = match ... { Ok(v) => v; Err(e) => return Err(e) }`; the returning
  arm is not joined, so the old `TAINT-INDEX` at `relro.mbt:408` (evidence
  `= 0 (synthesized input)`) is gone.
- **VisualExpert +1 / −0**: `visit_cycle` (`graph.mbt:114`) gains one
  `TAINT-INDEX` on `stack[top]` with `top` read from an arm.

#### THE SELF-SCAN AND THE REGISTER

On this tree: **89 files, 1,574 functions, 12,869 statements, 987,940 events,
253,943 steps, 127 L2 findings, 302 findings, 0 dead, 0 unreachable, 2
infinite-loop, 28 taint sinks, 562 range_vars**, `unsupported_statements`
**4** (unmodelled expression 4), `unsupported_expressions` **411** (arrow
lambda 6, catch handler 19, if-expression 375, string interpolation 5,
unmodelled expression 6; sums to 411; `match-expression` 0);
`match_inventory`: statements **580**, expressions **239**, arms **2,801**,
guards 0, bindings **2,128**; VCs **2 / 1 / 3**. The six self-scan runs read
**3,477 ms** to **4,402 ms** (3,477 / 3,805 / 3,883 / 3,904 / 3,987 /
4,402 ms) with identical counts; `node scripts/qa/selfscan_register.mjs`
passes **203** checks, 0 failures. The register is **245** claims (was 199);
all **125** `BUDGET-EXCEEDED` claims are COVERAGE claims: **+46** = 29 claims
on nine new functions of the round + 13 on ten existing functions that now
walk arm bodies + 7 more on nine existing rows − 3 gone.

#### ECOSYSTEM

`ecosystem_regression.mjs` on the same pinned trees:

- `moonbitlang/x@0.5.9`: statements **10,536 → 10,607** (+71),
  `unsupported_statements` **233** unchanged, `unsupported_expressions` **991
  → 912** (−79; the 79 `match-expression` shapes are gone), events **632,942 →
  635,317**, steps **75,373 → 75,782**, `range_vars` **219 → 218**, findings
  **296 → 299** (+3 / −0): two `INDEX-OOB` at `time/zone_windows_data.mbt:293`
  and `:347` and one `TAINT-INDEX` at `:380` in `Zone::from_windows_rules` —
  an arm expression `_ => offsets[candidates[0].1]`, a subject
  `match records[0]`, and `records[index]` whose `index` now carries `rules`'
  taint through the arm join.
- `moonbitlang/async@0.22.11`: statements **7,713 → 7,734** (+21),
  `unsupported_statements` **893** unchanged, `unsupported_expressions` **1,862
  → 1,797** (−65), events **193,395 → 223,144**, steps **18,400 → 23,096**,
  findings **181 unchanged, sidecar byte-identical**.
- `moonbitlang/lexer@0.4.5`: statements **437** unchanged,
  `unsupported_statements` **75** unchanged, `unsupported_expressions` **86 →
  78** (−8), events **11,152 → 11,156**, steps **1,962 → 2,110**, findings
  **4 unchanged, sidecar byte-identical**.

The baseline was rewritten deliberately with `--write-baseline` on the same
pinned versions, after which `ecosystem_regression.mjs` reads **PASS (3
comparisons, 0 differences)** and `ecosystem_regression_falsify.mjs` **PASS
(16 assertions, 0 failures)**.

#### WHAT THIS ROUND DOES NOT CLOSE

CFG does not branch on an `EMatch`: it sees the arm bodies for `break`/`return`
and gaps, not as separate nodes, so no `unreachable`/dead-code claim is made
about an arm expression. `eva` and `relation` keep their conservative defaults
for `EMatch`; `contract`'s `subst` and `collect_expr_vcs` treat it as opaque
(arm bodies' VCs are collected by `exec_contract_stmts`). Assignments to a
local env inside an `EMatch` arm are not propagated out through the expression
value. A match block without arrows stays a declared `match-expression` gap.
Each count is listed in `docs/qa/STATUS_2026-12-13.md` §16. No version bump was
made in this round; the tagged `v0.1.47` is unchanged, and the next release's
notes must name both `ExprKind::EInterp` and the new `ExprKind::EMatch`.

### The QA round of 2026-12-15, second pass — the raise clause is consumed, not the body

One question, asked of the tree the previous round left: **a function header's
`raise` clause is a declaration the parser must know how to step over — how
much of the body was it hiding, and what does the return type say?**

#### What was measured first, and what it falsified

A scan of the corpus found **262** `fn` lines with `raise` in **29** projects
(**149** typed raise, **48** bare raise, **65** other shapes). The round's own
prediction was that a `raise` header hides the whole function body. **The
measurement falsified that prediction for the typed form.** `fn f() -> Int
raise Error {` had its body parsed all along: `collect_type` ran past the
return type through `raise Error` and recorded `ret_ty` as `"Int raise
Error"` — a string that is not a type name. Only the **bare** `fn main raise {`
with no `->` left `raise` where `parse_fn_body` expected `{`, so it reported
"has no body" and the top-level loop skipped the whole brace block: **7
functions in 4 projects** (`ApplicationVerifier` 2, `KuiwanCodeSecurity` 3,
`Scudo` 1, `pydbg` 1). The first version of the tests — body parsed, no
`ret_ty` assertion — passed while the return type was still wrong; the `ret_ty`
pin was added, failed on `Int raise @base.ScanError`, and the parser was fixed.

#### What was repaired

`collect_type` gains a `stop_at_raise` flag (set only while collecting a
function header's return type) so a top-level `raise` ends the type;
`parse_fn_head` then consumes the clause — `raise`, an optional type path or
bare `raise` — and **does not model exception values**. A `raise` at depth > 0
inside a function-typed parameter (`() -> Unit raise CfgViolation`) is still
collected as part of the parameter type. `src/app/fn_raise_wbtest.mbt` holds
**6** tests pinning the bare clause, the typed clause (`ret_ty` `"Int"`), the
qualified clause (`ret_ty` `"Int"`), the generic return type (`ret_ty`
`"Result[Int, String]"`, `async`), a `raise` inside a function-typed parameter
(kept in the parameter's type), and a body-less declaration with a `raise`
clause (still reported as "has no body"). `moon test src/app` reads **504
passed, 0 failed** on native, wasm and js (498 → 504).

#### MEASURED, ON ONE VARIABLE: the corpus (70 projects)

The baseline binary is the tree at `ccc7a21`; the new binary is this tree. Both
ran over the same corpus snapshot. **Only 4 of the 70 projects moved**; the
other 66 are identical on every counter.

| project | functions | statements | unsupported expr | shapes moved | events | steps | findings |
| --- | ---: | ---: | ---: | --- | ---: | ---: | --- |
| `moonbit_ApplicationVerifier` | +2 | +77 | −24 | interpolation 111→83, match 27→31 | +86 | +77 | 0 |
| `moonbit_KuiwanCodeSecurity` | +3 | +55 | +3 | if-expression 157→159, match 173→174 | +3,516 | +2,020 | +1 |
| `moonbit_Scudo` | +1 | +25 | −13 | interpolation 13→0 | +38 | +30 | 0 |
| `moonbit_pydbg` | +1 | +37 | −18 | interpolation 22→4 | +43 | +32 | 0 |

Totals: functions **11,494 → 11,501** (+7), statements **76,956 → 77,150**
(+194), `unsupported_statements` **870** unchanged, `unsupported_expressions`
**5,873 → 5,821** (−52), findings **1,654 → 1,655** (+1), abstract findings
**1,061** unchanged, dead **0**, unreachable **1**, infinite-loop **8**, taint
sinks **324** unchanged, trace events **3,552,171 → 3,555,854** (+3,683), steps
**660,259 → 662,418** (+2,159). Shapes: arrow lambda 301→301, catch handler
590→590, if-expression 1,589→1,591 (+2), match-expression 1,687→1,692 (+5),
string interpolation **850→791** (−59), unmodelled expression 856→856;
`unsupported_expressions == sum(shapes)` holds 70/70 on both sides. Findings
sidecars: **69 identical, 1 different** — `KuiwanCodeSecurity` gains one
`BUDGET-EXCEEDED` at `p0-spike/moonbit-grammar/probe/main.mbt:52`, function
`run`. After the `ret_ty` stop was added, the 70-project recount was run again:
every total above is identical to the recount before it — the return-type
cleanup changes no counter on this corpus.

#### THE SELF-SCAN AND THE REGISTER

On this tree: **87 files, 1,510 functions, 11,711 statements, 876,035 events,
176,752 steps, 128 L2 findings, 256 findings, 0 dead, 0 unreachable, 2
infinite-loop, 28 taint sinks, 544 range_vars**, and `unsupported_expressions`
**521** (arrow lambda 6, catch handler 19, if-expression 293, match-expression
192, string interpolation 5, unmodelled expression 6; sums to 521); VCs
**2 / 1 / 3**. The **2×2** decomposition: old tree (`ccc7a21`) + old binary
reads **86 / 1,501 / 11,662 / 867,225 / 175,387**, old tree + new binary reads
the same on every counter, and new tree + old binary reads the row's new
numbers — so the analyser change alone moves nothing on the old tree's own
source and the source change alone moves the row. The new test file alone
carries **1 file, 9 functions, 43 statements, 68 events, 10 steps, 0 findings,
0 unsupported expressions**; `parser.mbt` alone moves **+6 statements**
(1,503 → 1,509), **+8,566 events** (47,893 → 56,459) and **+1,320 steps**
(10,873 → 12,193) with the same **10** L2 findings. The six self-scan runs read
**1,832 ms** to **2,027 ms** with identical counts; `node
scripts/qa/selfscan_register.mjs` passes **171** checks, 0 failures.

#### THE ECOSYSTEM DID NOT MOVE

`ecosystem_regression.mjs` on the same fetched trees reads **PASS (3
comparisons, 0 differences)** against the unchanged baseline —
`moonbitlang/x@0.5.9` unsupported **946**, `moonbitlang/async@0.22.11`
**1,861**, `moonbitlang/lexer@0.4.5` **86**, findings **296 / 181 / 4**, and the
findings sidecar SHA-256 unchanged on all three. No baseline rewrite was made;
`ecosystem_regression_falsify.mjs` passes **16** assertions, 0 failures.

#### WHAT THIS ROUND DOES NOT CLOSE

Exception values are not modelled: the `raise` type is consumed and discarded,
so an exception flow stays out of the abstract model. A body-less declaration
with a `raise` clause (5 trait declarations in the corpus) still produces the
parser's "has no body" issue, pinned by a test. A `raise` inside a
function-typed parameter stays part of the parameter type (7 in the corpus).
The interpolation residual is **791** (this round reads **59** back; the
previous round's `raise` attribution of 187 holes was an over-count — see the
correction above). Each count is listed in `docs/qa/STATUS_2026-12-13.md` §14.
No version bump was made in this round; the tagged `v0.1.47` is unchanged, and
the next release's notes must name the `ExprKind::EInterp` variant.

### The QA round of 2026-12-12 — the gap, by shape

One question, asked of the analyser itself: **where is it blind, and how much of the blindness is `match`?**

#### The count was published without what it counted

`summary.json` carried `unsupported_statements` — how many things the parser could not model —
and nothing that said **which**. A reader who wanted to know where the next improvement should
go had to guess, and a guess published as a fact is how a corpus ends up described by a number
no tool measured. The summary now carries the breakdown beside the count it explains:

| the field | what it is |
| --- | --- |
| `unsupported_shapes` | the count, broken down by the shape that caused each one |
| `unsupported_kinds` | the number of **statements** the parser refused, beside the number of **things** it could not model |
| `unsupported_expressions` | the **expressions** the analyser replaced with "unknown" |
| `unsupported_expression_shapes` | those expressions, with the label the analyser gave each |

**THE SHAPES ADD UP TO THE COUNT THEY EXPLAIN.** One increment, one shape: the breakdown *is*
the total, counted by cause, so the two cannot drift apart. The keys are sorted, so the same
measurement always produces the same bytes.

**THE EXPRESSION SIDE IS NOT THE STATEMENT SIDE, AND THAT IS THE POINT.** A statement whose
*expression* is not understood is still a modelled statement, so it counts in
`unsupported_statements` without counting in `unsupported_kinds`. And the arms of a `match`
**expression** are an expression the analyser could not model inside a statement it *did*
model — so the statement count never saw them at all. Publishing only the statement side would
have left the largest region of the blind spot unmeasured.

#### MEASURED, ON THE CORPUS THE LAST ROUND MEASURED

The corpus is a directory on the machine and it **moves**, so the measurement is over the
round-2 snapshot (`corpus-snap-2026-12-09`: 70 projects, **1,133** `.mbt`) — the corpus the
last round's published numbers describe. **The new binary over that corpus reproduces the last
round's totals to the digit**: files **1,133**, statements **66,843**, steps **280,375**,
unsupported **5,043**, findings **1,309**. A measurement-only change has to do exactly that,
and this is the first time a **full 70-project sweep has been run over a snapshot** at all.

**THE STATEMENT SIDE — 5,043 in all:**

| shape | count | share |
| --- | --- | --- |
| `match` | **3,600** | 71.4% |
| `unmodelled expression` | **1,435** | 28.5% |
| `let-destructure` | **4** | 0.1% |
| `for-header` | **3** | 0.1% |
| `struct` | **1** | 0.0% |

**THE EXPRESSION SIDE — 3,803 in all:** `unmodelled expression` **1,435** (the tails of
statements that were counted), `match-expression` **1,200**, `if-expression` **999**, `arrow
lambda` **169**. Of those, **2,368** are in **no statement count at all** — the arms of a
`match` expression, the blocks of an `if` used as an expression, the body of an arrow lambda:
The arms of a `match` expression are not even **parsed**; the other two are parsed and then
**discarded**. All three sit inside statements the analyser *did* model, which is exactly why
the statement count never saw them.

**SO THE GAP IS 7,411 COUNTED GAPS, NOT 5,043.** 5,043 statements, plus the 2,368 expressions no statement
count can see. And **`match` is 4,800 of them** — 3,600 statements plus 1,200 expressions —
which is **64.8%** of the whole gap. That is the size of the next round's work, measured by
the tool that has to do it. **AND A COUNT OF GAPS IS NOT A COUNT OF STATEMENTS**: one `match`
hides a whole body, so those 4,800 are 4,800 bodies the analyser never looks at — the number is
how many regions it skips, not how many lines they hold.

**AND A CLAIM THAT WAS NEVER ESTABLISHED IS RETIRED.** An exploration in the round's archive
claimed the `match` statements were "97%" of the gap. It was never published, and it could not
have been: the corpus-side number was a **regex over the source** and the analyser-side number
was the analyser's own total — two different things — and per project they agreed exactly in
**2 of 70**, with the aggregate agreement (**103.7%**) a coincidence of two errors pointing
opposite ways. The decomposition now comes from the analyser itself, so the question has an
answer that needs no guess: **71.4% of the statements, 64.8% of the whole gap.**

**AND THE SAME BREAKDOWN, MEASURED ON THE CORPUS AS IT STANDS TODAY.** The corpus has grown
since the round-2 snapshot — **1,138** `.mbt` now, and the snapshot of it has been swept in full
for the first time — and the breakdown moves with it and stays the same shape: **5,068**
unsupported statements (`match` **3,625**, 71.5%; `unmodelled expression` **1,435**, 28.3%;
`let-destructure` **4**; `for-header` **3**; `struct` **1**) and **3,810** expressions, of which
**2,375** are in no statement count (`match-expression` **1,199**; `if-expression` **1,007**;
`arrow lambda` **169**). Both breakdowns still add up to their counts, project by project.
A breakdown that moves with the corpus is a measurement; one that did not would be a constant.

**AND THE COUNT AND THE KINDS DIFFER, BY TWO.** **3,610** statements were refused; **5,043**
things were not modelled; the difference is 1,433 statement-level unmodelled expressions, and
**two** refused statements the counter never counted — the `let (a, b)` and `let [a, b]`
declarations with no initializer, the only two paths in the parser that produce a refused
statement without incrementing. Publishing both numbers is what makes that visible instead of
silent.

#### THE CORPUS IS NOW MEASURED TWICE OVER, AND BOTH TIMES BY THE TREE'S OWN TOOLS

**THE COVERAGE.** The analyser reads **1,138** of the **9,546** `.mbt` files on disk —
**11.9%** — and the arithmetic **closes**: read + skipped = on disk, with **0** modules
outside the corpus (`scripts/qa/workbuddy_measure.mjs --coverage-only`).

**THE SNAPSHOT.** `corpus-snap-2026-12-12` is **byte-identical to the corpus file by file**
(1,138 `.mbt` on each side, 0 files on one side only, 0 content differences), and it is taken
by the tool with the walk's own rules, so the copy holds exactly the files the analyser reads
(`--snapshot`).

#### THE ARMS, COUNTED BY THE ANALYSER THAT CANNOT SEE THEM

**THE COUNT.** `summary.json` now carries `match_inventory`: the arms of every `match` the
analyser reads, counted with the analyser's own tokens, **without the arms being modelled**.
The arms are still invisible to the analysis — that has not changed, and the INVENTORY moved
nothing by itself; what moved the numbers was the fix that came after it, and the amount is
measured below. What the count buys is that the size of the arms is now a number the tool
measured rather than a guess about how big the work is.

MEASURED on `corpus-snap-2026-12-12` (70 projects, 1,138 `.mbt`):

| the inventory | count |
| --- | ---: |
| matches | **4,824** — 3,625 statements, 1,199 expressions |
| arms | **14,707** |
| arms with an `if` guard | 96 |
| arms with a `\|` alternative | 370 |
| names the arms bind | 7,054 |

**THE PATTERNS.** `constructor` **10,987** (74.7%), `literal` **1,872** (12.7%), `wildcard`
**925** (6.3%), `other` **613** (4.2%), `tuple` **251** (1.7%), `binding` **59** (0.4%). The
bodies are `expression` **12,709** (86.4%) and `block` **1,998** (13.6%). Both breakdowns add
up to the arms they explain, project by project — **14,707 = 14,707** — and the matches the
inventory counted are **exactly** the matches the analyser refused (**4,824 = 4,824**), which is
the check that says the inventory is counting the same matches the analyser is refusing and
not something else.

**AND THE COUNT MOVED NOTHING — THE FIX THAT CAME AFTER IT MOVED SOMETHING, AND THE
AMOUNT IS MEASURED.** The inventory itself changed no count. The round that added it
compared the new binary with the last round's sweep **counter by counter, project by
project** — not just the five totals but every counter in the summary, including the three
maps the totals do not touch (`unsupported_shapes`, `unsupported_expression_shapes`,
`unsupported_kinds`): **1,540** comparisons, **0** differences, on today's corpus **and** on
the round-2 corpus, with no project on one side only.

**THE FIX THAT FOLLOWED IT MOVED THE NUMBERS, AND IT MOVED THEM THE SAME WAY ON BOTH
CORPORA.** The parser now skips a match's **own** block, so a brace in the **subject**
cannot take it (see below): **statements −80**, **steps −42**, **statements the frontend
could not model −1**, **findings 0**. MEASURED on today's snapshot: files **1,138**,
statements **67,466** (**67,546** before the fix), steps **284,674** (**284,716**),
unsupported **5,067** (**5,068**), findings **1,330** — unchanged. The eighty statements
were the arms the parser used to parse as statements of their own, because it had stopped
at the subject's block; the findings did not move, because that garbage was counting
statements, not producing claims.

**AND IT FOUND A DEFECT THE COUNT WAS HIDING.** The parser walks forward to the first `{`
after a `match` keyword and takes it for the match's own block — but a brace inside the
**subject** is not the match's block. MEASURED on the corpus: **42** matches hold a brace in
their subject (an `if` with blocks, a `catch`). The first version of the inventory counted the
arms of the block the parser landed on, and so counted **16** statement matches with no arms
at all — the inventory's own check against the refused count is what exposed them. The
inventory now finds the match's block **from the `match` keyword**, and **the parser's own
skip does too**: the match is skipped whole, subject and block, so its arms are no longer
parsed as statements of their own. The arms are still **not modelled** — they are simply not
garbage any more.

**AND THE ARMS ARE STILL OUT OF REACH.** Of the **6,236** `match` keywords in the corpus the
analyser refuses **4,824** (77.4%): **1,273** of them sit inside another `match`'s arms, and
**24** inside a `catch` block or a declaration block — all of them invisible to the analyser
for the same reason the arms are, and all of them **measured here** by the scanner below, so
the next round knows the size of what it is not seeing.

**AND A SCANNER THAT COUNTS FROM THE TEXT AGREES — AND SAYS WHERE IT DOES NOT.** A
probe that counts the arms from the **text**, with its own masking of the strings, the comments
and MoonBit's block strings, agrees with the analyser **project by project, exactly, on 54 of
the 70 projects**. Where the two differ, **the probe sees more**: **4,939** top-level matches
against the analyser's **4,824** — **115** of them the analyser never reaches as matches at
all, the largest being **62** in `moonbit_KuiwanCodeSecurity`. **The probe's rules about what
the analyser cannot reach were read off the analyser**, so this agreement is
**CORROBORATION, not a second, independent measurement**; the claim that stands on its own is
the ratio — the arms per match come out the same on both sides, **3.049** from the analyser,
**3.050** from the probe.

#### AND NOW THE ARMS ARE MODELLED, AND THE PRICE IS MEASURED

**THE MODEL.** A `match` **statement** is an `SMatch`: the **subject** and the
**arms**. Each arm carries the **names it binds**, an optional **guard** and a
**body**. The subject is evaluated; every arm starts from the **same** state,
its bindings **shadow** an outer name of the same name, the bodies are
analysed, and the arms are **joined**. The **pattern** is not interpreted — the
analyser reads the names a pattern binds and stops there — and a **guard** is
read as a condition, not as a narrowing. **No module is left with a silent
catch-all**: the new variant has an **explicit** arm in **33** places across
**11** analysis modules, so a site that forgets one is a compile error and not
a quietly smaller analysis.

**AND THE COUNT AND THE MODEL ARE ONE PASS, NOT TWO.** The arms are counted
and read in the same walk (`P::parse_match_arms`), so the number the inventory
publishes and the number the model carries **cannot** drift apart. On this
tree the inventory reads **444** statement matches, **187** expression
matches, **2,243** arms, **59** alternatives, **1,570** bound names and **0**
guards — and the model carries the same **2,243** arms and the same **1,570**
names.

**THE CORPUS, BEFORE AND AFTER, ON TWO SNAPSHOTS.** MEASURED on
`corpus-snap-2026-12-12` (70 projects, 1,138 `.mbt`) and on
`corpus-snap-2026-12-09` (1,133 `.mbt`), same analyser, same toolchain, the
only difference being the modelling — and **the step ceiling cannot move the
corpus**, which is measured on both sides further down:

| the corpus | 2026-12-12 | 2026-12-09 |
| --- | ---: | ---: |
| statements | 67,466 → **77,584** | 66,763 → **76,820** |
| statements the frontend could not model | 5,067 → **1,691** | 5,042 → **1,691** |
| of those, `match` statements | 3,625 → **23** | 3,600 → **23** |
| trace events | 2,165,544 → **3,440,724** | 2,133,836 → **3,367,228** |
| steps | 284,674 → **632,278** | 280,333 → **621,161** |
| findings | 1,330 → **1,648** | 1,309 → **1,626** |
| taint sinks | 302 → **321** | 298 → **317** |
| dead code | 0 → **0** | 0 → **0** |
| infinite loops | 3 → **8** | 3 → **8** |

**AND THE FAMILIES MOVE THE SAME WAY ON BOTH.** On the 2026-12-12 snapshot:
`BUDGET-EXCEEDED` **52 → 236**, `INDEX-OOB` **177 → 206**, `INTEGER-OVERFLOW`
**521 → 585**, `TAINT-INDEX` **430 → 473**, `TAINT-ALLOC` **41 → 42**,
`INFINITE-LOOP` **3 → 8**, `UNREACHABLE` **45 → 37**, `DEAD-CODE` **0 → 0**,
**TOTAL 1,330 → 1,648**. **A FAMILY THAT WENT DOWN IS THE BLINDNESS BEING
PAID BACK**: `UNREACHABLE` fell by **8** because a state the analyser could not
refresh is no longer stale.

**AND THE SAMPLING FOUND A REAL DEFECT IN THE NEW CODE, NOT ONLY IN THE OLD
CLAIMS.** Modelling the arms alone put **18** `DEAD-CODE` claims and **66**
`INFINITE-LOOP` claims on the corpus that were **false**, and the cause was
the analyser's own: a `break`, `continue` or `return` in an arm body was read
as an **expression** — a NAME — so the loop the arm sits in looked like it
could never end, and everything after it looked unreachable. MEASURED on the
corpus: `DEAD-CODE` **18 → 0**, `UNREACHABLE` **55 → 37** and `INFINITE-LOOP`
**74 → 8** are **102** claims withdrawn, `BUDGET-EXCEEDED` **254 → 236** is
**18** more, and **4** came **back** — `INTEGER-OVERFLOW` **582 → 585** and
`TAINT-INDEX` **472 → 473** — because the repair reads code the false claim
had stopped the analysis at. **THE CORPUS CARRIES 116 FEWER CLAIMS IN ALL.**
The repair reads an arm body that
is a control statement **as a statement**, and a test pins it
(`src/app/cfg_test.mbt`: *a break in a match arm breaks the loop it sits in*).

**AND THE ECOSYSTEM BASELINE MOVED, AND THE FOUR FALSE CLAIMS THE 0.1.42
RELEASE NOTES NAMED ARE WITHDRAWN.** The baseline is **re-measured**, not
edited: the three pinned targets are analysed with the analyser before the
modelling and with the one after it, over the **same** trees, and the two
sidecars are compared **row by row**. `moonbitlang/x@0.5.9` **249 → 296**
(**51** new, **4** withdrawn), `moonbitlang/async@0.22.11` **178 → 182**
(**4** new), `moonbitlang/lexer@0.4.5` **4 → 4** (**1** new, **1** withdrawn).
**THE FOUR WITHDRAWN ARE THE FOUR FALSE CLAIMS THE 0.1.42 NOTES NAMED** — one
`UNREACHABLE` and three `INDEX-OOB`, all in `Zone::from_windows_rules`, all
with the evidence `index [0,0] vs length [0,0]`: the analyser believed
`records` was **empty**, because the three `records.push(...)` calls are inside
a `match` it could not model. It can model it now, and the three claims that
said the index **is** out of bounds are replaced at the same three lines by the
weaker "the index **may** be out of bounds", which is what the evidence
actually supports.

**AND OF THE 51 NEW CLAIMS ON `x`, 48 ARE ON LINES INSIDE A MATCH ARM.**
**36** of them are in `encoding/decoding.mbt`'s `r_utf_8` — the arms of
`match length { 1 => …, 2 => …, 3 => … }` — and **4** more in `r_utf_16_lo`'s
`_ =>` arm; **2** in `encoding/encoding.mbt`'s `UTF16 | UTF16LE` arm, **2** in
`codec/base64/base64.mbt`'s `26..<52` arm, **3** in `bcrypt/base64.mbt`'s
`65..<=90` arm, and **1** `NONE-DEREF` in `time/zone_windows_data.mbt`'s
`None =>` arm. The other **3** are the weakened replacements of the three
claims withdrawn above. **THE ONE THAT NAMES A FAMILY THE BASELINE DID NOT
CARRY WAS ADJUDICATED AGAINST THE SOURCE**: `time/zone_windows_data.mbt:117`
is `None => gap.unwrap()`, and `gap` is only assigned inside a loop's
condition, so it **may** be `None` — a sound may-claim, and the arm that
carries it was invisible before this round.

**AND ON `lexer` A BUDGET DECLARATION WAS REPLACED BY A DECIDED CLAIM.**
`previous_significant_token` used to run out of its step budget at
`asi.mbt:429` and say so; with the match in the subject read, the function
completes and the analyser makes a **decided** claim instead — a `TAINT-INDEX`
on `tokens[i]`, where `i` comes from the parameter `before` and the loop only
bounds it below. **A budget declaration replaced by a decided claim is the step
forward the analyser is for.**

**AND THE PRICE IS MEASURED AND PAID IN THE OPEN.** The **per-function** step
budget was **not** raised — it is still **2,000** — and the cost shows up where
the analyser says what it did not see: `BUDGET-EXCEEDED` went **52 → 236** on
the corpus (**51 → 234** on the older one) and **7 → 49** on this tree's own
scan. **A function whose steps run out is a function the analyser did not
finish, and the analyser says so instead of pretending.**

**AND THE PACKAGE-WIDE CEILING WAS RAISED IN THIS ROUND, BECAUSE ON THIS TREE
IT WAS BOUND.** It went from **100,000** steps to **400,000**. MEASURED on this
tree, same analyser, only the ceiling changed: at **100,000** the scan read the
tree in **102,533** steps and made **217** findings, **160** of them about the
analyser's own source; at **400,000** it read it in **170,405** steps and made
**254** findings, **197** of them about this source. **THE 37 CLAIMS THAT CAME
ARE THE CLAIMS THE CEILING WAS HIDING, AND NONE WENT** — the register carries
**78** rows and **197** claims, of which **78** are budget claims spread over
**36** rows.

**AND THE CORPUS DOES NOT MOVE FOR THE BUDGET, AND THAT WAS MEASURED ON BOTH
SIDES, NOT ASSUMED.** The corpus was swept with the OLD analyser twice — once
with its ceiling at **100,000** and once with it at **400,000** — and **not one
of the 70 projects moved**: **284,674** steps, **1,330** findings, and all
fourteen family counts identical. The same pair of sweeps with the NEW
analyser moved nothing either (**632,278** steps, **1,648** findings). **SO THE
COMPARISON IN THE TABLE ABOVE IS THE MODELLING AND NOT THE BUDGET** — which is
what makes that table worth reading.

**AND WHAT IS STILL NOT MODELLED IS NAMED.** The `match` **expression** is
still refused — **1,687** of them on the 2026-12-12 snapshot, up from
**1,199** because more of them are now **seen** — and **23** `match`
**statements** still fall back to the refusal path, for a reason this round
did not chase. The **`raise`** is still not modelled, and that is the
analyser's own blind spot: of the **343** new claims on the corpus, **52** sit
in a file that holds a `raise`, where the guard the `raise` sits behind cannot
narrow. And the **patterns** are not interpreted, so `26..<52 => index - 26`
is still a may-claim the pattern would discharge.

#### AND THE LAST RESIDUE OF `match` IS NAMED: A `catch` CLAUSE IN THE SUBJECT

**THE LAST ROUND NAMED A GAP IT DID NOT CHASE — 23 `match` STATEMENTS THAT STILL
FELL BACK — AND THIS ROUND CHASED IT.** They are not a rare corner: **22 of the
23** sit in ONE project (`moonbit_MicrosoftPurviewInformationProtection`) and
**1** in another. A gap that is concentrated like that is ONE SHAPE repeated,
not 23 accidents, and it is where a real defect hides — the same way the arms
round found that a `break` inside an arm was being read as a name.

**THE SHAPE WAS FOUND BY MEASUREMENT, NOT BY READING.** Three candidate
spellings were written as a probe and analysed:

| the probe's statement | unmodelled statements | match statements modelled |
| --- | ---: | ---: |
| `match` whose subject contains `catch { e => … }` | **1** | **0** |
| `match` with a newline between the keyword and the subject | **0** | **1** |
| plain `match` | **0** | **1** |

**THE NEWLINE WAS A CANDIDATE AND IT IS NOT THE CAUSE.** The cause is the
`catch`: `swallow_expr_tail` broke on the keyword the way it breaks on `else`,
so the clause was left standing in front of the block, and a `match` whose
subject ends that way never reaches its own `{`. In a `let` or an `if` the same
leftover clause became statements no source line contains — the shredding this
project has fought before, wearing a different construct.

**AND THE LAW IS ONE SENTENCE: A `catch` CLAUSE BELONGS TO THE EXPRESSION IN
FRONT OF IT.** The clause is now consumed where the expression is understood —
in the grouped expression (`(f() catch {…})`), in a `match`'s subject, and in
the expression tail — and it is pre-consumed at the statement VALUE sites
(`let` ×2, an `if`/`while` condition, a `return`, an assignment's right-hand
side) so that a value the analyser cannot know does not also mark the
STATEMENT as refused. **The handler's body is still not read**, and it is
**counted by name**: `catch handler` is a new entry in the expression-shape map,
**19** on this tree and **590** on the corpus. **A gap that is counted is a gap;
a gap that is skipped is a lie.**

**THE CORPUS, BEFORE AND AFTER.** One corpus snapshot, one toolchain, and ONE
thing changed: the analyser. The "before" is the tree at `29bfdeb`, the "after"
is the tree of this round, and both read `corpus-snap-2026-12-12`. **The before
column was MEASURED TWICE — once in the previous round and once again for this
round, from the tree at `29bfdeb` — and the two readings agree on ALL SEVENTY
PROJECTS**: every counter of every project is the same number, which is what
makes the table a one-variable comparison rather than a story about two moving
things.

| the corpus | before | after |
| --- | ---: | ---: |
| `match` statements the frontend could not model | 23 | **0** |
| `catch` clauses the analyser counted by name | 0 | **590** |
| statements | 77,584 | **77,004** |
| statements the frontend could not model | 1,691 | **1,113** |
| trace events | 3,440,724 | **3,446,274** |
| findings | 1,648 | **1,644** |

**THE STATEMENT COUNT WENT DOWN BY 580, AND THAT IS THE SHREDDING BEING PAID
BACK, NOT CODE BEING LOST.** The identity inside a sweep is `statements =
modelled + unmodelled`: the total fell by **580** and the unmodelled count fell
by **578**, so only **2** statements that used to be modelled are gone — the
rest of the fall is the fragments themselves, the debris a clause left behind
in front of the block that belonged to it. Those fragments were never code:
nothing in the source is on their line. **The check that no REAL statement was
lost is a scope proof, not an aggregate:** the projects whose counters moved
are **43**, and the set of those projects is **exactly** the set of projects
the analyser counted a `catch` clause in — **43** projects, no more and no
less — while **0** of the projects without a clause moved at all. The affected
set is covered and its complement is empty.

**AND THE CLAIMS MOVED IN BOTH DIRECTIONS, WHICH IS WHY THEY WERE ADJUDICATED
ONE ROW AT A TIME.** The family totals barely move — `INDEX-OOB` **206 → 206**,
`TAINT-INDEX` **473 → 473**, `TAINT-ALLOC` **42 → 42** — and that stillness is
not an absence of change: the row-level diff of the corpus shows **26 rows left
and 21 came**, and those **47 rows are NOT 47 changes**. **11 claims account
for 22 of them** — the same `BUDGET-EXCEEDED` claim at a new position inside
its own function, because the function ran out of step budget at a different
line — **19 rows** are `BUDGET-EXCEEDED` rows that came or went because a
function's budget ran out at a different place (**9** left, **10** came), and
the remaining **6 rows** are the `UNREACHABLE` claims described next.
`BUDGET-EXCEEDED` therefore reads **236 → 238**, and the corpus carries
**1,644** claims where it carried **1,648**.

**AND THE REPAIR EXPOSED A THIRD DEFECT, AND IT WAS INVENTING CLAIMS IN SIX
PLACES.** `abs.mbt` modelled **`.to_string()` as the literal `<string>`** — a
placeholder meant to say "a string, contents unknown" — and `length` on a
string literal returns the literal's length, so **every `.to_string()` in the
corpus had length 8**. Any `x.length() == 0` behind one was therefore judged
IMPOSSIBLE, and the branch it guarded was reported `UNREACHABLE`. **Those six
claims were ALREADY in the corpus before this round** — measured: the "before"
sidecar carries all six and `UNREACHABLE` reads **37** there — and the round
took them away. (Inside the round they behaved like a ghost: the FIRST version
of the repair, which replaced the value of `e catch {…}` with an unknown, HID
them; the repair that keeps the value of `e` surfaced all six again **and
BIRTHED A SEVENTH** — at `runall.mbt:228`, where `rest = (t[colon + 1:] catch
{ _ => "" }).trim().to_string()` became a real expression for the first time
and the phantom 8 declared `rest.length() == 0` impossible, so the family read
**38**; only the `.to_string()` repair took all seven away, leaving **31**.)
**SIX claims across four projects were withdrawn, and they were adjudicated
against their source ONE BY ONE, because a family that falls is not
automatically good news:**

| site | what the analyser called impossible | is the claim true? | what the source says |
| --- | --- | --- | --- |
| `runall.mbt:133` `parse_int_opt` | the then-branch, on `t.length() == 0` | **false** | `parse_int_opt("")` returns `None` — that branch is the normal path |
| `runall.mbt:202` `parse_test_def_like_runall` | the then-branch, on `t.length() == 0` | **false** | an empty test definition is what its own message names |
| `runall.mbt:216` `parse_test_def_like_runall` | the then-branch, on `name.length() == 0` | **TRUE** | `name = t.trim()` and `t` is ALREADY trimmed, so `name == t`, and `t` is non-empty past line 202 — the branch cannot be taken |
| `WireShark/src/filter/expr.mbt:405` `parse_filter` | the then-branch, on `trimmed.length() == 0` | **false** | the comment above the function says an empty expression is equivalent to `true` |
| `SymantecDLP/audit.mbt:20` `hex8` | the else-branch, because `text.length() >= 8` was held to be ALWAYS true | **false** | `value = 1` gives `"1"`, length 1 — the padding branch is the common one |
| `DependencyWalker/version.mbt:106` `split_constraint` | the else-branch, because `b.to_string().length() > 0` was held to be ALWAYS true | **false** | a `StringBuilder` no character reached stays empty, so the condition is false |

`UNREACHABLE` on the corpus therefore reads **37 → 31**, a fall of **six**, and
**a family that falls is not automatically good news: FIVE of the six were
FALSE claims leaving, and ONE WAS TRUE.** The true one is `runall.mbt:216`, and
it is named here rather than buried in the number: the repair withdrew a claim
the analyser had got RIGHT, because the analyser no longer knows the length of
a `.to_string()` and **an analyser that does not know cannot claim**. A true
claim leaving is a LOSS, and it is the price of a repair that stopped inventing
five. The other five are named above with the source line that refutes each
one, and the seventh — the one the catch repair invented itself, and the only
false claim of the seven that the round had to kill on its own account — died
with them.

**AND ON THIS TREE THE REFUSED STATEMENTS FELL FROM 23 TO 4.** All **19** that
left were `unmodelled expression`, and this source holds **19** `catch` clauses
— the two counts are the same **19**. This tree had **no** `match` fallback to
begin with (its `match` shape map was already empty), so what the repair
changed here is the CLAUSE ACCOUNTING: a `let` whose value carries a `catch` is
a modelled `let` with its own value again, instead of a refused statement. The
**19** clauses in this source are counted by name as `catch handler`. The
**four** that remain are all `unmodelled expression` — `unsupported_kinds` reads
**0**, so there is no `let-destructure` left to name — and the tree's own
statement count rose by **17**, from **11,179** to **11,196**, because the
clauses are statements again instead of debris.

**AND THE ROUND FOUND A SECOND DEFECT, AND IT NAMES ITSELF IN THE REGISTER.**
`is_op` is a TWO-LINE predicate — `tok.kind == TOp && tok.text == text` — and
the self-scan reported **`BUDGET-EXCEEDED` on it**: *"this function's own step
budget was exhausted"*. That sentence cannot be true of two lines. The reason
is in `src/app/interp.mbt`: `p.steps` is the **TRIAL's** counter, and the check
that reports the claim runs inside **whichever function is executing**, so the
claim names the innermost CALLEE and not the budget's owner. **THE PROOF IS
THAT THE CLAIM MOVED WITHOUT ITS FUNCTION CHANGING, AND IT MOVED TWICE IN ONE
ROUND**: it sat on `skip_balanced_braces`, moved to `is_op` when the clause
repair changed where a trial runs out, and moved again to
`P::swallow_expr_tail` when the `.to_string()` repair did the same — while none
of those three functions changed. A claim that moves like that is a claim about
the trial. **It is recorded in the register as exactly that** — a coverage claim
whose wording is weaker than it sounds — and the repair (report the budget
against the ENTRY function, and say "the trial") is the NEXT round's target,
because moving it rewrites the identity of the corpus's largest family
(**238** claims) and that has to be one attributable round, not a side effect.

### The QA round of 2026-11-25

Two questions, asked of the tree that 0.1.37 shipped: **is every finding family pinned by a test**, and **what happens when the interpreter runs out of depth**.

#### The first question: forty-one families, and the one nothing pins

The roster is **41** finding families. **Five** of them are RESERVED — `PARSE-GAP`,
`USE-AFTER-FREE`, `POINTER-ARITHMETIC`, `MEMORY-LEAK` and `FORMAT-STRING` — and they
never fire, by construction. Of the **36** that do — **measured on the 0.1.37 tree, and
kept here as that measurement; the paragraphs below state what changed since**:

| coverage | families |
| --- | --- |
| blackbox **and** whitebox | **6** — `DEAD-CODE`, `UNREACHABLE`, `INFINITE-LOOP`, `TAINT-INDEX`, `INDEX-OOB`, `FFI-SIGNATURE-CONFLICT` |
| blackbox only | **26** |
| whitebox only | **3** — `TAINT-ALLOC`, `RANGE-VIOLATION`, `BUDGET-EXCEEDED` |
| **no test at all** | **1** — `UNSUPPORTED`, produced at `src/app/abs.mbt:1245` |

**AND THAT LAST ROW IS NOW EMPTY.** The audit reported `UNSUPPORTED` as the one
family of the 36 with no test at all, and the fix is one test in `src/app/eva_test.mbt`:
a tainted value that reaches `abort` is reported as `UNSUPPORTED`, with the evidence
naming the callee, the mode the abstract layer files it under, and the function it was
found in — **plus a control in the same test**, the same sink called with a literal
argument, which must produce no claim at all. Without the control a rule that reported
every `abort` would pass. The count is now **9 / 27 / 0 / 0**: nine families with
both a blackbox and a whitebox test (`BUDGET-EXCEEDED` joined them with the recursion
fix, and `TAINT-ALLOC` and `RANGE-VIOLATION` with the allocation tests below),
twenty-seven blackbox only, **none** whitebox only, and **none untested**.

**THE FALSIFICATION IS PROVEN, NOT ASSUMED.** With the producing site at
`src/app/abs.mbt:1249` re-pointed at another family, the new test fails at exactly the
line that claims the count — `expected 1, actual 0`, no panic and no abort — and with
the site restored it passes. A test that still passes when the behaviour it claims to
pin is removed is not a test.

**AND THE NAME READS LIKE SOMETHING IT IS NOT, WHICH IS WHY THE GAP HID.**
`UNSUPPORTED` sounds like "a construct the parser could not model" — and that is
`PARSE-GAP`, a RESERVED family that never becomes a finding. `UNSUPPORTED` is
`UnsupportedSink`, a **taint-sink** family: `abort`, `panic` and `fail` are sinks the
L2 treats specially because the parser does not model what they do to control flow.
The contract in `family.mbt` says so; the name does not. The test now pins the
difference by asserting the message, which reads *"may reach abort/panic"*.

**AND THE LAST TWO WHITEBOX-ONLY FAMILIES WERE WHITEBOX-ONLY BY PLACEMENT, NOT BY
NATURE.** The audit reported `TAINT-ALLOC` and `RANGE-VIOLATION` as covered by
`alloc_rules_wbtest.mbt` and nothing else. But that file's own `abs_count` calls
`run_abstract(ast, 10, 1000)` — **exactly** what `eva_test.mbt`'s `eva_count` calls —
so the same source string is measured by the same layer, and only the FILE KIND
differed. Four tests in `src/app/eva_test.mbt` now drive both families from a source,
each with a control:

| family | positive | control |
| --- | --- | --- |
| `TAINT-ALLOC` | `Array::make(n, 0)` with an untrusted `n` → exactly 1, message *"may control an allocation size"*, naming `n` | `Array::make(4, 0)` → **0** |
| `RANGE-VIOLATION` | the same source → exactly 1, message *"allocation size may be negative"* | a constant size → **0** |

The two families are separate on purpose, and the same source carries both: a size can
be tainted and provably non-negative, or untainted and negative. The assertions pin
WHICH range violation it is — `family.mbt` has two production sites for it, and the
negative-size message is the one this source produces.

**THE FALSIFICATIONS ARE PROVEN, AND FOR `TAINT-ALLOC` THEY RUN IN OPPOSITE
DIRECTIONS.** Making the family never fire (`abs.mbt:1195` → `if false`) reddens the
**positive** and leaves the control green; making it always fire (`|| constant_size`)
leaves the positive green and reddens the **control**. A test that survived both would
measure nothing. For `RANGE-VIOLATION` the sign test (`abs.mbt:1209`) was removed the
same way: positive red, control green. Each falsification was measured by the FAILING
TEST NAME out of a whole-suite run, not by parsing a summary line — two earlier
versions of that harness were wrong, and both were wrong in the MEASUREMENT: one could
not tell a compile failure from a test failure, and one passed a filter with spaces
through a shell, so `size` arrived as a positional DIRECTORY argument
(*"Failed to canonicalize input filter directory `size`"*).

#### The second question: the corpus contains no recursion at all

**ZERO** of the **251** embedded sources in the test corpus and **ZERO** of the **6**
fixture files contain a self-recursive function, and **ZERO** mutually recursive
pairs. That was measured with **two independent algorithms** — one that matches the
braces of a body, one that slices the body out by text — and the two agree exactly,
so the zero is not one parser's opinion.

The analyser's **own** source is the opposite: **61** self-recursive functions and
**16** mutually recursive pairs. The shape it sees most is the shape no test pins.

**THE SELF-LOOP HANDLING IS CORRECT — AND IT WAS UNPINNED UNTIL THE TESTS BELOW.** An
empty loop body makes `last_node` fall back to the header, so the CFG carries the
self-loop `h → h`; the empty-body and the with-body variants produce the **same 5**
findings (`UNREACHABLE`, `DEAD-CODE`, `INFINITE-LOOP` ×3). But the measurement found
**0 of the 242** `#|` blocks in the corpus with an empty loop body, and **0 of 713**
loops in the analyser's own source — so the shape was right by the fallback in
`last_node` and not by a test. That is now closed: `src/app/cfg_test.mbt` asserts the
self-loop (`from == to` with kind `EBack`) for an empty body, and the **control**
beside it asserts that the same loop WITH a body keeps its back edge on two different
nodes. Without the control a CFG that collapsed every loop to a self-loop would pass.
The falsification is proved: with the fallback at `cfg.mbt:195` re-pointed, the test
fails at the line that claims the count (`expected 1, actual 0`) while the **control
stays green** — so the falsification moves the one thing the test claims and nothing
else. `src/app/cfg.mbt` is byte-identical to HEAD afterwards.

#### And the round found a real defect: recursion lost its findings, silently

**THE DEPTH GUARD RETURNED `VUnknown` AND SAID NOTHING.** `src/app/interp.mbt`
followed a call chain until the depth budget was spent, and then returned
`VUnknown` — **no claim, no event, no trace**. A truncated analysis was
indistinguishable from a clean one: the report said "nothing to report" where it
should have said "I stopped looking".

**THE FIX REPORTS THE TRUNCATION; IT DOES NOT DEEPEN THE ANALYSIS.** The depth limit
itself is unchanged — it is **6**, at `src/command/command.mbt:1044` — and no
`--max-depth` flag was added, because the scope of this fix is the **report**, not
the budget. At the guard the interpreter now emits an **undecided**
`BUDGET-EXCEEDED` claim and an `EvBudget` trace event, exactly as the step budget
already does. **No new family was needed**: `BUDGET-EXCEEDED` already means "an
analysis budget was exhausted", and the two budgets are told apart by the claim's
**message** and **evidence**, the same way the L1 and the L2 step budgets already
share the family. The claim is made **once per function run**, mirroring the step
budget's own flag.

**THE ATTRIBUTION NEEDS CORRECTING, AND IT MATTERS: THE L2's LOSS IS NOT
RECURSION'S.** The L2 does not follow user calls at all — a disclosed limitation,
"the analyzer follows the call graph one function at a time" — so its `INDEX-OOB`
loss happens on an ordinary, **non-recursive** call too. What the recursion fix
repairs is the **L1's** depth guard.

#### MEASURED

| probe | before | after |
| --- | --- | --- |
| a self-recursive function | **0** claims, no event | **1** claim — verdict `unknown`, evidence `max_depth=6 depth=6 call=r_rec` |
| a mutually recursive pair | **0** claims | **2** claims — one per entry point |
| an ordinary, **non-recursive** call chain | **0** claims | **0** claims — the analyser must not claim a depth budget for an ordinary call |

**THE FALSIFICATION IS PROVEN, NOT ASSUMED.** With the fix reverted the two new test
files fail **cleanly** — `expected 1, actual 0` and `false is not true`, no panic and
no abort — and with it they pass **9 of 9**. A test that aborts the binary takes the
other tests' results down with it, so every read of a claim is guarded.

**THE RECURSION FIX MOVED NOTHING IN THE COMMITTED ARTEFACTS, AND THAT WAS MEASURED, NOT ASSUMED.**
`doubleML` 0.164.71 and `static_analysis` 0.6.1 each report **0** depth-budget
findings — **19** and **34** step-budget findings, unchanged — so the fix itself
changed no published total. (`reports/` WAS regenerated afterwards, and for a
different reason: the **registry** moved the corpora, not the fix. See the
pre-release rehearsal above.)

**AND THE ANALYSER'S OWN SOURCE NOW MAKES ONE MORE CLAIM, AND IT IS REGISTERED.**
The self-scan says **62** claims where it said **61**: `parser.mbt parse_if` reaches
the depth budget at `src/app/parser.mbt:1300`, with the evidence
`max_depth=6 depth=6 call=parse_expr` — the analyser's own recursive-descent parser.
A budget cannot be answered by a guard, because **the budget is the bound**, so the
claim is **registered** in `src/app/selfscan_guards_wbtest.mbt` rather than guarded
away. `node scripts/qa/selfscan_register.mjs` → **83 passed, 0 failures**.

**AND THE SECOND DEFECT THE ROUND FOUND WAS DIAGNOSED, NOT CHANGED.** The CLI's
default output directory is the repository's own committed `reports/`, and a
**non-existent** target exits **0** and writes "0 files / 0 findings" into it — that
is how the committed artefact was overwritten once. The behaviour is **unchanged**
here: it is a decision for the maintainers, not a defect this fix patches. What the
round adds is the **written-down** failure mode, and the finding that the gate is
innocent — all **55** steps were run individually with a tree check and **none**
writes to `reports/`.

**AND THE MAINTAINERS HAVE NOW MADE THAT DECISION — 0.1.40 CHANGES THE DEFAULT
OUTPUT DIRECTORY.** The default is a **build directory** now,
`_build/qa/lunaflow`, so a run nobody asked to keep leaves nothing behind in the
tree it was pointed at. See [What changed in 0.1.40](#what-changed-in-0-1-40) for
the measurement, the check and the falsifier. The **non-existent** target that
exits **0** is a separate defect and is **still open**: it writes into the build
directory now, so it can no longer overwrite the corpus, but it still claims a
clean scan of a tree that is not there.

### The QA round of 2026-11-23

Two rounds, the same day. The second one asked two questions the first one
could not, because the first one had to be asked before the release.

#### The first round: a register that had drifted

The same three views as the round before, over the tree as it stood then: the
**peer** analyser, the **published** LunaFlow, and the **local** build. The
published and the local build are the same program at two versions, so the
difference between their reports is exactly what the unpublished work changed.

```sh
moonx riantr/LunaFlow@latest . --out _build/qa/peer_round/published --funnel
moonx riantr/moonbit_static_analysis@latest . --exclude _build
moon run src/cli --target native -- analyze --dir . --out _build/qa/peer_round/local --funnel
```

**THE PUBLISHED 0.1.33 AND THE LOCAL BUILD AGREE ON EVERY NUMBER.** Over that
tree, both reported **64 files, 1,176 functions, 7,502 statements, 377
unsupported statements, 10,251 events, 3,040 steps, 0 dead, 0 unreachable, 0
infinite, 8 taint sinks, 60 range variables, level 3, 47 L2 findings, 2 / 1 / 3
VCs and 76 findings**. The unpublished work changed no claim: the counterexample
minimiser is a new *pass* over findings that already existed, and it adds a
section and a sidecar rather than a finding.

**AND THE ROUND FOUND SOMETHING THE PEER COULD NOT: A REGISTER THAT HAD
DRIFTED.** The register of the analyser's claims about its own source said
**26** claims. The analyser makes **29**. The three that nobody had answered
were all `INDEX-OOB` in `rule_dimension_matrix` — the function section 5.11
added, in a release whose own notes recorded that it added three L2 findings.
The register was not wrong about the code; it was **stale**, which is the same
failure with a different name: a claim nobody has answered is a claim nobody
has looked at.

The three are **guarded** — the loops bound the indexes by the lengths they
index — so nothing is reachable, and the right answer is to **register** them,
not to change the code. They are registered, and the register is now
**re-measured on every run** by `scripts/qa/selfscan_register.mjs` and proved
able to fail by `scripts/qa/selfscan_register_falsify.mjs`.

#### The second round: the published artefact, and the coverage of the peer's verdict

By the time this round ran, **0.1.34** was published — so the published tool
and the tree were the same program, and two new questions were worth asking.
The first is the one this repository's own rule points at: *the registry serves
a different artefact, and a reader runs that one.* The second is the one the
peer check's own wording had been leaving open.

**THE PUBLISHED ARTEFACT DID CARRY THE COUNTEREXAMPLES, AND NOTHING HAD CHECKED
THAT.** §5.12 shipped in 0.1.34, and every check of it measured the **local
build** — the tree. The registry serves the wasm artefact CI built, and a
release whose notes name the counterexamples but whose published artefact does
not carry them would be a release that does not contain the feature it
advertises. MEASURED: the published CLI writes the `_counterexamples.jsonl`
sidecar, its §5.12 table agrees with it row by row, and the sidecar is
**byte-identical** to the local build's — **2,204 bytes** each, **9** rows, over
the fixture corpus. A published tool that computed a *different* minimal input
than the tree would be a different analyser wearing the same version number.

So `scripts/qa/published_items.mjs` grew a **fourth item**, and
`scripts/qa/published_items_falsify.mjs` proves it can go red: it breaks a
**copy** of the local artefacts — one byte changed in the counterexample
sidecar, and the sidecar removed altogether — and asserts that the check goes
red and names the right reason.

**THE PEER'S VERDICT HAS A COVERAGE, AND THE CLAIM WAS QUIETER THAN THE
MEASUREMENT.** "The peer reports no actionable finding in this project's own
source" was true, and it was true over **71 of the 74** files the peer read:
the peer stops at the first parse error in **3** of them, and for those files it
has **no verdict at all**. The claim was published without saying so.

MEASURED, from the peer's own report: `PARSED 71/74 files understood (95.9 %);
3 more read only up to their first parse error`, and the three are the ones the
README already names — `src/command/command.mbt`, `src/app/ffi.mbt`,
`src/app/ipc.mbt`, each stopped by a construct the peer does not model. The
peer also reports the findings it **withheld** — the ones it knew about in a
file it could not parse — and that is **0**, so nothing the peer knew is
missing from the claim.

`scripts/qa/peer_scan.mjs` now measures that boundary instead of assuming it:
the peer must withhold **no** finding, the set of partly-read files must be
**exactly** the set recorded in `docs/qa/PEER_PARSE_GAPS.json`, and each gap
must be the construct the peer names. A new partly-read file — or a peer that
now understands one of them — turns the check **red on purpose**, because the
published claim has to be written again.
`scripts/qa/peer_scan_falsify.mjs` proves it can fail, on **copies** of the
ledger and of the peer's own captured report.

**WHAT THE ROUNDS CHANGED.**

| what | before | after |
|---|---|---|
| the analyser's claims about its own source | 26 registered | **29 registered, 29 measured** |
| claims with no registered answer | **3** | **0** |
| the peer's actionable findings in `src/` | 0 | **0** |
| the peer's files it fully understood | not published | **73 of 76**, the other 3 pinned in `docs/qa/PEER_PARSE_GAPS.json` |
| the peer check's own checks | 1 | **6** |
| the published-artefact check's checks | 11 | **14** |
| the gate | 46 steps | **52 steps** |

#### The third round: the default scan's bound

The question was the analyser's own biggest limit, asked in the sharpest form:
*can the default scan enter every function?* The answer was no, and it was
no because of a **count**: `--max-functions`, default **150**, took the
module's **first** 150 functions in file order.

**MEASURED, BEFORE ANYTHING CHANGED.** The cap was not a sample of a module —
it was a **directory** of one. On this tree the default scan read **8 of 64**
files, all of them in `src/app/`; on doubleML **20 of 220**; on the
static-analysis module **18 of 262**. The abstract layer was never affected:
its counts are identical with the cap and without it, because
`run_abstract` was already bounded by a step budget over the whole module.

**THE CAP WAS THE WRONG SHAPE.** The same 150 functions cost **3,011** steps
here and **47,835** on doubleML — a **16×** spread — so a count of functions
is not a bound on work. The cap became a **step budget** over the module, the
same shape the abstract layer already used, and the default is now
**100,000** steps.

**THE BUDGET IS A BOUND ON THE WORK, SO THE COVERAGE STILL VARIES WITH THE
MODULE.** This tree's **850** functions cost **25,153** steps, so every one of
them is entered. doubleML's **1,411** functions cost more than the budget, so
the scan enters **275** of them and the report says so. That is the honest
statement: *"every function, until the module's step budget is spent"*.

**AND TWO REAL DEFECTS CAME OUT OF IT.** `contract_above` walked up the source
lines with no upper bound, while the loop below it had one — and `start_line`
is a parameter of a **published** function, so a caller could read past the end
of the file. `P::peek` had no lower bound where `P::peek_at` had one. Both are
**fixed**: a claim about this source that a guard can answer is fixed, and
only a claim the analyser cannot reach is registered.

**THE REGISTER WAS REWRITTEN FROM THE MEASUREMENT.** The lifted scan raised
the claims from **29** to **60** in **35** sites, so the register was rewritten
to match — and its matcher was **tightened** in the same pass, so a row for
`P::peek` can no longer answer for `P::peek_at`. The counterexample limit
went **20 → 64** because at **20** the minimisation left **27 of the 50**
dynamic findings out; at **64** it leaves **0** out, and the report lists the
**6** that no input reproduced.

**AND THE GATE CAUGHT THE COUNTEREXAMPLE LYING ABOUT ITS INPUT.** One of the
findings the raised limit reached made the minimiser record an argument that
was not one of the analyser's own candidates, with the candidate index **−1**:
the function under analysis had written into the array it was given, so the
value was no longer the value the walk had chosen. The minimiser now reads
the candidate index of every input **before** it runs anything, and records the
candidate at that index. Two new tests pin it.

#### The fourth round: the package the registry can read

The release was ready — the gate green, the commit made — and the registry
**refused the upload**: `400 Bad Request, detail: Invalid ZIP archive`, twice,
with the same message. The archive was a **valid** zip locally and the
registry's own fetch path worked, so the cause had to be measured rather than
guessed.

**THE SIZE, MEASURED IN EVERY DIRECTION.** `moon publish` packs the working
tree minus the files the ignore rules match, and the package carried the raw
traces: **162,703,756** bytes unpacked and an **80,863,997**-byte entry. The
largest archive the registry had served — **0.1.34**, read from the registry's
own copy — carried **46,274,868** bytes unpacked and a **39,479,846**-byte
entry. And the **compressed** size was never the constraint: the registry
serves a **14,725,180**-byte package (`moonbitstack/mooncrypt@0.5.2`), larger
than the one it refused.

**THE TRACES STAY IN THE REPOSITORY; THE PACKAGE DOES NOT CARRY THEM.** One
`.gitignore` line keeps the raw traces out of the archive while they stay
committed, and the artefacts a reader uses — the report, the sidecar, the
summary — stay in it. The package this release publishes is **172 files**, and
its largest entry is **993,480** bytes.

**THE RULE MOVED AFTER THIS ROUND**, and the round keeps its own record: the
whole corpus leaves the package now, not only the raw traces. See
[The corpus is not in the package](#the-corpus-is-not-in-the-package).

**AND THE LIMIT IS A CHECK NOW, not a story.** `scripts/qa/package_envelope.mjs`
measures the package the tree would publish — with **git's own** ignore rules,
not a re-implementation of them — and keeps it inside the envelope the registry
has already accepted; it also says, in both directions, whether the traces are
packed (they must not be) and tracked (they must be).
`scripts/qa/package_envelope_falsify.mjs` proves that every one of those checks
can go red, on **copies**.

### The QA round of 2026-11-22

This tree was put through **two** of the published analyzers — the two the
README documents as a self-check — and the answers were taken as work to do,
not as a report to file.

```sh
moonx riantr/LunaFlow@latest . --out _build/qa/qa_lf_tree --funnel
moonx riantr/moonbit_static_analysis@latest . --exclude _build
```

**The first one — this analyzer, published, over this tree.** The published
`0.1.32` read **61 files, 6,983 statements, 10,249 events, 46 L2 findings** and
reported **75 findings** in all; the local build of the same tree reported
**the same 75, row for row**, and the only difference between the two sidecars
is the `verdict` key the local build adds: **74 `certain` and 1 `unknown`**. The
`unknown` one is the interpreter's step budget in `src/app/ffi.mbt` — the claim
the analyser could not decide, now reported as one. Two published artefacts that
agree on every row is worth more than either of them alone.

**The second one — the peer, over this tree.** The peer reported **13 actionable
findings**, and the triage is the interesting part:

- **Three** are in `fixtures/eva_demo/lib.mbt`. That corpus is **deliberately
  vulnerable** — it is what this analyzer is tested against — so a finding there
  is the tool working.
- **Ten** are in `src/app/scan.mbt`, and **every one of them was real**. The file
  held **two definitions of `walk_dir`**: one with six parameters, for the
  backends with a filesystem, and one with **five**, for the backends without
  one. The MoonBit compiler confirmed the second definition independently —
  `Unused function 'walk_dir'` — and it was never called on any backend. An
  analyser that does not evaluate `#cfg` sees both definitions and reads the two
  live calls as *"too many arguments to 'walk_dir': expected 5, got 6"*.

The dead definition is **gone**, and the peer now reports **no actionable finding
in this project's own source** — three, all in the fixture corpus.

**What the round changed.**

| what | before | after |
|---|---|---|
| `walk_dir` definitions in `src/app/scan.mbt` | 2, with different arities | 1 |
| the peer's actionable findings in `src/` | 10 | **0** |
| `moon check` warnings, native / wasm / js | 80 / 80 / 105 | **79 / 79 / 90** |
| the analyser's claims about this tree | 28 | **26** |
| the tests | 296 | **309** |

Two of the claims the analyzer made about this tree were claims it could not
decide, and the guards that answer them were **incomplete**: `render_tokens`
bounded its token range only from **above**, and `arg_value` bounded its
argument index only from **above**. Both are total now — and the claims are
gone with them: the L2 count moved **46 → 44**. The other **26** claims are
answered by guards that were already there, and they are **registered** in
`src/app/selfscan_guards_wbtest.mbt`, one test per site.

**Two checks make the round re-runnable**, because a QA result that lives only
in a chat is not a QA result:

- `node scripts/qa/cfg_signatures.mjs` — **a signature must not depend on the
  target**. Within a compilation unit, every definition of one name must take
  the same number of parameters. That is the invariant the peer could not
  check, and it is the defect class the dead `walk_dir` belonged to.
  `cfg_signatures_falsify.mjs` breaks the invariant on a **copy** of the tree
  and asserts that the check goes red, and that it names the right function.
- `node scripts/qa/peer_scan.mjs` — **the peer's verdict on this source**. The
  cross-check above, as a step that has to stay green. It needs the registry,
  so it exits **2** — "could not decide" — when it cannot reach it, rather
  than passing quietly.

### The cross-check against another analyzer's module

`riantr/moonbit_static_analysis` runs LunaFlow against its own source and
reports what it finds. On 0.4.45 that was **136 findings: 37 dead-code, 98
taint-index, 1 budget**. Every one of them was a false positive, and the
adjudication is worth recording because the reasons are not what the report
said.

**What the report got right.** The 21 rows in `src/flow/laws_test.mbt` were
multi-line `return` expressions whose continuation lines were parsed as
statements of their own, and the ones after the `return` inherited its
deadness. That was true, and it was LunaFlow's bug.

**What the report got wrong.** The 16 rows in `src/parser/parser.mbt` were
attributed to a nested `return` being treated as an exit of the enclosing
block. They were not: the cause was a struct literal being shredded into one
statement per field. And the observation that the verdict "is not a function
of the file's own bytes" had no mechanism until the positional 600-function CFG
window was found — a file's findings depended on how many functions preceded
it, and the window is now disclosed in the report and configurable with
`--max-cfg-functions`.

**The five root causes, all in the frontend.**

1. A struct literal was not modelled, so `{ a: x, b: 2, }` became one
   statement per fragment, and it ate the enclosing block's closing brace —
   which truncated the function.
2. A binary expression did not continue across a newline, so each continuation
   line became its own statement.
3. A `match` expression leaked its arms into the enclosing statement list.
4. `::` was lexed but not parsed, so `return CART::Leaf(...)` left the tail
   behind as statements. `::` is not a list-cons operator in MoonBit —
   `1 :: [2]` is a parse error in the real toolchain — so it is only ever a
   qualified path.
5. A string or character literal whose content was `{` was counted as a brace.
   `match rsplit_at(seg, "{") {` stopped the arm scanner at the string, the
   block ran on past the end of the function, and the functions after it were
   lost.

Two more were found while fixing those: a `for` that destructures
(`for k, v in entries`) left its loop body behind as a block, and an `if`
without an `else` was treated as an unconditional exit, so the code after a
guarded `return` was called unreachable.

**The repair is two layers.** The constructs above are now *modelled* — the
qualified path, the qualified record literal, the destructuring `for`, the
named argument, the `if` expression, the function literal. And the parser no
longer lets an unmodelled construct shred itself: a tail it has no rule for is
folded into the statement it belongs to and counted as unsupported, instead of
becoming statements of its own. The second layer is the one that generalises —
without it the next construct the parser does not know would shred itself
again, and the dead-code verdict would come back with it.

**Measured, on identical trees.**

| | published 0.1.4 | 0.1.5 |
|---|---:|---:|
| `moonbit_static_analysis@0.4.45` — dead code | 37 | **0** |
| `moonbit_static_analysis@0.4.45` — taint sinks | 98 | **5** |
| `moonbit_doubleML@0.164.64` — dead code | 137 | **0** |
| `moonbit_doubleML@0.164.64` — statements | 43,822 | **29,853** |
| `moonbit_doubleML@0.164.64` — frontend coverage | 99.87 % | **98.94 %** |

The statement count went **down** because it was wrong before: the old number
counted the shredded fragments, and a shredded fragment ate the closing brace
of its function, so whole function bodies were truncated. A per-function
cross-check against the published build confirms it — the two builds agree on
all 2,514 functions of doubleML, and the 184 functions where the new count is
*higher* are the ones the old build truncated (`sensitivity_analysis` was 3
statements, it is 13).

The taint sinks fell for two different reasons, and the two are worth telling
apart. 93 of the 98 rows on the peer module came from just two sites: the sink
list was deduplicated by whole-finding equality, and the observed value is in
the evidence, so one read observed in many trials became dozens of rows. The
sinks are now deduplicated by site. The other 5 were a bounds question the old
analysis did not ask: a tainted index whose observed value was *inside* the
array is now a warning that says so, and only an index that was witnessed out
of range — or one whose bounds could not be resolved — stays an error.

**What is still not covered.** The CFG pass builds the CFG for the first 600
functions in file order, so the other 1,920 functions of doubleML can carry no
CFG finding; the report says so in the ingestion table rather than letting
"no findings" read as "clean". The taint synthesizer's string candidates carry
no `::` or `/` shapes, so branches that depend on those shapes are not
explored. Nested function declarations are consumed as one unit and are not
analysed on their own. And the peer's own attribution of the 16 parser rows
was wrong in a way that would have sent the next fix in the wrong direction —
which is why the correction belongs here and not only in the fix.

**And the other direction: the peer, pointed at this module.** The same
command with the arguments the other way round —
`moonx riantr/moonbit_static_analysis@latest riantr/LunaFlow@latest` — asks
the peer to scan *this* source. It reports 3 actionable findings against 229
rows: an unused parameter and two unused locals, all three real, all three
confirmed by the MoonBit compiler. They are fixed in the revision above, and
0.4.46 reports them exactly as 0.4.45 did. The remaining 215 rows are the
peer's own scope notes, not defects: 215 of them say that an `if` expression,
a `match` arm, a struct, an enum or a test declaration is outside the subset
the peer analyses — and the `if` expression is a construct **this** module
models and the peer does not. The peer also cannot parse one file of this
module (`src/command/command.mbt`), and it says so rather than guessing.

**That one file is a shared blind spot, and both sides were wrong about it.**
MoonBit's multiline string literal -- the `#|` form -- is a *string*, not a
comment: `#|` opens it, the text after the marker is the first chunk, every
following line whose first non-blank characters are `#|` is one more chunk, and
the value is the chunks joined with `"\n"`. There is no `|#` terminator (a bare
`#` is a lexing error in MoonBit), and a bare `#|` line is an **empty chunk**,
not the end of the literal. The peer's model trims the chunks and joins them
with a space, and reads the bare `#|` as the closer, so it stops the literal
two lines into `usage()` and reads the rest as code. This module's model was
wrong in a different way: it took the rest of the first line and left the rest
of the literal in the token stream, so `usage()` was shredded into thirty-odd
statements and the function was not recognised at all. The semantics were
settled against the toolchain **by value** -- "does `moon check` accept it"
measures nothing here, because the toolchain accepts every shape of this
construct -- and `usage()`'s value is now byte-identical to the toolchain's
(1569 characters, same hash).

## What this is not

* **Not sound.** L1 reports what happened on synthesized inputs. L2 reports what
  the abstract input set cannot exclude. L3 proves individual VCs from
  specifications. Absence of a finding is never a proof.
* **Not a full MoonBit frontend.** Unsupported syntax is measured and reported
  (0.68 % of statements on doubleML, 3.95 % on static_analysis — **205** of
  **30,160** and **725** of **18,354**, from the committed artefacts' own
  summaries). Expression and
  statement nesting beyond 256 levels is refused as a recorded parse gap rather
  than risked on the native stack.
* **Not alias-aware.** Taint is field- and index-insensitive, with a depth-6
  interprocedural cutoff, and the rules print their own imprecision — no alias
  analysis, unsupported `match` arms — in every report.
* **Not trace-complete.** Slices and ranges cover the recorded trace only.
  Function names are not package-qualified, so a name-only criterion can match
  several packages (three packages define `render_reports` in static_analysis).
* **Not SMT-backed.** L3 is a WP-style VC generator with an interval decision
  procedure. Loop invariants are not yet placed per loop, so loop-dependent
  goals are havocked to `unknown`. The `//@` syntax is ACSL-inspired but adapted
  to MoonBit comments; ACSL itself targets C.
* **Not a database.** Reports, traces and summaries are plain files: diffable,
  human-readable, reproducible. `riantr/tesseract` was evaluated as a storage
  dependency — 0.1.17 raises the durable-memory ceiling to 9999 entries, but its
  dependency footprint is ~28 MB, so it is not adopted. If cross-run queries
  are needed, an optional SQLite sidecar is the smaller change.

## Quick Start

### Scan a published module — no dependency, no changes

```sh
moonx riantr/LunaFlow@latest riantr/moonbit_doubleML@latest
```

`moonx` downloads the **prebuilt wasm** that mooncakes built for the published
version, caches it, and runs it — no clone, no local build, and no install
step. The target is a registry coordinate (`author/module[@version]`) or a
path; omit it to scan the current directory. This is the same invocation
`riantr/moonbit_static_analysis` takes, so the two analyzers are used the
same way.

### Run it from a checkout

```sh
# analyze a published module; @latest is resolved once and pinned
moon run src/cli --target native -- analyze riantr/moonbit_doubleML@latest --out reports

# the full funnel, with a slice on a variable
moon run src/cli --target native -- analyze riantr/moonbit_doubleML@latest \
  --out reports --funnel --slice "theta_hat@aggregate_coef_se"

# a local checkout, no registry resolution
moon run src/cli --target native -- analyze --dir fixtures/vuln_demo \
  --out reports --funnel --slice "i@copy_prefix"

# focus on one function in a large module
moon run src/cli --target native -- analyze riantr/moonbit_static_analysis@latest \
  --function render_reports --slice "buf@render_reports" --out reports

# compiled coverage, when the target builds
moon coverage analyze -- -f summary
moon coverage report -f cobertura -o cov.xml
moon run src/cli --target native -- analyze <coord> --coverage cov.xml --out reports
```

The `-- -f summary` is not decoration for a module that uses a **reserved word**.
The reporter has **nine** formats — `bisect`, `caret`, `simp_caret`, `coveralls`,
`cobertura`, `html`, `summary`, `full_summary`, `sorted_summary` — and its own
default is **`bisect`** (MEASURED: `moon coverage report --help`). The
`simp_caret` format is the one that **parses** the covered sources, and the
reporter's own lexer reserves a few identifiers that the MoonBit compiler
accepts — `method` and `abstract` are two of them. A module that uses one of
them makes that format fail with *"cannot parse source file '…': N lexical
error(s)"*, and then the run produces no coverage data at all. This module's
own tree avoids them, so the bare `moon coverage analyze` works here; the other
**8 of the 9** formats read the same data without parsing the source, so
`-- -f summary` (or `-f caret`, `-f cobertura`, …) is the route that works for
every module. The Cobertura bridge is one of them, so the compiled-coverage
path above is unaffected.

The binary is `_build/native/debug/build/src/cli/cli.exe`, and the root
package's is `_build/native/debug/build/LunaFlow.exe`.

### The self-check

The target slot pointed at this module itself:

```sh
moonx riantr/LunaFlow@latest riantr/LunaFlow@latest
```

The flags are in [CLI reference](#cli-reference), and the peer publishes the
same list under the same name.

## Example

The funnel section is computed, not narrated. This is the fixture run — the
numbers below are the committed artefact's own (`reports/local_module_0.0.0.md`
§3.2), so a reader can check them against the file:

```text
L1 concrete: 15 findings
L2 abstract: 15 findings, 7 new
L3 contracts: 2 proved / 1 failed / 3 unknown
```

```mermaid
flowchart LR
  L1["L1 concrete: 15 findings"] -->|"dedup, escalate"| L2["L2 abstract: 15 findings, 7 new"]
  L2 -->|"critical functions"| L3["L3 contracts: 2 proved / 1 failed / 3 unknown"]
```

The contract table for the same run (excerpt — the report carries the
`Location` and `Detail` columns too, and six rows, one per VC):

| Function | VC kind | Status | Goal |
| --- | --- | --- | --- |
| `get_checked` | index-bounds | proved | `((n >= 0) && (n < values.length()))` |
| `get_checked` | ensures | unknown | `(values[n] >= 0)` |
| `get_unsafe` | index-bounds | unknown | `((n >= 0) && (n < values.length()))` |
| `get_unsafe` | ensures | unknown | `(values[n] >= 0)` |
| `get_negative` | index-bounds | failed | `((n >= 0) && (n < values.length()))` |
| `double` | ensures | proved | `((n + n) >= 0)` |

`get_negative`'s contract says `n < 0`, which refutes `0 <= n`; that is a
failed proof, reported as one. `get_unsafe` has no upper bound, so the index
condition is unknown rather than guessed — and it is unknown for **both** of its
VCs, which is what the report says as well.

## Gates and drift detectors

* `moon test` pins the fixture's static findings: 3 dead, 1 unreachable,
  1 infinite loop, and the L3 proved/failed/unknown split.
* `scripts/verify.mjs` fails on missing sections, invalid Mermaid structure,
  empty slices, missing L2/L3 counters, coverage below 95 %, or a runtime above
  60 s.
* `scripts/qa/gherkin.mjs` states the acceptance criteria as executable
  scenarios, including the two hostile-input regressions.
* `scripts/qa/size_taint.mjs` runs the analyser over nine shapes and checks
  that a container's SIZE taint is not its CONTENTS' taint — in both
  directions — and that the twenty doubleML claims the repair removed stay
  removed (`docs/qa/IFDS_PHASE2_LEDGER.json`).
* `scripts/qa/counterexamples.mjs` checks the counterexamples against the
  report that states them, over the fixture and over a live self-scan, and
  `scripts/qa/counterexamples_falsify.mjs` proves it can go red on copies.
* `scripts/qa/selfscan_register.mjs` re-measures the register of the
  analyser's claims about its own source, and
  `scripts/qa/selfscan_register_falsify.mjs` proves it can go red on a copy.
* `scripts/qa/peer_scan.mjs` is the peer's verdict on this source, with its
  **coverage** measured, and `scripts/qa/peer_scan_falsify.mjs` proves that
  can go red on copies.
* `scripts/qa/ecosystem_regression.mjs` is the **fixed regression target
  set**: the three most-**downloaded** modules in the ecosystem, by the
  registry's own ranking (`trends` = downloads in the last 7 days) —
  `moonbitlang/x`, `moonbitlang/async`, `moonbitlang/lexer`, at **pinned**
  versions, each analysed with this tree and compared with the committed
  baseline in `docs/qa/ecosystem/baseline.json` (every counter, the number of
  findings, the number per family, the number per file, and the sidecar's
  SHA-256). A target the registry cannot serve is **UNKNOWN**, not a failure;
  a target the analyser **crashes** on is a failure.
  `scripts/qa/ecosystem_regression_falsify.mjs` proves it can go red on
  **copies**.
* `scripts/qa/l1_coverage.mjs` measures the default scan's coverage rule --
  every function entered, the step budget as the bound -- and
  `scripts/qa/l1_coverage_falsify.mjs` proves it can go red on copies.
* `scripts/qa/published_items.mjs` and `scripts/qa/verify_published.mjs`
  check the **published** artefact — the one a reader downloads — rather
  than the tree, and `scripts/qa/published_items_falsify.mjs` proves the
  first can go red.
* `docs/design.md` §10 lists the quantified acceptance table (A1–A18); the
  measured column is updated from real runs, not from intent.
* Determinism: two runs produce identical `summary.json` except `elapsed_ms`,
  and a byte-identical trace.

## Used By

- `src/cli` — the executable in this module, the command line over the same
  library.
- `src/command` — the CLI implementation, shared by `src/cli` and the root
  package that `moonx` resolves.
- `scripts/qa/` — **87** `.mjs` harnesses and tools, including the `cli_bin.mjs`
  resolver they share, beside the `gate.ps1` + `gate-steps.json` runner. Most
  are dependency-free; **30** of them import that resolver to find and run the
  built binary, and **1** more — `release_rehearsal.mjs` — runs it without the
  resolver, on purpose. **3** of them run a **published** module through
  `moonx`: `published_items.mjs` against LunaFlow itself, and `peer_scan.mjs`
  and `peer_scan_falsify.mjs` against the peer analyser. The rest read
  committed artefacts or run the compiler.
- `docs/design.md` — the design record for the implementation in `src/app`.

Outside this repository: **none that the registry knows about.** The registry
lists 0 dependents for `riantr/LunaFlow`, and nothing is claimed here that
cannot be named.

## Attribution

- License: MIT (see `LICENSE`).
- The documentation layout of this README follows the
  [`riantr/tesseract`](https://mooncakes.io/docs/riantr/tesseract@0.1.17)
  module, whose release notes are a model of stating exactly what changed and
  what did not.
- The comparison baseline in `docs/design.md` §8 covers Frama-C /
  TrustInSoft Analyzer, Joern, CodeQL, SVF and Soot. Every place this module
  answers differently from those tools is a **stated limitation** in
  [What this is not](#what-this-is-not), not an omission.
