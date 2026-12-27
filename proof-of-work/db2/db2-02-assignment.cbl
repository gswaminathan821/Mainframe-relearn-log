       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCTDEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           EXEC SQL INCLUDE SQLCA END-EXEC.
       01  WS-ACCOUNT-ID         PIC X(10) VALUE 'A1001'.
       01  WS-WITHDRAW           PIC S9(7)V99 COMP-3
                                     VALUE 100.00.
       01  HV-BALANCE            PIC S9(7)V99 COMP-3.
       01  WS-NEW-BALANCE        PIC S9(7)V99 COMP-3.
       PROCEDURE DIVISION.
       1000-MAIN.
           EXEC SQL
               SELECT BALANCE
               INTO :HV-BALANCE
               FROM DEPOSIT_ACCOUNT
               WHERE ACCOUNT_ID = :WS-ACCOUNT-ID
           END-EXEC
           EVALUATE SQLCODE
               WHEN 0
                   DISPLAY 'OLD BALANCE: ' HV-BALANCE
                   IF HV-BALANCE >= WS-WITHDRAW
                       PERFORM 2000-UPDATE-BALANCE
                   ELSE
                       DISPLAY 'INSUFFICIENT FUNDS: ' HV-BALANCE
                       EXEC SQL ROLLBACK END-EXEC
                   END-IF
               WHEN 100
                   DISPLAY 'ACCOUNT NOT FOUND: '
                       WS-ACCOUNT-ID
                   EXEC SQL ROLLBACK END-EXEC
               WHEN OTHER
                   DISPLAY 'SELECT FAILED, SQLCODE = '
                       SQLCODE
                   EXEC SQL ROLLBACK END-EXEC
           END-EVALUATE
           STOP RUN.
       2000-UPDATE-BALANCE.
           EXEC SQL
               UPDATE DEPOSIT_ACCOUNT
               SET BALANCE = BALANCE - :WS-WITHDRAW
               WHERE ACCOUNT_ID = :WS-ACCOUNT-ID
           END-EXEC
           IF SQLCODE = 0
               COMPUTE WS-NEW-BALANCE =
                   HV-BALANCE - WS-WITHDRAW
               EXEC SQL COMMIT END-EXEC
               DISPLAY 'WITHDRAWAL SAVED. NEW BALANCE: '
                   WS-NEW-BALANCE
           ELSE
               DISPLAY 'UPDATE FAILED, SQLCODE = '
                   SQLCODE
               EXEC SQL ROLLBACK END-EXEC
           END-IF.
* Hand trace Case 1 A1001 withdraw 100: SELECT 0, 500,
* UPDATE runs, COMMIT, stored 400.
* Case 2 A1003 withdraw 200: SELECT 0, 125,
* INSUFFICIENT FUNDS, no UPDATE, ROLLBACK, stored 125.
