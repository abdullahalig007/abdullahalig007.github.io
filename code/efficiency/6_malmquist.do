* Teaching draft; not execution-tested. Check installed package documentation and output definitions.
* Malmquist decomposition: import matched positive index outputs from a documented solver.
* Required malmq_out.dta variables: farmid, year, tfpch, ec, tc.
use "malmq_out.dta", clear
isid farmid year
assert tfpch>0 & ec>0 & tc>0
assert abs(tfpch-ec*tc)<1e-6*max(1,abs(tfpch))
bysort year: summarize tfpch ec tc
