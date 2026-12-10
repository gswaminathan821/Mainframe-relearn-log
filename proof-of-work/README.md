# Proof of work — skills from my resume, shown

I am returning to mainframe development after relocating to the US
and waiting for work authorization (EAD now in hand). Alongside my
relearn log, this folder shows each skill from my resume as code
where code can show it. One small banking example runs through all
of it: deposit transactions, totals that must balance.

| Skill | Proof | File |
|---|---|---|
| COBOL (batch) | Conversion transform (source records into target format and rules, then reconciliation) and daily summary with control totals | `programs/conversion-transform.cbl`, `programs/deposit-daily-summary.cbl` |
| JCL | Runs the program, GDG backup step gated on return code | `jcl/run-deposit-summary.jcl` |
| DB2 / SQL | Schema, inserts, aggregate + join queries, index, view | `db2/deposit-schema-and-queries.sql` |
| COBOL + DB2 | Cursor program, SQLCODE checked after every statement | `db2/deposit-db2-report.cbl` |
| VSAM | KSDS define (IDCAMS) + random read by key, file status checked | `vsam/define-account-ksds.jcl`, `vsam/account-lookup.cbl` |
| CICS | Pseudo-conversational inquiry, COMMAREA state, RETURN TRANSID | `cics/deposit-inquiry.cbl` |
| Easytrieve | Totals report over the same transaction file | `easytrieve/deposit-report.ezt` |
| USS / Zowe CLI | Modern terminal commands for data sets, jobs, USS files | `uss/zowe-and-uss-commands.sh` |

Tools from my TCS work that code cannot show — Changeman, File-AID,
File Manager, CA ESP scheduling, TFS, ServiceNow, Visio — are part
of my experience and I am happy to discuss how I used them.

Sample input for the COBOL and Easytrieve programs:
`programs/transactions.txt`
(6 records: deposits $7,250.25, withdrawals $350.50,
net $6,899.75, 1 invalid record caught.)
