//DEFKSDS  JOB (ACCT),'G SWAMINATHAN',CLASS=A,MSGCLASS=X,
//             NOTIFY=&SYSUID
//* ---------------------------------------------------------------
//* DEFINE A VSAM KSDS FOR ACCOUNT MASTER DATA.                    *
//* KEY = ACCOUNT ID, 10 BYTES AT THE START OF EVERY RECORD,       *
//* SO PROGRAMS CAN READ ONE ACCOUNT DIRECTLY BY ITS KEY.          *
//* ---------------------------------------------------------------
//STEP1    EXEC PGM=IDCAMS
//SYSPRINT DD  SYSOUT=*
//SYSIN    DD  *
  DEFINE CLUSTER -
    (NAME(GAYATHRI.ACCOUNT.KSDS) -
     INDEXED -
     KEYS(10 0) -
     RECORDSIZE(80 80) -
     CYLINDERS(1 1) -
     SHAREOPTIONS(2 3) -
     FREESPACE(10 10))
  IF LASTCC = 0 THEN -
    LISTCAT ENTRIES(GAYATHRI.ACCOUNT.KSDS) ALL
/*
