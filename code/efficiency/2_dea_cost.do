* Teaching draft; not execution-tested. Check installed package documentation and output definitions.
* Obtain farm-specific minimum cost from a cost-minimising DEA linear programme:
* min_lambda w_i'X lambda subject to Y lambda >= y_i,
* lambda >= 0 and sum(lambda)=1 (VRS).
* Required file: cost_scores.dta with farmid, min_cost, total_cost, te_tech.
* Technical efficiency must be input-oriented under the same technology.
use "cost_scores.dta", clear
isid farmid
assert total_cost>0 & min_cost>0
assert te_tech>0 & te_tech<=1
gen double ce=min_cost/total_cost
assert ce<=te_tech+1e-8
gen double ae=ce/te_tech
summarize te_tech ce ae, detail
