* Teaching draft; not execution-tested.
* ==============================================================================
* STATA LEARNING: COMPLETE DO-FILE (BEGINNER → ADVANCED)
* ==============================================================================
clear all
set more off

* EXAMPLE 1: DATA IMPORT & CLEANING
import excel "https://stats.idre.ucla.edu/stat/data/hsb2.xls", firstrow clear
rename id ID
label variable read "Reading Score"
gen high_math = (math > 60)
save "hsb2_clean.dta", replace

* EXAMPLE 2: SURVEY DATA
webuse nhanes2f, clear
svyset psuid [pweight=finalwgt], strata(stratid)
svy: mean bpsystol, over(sex)
svy: regress bpsystol age i.sex

* EXAMPLE 3: PANEL DATA
webuse grunfeld, clear
xtset company year
xtreg invest mvalue kstock, fe
estimates store fe
xtreg invest mvalue kstock, re
estimates store re
hausman fe re

* EXAMPLE 4: AUTOMATION & LOOP
eststo clear
foreach var of varlist read write math science {
    eststo: quietly sum `var'
}
esttab using "summary_table.rtf", cells(mean sd) replace
