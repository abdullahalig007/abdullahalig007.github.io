* Teaching draft; not execution-tested. Check installed package documentation and output definitions.
* Luenberger indicator uses directional distance functions.
* The direction vector, reference technology and sign convention must be documented.
use "farm_data.dta", clear
isid farmid year
xtset farmid year
* Select and verify a solver before estimating directional distances.
* No package-specific command is asserted here without verification.
