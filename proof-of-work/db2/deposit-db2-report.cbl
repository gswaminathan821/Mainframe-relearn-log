      *****************************************************************
      * DEPOSIT-DB2-REPORT                                            *
      * COBOL + DB2: read today's transactions with a cursor and      *
      * print them with running totals. SQLCODE is checked after      *
      * every SQL statement - 0 = ok, 100 = no more rows.             *
      *****************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEPOSIT-DB2-REPORT.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
           EXEC SQL INCLUDE SQLCA END-EXEC.
       01  HV-ACCOUNT-ID           PIC X(10).
       01  HV-TRANS-TYPE           PIC X.
       01  HV-AMOUNT               PIC S9(7)V99 COMP-3.
       01  WS-EOF-FLAG             PIC X VALUE "N".
           88  WS-EOF              VALUE "Y".
       01  WS-TOTAL-DEPOSIT        PIC 9(9)V99 VALUE 0.
       01  WS-TOTAL-WITHDRAWAL     PIC 9(9)V99 VALUE 0.
       01  WS-DISP-AMOUNT          PIC $$,$$$,$$9.99.

       PROCEDURE DIVISION.
       0000-MAIN.
           EXEC SQL
               DECLARE TRANS-CURSOR CURSOR FOR
               SELECT ACCOUNT_ID, TRANS_TYPE, AMOUNT
               FROM DEPOSIT_TRANS
               WHERE TRANS_DATE = CURRENT DATE
               ORDER BY ACCOUNT_ID
           END-EXEC
           EXEC SQL OPEN TRANS-CURSOR END-EXEC
           PERFORM UNTIL WS-EOF
               EXEC SQL
                   FETCH TRANS-CURSOR
                   INTO :HV-ACCOUNT-ID, :HV-TRANS-TYPE, :HV-AMOUNT
               END-EXEC
               EVALUATE SQLCODE
                   WHEN 0
                       PERFORM 1000-PRINT-ROW
                   WHEN 100
                       SET WS-EOF TO TRUE
                   WHEN OTHER
                       DISPLAY "SQL ERROR, SQLCODE = " SQLCODE
                       SET WS-EOF TO TRUE
               END-EVALUATE
           END-PERFORM
           EXEC SQL CLOSE TRANS-CURSOR END-EXEC
           DISPLAY "TOTAL DEPOSITS    : " WS-TOTAL-DEPOSIT
           DISPLAY "TOTAL WITHDRAWALS : " WS-TOTAL-WITHDRAWAL
           STOP RUN.

       1000-PRINT-ROW.
           MOVE HV-AMOUNT TO WS-DISP-AMOUNT
           DISPLAY HV-ACCOUNT-ID " " HV-TRANS-TYPE " "
               WS-DISP-AMOUNT
           IF HV-TRANS-TYPE = "D"
               ADD HV-AMOUNT TO WS-TOTAL-DEPOSIT
           ELSE
               ADD HV-AMOUNT TO WS-TOTAL-WITHDRAWAL
           END-IF.
