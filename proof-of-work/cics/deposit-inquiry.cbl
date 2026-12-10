      *****************************************************************
      * DEPOSIT-INQUIRY                                               *
      * CICS pseudo-conversational program.                           *
      *                                                               *
      * Pseudo-conversational means the program does not wait while   *
      * the user types. It sends the screen, ends with RETURN         *
      * TRANSID, and CICS starts it again when the user presses       *
      * Enter. State between the two runs travels in the COMMAREA.    *
      * No task sits idle holding resources - that is the point.      *
      *****************************************************************
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DEPOSIT-INQUIRY.

       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-COMMAREA.
           05  CA-ACCOUNT-ID       PIC X(10).
           05  CA-STEP             PIC 9 VALUE 0.
       01  WS-MESSAGE              PIC X(60).

       LINKAGE SECTION.
       01  DFHCOMMAREA             PIC X(11).

       PROCEDURE DIVISION.
       0000-MAIN.
           IF EIBCALEN = 0
      *        FIRST TIME IN: SHOW THE EMPTY SCREEN AND END.
               MOVE 1 TO CA-STEP
               EXEC CICS SEND MAP("DEPIMAP") MAPSET("DEPIMAP")
                   ERASE
               END-EXEC
               EXEC CICS RETURN TRANSID("DEPI")
                   COMMAREA(WS-COMMAREA)
               END-EXEC
           ELSE
      *        USER PRESSED ENTER: READ THE SCREEN BACK.
               MOVE DFHCOMMAREA TO WS-COMMAREA
               EXEC CICS RECEIVE MAP("DEPIMAP") MAPSET("DEPIMAP")
               END-EXEC
               PERFORM 1000-LOOKUP-ACCOUNT
               EXEC CICS SEND MAP("DEPIMAP") MAPSET("DEPIMAP")
               END-EXEC
               EXEC CICS RETURN TRANSID("DEPI")
                   COMMAREA(WS-COMMAREA)
               END-EXEC
           END-IF
           EXEC CICS RETURN END-EXEC.

       1000-LOOKUP-ACCOUNT.
      *    IN THE REAL PROGRAM THIS READS THE ACCOUNT FROM DB2 OR
      *    VSAM BY KEY AND FILLS THE MAP FIELDS WITH THE BALANCE.
           MOVE "ACCOUNT FOUND - BALANCE DISPLAYED" TO WS-MESSAGE.
