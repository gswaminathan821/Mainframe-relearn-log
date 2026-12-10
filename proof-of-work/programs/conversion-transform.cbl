      *****************************************************************
      * CONVERSION-TRANSFORM                                          *
      *                                                               *
      * This is the pattern from my data conversion work at TCS.      *
      * Conversion work meant taking the source bank's records and    *
      * transforming them into the target bank's record type,         *
      * format, and rules, so the accounts could live on the target   *
      * system.                                                       *
      *                                                               *
      * Source layout (the acquired bank's format, 40 characters):    *
      *   positions  1-8   account number, numeric                    *
      *   positions  9-28  customer name, mixed case                  *
      *   positions 29-38  balance in cents, 10 digits                *
      *   position  39     status: A = active, C = closed             *
      *   position  40     account type: S = savings, K = checking    *
      *                                                               *
      * Target layout (the receiving bank's format, 60 characters):   *
      *   positions  1-10  account ID with prefix, e.g. BB00012345    *
      *   positions 11-40  customer name, upper case, padded          *
      *   positions 41-51  balance, 9 digits with implied decimal     *
      *   positions 52-53  status code: 01 = active, 09 = closed     *
      *   positions 54-57  product code: SV01 = savings, CK01 =       *
      *                    checking                                   *
      *   positions 58-60  spaces                                     *
      *                                                               *
      * After the load, reconciliation proves the conversion: the     *
      * record count and the balance total must match before and      *
      * after. Prove it balances, don't assume it.                    *
      *****************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONVERSION-TRANSFORM.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SOURCE-FILE ASSIGN TO "source-accounts.txt"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT TARGET-FILE ASSIGN TO "target-accounts.txt"
               ORGANIZATION IS LINE SEQUENTIAL.

       DATA DIVISION.
       FILE SECTION.
       FD  SOURCE-FILE.
       01  SOURCE-REC.
           05  SRC-ACCOUNT-NO      PIC 9(8).
           05  SRC-ACCOUNT-NO-X    REDEFINES SRC-ACCOUNT-NO
                                   PIC X(8).
           05  SRC-NAME            PIC X(20).
           05  SRC-BALANCE-CENTS   PIC 9(10).
           05  SRC-STATUS          PIC X.
           05  SRC-TYPE            PIC X.

       FD  TARGET-FILE.
       01  TARGET-REC.
           05  TGT-ACCOUNT-ID      PIC X(10).
           05  TGT-NAME            PIC X(30).
           05  TGT-BALANCE         PIC 9(9)V99.
           05  TGT-STATUS-CODE     PIC 9(2).
           05  TGT-PRODUCT-CODE    PIC X(4).
           05  FILLER              PIC X(3).

       WORKING-STORAGE SECTION.
       01  WS-EOF-FLAG             PIC X VALUE "N".
           88  WS-EOF              VALUE "Y".
       01  WS-COUNT-IN             PIC 9(7) VALUE 0.
       01  WS-COUNT-OUT            PIC 9(7) VALUE 0.
       01  WS-COUNT-REJECT         PIC 9(7) VALUE 0.
       01  WS-TOTAL-IN             PIC 9(11)V99 VALUE 0.
       01  WS-TOTAL-OUT            PIC 9(11)V99 VALUE 0.
       01  WS-BALANCE-DOLLARS      PIC 9(9)V99 VALUE 0.

       PROCEDURE DIVISION.
       0000-MAIN.
           OPEN INPUT SOURCE-FILE
           OPEN OUTPUT TARGET-FILE
           PERFORM UNTIL WS-EOF
               READ SOURCE-FILE
                   AT END
                       SET WS-EOF TO TRUE
                   NOT AT END
                       PERFORM 1000-CONVERT-RECORD
               END-READ
           END-PERFORM
           CLOSE SOURCE-FILE TARGET-FILE
           PERFORM 2000-RECONCILE
           STOP RUN.

       1000-CONVERT-RECORD.
           ADD 1 TO WS-COUNT-IN
           COMPUTE WS-BALANCE-DOLLARS = SRC-BALANCE-CENTS / 100
           ADD WS-BALANCE-DOLLARS TO WS-TOTAL-IN
      *    MAP EACH SOURCE FIELD INTO THE TARGET FORMAT AND RULES.
           MOVE SPACES TO TARGET-REC
           STRING "BB" SRC-ACCOUNT-NO-X
               DELIMITED BY SIZE
               INTO TGT-ACCOUNT-ID
           END-STRING
           MOVE FUNCTION UPPER-CASE(SRC-NAME) TO TGT-NAME
           MOVE WS-BALANCE-DOLLARS TO TGT-BALANCE
           EVALUATE SRC-STATUS
               WHEN "A"
                   MOVE 01 TO TGT-STATUS-CODE
               WHEN "C"
                   MOVE 09 TO TGT-STATUS-CODE
               WHEN OTHER
                   ADD 1 TO WS-COUNT-REJECT
                   DISPLAY "REJECTED, BAD STATUS: " SRC-ACCOUNT-NO
                   EXIT PARAGRAPH
           END-EVALUATE
           EVALUATE SRC-TYPE
               WHEN "S"
                   MOVE "SV01" TO TGT-PRODUCT-CODE
               WHEN "K"
                   MOVE "CK01" TO TGT-PRODUCT-CODE
               WHEN OTHER
                   ADD 1 TO WS-COUNT-REJECT
                   DISPLAY "REJECTED, BAD TYPE: " SRC-ACCOUNT-NO
                   EXIT PARAGRAPH
           END-EVALUATE
           WRITE TARGET-REC
           ADD 1 TO WS-COUNT-OUT
           ADD TGT-BALANCE TO WS-TOTAL-OUT.

       2000-RECONCILE.
           DISPLAY "CONVERSION RECONCILIATION"
           DISPLAY "-------------------------"
           DISPLAY "Records read     : " WS-COUNT-IN
           DISPLAY "Records written  : " WS-COUNT-OUT
           DISPLAY "Records rejected : " WS-COUNT-REJECT
           DISPLAY "Balance total in : " WS-TOTAL-IN
           DISPLAY "Balance total out: " WS-TOTAL-OUT
           IF WS-TOTAL-IN = WS-TOTAL-OUT
               DISPLAY "TOTALS BALANCE - CONVERSION PROVED"
           ELSE
               DISPLAY "TOTALS DO NOT BALANCE - INVESTIGATE"
           END-IF.
