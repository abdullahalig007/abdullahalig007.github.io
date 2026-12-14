* Teaching draft; not execution-tested. Verify paths, survey documentation and dependencies.
/**********************************************************************
TITLE:
Earnings, Wage Inequality and Returns to Education

Purpose
-------
This module develops a complete workflow for analysing wages using
PLFS microdata. It combines descriptive statistics, wage inequality,
human capital models and distributional analysis.

IMPORTANT
---------
Verify the appropriate earnings variable for your PLFS round and worker
category. In this template, ERSW_1 is used as an illustrative earnings
measure.

Input:
    plfs.dta

**********************************************************************/
use "plfs.dta", clear

*--------------------------------------------------------------------*
* SECTION 1. Sample selection
*--------------------------------------------------------------------*/

* Regular wage/salaried workers
keep if prnc_status_code==31

gen wage = ERSW_1
replace wage = . if wage<=0 | missing(wage)

drop if missing(wage)

gen ln_wage = ln(wage)
gen age2 = age^2
gen female = (sex==2)

summ wage ln_wage

*--------------------------------------------------------------------*
* SECTION 2. Descriptive wage analysis
*--------------------------------------------------------------------*/

table sector (sex) [pw=comb_wt], ///
    statistic(mean wage) ///
    statistic(median wage)

table gen_edu [pw=comb_wt], ///
    statistic(mean wage)

table social_group [pw=comb_wt], ///
    statistic(mean wage)

*--------------------------------------------------------------------*
* SECTION 3. Wage distribution
*--------------------------------------------------------------------*/

centile wage, centile(5 10 25 50 75 90 95)

_pctile wage [pw=comb_wt], nq(10)

histogram wage, fraction title("Monthly Wage Distribution")
graph export "Histogram_Wages.png", replace

histogram ln_wage, fraction normal ///
    title("Log Wage Distribution")
graph export "Histogram_Log_Wages.png", replace

*--------------------------------------------------------------------*
* SECTION 4. Mincer earnings equation
*--------------------------------------------------------------------*/

reg ln_wage ///
    c.age c.age2 ///
    i.gen_edu ///
    i.sex ///
    i.sector ///
    i.state ///
    [pw=comb_wt], vce(cluster state)

estimates store mincer

margins gen_edu
marginsplot

*--------------------------------------------------------------------*
* SECTION 5. Gender wage gap
*--------------------------------------------------------------------*/

mean wage [pw=comb_wt], over(sex)

reg ln_wage ///
    i.female ///
    c.age c.age2 ///
    i.gen_edu ///
    i.state ///
    [pw=comb_wt], vce(cluster state)

*--------------------------------------------------------------------*
* SECTION 6. Quantile regression
*--------------------------------------------------------------------*/

foreach q in 10 25 50 75 90 {

    qreg ln_wage ///
        c.age c.age2 ///
        i.gen_edu ///
        i.sex, quantile(`=`q'/100')

    estimates store q`q'
}

estimates table q10 q25 q50 q75 q90, b(%8.3f)

*--------------------------------------------------------------------*
* SECTION 7. Wage inequality
*--------------------------------------------------------------------*/

egen decile = cut(wage), group(10)

table decile [pw=comb_wt], ///
    statistic(mean wage)

graph box wage, over(sex)
graph export "Boxplot_Wages_Sex.png", replace

graph box wage, over(sector)
graph export "Boxplot_Wages_Sector.png", replace

*--------------------------------------------------------------------*
* SECTION 8. Rural-Urban comparison
*--------------------------------------------------------------------*/

ttest wage, by(sector)

*--------------------------------------------------------------------*
* SECTION 9. State rankings
*--------------------------------------------------------------------*/

preserve

collapse (mean) wage [pw=comb_wt], by(state)

gsort -wage

list state wage in 1/20, noobs

restore

*--------------------------------------------------------------------*
* SECTION 10. Publication tables
*--------------------------------------------------------------------*/

collect clear

table sector (sex), ///
    statistic(mean wage) ///
    statistic(sd wage)

collect export "Table_Wages.xlsx", replace
*****************************************************************************************************************************************************************
use "plfs2025.dta", clear

*---------------------------------------------------------------*
* Construct illustrative outcome variable
*---------------------------------------------------------------*

gen employed = (prnc_status_code < 81)
replace employed = 1 if !missing(subs_status_code)

label define emp 0 "Not employed" 1 "Employed", replace
label values employed emp

gen age2 = age^2

/**********************************************************************
MODEL 1. Linear Probability Model (LPM)

Useful benchmark despite known limitations.
**********************************************************************/

reg employed c.age c.age2 i.sex i.gen_edu i.sector [pw=comb_wt], vce(robust)

estimates store lpm

/**********************************************************************
MODEL 2. Probit Model

Coefficients are not marginal effects.
**********************************************************************/

probit employed c.age c.age2 i.sex i.gen_edu i.sector ///
    [pw=comb_wt], vce(robust)

margins, dydx(*) post

estimates store probit

/**********************************************************************
MODEL 3. Logit Model
**********************************************************************/

logit employed c.age c.age2 i.sex i.gen_edu i.sector ///
    [pw=comb_wt], vce(robust)

margins sex
*margins gen_edu

estimates store logit

/**********************************************************************
MODEL 4. Interaction Effects

Does the education gradient differ by sex?
**********************************************************************/

logit employed i.sex##i.gen_edu c.age c.age2 i.sector ///
    [pw=comb_wt], vce(robust)

margins sex#gen_edu
marginsplot

/**********************************************************************
MODEL 5. State Fixed Effects

Controls for time-invariant differences across states.
**********************************************************************/

reg employed c.age c.age2 i.sex i.gen_edu i.state ///
    [pw=comb_wt], vce(cluster state)

estimates store fe_state

/**********************************************************************

TOPIC:
Decomposition and Causal Inference Applications

Purpose
-------
This module introduces advanced empirical methods frequently used in
labour economics and development economics research.

NOTE
----
Some commands require user-written packages:
    ssc install oaxaca
    ssc install psmatch2

**********************************************************************/

clear all
set more off

use "plfs.dta", clear

*--------------------------------------------------------------------*
* Example outcome: Employment (PS+SS)
*--------------------------------------------------------------------*/

gen employed = (prnc_status_code < 81)
replace employed = 1 if !missing(subs_status_code)

gen female = (sex==2)
gen age2 = age^2

/**********************************************************************
PART A. Oaxaca–Blinder decomposition

Question:
How much of the male-female employment gap is explained by observable
characteristics such as education and age?
**********************************************************************/

capture which oaxaca
if _rc==0 {
    oaxaca employed age age2 gen_edu sector [pw=comb_wt], ///
        by(female)
}
else {
    display "Install package: ssc install oaxaca"
}

/**********************************************************************
PART B. Propensity Score Matching (Illustration)

Treatment:
    Female (=1)

Outcome:
    Employment

Interpretation:
Estimate the average difference in employment after balancing observed
characteristics. This is an illustration and should not be interpreted
as causal without strong assumptions.
**********************************************************************/

capture which psmatch2
if _rc==0 {
    psmatch2 female age age2 i.gen_edu i.sector, ///
        outcome(employed)
}
else {
    display "Install package: ssc install psmatch2"
}

/**********************************************************************
PART C. Inverse Probability Weighting

Illustrative propensity score estimation.
**********************************************************************/

logit female age age2 i.gen_edu i.sector

predict pscore, pr

gen ipw = .
replace ipw = 1/pscore if female==1
replace ipw = 1/(1-pscore) if female==0

mean employed [pw=ipw], over(female)

/**********************************************************************
PART D. Heterogeneity Analysis

Does the gender employment gap differ by education?
**********************************************************************/

logit employed i.female##i.gen_edu c.age c.age2 i.sector ///
    [pw=comb_wt], vce(robust)

margins female#gen_edu
marginsplot
