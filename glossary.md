# Glossary — terms in my own words

*Started December 2026. I add a term when I can explain it without looking it up.*

## z/OS and USS
- **Data set** — the mainframe's version of a file; a named collection of records stored and managed by z/OS.
- **USS (Unix System Services)** — the Unix side of z/OS: directories, files, and shell commands living inside the mainframe.
- **RACF** — the security system that decides who you are (user ID) and what you're allowed to touch (permissions); every access is checked and can be audited.
- **REXX** — the mainframe's built-in scripting language, used for small automation and ISPF macros.

## JCL
- **JCL** — the instructions that tell z/OS how to run a job: which program, which files, in what order.
- **JOB / EXEC / DD** — the three core JCL statements: the job itself, a step that runs a program, and a statement that connects a file name in the program to a real data set.
- **Return code** — the number a step ends with: 0 means clean, 4 a warning, 8 and up usually mean something failed.
- **PROC** — a reusable block of JCL steps; a cataloged PROC is stored in a library so many jobs can call it, and symbolic parameters let each caller pass in its own values.
- **GDG (Generation Data Group)** — a family of related data sets kept as generations: (0) is the current one, (-1) the one before, (+1) the one being created. Old generations roll off automatically.
- **Utility programs** — IBM's ready-made tools: IEBGENER copies data, IEFBR14 creates or deletes data sets, IDCAMS manages VSAM files. SYSIN is where their control cards go.
- **Abend** — an abnormal end to a job or step. **Restart** means starting the job again from a failed step (using the RESTART parameter); a **rerun** starts the whole job over; a **checkpoint** is a saved point a long job can resume from.
- **DFSORT** — the sort tool: control cards name the sort key, and it can also merge files and filter records.

## VSAM
- **VSAM** — z/OS's file system for direct-access data: records found by key, not just read in order.
- **KSDS** — key-sequenced: records stored and found by a key, like a dictionary. **ESDS** — entry-sequenced: records in arrival order, read one after another. **RRDS** — relative-record: each record has a fixed slot number.
- **START / READ NEXT** — START positions you at a key; READ NEXT steps to the record after it.
- **File status** — the two-digit code a COBOL program gets after every file operation; 00 is success, 23 is "record not found."

## COBOL
- **Four divisions** — IDENTIFICATION (the program's name), ENVIRONMENT (its connections to the system), DATA (everything it works with), PROCEDURE (the logic).
- **WORKING-STORAGE** — where a program keeps its own variables.
- **PIC clause** — the picture that defines a field: its type and size. **COMP-3** stores a number packed into fewer bytes — the format banking data loves.
- **Level numbers** — show how data is grouped: a record, its fields, its sub-fields. **OCCURS** makes a field repeat, like a table inside the record.
- **Level 88 / condition name** — a named true/false test on a field, so code can say IF ACCOUNT-IS-ACTIVE instead of comparing raw values.
- **PERFORM** — run a paragraph and come back. **EVALUATE** — COBOL's multi-way choice, cleaner than nested IFs.
- **File verbs** — OPEN, READ, WRITE, REWRITE, DELETE: how a program talks to its files.

## DB2 and SQL
- **Cursor** — a pointer that walks through query results one row at a time. You DECLARE it, OPEN it, FETCH each row into host variables, and CLOSE it.
- **Host variable** — a COBOL variable that carries values in and out of SQL statements.
- **SQLCODE** — the result code after every SQL statement: 0 is success, 100 is "no row found," negatives are errors.
- **COMMIT / ROLLBACK** — finish a unit of work (all changes saved) or undo it (none saved). A **unit of work** is the set of changes that must succeed or fail together.
- **JOIN** — combining rows from two tables on a shared key.
- **Index** — a shortcut structure DB2 uses to find rows without reading the whole table; without one, DB2 does a **tablespace scan** — the slow full read. **EXPLAIN** shows the access path DB2 plans to take, and **RUNSTATS** refreshes the statistics DB2 uses to choose it.
- **Lock** — DB2's "do not touch" sign on data being changed. A **lock wait** is waiting your turn; a **deadlock** is two programs each waiting for the other's lock; **lock escalation** trades many small locks for one big table lock; a **timeout** is DB2 giving up on a wait that's too long.
- **Isolation level** — how much of other programs' unfinished work you can see. A **dirty read** sees uncommitted changes; **cursor stability** (the default) reads committed data only; **read stability** keeps your rows from changing until you commit; **repeatable read** guarantees the same query gives the same answer twice.
- **Stored procedure** — a named block of SQL stored inside DB2 that any program can CALL, passing parameters (IN, OUT, INOUT) and optionally getting a result set of rows back.

## CICS
- **EXEC CICS** — how COBOL programs run CICS commands inside a transaction.
- **SEND / RECEIVE** — put a screen out to the user's terminal, and read back what they typed.
- **COMMAREA** — the block of data a program hands to the next program or transaction, and gets back on RETURN.
