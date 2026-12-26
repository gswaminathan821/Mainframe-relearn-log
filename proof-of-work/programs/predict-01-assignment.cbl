       IDENTIFICATION DIVISION.
       PROGRAM-ID. BRKSUM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TRANS-FILE ASSIGN TO TRANSIN
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  TRANS-FILE.
       01  TRANS-REC.
           05 TR-BRANCH      PIC X(4).
           05 TR-AMOUNT      PIC 9(5)V99.
       WORKING-STORAGE SECTION.
       01  WS-EOF-FLAG       PIC X VALUE 'N'.
           88 END-OF-FILE    VALUE 'Y'.
       01  WS-FIRST-FLAG     PIC X VALUE 'Y'.
       01  WS-SAVE-BRANCH    PIC X(4) VALUE SPACES.
       01  WS-BRANCH-TOTAL   PIC 9(7)V99 VALUE 0.
       01  WS-BRANCH-DISPLAY PIC 9(7).99.
       01  WS-GRAND-TOTAL    PIC 9(7)V99 VALUE 0.
       01  WS-GRAND-DISPLAY  PIC 9(7).99.
       01  WS-BRANCH-COUNT   PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.      
       1000-MAIN.
           OPEN INPUT TRANS-FILE
           PERFORM UNTIL END-OF-FILE
               READ TRANS-FILE
                   AT END SET END-OF-FILE TO TRUE
                   NOT AT END PERFORM 2000-PROCESS
               END-READ
           END-PERFORM
           IF WS-SAVE-BRANCH NOT = SPACES
               PERFORM 3000-PRINT-BREAK
               MOVE WS-GRAND-TOTAL TO WS-GRAND-DISPLAY
               DISPLAY 'TOTAL : ' WS-GRAND-DISPLAY
           END-IF
           CLOSE TRANS-FILE
           STOP RUN.
       2000-PROCESS.
           IF WS-FIRST-FLAG = 'Y'
               MOVE TR-BRANCH TO WS-SAVE-BRANCH
               MOVE 'N' TO WS-FIRST-FLAG
           END-IF
      * Control break: print totals when the branch changes.           
           IF TR-BRANCH NOT = WS-SAVE-BRANCH
               PERFORM 3000-PRINT-BREAK
               MOVE TR-BRANCH TO WS-SAVE-BRANCH
               MOVE 0 TO WS-BRANCH-COUNT
               MOVE 0 TO WS-BRANCH-TOTAL
           END-IF
           ADD 1 TO WS-BRANCH-COUNT
           ADD TR-AMOUNT TO WS-BRANCH-TOTAL
           ADD TR-AMOUNT TO WS-GRAND-TOTAL.
       3000-PRINT-BREAK.
           MOVE WS-BRANCH-TOTAL TO WS-BRANCH-DISPLAY
           DISPLAY WS-SAVE-BRANCH ' ' WS-BRANCH-COUNT
               ', Total ' WS-BRANCH-DISPLAY.

      * Example trace, hand-traced 2026-12-24:
      * Input: EAST 40.00, EAST 60.00, WEST 30.00
      * EAST 40.00 - first record, save EAST, count 1,
      *     branch total 40.00, grand total 40.00.
      * EAST 60.00 - same branch, count 2,
      *     branch total 100.00, grand total 100.00.
      * WEST 30.00 - branch changes, so EAST prints first
      *     (count 2, total 100.00), count and branch total
      *     reset, save WEST, count 1, branch total 30.00,
      *     grand total 130.00.
      * End of file - final break prints WEST
      *     (count 1, total 30.00), then TOTAL : 130.00.
      * Empty file - WS-SAVE-BRANCH is still SPACES, so
      *     the final break and grand total do not print.
