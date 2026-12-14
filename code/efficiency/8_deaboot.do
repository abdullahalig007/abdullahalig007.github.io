* Teaching draft; not execution-tested. Check installed package documentation and output definitions.
* Required bootstrap_results.dta: farmid, te_original, mean_boot_te, ci_lower, ci_upper.
* Bootstrap estimates must come from a documented frontier bootstrap, not ordinary resampling.
use "bootstrap_results.dta", clear
isid farmid
gen double bias=mean_boot_te-te_original
gen double te_bc=te_original-bias
assert ci_lower<=ci_upper
summarize te_original te_bc ci_lower ci_upper
* Do not silently truncate bias-corrected scores; inspect and report anomalies.
