* Teaching draft; not execution-tested. Check installed package documentation and output definitions.
version 17.0
clear all
set more off
set seed 13579
set obs 1000
gen long farmid = ceil(_n/5)
bysort farmid: gen int year = 2017 + _n
by farmid: gen byte region = ceil(runiform()*3) if _n==1
by farmid: replace region=region[1]
by farmid: gen double education=runiform(6,18) if _n==1
by farmid: replace education=education[1]
gen double rain=max(1,800+rnormal(0,150))
gen double labor=exp(rnormal(ln(20),.25))
gen double capital=exp(rnormal(ln(50),.25))
gen double ln_l=ln(labor)
gen double ln_k=ln(capital)
gen double ln_l2=ln_l^2
gen double ln_k2=ln_k^2
gen double ln_lk=ln_l*ln_k
gen double u=abs(rnormal(0,.3))
gen double v=rnormal(0,.15)
gen double yield=exp(2.5+.4*ln_l+.3*ln_k-.05*ln_l2-.04*ln_k2+.06*ln_lk-u+v)
gen double wage=max(1,120+20*(region-1)+rnormal(0,10))
gen double rental=max(1,300+50*(region-1)+rnormal(0,20))
gen double total_cost=wage*labor+rental*capital
isid farmid year
xtset farmid year
assert labor>0 & capital>0 & yield>0 & wage>0 & rental>0
save "farm_data.dta", replace
