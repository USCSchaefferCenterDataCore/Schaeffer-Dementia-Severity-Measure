/* Adapted from 2b_ADAMS_Waves.sas (USCSchaefferCenterDataCore/Schaeffer-Dementia-Severity-Measure).
   Reproduces the ADAMS-to-HRS-wave date-matching logic unmodified: build an
   ADAMS interview date from year/month (mdy()), compare its distance to the
   HRS wave-5 and wave-6 interview end dates, and assign whichever wave is
   closer (with the same missing-value fallback rules as the source). The
   original merges HRS.rndHRS_p and adams.adamsa, both restricted-access HRS/
   ADAMS survey extracts under a DUA and not present in this repo -- here it
   is stood in with a small mock dataset (10 synthetic respondents, fake
   HHIDPN ids) carrying the wave-5/wave-6 interview-end dates and the ADAMS
   interview year/month the script actually reads. */

data HRS;
  input HHIDPN $ R5IWEND :mmddyy10. R6IWEND :mmddyy10.;
  format R5IWEND R6IWEND mmddyy10.;
  datalines;
90001010 03/15/2002 03/10/2004
90002020 06/20/2002 06/18/2004
90003030 . 09/05/2004
90004040 11/02/2002 .
90005050 01/25/2002 01/20/2004
90006060 04/14/2002 04/09/2004
90007070 07/30/2002 07/28/2004
90008080 . .
90009090 02/11/2002 02/09/2004
90010100 10/05/2002 10/03/2004
;
run;

data ADAMSa;
  input HHIDPN $ AYEAR AMONTH;
  datalines;
90001010 2002 4
90002020 2002 7
90003030 2004 9
90004040 2002 11
90005050 2002 2
90006060 2002 5
90007070 2002 8
90008080 9997 .
90009090 2004 3
90010100 2002 10
;
run;

*merging;
proc sort data=HRS;
by HHIDPN;
run;

proc sort data=ADAMSa;
by HHIDPN;
run;

data ADAMS_HRS;
  merge HRS (in=a) ADAMSa (in=b);
  by HHIDPN;

  HRS=a;
  ADAMSa=b;
run;

data ADAMS_HRS;
  set ADAMS_HRS;
  where HRS=1 and ADAMSa=1;
run;

*creating adamsdt;
data ADAMS_HRS_a;
  set ADAMS_HRS;

  if ayear ne 9997 then adamsdt=mdy(amonth, 15, ayear);
  format adamsdt mmddyy10.;
  format R5IWEND mmddyy10.;
  format R6IWEND mmddyy10.;
run;

data ADAMS_HRS_b;
  set ADAMS_HRS_a;
  if adamsdt=. then delete;
run;

data ADAMS_HRS_b;
  set ADAMS_HRS_b;
  date15=abs(adamsdt-R5IWEND);
  date16=abs(adamsdt-R6IWEND);
run;

data ADAMS_HRS_c;
  set ADAMS_HRS_b;

  date1=.;
  if (date15<date16 or date15=date16) and date15 ne . then date1=date15;
  if date16<date15 and date16 ne . then date1=date16;
run;

*filling the missings;
data ADAMS_HRS_d;
  set ADAMS_HRS_c;

  if date1 = . then do;
  if date16=. and date15 ne . then date1=date15;
  if date15=. and date16 ne . then date1=date16;
  end;
run;

*creating ADAMS wave variable;
data ADAMS_HRS_e;
  set ADAMS_HRS_d;

  adamswave=.;
  if date1=date15 and date15 ne . then adamswave=5;
  if date1=date16 and date16 ne . then adamswave=6;
run;

proc freq data=ADAMS_HRS_e;
  tables adamswave/missing;
run;

proc print data=ADAMS_HRS_e noobs;
  var HHIDPN R5IWEND R6IWEND adamsdt adamswave;
run;
