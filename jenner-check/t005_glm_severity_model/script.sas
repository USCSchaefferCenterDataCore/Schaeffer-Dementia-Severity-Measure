/* Adapted from 4_Models.sas (USCSchaefferCenterDataCore/Schaeffer-Dementia-Severity-Measure).
   Reproduces the repo's primary OLS severity model unmodified -- the same
   CLASS list (GENDER, racethn, EDYRS_new, ADL_cat, IADL_cat, CIDI_CESD,
   proxy_adams, cogstate) and the same MODEL statement predicting the
   3-category CDR severity variable (ADCDRSTG_n3) from age, age-squared,
   demographics and the ADL/IADL/depression/proxy covariates built by the
   repo's earlier cleaning scripts, then PROC PLM restore/score to generate
   predicted severity exactly as the source does. The original trains and
   scores against n.HRS_ADAMSA_final_version and n.HRS6_70yr_NoFmt, both
   built from restricted-access CMS/HRS/ADAMS survey extracts under a DUA
   and never present in this repo -- here it is stood in with a small mock
   analysis dataset (30 synthetic respondents, fake HHIDPN ids) carrying the
   exact covariate set the MODEL statement reads. */

data n_HRS_ADAMSA_final_version;
  input HHIDPN $ ADCDRSTG_n3 AAGE GENDER EDYRS_new racethn proxy_adams cogstate ADL_cat IADL_cat CIDI_CESD;
  datalines;
82001010 0 71 1 1 1 0 3 0 0 0
82002020 1 74 2 2 1 0 2 0 1 0
82003030 2 78 1 3 2 1 1 1 1 1
82004040 0 70 2 1 1 0 3 0 0 1
82005050 3 88 1 2 3 1 1 2 2 1
82006060 1 73 2 3 1 0 2 1 1 0
82007070 1 72 1 1 4 0 3 0 0 0
82008080 2 82 2 2 2 1 1 1 2 1
82009090 0 76 1 3 1 0 2 0 1 0
82010100 0 70 2 1 1 0 3 0 0 0
82011110 3 91 1 1 3 1 1 2 2 1
82012120 2 75 2 2 1 0 2 1 0 0
82013130 0 71 1 3 4 0 3 0 0 0
82014140 2 80 2 1 2 1 1 1 1 1
82015150 1 74 1 2 1 0 2 0 1 0
82016160 1 72 2 3 1 0 3 0 0 0
82017170 3 89 1 1 3 1 1 2 2 1
82018180 1 77 2 2 1 0 2 1 0 0
82019190 0 70 1 1 4 0 3 0 0 0
82020200 3 83 2 3 2 1 1 1 2 1
82021210 1 75 1 2 1 0 2 0 1 0
82022220 0 71 2 1 1 0 3 0 0 0
82023230 2 90 1 1 3 1 1 2 2 1
82024240 1 76 2 2 1 0 2 1 0 0
82025250 1 73 1 3 4 0 3 0 0 0
82026260 3 81 2 1 2 1 1 1 1 1
82027270 0 74 1 2 1 0 2 0 1 0
82028280 0 72 2 3 1 0 3 0 0 0
82029290 2 92 1 1 3 1 1 2 2 1
82030300 1 78 2 2 1 0 2 1 0 0
;
run;

data n_HRS_ADAMSA_final_version;
  set n_HRS_ADAMSA_final_version;
  age_sqrd = AAGE*AAGE;
run;

/* Wave-6 HRS scoring sample, same covariate shape as n.HRS6_70yr_NoFmt. */
data n_HRS6_70yr_NoFmt;
  input HHIDPN $ AAGE GENDER EDYRS_new racethn proxy_adams cogstate ADL_cat IADL_cat CIDI_CESD;
  datalines;
83001010 72 1 1 1 0 3 0 0 0
83002020 79 2 2 1 1 1 1 2 1
83003030 70 1 3 2 0 3 0 0 0
83004040 85 2 1 3 1 1 2 2 1
83005050 74 1 2 1 0 2 0 1 0
;
run;

data n_HRS6_70yr_NoFmt;
  set n_HRS6_70yr_NoFmt;
  age_sqrd = AAGE*AAGE;
run;

****REGRESSION MODELS****;
*ols;
proc glm data = n_HRS_ADAMSA_final_version;

  class GENDER (ref="1") racethn(ref="1") EDYRS_new (ref="1") ADL_cat(ref="0") IADL_cat(ref="0")
      CIDI_CESD(ref="0") proxy_adams(ref="0") cogstate(ref="3");
  model ADCDRSTG_n3 = AAGE age_sqrd GENDER EDYRS_new racethn proxy_adams cogstate
              ADL_cat IADL_cat CIDI_CESD/solution clparm;
  store out=OLS_adams;
run;

*predicting severity in HRS;
proc plm restore=OLS_adams;
  score data=n_HRS6_70yr_NoFmt out=hrs6_final_scored_ols
  pred=Predicted lcl=Lower ucl=Upper/ilink;
run;

*distribution of predicted severity in HRS wave 6;
proc means data=hrs6_final_scored_ols n nmiss mean std min max maxdec=2;
var predicted;
run;

data HRS_ADAMSA_scored_ols_r;
  set hrs6_final_scored_ols;
  pred_rounded=round(predicted);
run;

proc print data=HRS_ADAMSA_scored_ols_r noobs;
  var HHIDPN Predicted pred_rounded;
run;
