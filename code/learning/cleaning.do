* Teaching draft; not execution-tested.
********************************************************************************
* DATA CLEANING TEMPLATE
* AUTHOR: Dr Abdulla
* DESCRIPTION: Handle missings, outliers, duplicates, and validate data.
********************************************************************************
clear all
set more off
global project_root "C:/Users/YourName/Dropbox/Projects/YourProject"
global data_raw      "$project_root/01_data/raw"
global data_clean    "$project_root/01_data/clean"
global log           "$project_root/04_log"

capture log close
log using "$log/cleaning_`c(current_date)'.log", replace

use "$data_raw/raw_data.dta", clear
missings report
replace income = . if income == -999
* Inspect outliers before specifying a treatment rule.
summarize income age, detail
duplicates report id
isid id
recode gender (1=0 "Male") (2=1 "Female"), gen(gender_bin)
save "$data_clean/cleaned_data.dta", replace
log close
