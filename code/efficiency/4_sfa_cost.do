* Teaching draft; not execution-tested. Check installed package documentation and output definitions.
version 17.0
use "farm_data.dta", clear
keep if year==2022
* Normalise cost and the wage by the rental price to impose price homogeneity.
gen double ln_c_r=ln(total_cost/rental)
gen double ln_y=ln(yield)
gen double ln_w_r=ln(wage/rental)
gen double y2=ln_y^2
gen double w2=ln_w_r^2
gen double yw=ln_y*ln_w_r
frontier ln_c_r ln_y ln_w_r y2 w2 yw, cost distribution(hnormal)
predict double ce_sfa, te
summarize ce_sfa, detail
* Check monotonicity, concavity and the prediction convention before interpretation.
