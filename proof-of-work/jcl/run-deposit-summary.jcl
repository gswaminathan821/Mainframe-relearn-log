//RUNDEPSM JOB (ACCT),'G SWAMINATHAN',CLASS=A,MSGCLASS=X,
//             NOTIFY=&SYSUID
//* ---------------------------------------------------------------
//* RUN THE DEPOSIT DAILY SUMMARY PROGRAM                          *
//* STEP1 RUNS THE COBOL PROGRAM AGAINST THE DAY'S TRANSACTION     *
//* FILE. THE RETURN CODE TELLS THE SCHEDULER (CA ESP) WHETHER     *
//* THE NEXT JOB IN THE CHAIN MAY RUN.                             *
//* ---------------------------------------------------------------
//* DEPSUM IS THE 8-CHARACTER LOAD MODULE NAME FOR THE
//* DEPOSIT-DAILY-SUMMARY COBOL PROGRAM.
//STEP1    EXEC PGM=DEPSUM
//STEPLIB  DD  DSN=GAYATHRI.LOADLIB,DISP=SHR
//TRANSIN  DD  DSN=GAYATHRI.DEPOSIT.TRANS(+0),DISP=SHR
//SYSOUT   DD  SYSOUT=*
//SYSPRINT DD  SYSOUT=*
//SYSUDUMP DD  SYSOUT=*
//* ---------------------------------------------------------------
//* BACK UP THE INPUT AS A NEW GDG GENERATION, ONLY IF STEP1       *
//* ENDED CLEANLY (RC 0).                                          *
//* ---------------------------------------------------------------
//STEP2    EXEC PGM=IEBGENER,COND=(0,NE,STEP1)
//SYSPRINT DD  SYSOUT=*
//SYSUT1   DD  DSN=GAYATHRI.DEPOSIT.TRANS(+0),DISP=SHR
//SYSUT2   DD  DSN=GAYATHRI.DEPOSIT.TRANS(+1),
//             DISP=(NEW,CATLG,DELETE),
//             SPACE=(CYL,(1,1),RLSE),
//             DCB=(RECFM=FB,LRECL=80,BLKSIZE=0)
//SYSIN    DD  DUMMY
