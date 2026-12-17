// READ THE DIMENSION MATRIX OUT OF A REPORT, AND READ THE FINDINGS TABLES
// THE SAME WAY.
//
// §5.11 of a report crosses the finding FAMILIES with the METHOD that found
// each one.  It is the only table in the report that is not a list of
// findings: its rows are families and its cells are COUNTS.  So anything
// that reads a report has to tell the two apart, and this module is where
// that is done -- once, for every reader.
//
// Three shapes are recognised, and they are recognised by their HEADERS:
//
//   | Rule | Severity | Verdict | Function | Location | Scope | Message |
//     | Method | Confidence |          a FINDINGS TABLE: one row per finding
//   | Family | Project | Dependency | Total |  the COUNT TABLE that precedes a
//                                        truncated findings table, and holds
//                                        the per-family counts of the WHOLE
//                                        set, split by SCOPE
//   | Family | <method> | ... | Total | the MATRIX: one row per family
//
// The findings table is found by its header and NOT by its position, so a
// section added to the report cannot change what is being read.
//
// THE COLUMN INDICES ARE NAMED, not written inline. The SCOPE column was
// added to the findings table and to the count table, and every index that
// moved was a chance to count the wrong cell. So the indices below are
// constants with a name, and a row that does not have the expected number of
// cells is SKIPPED rather than read at a shifted index.
//
// TWO SHAPES OF EACH TABLE ARE READ, AND THE OLD ONE IS THE PUBLISHED ONE.
//
// The COMMITTED CORPUS is the artefact the registry served, and it was
// REGENERATED with the published recipe in 0.1.43 -- so it carries the
// CURRENT shape: a findings table with a SCOPE column, and a count table that
// splits each family by scope. The corpus is not regenerated in the middle of
// a release -- it is regenerated with the PUBLISHED recipe, and a corpus
// regenerated with a local build would no longer be evidence of what was
// published.
//
// But the corpus is not the only thing this reader reads. `published_items.mjs`
// runs the PUBLISHED module -- any published version -- over a corpus and
// reads ITS report, and every release before 0.1.43 published a report in the
// OLD shape. So the reader knows both shapes: the current one, and the one the
// older published releases carry.
//
// The old shape is DROPPED the day the OLDEST published release the harness
// still checks is one that carries the current shape -- NOT the day the corpus
// is regenerated, which was 0.1.43 and did not change that. It says so here,
// because a reader that quietly supports a shape forever is a reader nobody
// remembers to clean up.
//
// Dependency-free, like the rest of the harness.

export const FINDINGS_HEADER =
  '| Rule | Severity | Verdict | Function | Location | Scope | Message | Method | Confidence |';
// The count table splits each family by SCOPE.  Since 0.1.50 there are THREE
// scopes -- project (production code), test (the module's own `*_test.mbt` /
// `*_wbtest.mbt`), dependency -- so the CURRENT header has five columns; the
// 0.1.43-0.1.49 header (two scopes) is kept as a supported shape because the
// committed corpus and published artefacts carry it.
export const COUNT_HEADER =
  '| Family | Project | Test | Dependency | Total |';
export const COUNT_HEADER_V1 = '| Family | Project | Dependency | Total |';
export const MATRIX_HEADING = '### 5.11 Which dimension found which rule';

// The shapes the releases before 0.1.43 published: no SCOPE column, and a
// count table with one number per family.
export const LEGACY_FINDINGS_HEADER =
  '| Rule | Severity | Verdict | Function | Location | Message | Method | Confidence |';
export const LEGACY_COUNT_HEADER = '| Family | Findings |';

// The columns of a findings row.
export const COL_RULE = 0;
export const COL_LOCATION = 4;
export const COL_SCOPE = 5;
export const COL_METHOD = 7;
export const FINDINGS_CELLS = 9;

// The columns of a count-table row: the family, the three scopes, the total.
export const COUNT_CELLS = 5;
export const COUNT_PROJECT = 1;
export const COUNT_TEST = 2;
export const COUNT_DEPENDENCY = 3;
export const COUNT_TOTAL = 4;

// The columns of a 0.1.43-0.1.49 count-table row: the family, two scopes,
// the total.
export const COUNT_V1_CELLS = 4;
export const COUNT_V1_PROJECT = 1;
export const COUNT_V1_DEPENDENCY = 2;
export const COUNT_V1_TOTAL = 3;

// The columns of a LEGACY count-table row: the family and the count.
export const LEGACY_COUNT_CELLS = 2;
export const LEGACY_COUNT_TOTAL = 1;

/// The shape of a findings table, by its header.
export const FINDINGS_SHAPES = [
  {
    header: FINDINGS_HEADER,
    cells: FINDINGS_CELLS,
    rule: COL_RULE,
    method: COL_METHOD,
    legacy: false,
  },
  {
    header: LEGACY_FINDINGS_HEADER,
    cells: 8,
    rule: COL_RULE,
    method: 6,
    legacy: true,
  },
];

/// The shape of a count table, by its header.
export const COUNT_SHAPES = [
  {
    header: COUNT_HEADER,
    cells: COUNT_CELLS,
    project: COUNT_PROJECT,
    test: COUNT_TEST,
    dependency: COUNT_DEPENDENCY,
    total: COUNT_TOTAL,
    legacy: false,
  },
  {
    header: COUNT_HEADER_V1,
    cells: COUNT_V1_CELLS,
    project: COUNT_V1_PROJECT,
    dependency: COUNT_V1_DEPENDENCY,
    total: COUNT_V1_TOTAL,
    legacy: false,
  },
  { header: LEGACY_COUNT_HEADER, cells: LEGACY_COUNT_CELLS, total: LEGACY_COUNT_TOTAL, legacy: true },
];

/// The findings shape a header has, or null.
export const findingsShapeOf = (header) =>
  FINDINGS_SHAPES.find((s) => s.header === header) ?? null;

/// The count shape a header has, or null.
export const countShapeOf = (header) =>
  COUNT_SHAPES.find((s) => s.header === header) ?? null;

/// The cells of a table row.  A row is `| a | b |`, so the first and the
/// last element of the split are empty and are dropped.
export const cellsOf = (line) =>
  line
    .split('|')
    .slice(1, -1)
    .map((c) => c.trim());

/// Every table in a text, in the order they appear.
export function parseTables(text) {
  const tables = [];
  let current = null;
  for (const line of text.split(/\r?\n/)) {
    if (line.startsWith('|')) {
      if (!current) {
        current = { header: line, rows: [] };
        continue;
      }
      current.rows.push(line);
    } else if (current) {
      tables.push(current);
      current = null;
    }
  }
  if (current) tables.push(current);
  return tables;
}

/// The matrix, or null when the report does not have one.
///
/// The numbers are parsed, not carried: a cell is a number, or the DOT that
/// means "this lens did not fire".  A cell that is neither is reported as a
/// broken cell rather than being read as a zero.
export function parseMatrix(text) {
  const lines = text.split(/\r?\n/);
  const at = lines.findIndex((l) => l.startsWith(MATRIX_HEADING));
  if (at < 0) return null;
  let i = at + 1;
  const table = [];
  while (i < lines.length && !lines[i].startsWith('|')) i += 1;
  while (i < lines.length && lines[i].startsWith('|')) {
    table.push(lines[i]);
    i += 1;
  }
  // The prose that follows the table, up to the next heading: the sentence
  // that says which families more than one method found.
  const prose = [];
  while (i < lines.length && !lines[i].startsWith('#')) {
    if (lines[i].trim() !== '') prose.push(lines[i].trim());
    i += 1;
  }
  if (table.length < 2) return null;
  const header = cellsOf(table[0]);
  if (header[0] !== 'Family' || header[header.length - 1] !== 'Total') return null;
  const methods = header.slice(1, header.length - 1);
  const rows = [];
  let totals = null;
  let grand = null;
  const broken = [];
  for (const line of table.slice(1)) {
    const c = cellsOf(line);
    if (c.length !== header.length) continue;
    if (/^:?-+:?$/.test(c[0])) continue; // the rule under the header
    if (c[0].replace(/\*/g, '') === 'Total') {
      totals = c.slice(1, c.length - 1).map((x) => Number(x.replace(/\*/g, '')));
      grand = Number(c[c.length - 1].replace(/\*/g, ''));
      continue;
    }
    const cells = c.slice(1, c.length - 1).map((x) => {
      if (x === '·') return 0;
      const n = Number(x);
      if (Number.isNaN(n)) broken.push(`${c[0]}: ${x}`);
      return Number.isNaN(n) ? -1 : n;
    });
    rows.push({ family: c[0], cells, total: Number(c[c.length - 1]) });
  }
  return { methods, rows, totals, grand, broken, prose: prose.join(' ') };
}

/// The findings of the report, counted by family AND by method.
///
/// A table that was TRUNCATED shows only its first rows, and the count
/// table above it holds the per-family counts of the whole set -- so the
/// count table is what a truncated table is counted from.  A table that was
/// not truncated is counted from its own rows.
///
/// The per-METHOD counts are only ever taken from the rows that are there,
/// so a report with a truncated table has an INCOMPLETE cross-tabulation:
/// `truncated` says so, and the caller compares the cells as "at least"
/// rather than "exactly" in that case.
export function findingCounts(text) {
  const tables = parseTables(text);
  const counts = new Map();
  const cells = new Map();
  let total = 0;
  let tablesSeen = 0;
  let truncated = false;
  let pendingCountTable = null;
  let error = null;
  for (const t of tables) {
    const countShape = countShapeOf(t.header);
    if (countShape) {
      pendingCountTable = { table: t, shape: countShape };
      continue;
    }
    const shape = findingsShapeOf(t.header);
    if (!shape) {
      pendingCountTable = null;
      continue;
    }
    tablesSeen += 1;
    const isTruncated = t.rows.some((r) => /\(truncated at/.test(r));
    if (isTruncated) truncated = true;
    const rows = t.rows.filter(
      (r) =>
        !/^\|\s*\.\.\./.test(r) && !/^:?-+:?$/.test(cellsOf(r)[0] ?? ''),
    );
    // The rows that ARE there are findings, whatever the table was given.
    for (const r of rows) {
      const c = cellsOf(r);
      if (c.length !== shape.cells) continue;
      const key = cellKey(c[shape.rule], c[shape.method]);
      cells.set(key, (cells.get(key) ?? 0) + 1);
    }
    let perFamily = new Map();
    if (isTruncated) {
      if (!pendingCountTable) {
        error = 'a truncated findings table has no count table above it';
        continue;
      }
      const countShape2 = pendingCountTable.shape;
      for (const r of pendingCountTable.table.rows) {
        if (/^:?-+:?$/.test(cellsOf(r)[0] ?? '')) continue;
        const c = cellsOf(r);
        if (c.length !== countShape2.cells) continue;
        perFamily.set(c[0], Number(c[countShape2.total]));
      }
      pendingCountTable = null;
    } else {
      for (const r of rows) {
        const c = cellsOf(r);
        if (c.length < 2) continue;
        perFamily.set(c[0], (perFamily.get(c[0]) ?? 0) + 1);
      }
    }
    for (const [family, n] of perFamily) {
      counts.set(family, (counts.get(family) ?? 0) + n);
      total += n;
    }
  }
  return { counts, cells, total, tables: tablesSeen, truncated, error };
}

/// The key of one cell of the cross-tabulation.
export const cellKey = (family, method) => `${family}${method}`;

/// The families more than one method found, and the methods that found them.
export function corroboratedFamilies(matrix) {
  const out = [];
  for (const row of matrix.rows) {
    const methods = row.cells
      .map((n, i) => (n > 0 ? matrix.methods[i] : null))
      .filter((m) => m !== null);
    if (methods.length > 1) out.push({ family: row.family, methods });
  }
  return out;
}

/// The list of families the matrix's closing sentence names.
///
/// The sentence is "…and so rest on more than one kind of evidence: A, B." --
/// so the list is what is after the LAST colon, without the full stop.
export function namedFamilies(prose) {
  const at = prose.lastIndexOf(':');
  if (at < 0) return null;
  const list = prose.slice(at + 1).trim().replace(/\.$/, '');
  if (list === '') return [];
  return list.split(',').map((s) => s.trim());
}
