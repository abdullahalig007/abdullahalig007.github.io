* Teaching draft; not execution-tested. Check installed package documentation and output definitions.
* Battese-Coelli (1995): time-varying inefficiency effects, not a persistent/transient decomposition.
use "farm_data.dta", clear
isid farmid year
xtset farmid year
gen double ln_y=ln(yield)
* Review the installed sfpanel package's help for BC95 syntax and predictions.
which sfpanel
help sfpanel
* Specify inefficiency covariates only after confirming syntax.
* Do not multiply alternative predictions as if they were distinct components.
