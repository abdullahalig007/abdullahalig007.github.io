* Teaching draft; not execution-tested.
********************************************************************************
* DATA TRANSFORMATION TEMPLATE
********************************************************************************
use "$data_clean/cleaned_data.dta", clear
gen log_income = log(income + 1)
egen z_age = std(age)
reshape long sales_, i(id) j(year)
merge 1:1 id year using "$data_clean/covariates.dta", nogen
bysort region: egen mean_income = mean(income)
save "$data_transform/analysis_ready.dta", replace
