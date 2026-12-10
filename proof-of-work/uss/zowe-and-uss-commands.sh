#!/bin/sh
# Modern tooling refresh: USS + Zowe CLI.
#
# The same mainframe work, driven from a modern terminal instead
# of only TSO/ISPF screens. These are the commands I practise
# with in my IBM Z Xplore refresh - list data sets, submit a
# job, read its output, and work with files in USS.

# --- Zowe CLI: data sets and jobs ---------------------------------
# List my data sets
zowe zos-files list data-set "GAYATHRI.*"

# Submit the deposit summary job from a data set
zowe zos-jobs submit data-set "GAYATHRI.JCL(RUNDEPSM)"

# List recent jobs and check how they ended
zowe zos-jobs list jobs --owner GAYATHRI

# Read the spool output of a finished job (use its job id)
# zowe zos-jobs view spool-file-by-id JOB01234 102

# --- USS: the UNIX side of z/OS -----------------------------------
# Where am I, and what is in my home directory
pwd
ls -la

# Look at a file, count its lines, search inside it
cat transactions.txt
wc -l transactions.txt
grep -c "^ACC" transactions.txt

# Copy a USS file into a data set for a batch job
cp transactions.txt "//'GAYATHRI.DEPOSIT.TRANS'"
