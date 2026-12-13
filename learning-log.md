# Learning log

Dated entries from my mainframe relearn, newest at the
bottom. One entry per topic, in my own words.

| Date | Topic | Proof |
|---|---|---|
| 2026-12-05 | IBM Z Xplore Concepts badge | Badge earned on Credly |
| 2026-12-11 | COBOL divisions | Code-along exercises completed |
| 2026-12-12 | Control break logic | Code-along exercises completed |

---

## 2026-12-11 — COBOL divisions

**What I learned:** A COBOL program has four divisions.
Identification names it, Environment connects files,
Data describes memory, and Procedure is the only one
that runs.

**Key points:**
- READ uses the inside name from the SELECT, never the
  JCL DD name.
- Every accumulator starts with VALUE 0; uninitialized
  fields hold whatever is in memory.
- PERFORM returns to the caller; GO TO does not.

**Keywords:** PROGRAM-ID, FILE-CONTROL, FD,
WORKING-STORAGE, 88 level, OCCURS, PERFORM UNTIL,
ON SIZE ERROR

**Proof / practice:** Completed code-along exercises on
all four divisions, predicting outputs and explaining
the reasoning for each answer.

**Next:** Control break, then table search and
two-file matching.

---

## 2026-12-12 — Control break logic

**What I learned:** A control break report prints a
subtotal whenever the key field changes. The input must
be sorted by the break key, so all records for one group
arrive together.

**Key points:**
- Keep a save area for the current key and a subtotal;
  accumulate while the key stays the same.
- When the key changes: print the subtotal first, then
  save the new key, then reset the subtotal to zero.
  Order matters, or the subtotal gets the wrong label
  or prints as zero.
- The last group needs a final break after end of file,
  or its subtotal never prints.
- If the input is not sorted, the same group appears
  several times and prints as separate subtotals.

**Keywords:** control break, break key, save area,
subtotal, grand total, final break, sorted input

**Proof / practice:** Completed code-along exercises on
control-break logic, predicting subtotal lines and
explaining the final-break and unsorted-input cases.

**Next:** Table search, then two-file matching.
