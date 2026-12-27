# Learning log

Dated entries from my mainframe relearn, newest at the
bottom. One entry per topic, in my own words.

| Date | Topic | Proof |
|---|---|---|
| 2026-12-05 | IBM Z Xplore Concepts badge | Badge earned on Credly |
| 2026-12-11 | COBOL divisions | Code-along exercises completed |
| 2026-12-12 | Control break logic | Code-along exercises completed |
| 2026-12-17 | Table search logic | Code-along exercises completed |
| 2026-12-17 | Two-file matching logic | Code-along exercises completed |
| 2026-12-20 | IBM Z Xplore Advanced badge | Badge earned on Credly |
| 2026-12-24 | Control break, predict the output | Own variant program written and hand-traced (`predict-01-assignment.cbl`) |
| 2026-12-25 | DB2 cursor processing | Own variant program written and hand-traced (`db2-01-assignment.cbl`) |
| 2026-12-26 | GitHub Copilot in VS Code | Used Copilot to explain, test, and review my own COBOL program (`predict-01-assignment.cbl`) |
| 2026-12-27 | DB2 single-row SELECT, COMMIT and ROLLBACK | Own withdrawal program written and hand-traced (`db2-02-assignment.cbl`) |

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

---

## 2026-12-17 — Table search logic

**What I learned:** A table search looks up a code in a
table held in memory and returns the matching value, for
example a branch code returning a branch name. The result
and found flag must be reset before every lookup, or a
failed search can return the previous record's answer.

**Key points:**
- SEARCH checks entries one by one; AT END handles the
  code that is not in the table.
- Without a reset, an unknown code can silently take the
  last found value and post to the wrong branch.
- SEARCH ALL is a binary search, so the table must be
  sorted by the search key.

**Keywords:** OCCURS, SEARCH, SEARCH ALL, WHEN, AT END,
found flag, sorted table

**Proof / practice:** Completed code-along exercises on
table search, predicting lookup results for known and
unknown codes and explaining the reset and sorted-table
rules.

**Next:** Two-file matching.

---

## 2026-12-17 — Two-file matching logic

**What I learned:** Two-file matching compares a master
file and a transaction file, both sorted by the same
key, and advances whichever key is lower. Every record
ends in one of three buckets: matched, master-only, or
transaction-only.

**Key points:**
- Equal keys match; on a match, advance the transaction
  first, because one master can have many transactions.
- A master with no transaction is master-only, and a
  transaction with no master is transaction-only. Both
  are reported, never silently dropped.
- A transaction with no master can mean a closed or new
  account, a timing difference, or a keying error. It is
  money with nowhere to go, so it goes to an exception
  report for investigation.
- Counts must reconcile: matched plus master-only plus
  transaction-only accounts for every record read.

**Keywords:** master file, transaction file, matching
key, advance the lower key, master-only,
transaction-only, exception report, reconcile

**Proof / practice:** Completed code-along exercises on
two-file matching, sorting sample master and transaction
records into the three buckets and explaining the
orphan-transaction case. This completes the three logic
patterns: control break, table search, and two-file
matching.

**Next:** Solving program logic — predict the output,
find the bug, and design logic aloud.

---

## 2026-12-20 — IBM Z Xplore Advanced badge

**What I learned:** I completed five Advanced challenges on
IBM Z Xplore: COBOL + HTML, PDS1, PDS2, USS2, and Zowe CLI
with VSAM. The work was hands-on on a real z/OS system:
partitioned data sets, UNIX System Services, VSAM files,
COBOL serving HTML, and modern tooling through Zowe CLI.

**Key points:**
- PDS1 and PDS2: partitioned data sets, members, and how
  source libraries are organized on z/OS.
- USS2: working in UNIX System Services, files and shell
  commands beside traditional data sets.
- COBOL + HTML: a COBOL program producing HTML output,
  mainframe logic reaching a browser.
- Zowe CLI with VSAM: defining and working with VSAM
  through modern command-line tooling.

**Keywords:** IBM Z Xplore Advanced, PDS, USS, VSAM,
Zowe CLI, COBOL, HTML

**Proof / practice:** IBM Z Xplore Advanced badge earned
on Credly, after the Concepts badge on 2026-12-05.

**Next:** DB2 cursor processing and program-logic
exercises, one topic at a time, with proof of work
for each topic.

---

## 2026-12-24 — Control break, predict the output

**What I learned:** I traced a complete control-break
program (BRKSUM) by hand and extended it myself with a
count of transactions per branch and a grand total. The
final break after the loop is what prints the last
branch, because inside the loop a branch only prints
when the next branch arrives.

**Key points:**
- Print before reset: when the branch changes, print the
  saved branch with its count and total first, then save
  the new branch and reset count and total to zero.
- The grand total is never reset; every record adds to
  it, and it prints once after the final break.
- Empty-file case: if no record was read, the save area
  is still spaces, so an unguarded final break would
  print a blank branch with a zero total. I guarded it:
  `IF WS-SAVE-BRANCH NOT = SPACES`, so nothing prints
  for an empty file.

**Example trace:** Input EAST 40.00, EAST 60.00,
WEST 30.00.
- EAST 40.00 — first record, save EAST, count 1,
  branch total 40.00, grand total 40.00.
- EAST 60.00 — same branch, count 2,
  branch total 100.00, grand total 100.00.
- WEST 30.00 — branch changes, so EAST prints first
  (count 2, total 100.00), count and branch total
  reset, save WEST, count 1, branch total 30.00,
  grand total 130.00.
- End of file — final break prints WEST
  (count 1, total 30.00), then TOTAL : 130.00.

**Keywords:** control break, save area, final break,
per-branch count, grand total, empty file guard

**Proof / practice:** Traced a control-break COBOL
program by hand and extended it with per-branch counts
and a grand total in my own variant,
`predict-01-assignment.cbl`, including the empty-file
guard.

**Next:** DB2 cursor processing.

---

## 2026-12-25 — DB2 cursor processing

**What I learned:** When a SELECT returns more than one
row, I use a cursor. I declare the cursor with the
SELECT, open it, and fetch one row at a time into host
variables. After every SQL statement I check SQLCODE:
0 means a row arrived, 100 means no more rows, and a
negative code means an error that I report instead of
continuing. When the fetch loop ends, I close the cursor.

**Key points:**
- A single SELECT INTO expects exactly one row; with
  three accounts DB2 returns SQLCODE -811, so a cursor
  is needed for many rows.
- Host variables are COBOL fields used inside SQL,
  written with a leading colon. Without the colon, DB2
  looks for a table column with that name.
- The WHERE clause filters before FETCH: only branch
  AUST accounts at or above the minimum balance are
  returned, in ACCOUNT_ID order because of ORDER BY.
- SQLCODE 100 on the first FETCH means no matching
  rows: no account lines print, count 0, total 0.

**Example trace:** Sample rows A1002 AUST 250.00,
B2001 BOST 900.00, A1001 AUST 500.00, A1003 AUST 125.00,
with minimum balance 200.00.
- A1001 500.00 HIGH — above 400, count 1, total 500.00.
- A1002 250.00 — count 2, total 750.00.
- A1003 is filtered out by the minimum balance and
  B2001 by the branch. Next FETCH returns SQLCODE 100,
  so ACCOUNTS: 2 and TOTAL: 750.00 print.

**Keywords:** DB2 cursor, DECLARE, OPEN, FETCH, CLOSE,
host variable, SQLCA, SQLCODE, SELECT INTO, ORDER BY

**Proof / practice:** Wrote a COBOL program using a DB2
cursor with host variables and SQLCODE handling in my
own variant, `db2-01-assignment.cbl`, adding a
minimum-balance filter and a HIGH flag above 400, and
traced the fetch loop by hand against sample rows.

**Next:** GitHub Copilot in VS Code, then DB2 single-row SELECT and COMMIT/ROLLBACK.

---

## 2026-12-26 — GitHub Copilot in VS Code

**What I learned:** I used GitHub Copilot in VS Code to
explain, test, and review my own control-break COBOL
program, `predict-01-assignment.cbl`, and I checked every
suggestion myself. Copilot explained the program
correctly and found my empty-file guard,
`IF WS-SAVE-BRANCH NOT = SPACES`.

**Key points:**
- Copilot suggested five test cases, including records
  not sorted by branch. Unsorted input breaks the
  control-break assumption, so the same branch prints as
  separate subtotals.
- I accepted one readability suggestion: adding a
  control-break comment before the branch check, because
  it makes the logic easier to follow.
- I found a display-formatting point I had not noticed:
  an amount declared with an implied decimal, such as
  `PIC 9(7)V99`, does not print a decimal point on
  DISPLAY. The `V` is for calculation, not printing. To
  show the decimal point, I move the value to an edited
  display field, such as `PIC ZZ,ZZ9.99`, before
  displaying it. The file and calculation fields keep
  the `V`.

**Keywords:** GitHub Copilot, VS Code, code review,
test cases, sorted input, implied decimal, edited
picture, DISPLAY

**Proof / practice:** Used Copilot to explain, test, and
review my own COBOL program and judged each suggestion
myself, including accepting the control-break comment
suggestion because it was useful.

**Next:** DB2 single-row SELECT and COMMIT/ROLLBACK (done Dec 27, 2026).

---

## 2026-12-27 — DB2 single-row SELECT, COMMIT and ROLLBACK

**What I learned:** When I need exactly one row by its
key, I use SELECT INTO and check SQLCODE after it:
0 means the row was found, 100 means the account does
not exist, and -811 means more than one row matched,
which tells me a cursor is needed when many rows can
return. A host variable is a Working-Storage field used
inside SQL with a colon, such as `:HV-BALANCE`, and the
colon is needed in the UPDATE too, as in
`SET BALANCE = BALANCE - :WS-WITHDRAW`, so DB2 updates
the stored balance rather than a stale copy.

**Key points:**
- COMMIT and ROLLBACK belong to INSERT, UPDATE and
  DELETE work, not to SELECT INTO alone. A read-only
  cursor does not need them; a cursor that updates does.
- Related updates stay in one unit of work. I commit
  only after every statement has succeeded, and I roll
  back if any part fails, so the database never keeps
  half a business action. In a transfer, the debit and
  the credit come first and one COMMIT follows both.
- COMMIT makes the change permanent and releases locks.
  After COMMIT, ROLLBACK cannot undo it, so all checks
  happen before the COMMIT and no success message prints
  before it.
- If the UPDATE fails, for example SQLCODE -911 for a
  deadlock or timeout, I roll back and display the
  failure instead of claiming the withdrawal was saved.
- The WHERE clause on UPDATE limits the change to the
  one account. Without it, every row would be updated.

**Example trace:** Sample rows A1001 AUST 500.00 and
A1003 AUST 125.00.
- A1001, withdrawal 100.00: SELECT returns SQLCODE 0
  with balance 500.00, which covers the withdrawal, so
  UPDATE runs, COMMIT follows, and 400.00 is stored.
- A1003, withdrawal 200.00: SELECT returns SQLCODE 0
  with balance 125.00, which does not cover the
  withdrawal, so INSUFFICIENT FUNDS prints, UPDATE does
  not run, ROLLBACK ends the unit of work, and the
  stored balance stays 125.00.

**Keywords:** DB2, SELECT INTO, singleton select,
SQLCODE 0, SQLCODE 100, SQLCODE -811, SQLCODE -911,
host variable, UPDATE, WHERE, unit of work, COMMIT,
ROLLBACK, locks

**Proof / practice:** Wrote my own withdrawal variant,
`db2-02-assignment.cbl`, with a balance check before
the UPDATE, SQLCODE checked after SELECT and after
UPDATE, COMMIT only on success, ROLLBACK on
insufficient funds, not-found and failure, and traced
the success and insufficient-funds cases by hand
against sample rows.

**Next:** CICS MAP, SEND/RECEIVE and COMMAREA.
