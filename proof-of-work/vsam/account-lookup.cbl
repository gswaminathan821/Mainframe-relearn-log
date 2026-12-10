      *****************************************************************
      * ACCOUNT-LOOKUP                                                *
      * COBOL + VSAM KSDS: read one account directly by its key.      *
      * File status is checked after every I/O: 00 = found,           *
      * 23 = record not found. Never assume the read worked.          *
      *****************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCOUNT-LOOKUP.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ACCOUNT-FILE ASSIGN TO ACCTKSDS
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS AC-ACCOUNT-ID
               FILE STATUS IS WS-FILE-STATUS.

       DATA DIVISION.
       FILE SECTION.
       FD  ACCOUNT-FILE.
       01  ACCOUNT-REC.
           05  AC-ACCOUNT-ID       PIC X(10).
           05  AC-CUST-NAME        PIC X(40).
           05  AC-BALANCE          PIC S9(9)V99 COMP-3.
           05  FILLER              PIC X(25).

       WORKING-STORAGE SECTION.
       01  WS-FILE-STATUS          PIC XX.
       01  WS-SEARCH-ID            PIC X(10) VALUE "ACC0001001".
       01  WS-DISP-BALANCE         PIC -$$,$$$,$$9.99.

       PROCEDURE DIVISION.
       0000-MAIN.
           OPEN INPUT ACCOUNT-FILE
           IF WS-FILE-STATUS NOT = "00"
               DISPLAY "OPEN FAILED, STATUS = " WS-FILE-STATUS
               STOP RUN
           END-IF
           MOVE WS-SEARCH-ID TO AC-ACCOUNT-ID
           READ ACCOUNT-FILE
               KEY IS AC-ACCOUNT-ID
           END-READ
           EVALUATE WS-FILE-STATUS
               WHEN "00"
                   MOVE AC-BALANCE TO WS-DISP-BALANCE
                   DISPLAY "ACCOUNT : " AC-ACCOUNT-ID
                   DISPLAY "NAME    : " AC-CUST-NAME
                   DISPLAY "BALANCE : " WS-DISP-BALANCE
               WHEN "23"
                   DISPLAY "ACCOUNT NOT FOUND: " WS-SEARCH-ID
               WHEN OTHER
                   DISPLAY "READ FAILED, STATUS = " WS-FILE-STATUS
           END-EVALUATE
           CLOSE ACCOUNT-FILE
           STOP RUN.
