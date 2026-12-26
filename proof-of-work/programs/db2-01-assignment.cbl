       IDENTIFICATION DIVISION.
       PROGRAM-ID. BRCHBAL.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
           EXEC SQL INCLUDE SQLCA END-EXEC.

       01  WS-BRANCH             PIC X(4) VALUE 'AUST'.
       01  WS-MIN-BALANCE        PIC S9(7)V99 COMP-3
                                     VALUE 200.00.
       01  HV-ACCOUNT-ID         PIC X(10).
       01  HV-BALANCE            PIC S9(7)V99 COMP-3.
       01  WS-EOF-FLAG           PIC X VALUE 'N'.
           88  END-OF-ROWS       VALUE 'Y'.
       01  WS-COUNT              PIC 9(5) VALUE 0.
       01  WS-TOTAL              PIC 9(9)V99 VALUE 0.

           EXEC SQL
               DECLARE ACCT-CURSOR CURSOR FOR
               SELECT ACCOUNT_ID, BALANCE
               FROM DEPOSIT_ACCOUNT
               WHERE BRANCH = :WS-BRANCH
                 AND BALANCE >= :WS-MIN-BALANCE
               ORDER BY ACCOUNT_ID
           END-EXEC.

       PROCEDURE DIVISION.
       1000-MAIN.
           EXEC SQL OPEN ACCT-CURSOR END-EXEC
           IF SQLCODE NOT = 0
               DISPLAY 'OPEN FAILED, SQLCODE = ' SQLCODE
               STOP RUN
           END-IF
           PERFORM UNTIL END-OF-ROWS
               EXEC SQL
                   FETCH ACCT-CURSOR
                   INTO :HV-ACCOUNT-ID, :HV-BALANCE
               END-EXEC
               EVALUATE SQLCODE
                   WHEN 0
                       IF HV-BALANCE > 400
                           DISPLAY HV-ACCOUNT-ID ' '
                               HV-BALANCE ' HIGH'
                       ELSE
                           DISPLAY HV-ACCOUNT-ID ' '
                               HV-BALANCE
                       END-IF
                       ADD 1 TO WS-COUNT
                       ADD HV-BALANCE TO WS-TOTAL
                   WHEN 100
                       MOVE 'Y' TO WS-EOF-FLAG
                   WHEN OTHER
                       DISPLAY 'FETCH FAILED, SQLCODE = '
                           SQLCODE
                       MOVE 'Y' TO WS-EOF-FLAG
               END-EVALUATE
           END-PERFORM
           EXEC SQL CLOSE ACCT-CURSOR END-EXEC
           DISPLAY 'ACCOUNTS: ' WS-COUNT
           DISPLAY 'TOTAL: ' WS-TOTAL
           STOP RUN.

      * Example trace, hand-traced 2026-12-25:
      * Sample rows: A1002 AUST 250.00, B2001 BOST 900.00,
      *     A1001 AUST 500.00, A1003 AUST 125.00.
      * The cursor keeps branch AUST with balance at or
      *     above 200.00, in account order, so it returns
      *     A1001 then A1002. A1003 is below the minimum
      *     balance and B2001 is a different branch.
      * A1001 500.00 HIGH - above 400, count 1,
      *     total 500.00.
      * A1002 250.00 - count 2, total 750.00.
      * Next FETCH returns SQLCODE 100, the loop ends,
      *     and the program prints ACCOUNTS: 2 and
      *     TOTAL: 750.00.
