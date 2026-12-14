* Teaching draft; not execution-tested. Check installed package documentation and output definitions.
* Prepare matched input-oriented CRS and VRS DEA scores using a documented solver.
* Required file: dea_scores.dta with farmid, te_crs, te_vrs; scores on (0,1].
use "dea_scores.dta", clear
isid farmid
assert inrange(te_crs,0,1) & inrange(te_vrs,0,1)
assert te_crs>0 & te_vrs>0
assert te_crs<=te_vrs+1e-8
gen double se=te_crs/te_vrs
summarize te_crs te_vrs se, detail
