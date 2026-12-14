* Teaching draft; not execution-tested. Verify paths, survey documentation and dependencies.
/*******************************************************************************
  PLFS 2023-24 DATA CLEANING AND ESTIMATION SCRIPT
  Purpose: To ingest, merge, and analyze household and individual-level data 
           from the Periodic Labour Force Survey (PLFS).
           Calculates WPR, LFPR, and UR across different status frameworks.
*******************************************************************************/

/* =============================================================================
   PHASE 1: PREPARING THE HOUSEHOLD-LEVEL DATASET
   ============================================================================= */
/* I am setting working directory in simple way */
cd "`Path'"

/* Step 1.1: Import raw text data using the dictionary file. 
   PLFS provides fixed-width text files, so the dictionary tells Stata 
   where each variable starts and ends.
*/
infile using "hhdct.txt", using("HHV1.TXT")
gen round=9 // This is my personal survey round no. as I have appended previous rounds of PLFS and EU surveys as well. You can ignore that.
save "plfs_hh.dta", replace
clear

/* Import individual level data to be used in Phase 2 */
infile using "dct_pl.txt", using("PERV1.TXT")
gen survey=2023
save "plfs_ind.dta", replace

use "plfs_hh.dta"

/* Step 1.2: Generate unique household ID.
   Because PLFS does not provide a single unique ID, we must concatenate 
   the survey design variables to create one. This is crucial for merging later.
*/
egen hhid = concat(quarter visit fsu hg sss hh_no)
label var hhid "Unique household ID - Generated"

/* Step 1.3: Apply Survey Multipliers (Weights).
   PLFS uses a multi-stage stratified design. To make our sample represent the 
   actual Indian population, we apply weights. If the two sub-samples (nss and nsc) 
   are combined, we divide by 100. If evaluated separately, we divide by 200.
*/
gen comb_wt = mult/100 if nss == nsc
replace comb_wt = mult/200 if nss != nsc
// is 095. We have corrected this misclassification.

/* Step 1.4: Assign value labels to categorical variables for readability */
cap label drop response_code
label define response_code 1 "co-operative and capable" 2 "co-operative but not capable" 3 "busy" 4 "reluctant" 9 "others"
label values response_code response_code

cap label drop survey_code
label define survey_code 1 "original" 2 "substitute" 3 "casualty" 
label values survey_code survey_code

cap label drop subs_reason
label define subs_reason 1 "informant busy" 2 "members away from home" 3 "informant non-cooperative" 9 "others"
label values subs_reason subs_reason

/* slightly different codes for urban areas */
cap label drop hh_type
recode hh_type 1=6 2=7 3=8 9=10 if sector==2
label define hh_type 1 "rural: self-employed in agriculture" 2 "rural: self-employed in non-agriculture" 3 "rural: regular wage/salary earning" 4 "rural: casual labour in agriculture" 5 "rural: casual labour in non-agriculture" 6 "urban: self-employed" 7 "urban: regular wage/salary earning" 8 "urban: casual labour" 9 "rural: others" 10 "urban: others" 
label values hh_type hh_type

cap label drop religion
label define religion 1 "Hinduism" 2 "Islam" 3 "Christianity" 4 "Sikhism" 5 "Jainism" 6 "Buddhism" 7 "Zoroastrianism" 9 "others"
label values religion religion

cap label drop social_group
label define social_group 1 "scheduled tribe" 2 "scheduled caste" 3 "other backward class" 9 "others"
label values social_group social_group

cap label drop sector
label define sector 1 "Rural" 2 "Urban"
label values sector sector

order hhid state
save "plfs_hh.dta", replace
clear


/* =============================================================================
   PHASE 2: PREPARING THE INDIVIDUAL-LEVEL DATASET
   ============================================================================= */
use "plfs_ind.dta"

/* Step 2.1: Recreate household ID and generate unique Person ID.
   We add the Person Serial Number (per_sn) to the household ID. 
*/
egen hhid = concat(quarter visit fsu hg sss hh_no)
label var hhid "Unique household ID - Generated"

egen pid = concat(quarter visit fsu hg sss hh_no per_sn)
label var pid "unique person ID - Generated"
 
/* Step 2.2: Data Integrity Check.
   'isid' checks if 'pid' uniquely identifies every row. If this throws an error, 
   there are duplicates in the data that need fixing before proceeding.
*/
isid pid

/* Step 2.3: Destring variables.
   Certain variables like wages often import as strings (text). We must convert 
   them to numeric so Stata can perform calculations on them.
*/
destring ERSW_1, replace
destring ERSW_2, replace
destring nss, replace
destring nsc, replace

/* Step 2.4: Assign value labels to individual demographic and activity codes */
label define rel_head 1 "self" 2 "spouse of head" 3 "married child" 4 "spouse of married child" 5 "unmarried child" 6 "grandchild" 7 "father/mother/father-in-law/mother-in-law" 8 "brother/sister/brother-in-law/ sister-in-law/other relatives" 9 "servants/employees/other non-relatives"
label values rel_head rel_head

label define sex 1 "male" 2 "female" 3 "third gender"
label values sex sex

label define marital_status 1 "never married" 2 " currently married" 3 "widowed" 4 "divorced/separated"
label values marital_status marital_status

label  define gen_edu 01 "not literate" 02 "literate without formal schooling: EGS/ NFEC/ AEC" 03 "literate without formal schooling: TLC" 04 "literate without formal schooling: others" 05 "literate: below primary" 06 "literate: primary"07 "literate: middle" 08 "literate: secondary" 10 "literate: higher secondary" 11 "literate: diploma/certificate course" 12 "literate: graduate" 13 "literate: postgraduate and above" 
label values gen_edu gen_edu

label define tech_edu 01 "no technical education" 02 "technical degree in: agriculture" 03 "technical degree in: engineering/ technology" 04 "technical degree in: medicine" 05 "technical degree in: crafts" 06 "technical degree in: other subjects" 07 "diploma or certificate (below graduate level) in: agriculture" 08 "diploma or certificate (below graduate level) in: engineering/technology" 09 "diploma or certificate (below graduate level) in: medicine" 10 "diploma or certificate (below graduate level) in: crafts" 11 "diploma or certificate (below graduate level) in: other subjects" 12 "diploma or certificate (graduate and above level) in: agriculture" 13 "diploma or certificate (graduate and above level) in: engineering/technology" 14 "diploma or certificate (graduate and above level) in: medicine" 15 "diploma or certificate (graduate and above level) in: crafts" 16 "diploma or certificate (graduate and above level) in: other subjects"
label values tech_edu tech_edu

label define curr_attnd 01 "never attended: school too far" 02 "never attended: to supplement household income" 03 "never attended: education not considered necessary" 04 "never attended: to attend domestic chores" 05 "never attended: others" 11 "ever attended but currently not attending: school too far" 12 "ever attended but currently not attending: to supplement household income" 13 "ever attended but currently not attending:education not considered necessary" 14 "ever attended but currently not attending: to attend domestic chores" 15 "ever attended but currently not attending: others" 21 "currently attending in: EGS/ NFEC/ AEC" 22 "currently attending in: TLC" 23 "currently attending in: pre-primary (nursery/ Kindergarten, etc.)" 24 "currently attending in: primary (class I to IV/ V)" 25 "currently attending in: middle" 26 "currently attending in: secondary" 27 "currently attending in: higher secondary" 28 "graduate in: agriculture" 29 "graduate in: engineering/ technology" 30 "graduate in: medicine" 31 "graduate in: other subjects" 32 "post graduate and above" 33 "diploma or certificate (below graduate level) in: agriculture" 34 "diploma or certificate (below graduate level) in: engineering/ technology" 35 "diploma or certificate (below graduate level) in: medicine" 36 "diploma or certificate (below graduate level) in: crafts" 37 "diploma or certificate (below graduate level) in: other subjects" 38 "diploma or certificate (graduate level) in: agriculture" 39 "diploma or certificate (graduate level) in: engineering/ technology" 40 "diploma or certificate (graduate level) in: medicine" 41 "diploma or certificate (graduate level) in: crafts" 42 "diploma or certificate (graduate level) in: other subjects" 43 "diploma or certificate in post graduate and above level"
label values curr_attnd curr_attnd

label define voc_train 1 "yes: received formal vocational/technical training-1" 2 "received vocational/technical training other than formal vocational/technical training: hereditary" 3 "received vocational/technical training other than formal vocational/technical training: self-leanring" 4 "received vocational/technical training other than formal vocational/technical training: learning on the job" 5 "received vocational/technical training other than formal vocational/technical training: others" 6 "did not receive any vocational/technical training"
label values  voc_train voc_train

label define train_compl 1 "yes" 2 "no"
label values train_compl train_compl

label define train_field 01 "aerospace and aviation" 02 "agriculture, non-crop based agriculture, food processing" 03 "allied manufacturinggems and jewellery, leather, rubber, furniture and fittings, printing" 04 "artisan/craftsman/handicraft/creative arts and cottage based production" 05 "automotive" 06"beauty and wellness" 07 "chemical engineering, hydrocarbons, chemicals and petrochemicals" 08 "civil engineering- construction, plumbing, paints and coatings" 09 "electrical, power and electronics" 10 "healthcare and life sciences" 11 "hospitality and tourism" 12 "iron and steel, mining, earthmoving and infra building" 13 "IT-ITeS" 14 "logistics" 15 "mechanical engineeringcapital goods, strategic manufacturing" 16 "media-journalism, mass communication and entertainment" 17 "office and business related work" 18 "security" 19 "telecom" 20 "textiles and handlooms, apparels" 21 "work related to childcare, nutrition, pre-school and crèche" 99 "other"
label values train_field train_field

label define dur_train 1 "less than 3 months" 2 "3 months or more but less than 6 months" 3 "6 months or more but less than 12 months" 4 "12 months or more but less than 18 months" 5 "18 months or more but less than 24 months" 6 "24 months or more"
label values dur_train dur_train

label define type_train 1 "on the job" 2 "other than on the job: part time" 3 "other than on the job: full time"
label values type_train type_train

label define source_fund_train 1 "govt" 2 "own funding" 9 "others"
label values source_fund_train source_fund_train

label define prnc_status_code 11 "worked in h.h. enterprise (self-employed): own account worker" 12 "worked in h.h. enterprise (self-employed): employer" 21 "worked in h.h. enterprise (self-employed): worked as helper in h.h. enterprise (unpaid family worker)" 31 "worked as regular salaried/ wage employee" 41 "worked as casual wage labour: in public works" 51 "worked as casual wage labour: in other types of work" 81 "did not work but was seeking and/or available for work" 91 "attended educational institution" 92 "attended domestic duties only" 93 "attended domestic duties and was also engaged in fre collection of goods (vegetables, roots, firewood, cattle feed, etc.), sewing, tailoring, weaving, etc. for household use" 94 "rentiers, pensioners , remittance recipients, etc." 95 "not able to work due to disability" 97 "others (including begging, prostitution, etc.)" 99 "children aged 0-4 yrs"
label values prnc_status_code prnc_status_code

label define subs_cap 1 "yes" 2 "no"
label value subs_cap subs_cap

label define prnc_work_loc 10 "workplace in rural areas and located in: own dwelling unit" 11 "workplace in rural areas and located in: structure attached to own dwelling unit" 12 "workplace in rural areas and located in: open area adjacent to own dwelling unit" 13 "workplace in rural areas and located in:detached structure adjacent to own dwelling unit" 14 "workplace in rural areas and located in: own enterprise/unit/office/shop but away from own dwelling" 15 "workplace in rural areas and located in: employer's dwelling unit" 16 "workplace in rural areas and located in: employer's enterprise/unit/office/shop but outside employer's dwelling" 17 "workplace in rural areas and located in: street with fixed location" 18 "workplace in rural areas and located in:construction site" 19 "workplace in rural areas and located in: others" 20 "workplace in urban areas and located in: own dwelling unit" 21 "workplace in urban areas and located in: structure attached to own dwelling unit" 22 "workplace in urban areas and located in: open area adjacent to own dwelling unit" 23 "workplace in urban areas and located in: detached structure adjacent to own dwelling unit" 24 "workplace in urban areas and located in: own enterprise/unit/office/shop but away from own dwelling" 25 "workplace in urban areas and located in: employer's dwelling unit" 26 "workplace in urban areas and located in: employer's enterprise/unit/office/shop but outside employer's dwelling" 27 "workplace in urban areas and located in: street with fixed location" 28 "workplace in urban areas and located in: construction site" 29 "workplace in urban areas and located in: others" 99 "no fixed workplace"
label values prnc_work_loc prnc_work_loc

label define prnc_ent_code 01 "proprietary: male" 02 "proprietary: female" 03 "partnership: with members from same household" 04 "partnership: with members from different household" 05 "Government/local body" 06 "Public Sector Enterprises" 07 "Autonomous Bodies" 08 "Public/Private limited company" 10"Co-operative societies" 11 "trust/other non-profit institutions" 12 "employer's households(i.e., private households employing maid servant, watchman, cook, etc.)" 19 "others"
label values prnc_ent_code prnc_ent_code 

label define prnc_workers 1 "less than 6" 2 "6 and above but less than 10" 3 "10 and above but less than 20" 4 "20 and above" 9 "not known"
label values prnc_workers prnc_workers

label define prnc_job_cntrct 1 "no written job contract" 2 "written job contract: for 1 year or less" 3 "written job contract: more than 1 year to 3 years" 4 "written job contract: more than 3 years" 
label values prnc_job_cntrct prnc_job_cntrct

label define prnc_paid_leave 1 "yes" 2 "no"
label values prnc_paid_leave prnc_paid_leave

label define prnc_ssb 1 "eligible for: only PF/ pension (i.e., GPF, CPF, PPF, pension, etc.)" 2 "eligible for: only gratuity" 3 "eligible for: only health care & maternity benefits" 4 "eligible for: only PF/ pension and gratuity" 5 "eligible for: only PF/ pension and health care & maternity benefits" 6 "eligible for: only gratuity and health care & maternity benefits" 7 "eligible for: PF/ pension, gratuity, health care & maternity benefits" 8 "not eligible for any of above social security benefits" 9 "not known" 
label values prnc_ssb prnc_ssb

label define subs_status_code 11 "worked in h.h. enterprise (self-employed): own account worker" 12 "worked in h.h. enterprise (self-employed): employer" 21 "worked in h.h. enterprise (self-employed): worked as helper in h.h. enterprise (unpaid family worker)" 31 "worked as regular salaried/ wage employee" 41 "worked as casual wage labour: in public works" 51 "worked as casual wage labour: in other types of work"
label values subs_status_code subs_status_code

label define subs_work_loc 10 "workplace in rural areas and located in: own dwelling unit" 11 "workplace in rural areas and located in: structure attached to own dwelling unit" 12 "workplace in rural areas and located in: open area adjacent to own dwelling unit" 13 "workplace in rural areas and located in:detached structure adjacent to own dwelling unit" 14 "workplace in rural areas and located in: own enterprise/unit/office/shop but away from own dwelling" 15 "workplace in rural areas and located in: employer's dwelling unit" 16 "workplace in rural areas and located in: employer's enterprise/unit/office/shop but outside employer's dwelling" 17 "workplace in rural areas and located in: street with fixed location" 18 "workplace in rural areas and located in:construction site" 19 "workplace in rural areas and located in: others" 20 "workplace in urban areas and located in: own dwelling unit" 21 "workplace in urban areas and located in: structure attached to own dwelling unit" 22 "workplace in urban areas and located in: open area adjacent to own dwelling unit" 23 "workplace in urban areas and located in: detached structure adjacent to own dwelling unit" 24 "workplace in urban areas and located in: own enterprise/unit/office/shop but away from own dwelling" 25 "workplace in urban areas and located in: employer's dwelling unit" 26 "workplace in urban areas and located in: employer's enterprise/unit/office/shop but outside employer's dwelling" 27 "workplace in urban areas and located in: street with fixed location" 28 "workplace in urban areas and located in: construction site" 29 "workplace in urban areas and located in: others" 99 "no fixed workplace"
label values subs_work_loc subs_work_loc

label define subs_ent_code 01 "proprietary: male" 02 "proprietary: female" 03 "partnership: with members from same household" 04 "partnership: with members from different household" 05 "Government/local body" 06 "Public Sector Enterprises" 07 "Autonomous Bodies" 08 "Public/Private limited company" 10"Co-operative societies" 11 "trust/other non-profit institutions" 12 "employer's households(i.e., private households employing maid servant, watchman, cook, etc.)" 19 "others"
label values subs_ent_code subs_ent_code

label define subs_workers 1 "less than 6" 2 "6 and above but less than 10" 3 "10 and above but less than 20" 4 "20 and above" 9 "not known"
label values subs_workers subs_workers

label define subs_job_cntrct 1 "no written job contract" 2 "written job contract: for 1 year or less" 3 "written job contract: more than 1 year to 3 years" 4 "written job contract: more than 3 years" 
label values subs_job_cntrct subs_job_cntrct

label define subs_paid_leave 1 "yes" 2 "no"
label values subs_paid_leave subs_paid_leave

label define subs_ssb 1 "eligible for: only PF/ pension (i.e., GPF, CPF, PPF, pension, etc.)" 2 "eligible for: only gratuity" 3 "eligible for: only health care & maternity benefits" 4 "eligible for: only PF/ pension and gratuity" 5 "eligible for: only PF/ pension and health care & maternity benefits" 6 "eligible for: only gratuity and health care & maternity benefits" 7 "eligible for: PF/ pension, gratuity, health care & maternity benefits" 8 "not eligible for any of above social security benefits" 9 "not known"
label values subs_ssb subs_ssb

label define stat_code 11 "worked in h.h. enterprise (self-employed): own account worker" 12 "worked in h.h. enterprise (self-employed): employer" 21 "worked in h.h. enterprise (self-employed): worked as helper in h.h. enterprise (unpaid family worker)" 31 "worked as regular salaried/ wage employee" 51 "worked as casual wage labour: in other types of work" 91 "attended educational institution" 92 "attended domestic duties only" 93 "attended domestic duties and was also engaged in fre collection of goods (vegetables, roots, firewood, cattle feed, etc.), sewing, tailoring, weaving, etc. for household use" 94 "rentiers, pensioners , remittance recipients, etc." 95 "not able to work due to disability" 97 "others (including begging, prostitution, etc.)" 41 "worked as casual wage labour in public works other than MGNREG works" 42 "worked as casual wage labour in MGNREG works" 61 "had work in h.h. enterprise but did not work due to: sickness" 62 "had work in h.h. enterprise but did not work due to: other reasons" 71 "had regular salaried/wage employment but did not work due to: sickness" 72 "had regular salaried/wage employment but did not work due to: other reasons" 81 "sought work" 82 "did not seek but was available for work" 98 "did not work due to temporary sickness (for casual workers only)" 99 "children aged 0-4 yrs"

cap label drop sector
label define sector 1 "Rural" 2 "Urban"
label values sector sector
order hhid state

/* label current weekly status codes */
label values sta_codeact1_7 stat_code
label values sta_codeact2_7 stat_code
label values sta_codeact1_6 stat_code
label values sta_codeact2_6 stat_code
label values sta_codeact1_5 stat_code
label values sta_codeact2_5 stat_code
label values sta_codeact1_4 stat_code
label values sta_codeact2_4 stat_code
label values sta_codeact1_3 stat_code
label values sta_codeact2_3 stat_code
label values sta_codeact1_2 stat_code
label values sta_codeact2_2 stat_code
label values sta_codeact1_1 stat_code
label values sta_codeact2_1 stat_code
label values CWS stat_code  


/* =============================================================================
   PHASE 3: MERGING DATASETS
   ============================================================================= */
/* Step 3.1: Many-to-One Merge. 
   We merge the individual dataset (many people) with the household dataset 
   (one household) using 'hhid'. This brings household-level data (e.g., sector) 
   down to each individual person's row.
*/
save "plfs_ind.dta", replace
merge m:1 hhid using "plfs_hh.dta"
tab _merge
assert _merge==3
drop _merge
save "plfs.dta", replace


/* =============================================================================
   PHASE 4: CONSTRUCTING LABOUR FORCE INDICATORS
   ============================================================================= */

/* 
   WHAT THIS IS: We load the merged dataset containing both household and individual data.
*/
use "plfs.dta"

/* --- 1. USUAL PRINCIPAL STATUS (PS) --- */
/* 
   WHY WE CALCULATE THIS: The Principal Status (PS) measures the activity a person 
   spent the *majority* of their time doing over the last 365 days. It is a long-term 
   measure of labor attachment.
   
   NSSO STATUS CODE LOGIC:
   Codes 11 to 51 = Various forms of employment (Self-employed, Regular wage, Casual labor)
   Code 81 = Unemployed (seeking/available for work)
   Codes 91 to 99 = Out of Labour Force (Students, Homemakers, Pensioners, Children)
*/

/* 
   COMMAND EXPLANATION: In Stata, evaluating an expression in parentheses like 
   (var < 90) returns a 1 if true, and 0 if false. Because all employment codes 
   are below 90, this elegantly creates a binary dummy where 1 = Employed, 0 = Not Employed.
*/
gen lab_for = (prnc_status_code < 90) //labour force ps

/* 
   COMMAND EXPLANATION: We manually assign '2' to those who are strictly unemployed (code 81).
   Now our variable has 1=Employed, 2=Unemployed, 0=Everyone else.
*/
replace lab_for=2 if prnc_status_code==81 //unemployed

/* 
   COMMAND EXPLANATION: We duplicate the variable to safely create a composite categorical 
   variable without destroying our original calculation.
*/
gen lab_comp=lab_for

/* 
   COMMAND EXPLANATION: We isolate students (Code 91) and assign them '3'.
*/
replace lab_comp=3 if prnc_status_code==91 //in education

/* 
   COMMAND EXPLANATION: The `recode` command reorganizes our numbers into a clean, 
   consecutive categorical variable. 
   Old 3 (Education) becomes New 1. 
   Old 1 (Employed) becomes New 2. 
   Old 2 (Unemployed) becomes New 3. 
   Old 0 (Other OLF like homemakers) becomes New 4.
*/
recode lab_comp (3=1) (1=2) (2=3) (0=4) (.=.) , gen(lab_cb) 

/* 
   COMMAND EXPLANATION: We attach text labels to these numbers so our tables are readable.
*/
label define lab_cb 1 "Education" 2 "Employed" 3 "Unemployed" 4 "OLF"
label value lab_cb lab_cb

/* 
   COMMAND EXPLANATION: The `table` command generates cross-tabulations. 
   - [pw=comb_wt]: Applies the probability weights so the sample scales to the population.
   - stat(fvpercent ...): Tells Stata to output the percentages of the categories.
*/
table  survey (  sector sex) [pw=comb_wt], stat(fvpercent lab_for ) nformat(%5.2f)
table  survey (  sector sex) [pw=comb_wt], stat(fvpercent lab_cb ) nformat(%5.2f)


/* --- 2. USUAL PRINCIPAL AND SUBSIDIARY STATUS (PS+SS) --- */
/* 
   WHY WE CALCULATE THIS: The Indian economy has vast informal and seasonal sectors. 
   A person might be a student for 9 months (PS=Education) but work on a farm for 2 
   months during harvest. The PS+SS framework captures this by "upgrading" anyone 
   who did at least 30 days of economic activity in a subsidiary capacity.
*/

/* 
   COMMAND EXPLANATION: Checks if the person has a valid subsidiary employment code (11 to 51).
   Returns 1 if they do, 0 if they don't.
*/
gen lab_for_ss = ( subs_status_code <=51) //having sub status (ss)

/* 
   COMMAND EXPLANATION: Anyone who was already employed in their Principal Status 
   must automatically be counted as employed in PS+SS.
*/
replace lab_for_ss = 1 if lab_for==1 // having ps status so counting in the labour force

/* 
   COMMAND EXPLANATION: We copy the 4-category PS variable we made earlier.
*/
gen lab_cbpss=lab_cb // Copy the PS status first

/* 
   COMMAND EXPLANATION: THE CRITICAL STEP. If a person has *any* value in the 
   subsidiary status code (i.e., not missing `!=.`), we forcefully change their 
   status to '2' (Employed). This overrides their student or OLF status.
*/
replace lab_cbpss=2 if  subs_status_code!=. 
label value lab_cbpss lab_cb

/* 
   WHY WE DO THIS: This `tab` is a sanity check. We look at the matrix to ensure 
   that nobody moved from "Employed" to "Unemployed". The only movement should be 
   people from Education/OLF migrating into the Employed row.
*/
tab lab_cbpss lab_cb

/* 
   COMMAND EXPLANATION: This generates the Worker Population Ratio (WPR) for PS+SS.
*/
table  sector ( sex   ) [pw=comb_wt], stat(fvpercent lab_cbpss ) nformat(%5.1f) 
// Report match: Rural male (56.3%), Rural female (34.8%), Urban male (56.4%), Urban female (20.7%)

/* 
   WHY WE USE 'if age>=15&age<=29': The government explicitly tracks "Youth" metrics 
   to monitor new labor market entrants.
*/
table  sector ( sex   ) [pw=comb_wt] if age>=15&age<=29, stat(fvpercent lab_cbpss ) nformat(%5.1f) 
// Report match: LFPR = Employed + Unemployed. Rural (48.1%), Urban (42.6%)


/* =============================================================================
   PHASE 5: ESTIMATING MACROECONOMIC RATES (LFPR & UR)
   ============================================================================= */

/* --- ESTIMATING UNEMPLOYMENT RATE (UR) FOR PS+SS --- */
/* 
   WHY THIS CALCULATION MATTERS: Graduate students often incorrectly calculate the 
   Unemployment Rate by dividing the unemployed by the *entire* population. 
   Econometrically, UR = Unemployed / (Employed + Unemployed). You MUST exclude 
   students and homemakers, or your UR will be artificially low.
*/

/* 
   COMMAND EXPLANATION: `if age>=15 & (lab_cbpss==2 | lab_cbpss==3)` restricts 
   the denominator. It tells Stata: "Only run this table for people aged 15+ WHO ARE ALSO 
   currently employed (2) or unemployed (3)."
*/
table  sector ( sex   ) [pw=comb_wt] if age>=15&(lab_cbpss==2|lab_cbpss==3), stat(fvpercent lab_cbpss ) nformat(%5.1f) 
// Report match: Rural male (2.7%), Rural female (2.1%), Urban male (4.4%), Urban female (7.1%)

/* 
   WHY WE DO THIS: Creating a strict 0/1 binary variable for Labour Force Participation. 
   When a variable is 0 or 1, the mean of that variable is equal to the proportion (rate).
*/
gen lab_forpss=.
replace lab_forpss=0 if lab_cbpss==1|lab_cbpss==4 // 0 = OLF or Education
replace lab_forpss=1 if lab_cbpss==2|lab_cbpss==3 // 1 = Employed or Unemployed
table  sector ( sex   ) [pw=comb_wt] if age>=15&age<=29, stat(fvpercent lab_forpss ) nformat(%5.1f) 

/* 
   WHY WE DO THIS: Creating a strict 0/1 binary variable for Unemployment. 
   Notice that students/OLF are left as missing (.). They are completely excluded 
   from the calculation.
*/
gen ur_psss=.
replace ur_psss=0 if lab_cbpss==2 // 0 = Employed
replace ur_psss=1 if lab_cbpss==3 // 1 = Unemployed
table  sector ( sex   ) [pw=comb_wt] if age>=15, stat(fvpercent ur_psss ) nformat(%5.1f) 


/* --- 3. CURRENT WEEKLY STATUS (CWS) --- */
/* 
   WHY WE CALCULATE THIS: CWS uses a much shorter reference period (the last 7 days). 
   If someone worked for even 1 hour in the last week, they are employed. This metric 
   is highly sensitive to short-term economic shocks and seasonal variations.
   
   Note: CWS has TWO unemployment codes: 
   81 = Sought work
   82 = Did not seek but was available for work (capturing discouraged workers).
*/

/* COMMAND EXPLANATION: Creates binary Employed dummy (codes below 90) */
gen lab_for_cws = (CWS < 90) //labour force cws

/* COMMAND EXPLANATION: Assigns 2 for both types of CWS unemployment */
replace lab_for_cws=2 if CWS==81 //unemployed
replace lab_for_cws=2 if CWS==82 //unemployed (did not seek but was available for work)

gen lab_comp_cws=lab_for_cws

/* COMMAND EXPLANATION: Isolates students for the CWS timeframe */
replace lab_comp_cws=3 if CWS==91 //in education

/* COMMAND EXPLANATION: Recodes into the standard 4-category framework */
recode lab_comp_cws (3=1) (1=2) (2=3) (0=4) (.=.) , gen(lab_cb_cws) //labour force composition cws
label define lab_cb_cws 1 "Education" 2 "Employed" 3 "Unemployed" 4 "OLF"
label value lab_cb_cws lab_cb_cws

/* 
   COMMAND EXPLANATION: Creates the 0/1 binary for CWS Labour Force Participation.
*/
gen lab_forpss_cws=.
replace lab_forpss_cws=0 if lab_cb_cws==1|lab_cb_cws==4
replace lab_forpss_cws=1 if lab_cb_cws==2|lab_cb_cws==3

table  sector ( sex   ) [pw=comb_wt] if age>=15, stat(fvpercent lab_forpss_cws ) nformat(%5.1f) 
// Report match: Rural male (78.7%), Rural female (39.6%), Urban male (75.0%), Urban female (26.1%)

/* 
   COMMAND EXPLANATION: Creates the 0/1 binary for CWS Unemployment Rate.
*/
gen ur_cws=.
replace ur_cws=0 if lab_cb_cws==2
replace ur_cws=1 if lab_cb_cws==3

table  sector ( sex   ) [pw=comb_wt] if age>=15, stat(fvpercent ur_cws ) nformat(%5.1f) 
// Report match: Rural male (4.4%), Rural female (3.9%), Urban male (6.0%), Urban female (8.7%)

/* 
   COMMAND EXPLANATION: Calculates the standard CWS categorical proportions (Worker Population Ratio).
*/
table  sector ( sex   ) [pw=comb_wt] if age>=15, stat(fvpercent lab_cb_cws ) nformat(%5.1f) 
// Report match: Rural male (75.3%), Rural female (38.1%), Urban male (70.5%), Urban female (23.9%)

/* =============================================================================
   PHASE 5.5: CALCULATING THE NEET RATE (Not in Employment, Education, or Training)
   ============================================================================= */
/* WHY WE CALCULATE THIS: The NEET rate is a crucial indicator of youth vulnerability. 
   Traditional Unemployment Rates (UR) only capture youth actively looking for jobs. 
   NEET captures youth who are completely detached from both the labor market and 
   human capital accumulation (e.g., discouraged workers, or women doing unpaid domestic work).
   
   ECONOMETRIC LOGIC:
   We already categorized the population into 4 groups:
   1 = Education (Code 91)
   2 = Employed (Codes 11-51)
   3 = Unemployed (Codes 81, 82)
   4 = Out of Labor Force / Non-Student (Codes 92, 93, 94, 95, 97)

   Therefore:
   Not NEET (0) = Categories 1 and 2
   NEET (1)     = Categories 3 and 4
*/

// 1. Generate the NEET indicator for the PS+SS framework
gen neet_psss = .
replace neet_psss = 0 if lab_cbpss == 1 | lab_cbpss == 2
replace neet_psss = 1 if lab_cbpss == 3 | lab_cbpss == 4

// Apply text labels for clean output
label define neet_lbl 0 "Not NEET" 1 "NEET"
label values neet_psss neet_lbl

// 2. Generate the NEET indicator for the Current Weekly Status (CWS) framework
gen neet_cws = .
replace neet_cws = 0 if lab_cb_cws == 1 | lab_cb_cws == 2
replace neet_cws = 1 if lab_cb_cws == 3 | lab_cb_cws == 4
label values neet_cws neet_lbl

/* COMMAND EXPLANATION: We use `svy: proportion` with our `youth` subpopulation 
   (Age 15-29). Look at the "_prop_2" (or "NEET") row in the output to see the 
   percentage of youth who are NEET, broken down by rural/urban and gender.
*/

// Estimate NEET Rate (PS+SS) for Youth (15-29)
display "--- NEET RATE (PS+SS) FOR YOUTH 15-29 ---"
svy, subpop(youth): proportion neet_psss, over(sector sex)

// Estimate NEET Rate (CWS) for Youth (15-29)
display "--- NEET RATE (CWS) FOR YOUTH 15-29 ---"
svy, subpop(youth): proportion neet_cws, over(sector sex)

/* DEEP DIVE FOR THESIS (OPTIONAL): 
   Why are they NEET? Let's break down the NEET youth by their actual activity code.
   This will show if NEET is driven by unemployment (81) or domestic duties (92/93).
*/
display "--- COMPOSITION OF NEET YOUTH (PS+SS) ---"
svy, subpop(if youth==1 & neet_psss==1): tabulate prnc_status_code sex, col format(%5.1f)

save "plfs_complete.dta", replace
