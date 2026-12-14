* Teaching draft; not execution-tested. Check installed package documentation and output definitions.
version 17.0
use "farm_data.dta", clear
keep if year==2022
gen double ln_y=ln(yield)
* ln_l, ln_k and their second-order terms already exist.
frontier ln_y ln_l ln_k ln_l2 ln_k2 ln_lk, distribution(hnormal)
predict double te_sfa, te
summarize te_sfa, detail
