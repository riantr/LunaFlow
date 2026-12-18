///|
/// THE REASON CODE OF A FINDING: a stable, machine-readable name for the
/// CONDITION the finding is about, independent of the sentence that states
/// it (S7 of the openssl QA round).
///
/// TAINT-ALLOC used to be one family whose message came in four wordings --
/// a parameter may control a size, a witnessed tainted size, an unwitnessed
/// size that was negative, an unwitnessed size the model could not compute.
/// They are four different CONDITIONS, and the reason code names which one
/// fired.  Every code here is STABLE: a new wording never renames a code.
pub fn Finding::reason_code(self : Finding) -> String {
  match self.kind {
    FTaintAlloc =>
      if self.verdict == VerdictUnknown {
        if self.message.contains("no allocation was witnessed") {
          if self.message.contains("size is negative") {
            "TAINT-ALLOC.unwitnessed.size-negative"
          } else if self.message.contains("size is not a number") {
            "TAINT-ALLOC.unwitnessed.size-not-computed"
          } else if self.message.contains("outside the range") {
            "TAINT-ALLOC.unwitnessed.size-out-of-model"
          } else {
            "TAINT-ALLOC.unwitnessed"
          }
        } else if self.message.contains("from parameter") {
          "TAINT-ALLOC.may-parameter"
        } else if self.message.contains("from ") {
          "TAINT-ALLOC.may-source"
        } else {
          "TAINT-ALLOC.unwitnessed"
        }
      } else {
        "TAINT-ALLOC.witnessed"
      }
    FTaintIndex =>
      if self.verdict == VerdictUnknown {
        if self.message.contains("no out-of-bounds access was witnessed") {
          "TAINT-INDEX.unwitnessed"
        } else if self.message.contains("from parameter") {
          "TAINT-INDEX.may-parameter"
        } else if self.message.contains("from ") {
          "TAINT-INDEX.may-source"
        } else {
          "TAINT-INDEX.unwitnessed"
        }
      } else {
        "TAINT-INDEX.witnessed"
      }
    FTaintIndexRange =>
      if self.verdict == VerdictUnknown {
        if self.message.contains("caller-supplied array") {
          "TAINT-INDEX-RANGE.parameter-assumed-in-bounds"
        } else {
          "TAINT-INDEX-RANGE.unwitnessed"
        }
      } else if self.mode.has_prefix("dynamic") {
        "TAINT-INDEX-RANGE.observed-in-range"
      } else {
        "TAINT-INDEX-RANGE.may-in-range"
      }
    FTaintAbort =>
      if self.verdict == VerdictUnknown {
        if self.message.contains("from parameter") {
          "TAINT-ABORT.may-parameter"
        } else if self.message.contains("from ") {
          "TAINT-ABORT.may-source"
        } else {
          "TAINT-ABORT.unwitnessed"
        }
      } else {
        "TAINT-ABORT.witnessed"
      }
    FIndexOob =>
      if self.message.contains("may be out of bounds") {
        "INDEX-OOB.may-out-of-bounds"
      } else if self.message.contains("proves the index is out of bounds") {
        "INDEX-OOB.proven-out-of-bounds"
      } else {
        "INDEX-OOB.witnessed"
      }
    FIntOverflow =>
      // The EVA wording says "may leave the range" for a may-claim and
      // "leaves the range" for a definite one.  The old rule looked for
      // "may overflow", a sentence this producer never writes, so every
      // may-claim was filed as a WITNESSED overflow (round 12 S4).
      if self.message.contains("may leave the range") {
        "INTEGER-OVERFLOW.may-overflow"
      } else if self.message.contains("leaves the range") {
        "INTEGER-OVERFLOW.proven-overflow"
      } else {
        "INTEGER-OVERFLOW.witnessed"
      }
    FDivZero =>
      if self.message.contains("divisor may be zero") {
        "DIVISION-BY-ZERO.may-zero"
      } else if self.message.contains("divisor is zero") {
        "DIVISION-BY-ZERO.proven-zero"
      } else {
        "DIVISION-BY-ZERO.witnessed"
      }
    FRangeViolation =>
      if self.message.contains("allocation size may be negative") {
        "RANGE-VIOLATION.allocation-size-may-be-negative"
      } else if self.message.contains("assertion may fail") {
        "RANGE-VIOLATION.assertion-may-fail"
      } else if self.message.contains("index out of bounds") {
        "RANGE-VIOLATION.index-witnessed"
      } else if self.message.contains("store index out of bounds") {
        "RANGE-VIOLATION.store-index-witnessed"
      } else {
        "RANGE-VIOLATION.range-violated"
      }
    FBudget =>
      if self.message.contains("recursion depth") {
        "BUDGET-EXCEEDED.depth"
      } else if self.message.contains("abstract interpretation") {
        "BUDGET-EXCEEDED.abstract-steps"
      } else if self.message.contains("own step budget") {
        "BUDGET-EXCEEDED.function-steps"
      } else {
        "BUDGET-EXCEEDED.steps"
      }
    FFfiAddressUnknown => "FFI-ADDRESS-UNKNOWN.constant-elsewhere"
    FFfiAddressConflict => "FFI-ADDRESS-CONFLICT.multi-symbol"
    FInfinite =>
      if self.verdict == VerdictUnknown {
        "INFINITE-LOOP.unmodelled-body"
      } else {
        "INFINITE-LOOP.cap-reached"
      }
    _ => self.kind.code() + "." + self.verdict.code()
  }
}

///|
/// WHAT THE CLAIM ASSUMES: the premise a reader has to accept for the
/// finding to be about the program rather than about the model (S6).
pub fn Finding::assumption(self : Finding) -> String {
  let code = self.reason_code()
  if code.has_prefix("TAINT-ALLOC.unwitnessed") {
    "the analyser's own synthesized size was not a modelled allocation, so no allocation witness exists"
  } else if code == "TAINT-ALLOC.may-parameter" ||
    code == "TAINT-ALLOC.may-source" {
    "the tainted value may control the allocation size on some input"
  } else if code == "TAINT-ALLOC.witnessed" {
    "the allocation ran on the synthesized input and its size came from tainted data"
  } else if code == "TAINT-INDEX.unwitnessed" {
    "the tainted index could not be compared with a modelled array length, so no out-of-bounds access was witnessed"
  } else if code == "TAINT-INDEX.may-parameter" ||
    code == "TAINT-INDEX.may-source" {
    "the tainted value may reach an array index on some input"
  } else if code == "TAINT-INDEX.witnessed" {
    "the observed tainted index fell outside the modelled array"
  } else if code == "TAINT-ABORT.may-parameter" ||
    code == "TAINT-ABORT.may-source" {
    "the tainted value may reach an abort/panic sink on some input; no concrete execution witnessed the sink being reached"
  } else if code == "TAINT-ABORT.witnessed" {
    "a concrete execution observed a tainted value reach an abort/panic sink"
  } else if code == "TAINT-ABORT.unwitnessed" {
    "the tainted value may reach an abort/panic sink, and no witness or source path was recorded"
  } else if code == "TAINT-INDEX-RANGE.parameter-assumed-in-bounds" {
    "the array is a caller-supplied parameter of symbolic length N; the index is assumed to be within [0, N)"
  } else if code == "TAINT-INDEX-RANGE.observed-in-range" {
    "the observed tainted index fell inside the modelled array"
  } else if code == "INDEX-OOB.may-out-of-bounds" {
    "the abstract interval of the index is not contained in the abstract interval of the array length for every modelled input"
  } else if code == "INDEX-OOB.proven-out-of-bounds" {
    "the abstract interval of the index is outside every array length the model allows; no concrete execution witnessed it"
  } else if code == "INTEGER-OVERFLOW.may-overflow" ||
    code == "INTEGER-OVERFLOW.proven-overflow" {
    "the integer interval computed by the abstract analysis leaves the type's range; no concrete execution witnessed it"
  } else if code == "DIVISION-BY-ZERO.may-zero" ||
    code == "DIVISION-BY-ZERO.proven-zero" {
    "the abstract interval of the divisor contains zero; no concrete execution witnessed it"
  } else if code == "BUDGET-EXCEEDED.function-steps" ||
    code == "BUDGET-EXCEEDED.abstract-steps" {
    "the step budget ran out before the function was fully analysed; the rest of the path is undecided"
  } else if code == "BUDGET-EXCEEDED.depth" {
    "the recursion depth budget ran out before the call chain was fully followed"
  } else if code == "FFI-ADDRESS-UNKNOWN.constant-elsewhere" {
    "the slot is passed a constant elsewhere in the module; IF that slot carries an address, the region cannot be named"
  } else if code == "FFI-ADDRESS-CONFLICT.multi-symbol" {
    "the same constant reaches more than one C symbol; IF it is an address, at most one symbol can own it"
  } else {
    "none beyond the finding's own message"
  }
}

///|
/// WHAT WAS WITNESSED: "yes" when a concrete execution observed it, "no"
/// when the claim could not be decided (no witness), "static" when the claim
/// is a may-claim over the modelled input space rather than an observation.
pub fn Finding::witnessed(self : Finding) -> String {
  if self.verdict == VerdictUnknown {
    "no"
  } else if self.mode.has_prefix("dynamic") {
    "yes"
  } else {
    "static"
  }
}

///|
/// THE CLAIM MODALITY: ONE word per row, the same word for every family
/// (round 15; tesseract QA: "give every row one claim modality, and use the
/// same word across families ... reserve certain for a witnessed violation,
/// use possible for a modelled input").
///
///   * "witnessed" -- a concrete execution observed the violation
///     (`verdict = certain`, `witnessed = yes`; the dynamic interpreter and
///     the static proofs over concrete values);
///   * "proven"    -- a claim decided without running the program
///     (`verdict = certain`, static: unreachable branches, FFI conflicts,
///     dead code);
///   * "may"       -- a claim over the modelled input space, undecided
///     (`verdict = unknown`; every L2/EVA claim, every standalone synthesized
///     entry, every tainted index whose length is not known).
///
/// The modality is never implied by the severity: severity answers "what
/// happens if it is true", modality answers "how do we know".
pub fn Finding::modality(self : Finding) -> String {
  if self.verdict == VerdictUnknown {
    "may"
  } else if self.mode.has_prefix("dynamic") {
    "witnessed"
  } else {
    "proven"
  }
}

///|
/// THE MODELLED RANGE A FINDING IS ABOUT, when the evidence names one
/// (round 15; moonbit_openssl QA: a guard that raises moved the evidence
/// from `b[offset] = -1` to `b[offset] = 0` and the reader had to diff two
/// reports by hand; the range field says which values the model observed
/// and what the array length was).
///
/// Empty when the family carries no interval (a budget row, an FFI row, a
/// taint-abort row): a field that would be invented for every row would be
/// noise, not evidence.
pub fn Finding::range_text(self : Finding) -> String {
  match self.kind {
    FIndexOob | FIntOverflow | FDivZero | FRangeViolation => self.evidence
    FTaintIndex => {
      // Dynamic evidence: "<base>[<idx>] = <value> (synthesized input...)".
      // Split after " = " and read the length state from the tail.
      let ev = self.evidence
      let sep = ev.find(" = ")
      match sep {
        Some(i) => {
          let rest = ev[i + 3:ev.length()].to_owned()
          let value = match rest.find(" (") {
            Some(j) => rest[0:j].to_owned()
            None => rest
          }
          let length_txt = if ev.contains("as modelled") {
            match ev.find("length ") {
              Some(k) => {
                let tail = ev[k + 7:ev.length()].to_owned()
                let end = match tail.find(" as modelled") {
                  Some(m) => m
                  None => tail.length()
                }
                tail[0:end].to_owned() + " as modelled"
              }
              None => "unknown"
            }
          } else {
            "unknown"
          }
          "observed index " + value + " (modelled); array length " + length_txt
        }
        None => ""
      }
    }
    _ => ""
  }
}

///|
/// WHICH MODEL STATE the claim came from: the engine and the input universe.
pub fn Finding::model_state(self : Finding) -> String {
  if self.mode.has_prefix("dynamic") {
    "dynamic execution over synthesized inputs"
  } else if self.mode == "L2-abstract" {
    "abstract interpretation over the modelled input space"
  } else if self.mode == "L2-EVA" {
    "evolved value analysis over the modelled input space"
  } else if self.mode.has_prefix("L2-FFI") {
    "FFI boundary model over the module's declarations and call sites"
  } else if self.mode.has_prefix("L3") {
    "contract analysis"
  } else {
    self.mode
  }
}

///|
/// Normalise a run of digits to "N" so two values of the same shape cluster
/// together.
fn shape_digits(s : String) -> String {
  let out = StringBuilder()
  let mut in_num = false
  for c in s {
    if c >= '0' && c <= '9' {
      if !in_num {
        out.write_char('N')
        in_num = true
      }
    } else {
      in_num = false
      out.write_char(c)
    }
  }
  out.to_string()
}

///|
/// THE MESSAGE SHAPE of a finding: the message with backticked identifiers
/// collapsed to `X` and numbers collapsed to N.  Two findings with the same
/// rule and the same message shape are the same wording (S9).
pub fn Finding::cluster_message(self : Finding) -> String {
  let s = self.message
  let out = StringBuilder()
  let mut i = 0
  let mut in_tick = false
  while i < s.length() {
    let c = s.get_char(i).unwrap_or(' ')
    if c == '`' {
      if in_tick {
        in_tick = false
        out.write_char('`')
      } else {
        in_tick = true
        out.write_char('`')
        out.write_char('X')
      }
    } else if in_tick {
      ()
    } else {
      out.write_char(c)
    }
    i = i + 1
  }
  shape_digits(out.to_string())
}

///|
/// THE EVIDENCE SHAPE of a finding: the evidence with its values and names
/// reduced to the shape that identifies how the claim was produced (S9).
pub fn Finding::cluster_evidence(self : Finding) -> String {
  let ev = self.evidence
  if ev.contains("synthesized input") {
    if ev.contains("parameter array") {
      // The evidence says whether the observed index was negative or past the
      // modelled length (round 12 S3).  The old shape string still said
      // "index assumed in bounds" beside "length as modelled", contradicting
      // the evidence it summarised (round 14 S2).
      if ev.contains("observed index is negative") {
        "synthesized input; parameter array (length as modelled, observed index negative)"
      } else if ev.contains("observed index is past") {
        "synthesized input; parameter array (length as modelled, observed index past the modelled length)"
      } else {
        "synthesized input; parameter array (length as modelled)"
      }
    } else if ev.contains("no allocation was witnessed") {
      "synthesized input; allocation not modelled"
    } else if ev.contains("array length") {
      "synthesized input; array length as modelled"
    } else {
      "synthesized input"
    }
  } else if ev.has_prefix("index [") {
    shape_digits(ev)
  } else if ev.has_prefix("size [") {
    shape_digits(ev)
  } else if ev.contains(" -> ") {
    shape_digits(ev)
  } else {
    let s = shape_digits(ev)
    if s.length() > 64 {
      s[0:64].to_owned() + "..."
    } else {
      s
    }
  }
}
