* Teaching draft; not execution-tested. Check installed package documentation and output definitions.
* Required metafrontier_scores.dta: farmid, region, te_group, te_meta.
* Use consistent input/output orientation and a common enveloping metafrontier.
use "metafrontier_scores.dta", clear
isid farmid
assert te_group>0 & te_group<=1
assert te_meta>0 & te_meta<=1
assert te_meta<=te_group+1e-8
gen double tgr=te_meta/te_group
assert abs(te_meta-te_group*tgr)<1e-8
bysort region: summarize tgr
