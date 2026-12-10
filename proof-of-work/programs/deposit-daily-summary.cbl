      *****************************************************************
      * DEPOSIT-DAILY-SUMMARY                                         *
      *                                                               *
      * Reads a file of deposit transactions and prints a daily      *
      * summary: counts, deposit total, withdrawal total, net.       *
      *                                                               *
      * Control totals are how we proved our work in banking: every  *
      * record is counted, every amount is totalled, and the summary *
      * must balance. Prove it balances, don't assume it.            *
      *                                                               *
      * Input record layout (20 characters, fixed):                  *
      *   positions  1-10  account number                             *
      *   position     11  type: D = deposit, W = withdrawal          *
      *   positions 12-20  amount, 9 digits, implied decimal (V99)    *
      *                                                               *
      * Example input line:  ACC0001001D000150000  = deposit 1500.00  *
      *****************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEPOSIT-DAILY-SUMMARY.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
      *    TRANSIN IS THE DD NAME IN THE JCL (SEE
      *    jcl/run-deposit-summary.jcl) - THE DD STATEMENT POINTS
      *    THIS PROGRAM AT THE DAY'S TRANSACTION DATA SET.
           SELECT TRANS-FILE ASSIGN TO TRANSIN
               ORGANIZATION IS LINE SEQUENTIAL.

       DATA DIVISION.
       FILE SECTION.
       FD  TRANS-FILE.
       01  TRANS-REC.
           05  TR-ACCOUNT          PIC X(10).
           05  TR-TYPE             PIC X.
           05  TR-AMOUNT           PIC 9(7)V99.

       WORKING-STORAGE SECTION.
       01  WS-EOF-FLAG             PIC X VALUE "N".
           88  WS-EOF              VALUE "Y".
       01  WS-COUNT-TOTAL          PIC 9(7) VALUE 0.
       01  WS-COUNT-DEPOSIT        PIC 9(7) VALUE 0.
       01  WS-COUNT-WITHDRAWAL     PIC 9(7) VALUE 0.
       01  WS-COUNT-INVALID        PIC 9(7) VALUE 0.
       01  WS-TOTAL-DEPOSIT        PIC 9(9)V99 VALUE 0.
       01  WS-TOTAL-WITHDRAWAL     PIC 9(9)V99 VALUE 0.
       01  WS-NET                  PIC S9(9)V99 VALUE 0.
       01  WS-DISP-DEPOSIT         PIC $$,$$$,$$9.99.
       01  WS-DISP-WITHDRAWAL      PIC $$,$$$,$$9.99.
       01  WS-DISP-NET             PIC -$$,$$$,$$9.99.

       PROCEDURE DIVISION.
       0000-MAIN.
           OPEN INPUT TRANS-FILE
           PERFORM UNTIL WS-EOF
               READ TRANS-FILE
                   AT END
                       SET WS-EOF TO TRUE
                   NOT AT END
                       PERFORM 1000-PROCESS-RECORD
               END-READ
           END-PERFORM
           CLOSE TRANS-FILE
           PERFORM 2000-PRINT-SUMMARY
           STOP RUN.

       1000-PROCESS-RECORD.
           ADD 1 TO WS-COUNT-TOTAL
           EVALUATE TR-TYPE
               WHEN "D"
                   ADD 1 TO WS-COUNT-DEPOSIT
                   ADD TR-AMOUNT TO WS-TOTAL-DEPOSIT
               WHEN "W"
                   ADD 1 TO WS-COUNT-WITHDRAWAL
                   ADD TR-AMOUNT TO WS-TOTAL-WITHDRAWAL
               WHEN OTHER
                   ADD 1 TO WS-COUNT-INVALID
           END-EVALUATE.

       2000-PRINT-SUMMARY.
           COMPUTE WS-NET = WS-TOTAL-DEPOSIT - WS-TOTAL-WITHDRAWAL
           MOVE WS-TOTAL-DEPOSIT TO WS-DISP-DEPOSIT
           MOVE WS-TOTAL-WITHDRAWAL TO WS-DISP-WITHDRAWAL
           MOVE WS-NET TO WS-DISP-NET
           DISPLAY "DAILY DEPOSIT SUMMARY"
           DISPLAY "---------------------"
           DISPLAY "Transactions read : " WS-COUNT-TOTAL
           DISPLAY "Deposits          : " WS-COUNT-DEPOSIT
               "  total " WS-DISP-DEPOSIT
           DISPLAY "Withdrawals       : " WS-COUNT-WITHDRAWAL
               "  total " WS-DISP-WITHDRAWAL
           DISPLAY "Invalid records   : " WS-COUNT-INVALID
           DISPLAY "Net movement      : " WS-DISP-NET.
