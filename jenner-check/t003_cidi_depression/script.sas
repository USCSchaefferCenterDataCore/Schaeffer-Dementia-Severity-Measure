/* Adapted from 2c_Final_Cleaning_ADAMS.sas (USCSchaefferCenterDataCore/Schaeffer-Dementia-Severity-Measure).
   Reproduces the CIDI-SF depression-screening score derivation unmodified --
   the stem-question gating (ABC1-ABC3 depressed-mood branch, ABC14-ABC16
   anhedonia branch), the 21-item symps array, the ciditot/cidi3pl/cidi5pl
   cut points, and the NPI-based any_depression flag all match the source
   script line for line. The original runs against n.HRS_ADAMSA_all, a merge
   of restricted-access HRS and ADAMS survey extracts that is not present in
   this repo -- here it is stood in with a small mock dataset (10 synthetic
   respondents, fake HHIDPN ids) carrying just the ABC1-ABC24 CIDI item
   responses and ABNPD16/ABNPD17 neuropsychiatric-inventory items the script
   actually consumes. */

data n_HRS_ADAMSA_all_fill;
  input HHIDPN $ ABC1 ABC2 ABC3 ABC4 ABC5 ABC6 ABC7 ABC9 ABC10 ABC11 ABC12
        ABC14 ABC15 ABC16 ABC17 ABC18 ABC19 ABC21 ABC22 ABC23 ABC24
        ABNPD16 ABNPD17;
  datalines;
81001010 1 1 1 1 1 0 0 1 1 0 0   2 2 2 2 2 2 2 2 2 2   1 1
81002020 2 2 2 2 2 2 2 2 2 2 2   1 1 1 1 0 0 1 1 1 1   2 2
81003030 1 2 2 0 0 0 0 0 0 0 0   1 1 1 0 0 0 0 0 0 0   1 0
81004040 97 2 2 . . . . . . . . 97 2 2 . . . . . . .   1 1
81005050 1 1 1 1 1 1 0 1 1 1 1   1 1 1 1 1 1 1 1 1 1   4 3
81006060 2 2 2 2 2 2 2 2 2 2 2   2 2 2 2 2 2 2 2 2 2   0 0
81007070 1 1 2 1 0 0 0 1 0 0 0   2 2 2 2 2 2 2 2 2 2   1 1
81008080 1 1 1 0 1 0 1 0 1 0 0   1 1 2 1 0 0 1 0 1 0   5 4
81009090 2 2 2 2 2 2 2 2 2 2 2   1 2 2 1 1 0 0 1 0 1   1 1
81010100 1 2 1 1 1 0 0 1 1 1 0   2 2 2 2 2 2 2 2 2 2   2 1
;
run;

data n_HRS_ADAMSA_all_fill;
  set n_HRS_ADAMSA_all_fill;

    if (ABC1>5 or ABC1=97) and (ABC14>5 or ABC14=97) then
      cidimiss=1;
    else
      cidimiss=0;

    if cidimiss=1 then cidimeds=. ;
    else if ABC1=2 or ABC14=2 then cidimeds=1;
    else cidimeds=0;

    *Begin CIDI;
    array symps (21) dsymp1-dsymp7 asymp1-asymp7 symp1-symp7;

    do i=1 to 21;
      if cidimiss=0 then
        symps(i)=0;
    end;

    if ABC1=1 and (ABC2=1 or ABC2=2) and (ABC3=1 or ABC3=2) then
      do;
        sfd=1;

        *Lost interest in things (anhedonia);
        if ABC4=1 then
          dsymp1=1;

        *Felt tired;
        if ABC5=1 then
          dsymp2=1;

        *Change in appetite (increase or decrease);
        if (ABC6=1 or ABC7=1) then
          dsymp3=1;

        *Trouble sleeping for nearly every night or every night;
        if (ABC9=1 or ABC9=2) then
          dsymp4=1;

        *Trouble concentrating;
        if ABC10=1 then
          dsymp5=1;

        *Feeling down on self;
        if ABC11=1 then
          dsymp6=1;

        *Thoughts of death;
        if ABC12=1 then
          dsymp7=1;
      end;

    if sfd=0 and ABC14=1 and (ABC15=1 or ABC15=2) and (ABC16=1 or ABC16=2) then
      do;

        *Felt tired;
        if ABC17=1 then
          asymp2=1;

        *Change in appetite (increase or decrease);
        if (ABC18=1 or ABC19=1) then
          asymp3=1;

        *Trouble sleeping for nearly every night or every night;
        if (ABC21=1 or ABC21=2) then
          asymp4=1;

        *Trouble concentrating;
        if ABC22=1 then
          asymp5=1;

        *Feeling down on self;
        if ABC23=1 then
          asymp6=1;

        *Thoughts of death;
        if ABC24=1 then
          asymp7=1;
      end;

    *Create variable indicating symptom regardless of stem question (i.e. SYMP1= DSYMP1+ASYMP1, etc.);
    do i=1 to 7;
      symps(i+14)=symps(i)+symps(i+7);
    end;

    *Create the total CIDI score by summing symptoms 1 through 7;
    ciditot=sum (of symp1-symp7);

    *Create two dichotomous variables for suggested cut points of A3 or more symptoms@ (cidi3pl) and A5
      or more symptoms@ (cidi5pl);
    cidi3pl=.;
    if ciditot>2 then cidi3pl=1;
    if ciditot in (0,1,2) then cidi3pl=0;

    cidi5pl=.;
    if ciditot>4 then cidi5pl=1;
    if ciditot in (0,1,2,3,4) then cidi5pl=0;

    *creating a variable for combination of cidi-sf and those who take meds for depression;
    if cidi5pl=0 then ciditot_cat=0;
    if cidi5pl=1 or cidimeds=1 then ciditot_cat=1;

    *NPI;
    if ABNPD16 > 4 then ABNPD16=.;
    if ABNPD17 > 3 then ABNPD17=.;

    NPI=ABNPD16*ABNPD17;

    NPI_bin=.;
    if 0 =< NPI <4 then NPI_bin=0;
    if NPI ge 4 then NPI_bin=1;

    any_depression=max(NPI_bin,ciditot_cat);

    *missing categories;
    if ciditot_cat=. then ciditot_cat=2;
    if any_depression=. then any_depression=2;

run;

proc freq data=n_HRS_ADAMSA_all_fill;
  tables ciditot_cat any_depression cidi5pl / missing;
run;

proc print data=n_HRS_ADAMSA_all_fill noobs;
  var HHIDPN ciditot cidi5pl ciditot_cat NPI NPI_bin any_depression;
run;
