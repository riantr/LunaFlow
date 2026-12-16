///|
pub(all) enum Value {
  VInt(Int32)
  VDouble(Double)
  VBool(Bool)
  VStr(String)
  VChar(Char)
  VUnit
  VArr(Array[Value])
  VTuple(Array[Value])
  VUnknown
  /// A value that came from the C side: the symbol that produced it. It
  /// lives in the FOREIGN address space, and the analyzer cannot know what
  /// it holds -- only where it came from.
  VForeign(String)
}

///|
pub fn Value::repr(self : Value) -> String {
  match self {
    VInt(n) => n.to_string()
    VDouble(d) => format_double(d)
    VBool(b) => if b { "true" } else { "false" }
    VStr(s) => "\"" + truncate(s, 40) + "\""
    VChar(c) => "'" + c.to_string() + "'"
    VUnit => "()"
    VArr(xs) => {
      let parts : Array[String] = []
      for x in xs {
        parts.push(x.repr())
      }
      "[" + parts.join(", ") + "]"
    }
    VTuple(xs) => {
      let parts : Array[String] = []
      for x in xs {
        parts.push(x.repr())
      }
      "(" + parts.join(", ") + ")"
    }
    VUnknown => "?"
    VForeign(sym) => "foreign(" + sym + ")"
  }
}

///|
pub fn Value::numeric(self : Value) -> Double? {
  match self {
    VInt(n) => Some(n.to_double())
    VDouble(d) => Some(d)
    VBool(b) => Some(if b { 1.0 } else { 0.0 })
    VUnknown => None
    _ => None
  }
}

///|
pub fn Value::bool_of(self : Value) -> Bool? {
  match self {
    VBool(b) => Some(b)
    VInt(n) => Some(n != 0)
    VUnknown => None
    _ => None
  }
}

///|
pub fn Value::len_of(self : Value) -> Int32? {
  match self {
    VArr(xs) => Some(xs.length())
    VStr(s) => Some(s.length())
    VUnknown => None
    _ => None
  }
}

///|
pub struct Val {
  v : Value
  tainted : Bool
}

///|
pub fn Val::new(v : Value, tainted : Bool) -> Val {
  { v, tainted, }
}

///|
pub fn clean(v : Value) -> Val {
  { v, tainted: false, }
}

///|
pub fn tainted_value(v : Value) -> Val {
  { v, tainted: true, }
}

///|
pub fn is_numeric_type(ty : String) -> Bool {
  ty.contains("Int") ||
  ty.contains("Double") ||
  ty.contains("UInt") ||
  ty.contains("Byte")
}

///|
pub fn is_string_type(ty : String) -> Bool {
  ty.contains("String") || ty.contains("Char")
}

///|
pub fn is_array_type(ty : String) -> Bool {
  ty.contains("Array") || ty.has_prefix("Array") || ty.contains("FixedArray")
}

///|
pub fn int_candidates() -> Array[Value] {
  [VInt(-1), VInt(0), VInt(1), VInt(2), VInt(5)]
}

///|
pub fn double_candidates() -> Array[Value] {
  [VDouble(0.0), VDouble(1.0), VDouble(-1.5), VDouble(1024.0)]
}

///|
pub fn string_candidates() -> Array[Value] {
  [
    VStr(""),
    VStr("abc"),
    VStr("../../etc/passwd"),
    VStr("0000000000000000000000000000000000000000000000000000000000000000"),
  ]
}

///|
/// The ELEMENT type of an array type: `Array[Array[Double]]` -> `Array[Double]`,
/// `Array[Int]` -> `Int`.  Empty when the spelling is not an array type.
fn array_element_type(ty : String) -> String {
  match ty.find("[") {
    Some(i) =>
      if ty.has_suffix("]") && i + 1 < ty.length() {
        ty[i + 1:ty.length() - 1].to_owned()
      } else {
        ""
      }
    None => ""
  }
}

///|
pub fn array_candidates(ty : String) -> Array[Value] {
  // `-1` FIRST among the integer elements: a negative index is the value that
  // WITNESSES an index defect, and the minimiser walks the candidate list in
  // this order.  MEASURED on `moonbit_causalnex` (2026-12-15): the minimal
  // counterexample for an unguarded `row[ix]` over `for ix in indices` was
  // `indices = [0]` when `0` came first, which does not show the negative
  // index the finding is about; with `-1` first it is `indices = [-1]`.
  let ints : Array[Value] = [VInt(-1), VInt(0), VInt(1), VInt(5)]
  let doubles : Array[Value] = [VDouble(0.0), VDouble(1.5), VDouble(-2.0)]
  let strs : Array[Value] = [VStr(""), VStr("x")]
  let inner = array_element_type(ty)
  let elems : Array[Value] = if inner != "" && is_array_type(inner) {
    // A NESTED array parameter: its elements are ARRAYS, not numbers.
    // `Array[Array[Double]]` used to be read as an array of Doubles -- the
    // type contains "Double" -- so `for row in data` bound `row` to a
    // DOUBLE, `row.length()` was unknown, and the guarded read
    // `if ix >= 0 && ix < row.length() { row[ix] }` was executed on a value
    // that is not an array at all.  MEASURED on `moonbit_causalnex`
    // `select_columns` (2026-12-15): two TAINT-INDEX rows from that shape.
    //
    // The EMPTY inner array is dropped from the element list: an outer
    // candidate whose rows are all empty never reaches a guarded `row[ix]`,
    // so the first few trials would never exercise the body.
    let sub = array_candidates(inner)
    let nonempty : Array[Value] = []
    for v in sub {
      match v {
        VArr(xs) => if xs.length() > 0 { nonempty.push(v) }
        _ => nonempty.push(v)
      }
    }
    if nonempty.length() > 0 {
      nonempty
    } else {
      sub
    }
  } else if ty.contains("Double") {
    doubles
  } else if ty.contains("String") {
    strs
  } else {
    ints
  }
  let empty : Array[Value] = []
  let e0 = elems[0]
  let e1 = if elems.length() > 1 { elems[1] } else { e0 }
  let e2 = if elems.length() > 2 { elems[2] } else { e0 }
  [VArr(empty), VArr([e0]), VArr([e0, e1, e2]), VArr([e1, e0])]
}

///|
pub fn candidates_for(ty : String) -> Array[Value] {
  if is_array_type(ty) {
    array_candidates(ty)
  } else if ty.contains("Bool") {
    [VBool(false), VBool(true)]
  } else if ty.contains("Double") {
    double_candidates()
  } else if is_string_type(ty) {
    string_candidates()
  } else if ty.contains("Int") || ty.contains("UInt") || ty.contains("Byte") {
    int_candidates()
  } else {
    [VUnknown]
  }
}

///|
pub struct InputSet {
  args : Array[Val]
}

///|
pub fn synthesize(fn_name : Func, max_trials : Int32) -> Array[InputSet] {
  let per_param : Array[Array[Value]] = []
  for p in fn_name.params {
    per_param.push(candidates_for(p.ty))
  }
  let out : Array[InputSet] = []
  if per_param.length() == 0 {
    out.push({ args: [], })
    return out
  }
  let n = per_param.length()
  let idxs : Array[Int32] = []
  let mut i = 0
  while i < n {
    idxs.push(0)
    i = i + 1
  }
  let mut produced = 0
  while produced < max_trials {
    let args : Array[Val] = []
    let mut j = 0
    while j < n {
      let candidates = per_param[j]
      let pick = if candidates.length() == 0 {
        VUnknown
      } else {
        candidates[idxs[j] % candidates.length()]
      }
      args.push(tainted_value(pick))
      j = j + 1
    }
    out.push({ args, })
    produced = produced + 1
    let mut k = n - 1
    let mut carry = true
    while k >= 0 && carry {
      let cands = per_param[k]
      let next = idxs[k] + 1
      if next >= cands.length() {
        idxs[k] = 0
        k = k - 1
      } else {
        idxs[k] = next
        carry = false
      }
    }
    if carry {
      break
    }
  }
  out
}
