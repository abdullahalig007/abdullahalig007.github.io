* Teaching draft; not execution-tested.
********************************************************************************
* GEOSPATIAL MAPPING TEMPLATE
********************************************************************************
shp2dta using "$gis_data/india_adm2.shp", database(india_db) coord(india_coord) genid(id) replace
use "$data_transform/analysis_ready.dta", clear
merge m:1 district using "india_db.dta", keepusing(id) nogen

spmap income using "india_coord.dta", id(id) ///
    fcolor(Blues) clmethod(quantile) clnumber(5) ///
    title("Income by District") legend(pos(4))
graph export "$output/income_map.pdf", replace
