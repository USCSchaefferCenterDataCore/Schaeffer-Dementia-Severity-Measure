/* Adapted from 2a_Cleaning_ADAMS.sas (USCSchaefferCenterDataCore/Schaeffer-Dementia-Severity-Measure).
   Reproduces the ADAMS-wave-A recoding logic unmodified: the 5/8/97-coded survey
   sentinel values are remapped to 0/missing, then ADL_ADAMS, IADL_ADAMS and
   TICS_ADAMS are derived exactly as in the source script. The original reads
   adams.ADAMSA from a restricted-access DUA data library
   (/schaeffer-a/sch-data-library/dua-data/HRS/Sensitive/Adams/Sas), which is not
   and cannot be present in this repo -- here it is stood in with a small mock
   dataset (12 synthetic respondents, fake HHIDPN ids) shaped like the columns
   the script actually reads (AGQ30A-E/G-K activity items, ANIMMCR1/ANDELCOR/
   ANSER7T/ANBWC201/ANBWC202 cognitive items, proxy flag). */

data ADAMSA_1;
  input HHIDPN $ ADCDRSTG AGQ30A AGQ30B AGQ30C AGQ30D AGQ30E
        AGQ30G AGQ30H AGQ30I AGQ30J AGQ30K
        ANIMMCR1 ANDELCOR ANSER7T ANBWC201 ANBWC202 proxy;
  datalines;
81001010 0   1 1 1 1 1  1 1 1 1 1   6 5 4 1 1  0
81002020 0.5 5 5 1 1 1  1 5 1 1 1   4 3 2 1 0  0
81003030 1   1 8 1 5 1  8 1 5 1 1   97 6 97 1 1  1
81004040 2   1 1 1 1 5  1 1 1 8 1   3 2 1 0 1  0
81005050 3   5 5 5 5 5  5 5 5 5 5   0 0 0 0 0  1
81006060 4   1 1 1 1 1  1 1 1 1 1   5 4 3 1 1  0
81007070 0   1 1 5 1 1  1 1 1 1 5   6 5 5 1 1  0
81008080 .   1 1 1 1 1  1 1 1 1 1   6 5 5 1 1  0
81009090 0.5 1 5 1 1 8  1 1 1 1 1   2 1 0 0 0  1
81010100 1   1 1 1 5 1  8 1 1 1 1   3 3 2 1 0  0
81011110 2   5 1 1 1 1  1 8 1 1 1   4 3 3 1 1  0
81012120 0   1 1 1 1 1  1 1 1 1 1   6 6 6 1 1  0
;
run;

data ADAMSA_1;
  set ADAMSA_1;
  if ADCDRSTG=. then delete;
run;

data ADAMSA_2;
  set ADAMSA_1;

  if ANBWC201 IN (6,97, 99) then ANBWC201=.;
  if ANBWC202 IN (97, 99) then ANBWC202=.;

/*ADLA*/
  if AGQ30A =5 then AGQ30A=0;
  if AGQ30B =5 then AGQ30B=0;
  if AGQ30C =5 then AGQ30C=0;
  if AGQ30D =5 then AGQ30D=0;
  if AGQ30E =5 then AGQ30E=0;

  if AGQ30A =8 then AGQ30A=.;
  if AGQ30B =8 then AGQ30B=.;
  if AGQ30C =8 then AGQ30C=.;
  if AGQ30D =8 then AGQ30D=.;
  if AGQ30E =8 then AGQ30E=.;

/*IADL*/
  if AGQ30K =5 then AGQ30K=0;
  if AGQ30G =5 then AGQ30G=0;
  if AGQ30H =5 then AGQ30H=0;
  if AGQ30I =5 then AGQ30I=0;
  if AGQ30J =5 then AGQ30J=0;

  if AGQ30K in (7, 8) then AGQ30K=.;
  if AGQ30G in (7, 8) then AGQ30G=.;
  if AGQ30H in (7, 8) then AGQ30H=.;
  if AGQ30I in (7, 8) then AGQ30I=.;
  if AGQ30J in (7, 8) then AGQ30J=.;

  if ANIMMCR1 = 97 then ANIMMCR1=.;
  if ANDELCOR = 97 then ANDELCOR=.;

  IF ANSER7T=97 THEN ANSER7T=.;

run;

data ADAMSA_2;
  set ADAMSA_2;

  ADL_ADAMS = sum (of AGQ30A AGQ30B AGQ30C AGQ30D AGQ30E);
  IADL_ADAMS = sum (of AGQ30I AGQ30J AGQ30K AGQ30H AGQ30G);
  TICS_ADAMS = sum (of ANIMMCR1 ANDELCOR ANSER7T ANBWC201 ANBWC202);

  *rename proxy to not mix up with proxy from HRS;
  proxy_adams=proxy;

run;

proc means data=ADAMSA_2 n nmiss mean min max;
  var ADL_ADAMS IADL_ADAMS TICS_ADAMS;
run;

proc print data=ADAMSA_2 noobs;
  var HHIDPN ADCDRSTG ADL_ADAMS IADL_ADAMS TICS_ADAMS proxy_adams;
run;
