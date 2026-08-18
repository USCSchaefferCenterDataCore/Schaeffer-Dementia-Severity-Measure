/* Adapted from 3_HRS_Wave6.sas (USCSchaefferCenterDataCore/Schaeffer-Dementia-Severity-Measure).
   Reproduces the HRS-wave-6-to-ADAMS-variable-naming recode unmodified: the
   Race_Ethnicity / Education / ADLA_cat / IADLZA_cat / CESD_3 derivations, the
   age-70 restriction, and the final rename block (AGEY_E -> AAGE, etc.) all
   match the source script. The original reads n.HRS_Final_with_Demog, itself
   built upstream from restricted-access RAND-HRS survey data
   (/schaeffer-a/sch-data-library/public-data/HRS/Unrestricted/RAND-HRS is the
   public-use HRS extract, but the merged final analysis file is a project
   output and not shipped in this repo) -- here it is stood in with a small
   mock dataset (12 synthetic respondents, fake HHIDPN ids) shaped like the
   columns the script reads (wave_numeric, AGEY_E, RARACEM/RAHISPAN,
   RAEDUC, ADLA/IADLZA, CESD, cogstate, proxy). */

data n_HRS_Final_with_Demog;
  input HHIDPN $ wave_numeric AGEY_E RARACEM RAHISPAN RAEDUC ADLA IADLZA CESD cogstate proxy;
  datalines;
90001010 6 72 1 0 1 0 0 1 3 0
90002020 6 68 2 0 3 1 0 4 2 1
90003030 6 81 1 0 5 3 2 7 1 0
90004040 6 75 3 0 2 0 1 2 3 0
90005050 6 90 1 1 4 5 5 8 1 1
90006060 6 66 2 0 1 2 0 3 2 0
90007070 6 77 1 0 5 0 0 0 3 0
90008080 6 73 1 0 2 1 1 5 2 1
90009090 6 84 2 1 3 4 3 6 1 0
90010100 6 79 1 0 4 0 0 1 3 0
90011110 6 71 3 0 1 2 2 4 2 1
90012120 6 69 1 0 5 0 0 2 3 0
;
run;

*HRS wave 6 only;
data n_HRS6_final;
  set n_HRS_Final_with_Demog;
  where wave_numeric=6;
run;

*recoding for HRS wave 6 to match adams variables ;
data n_HRS6_final;
  set n_HRS6_final;

  AgeSQRD=AGEY_E*AGEY_E;

  Race_Ethnicity=.;
    if RARACEM=1 and RAHISPAN=0 then Race_Ethnicity=1;
    else if RARACEM=2 and RAHISPAN=0 then Race_Ethnicity=2;
    else if RAHISPAN=1 then Race_Ethnicity=3;
    else if RARACEM=3 and RAHISPAN=0 then Race_Ethnicity=4;
    else delete;/*missing*/

  Education=.;
    if RAEDUC=1 then Education=1;
    else if RAEDUC in (2,3,4) then Education=2;
    else if RAEDUC=5 then Education=3;
    else delete;/*missing*/

  ADLA_cat=.;
    if ADLA =0 then ADLA_cat=0;
    else if ADLA in (1:2) then ADLA_cat=1;
    else if ADLA in (3:5) then ADLA_cat=2;
    else delete; /*missing*/

  IADLZA_cat=.;
    if IADLZA=0 then IADLZA_cat=0;
    else if IADLZA in (1:2) then IADLZA_cat=1;
    else if IADLZA in (3:5) then IADLZA_cat=2;
    else delete; /*missing*/

    if cogstate=. then delete;

  *cut off of 3 for CESD, to match cidi5pl(cut-off of 5 symptoms and more that indicates depression) in ADAMS;
  CESD_3=.;
    if CESD in (0:2) then CESD_3=0;
    else if CESD in (3:8) then CESD_3=1;
    else CESD_3=2;
run;

****final dataset for HRS wave 6, keeping only age 70 and higher to match ADAMS age restriction;
data n_HRS6_final_age70;
  set n_HRS6_final;
  if AGEY_E lt 70 then delete;
run;

*Removing formats to not get warnings for regression models;
data n_HRS6_70yr_NoFmt;
  set n_HRS6_final_age70 ;

  *HRS variables to ADAMS-A variables;
  rename Agey_e= AAGE;
  rename AgeSQRD =age_sqrd;
  rename CESD_3=CIDI_CESD;
  rename ADLA_cat=ADL_cat;
  rename IADLZA_cat=IADL_cat;
  rename race_ethnicity=racethn;
  rename proxy=proxy_adams;
  rename education=edyrs_new;

  format _all_;
  informat _all_;
run;

proc contents data=n_HRS6_70yr_NoFmt varnum;
run;

proc print data=n_HRS6_70yr_NoFmt noobs;
  var HHIDPN AAGE age_sqrd racethn edyrs_new ADL_cat IADL_cat CIDI_CESD;
run;
