cd "C:\Users\dwwaites\Box\388 Projects\Data Assignment 3"

clear
cap log close
log using datassignment3, replace

//Prepare Chat
use "chat.dta", clear
keep if inrange(year, 1970, 2000)

//Rename Countries 
recast str80 country_name

replace country_name = "Bolivia (Plurinational State of)" if country_name == "Bolivia"
replace country_name = "Bosnia and Herzegovina" if country_name == "Bosnia-Herzegovina"
replace country_name = "Myanmar" if country_name == "Burma"
replace country_name = "China, Hong Kong SAR" if country_name == "Hong Kong"
replace country_name = "Iran (Islamic Republic of)" if country_name == "Iran"
replace country_name = "Côte d'Ivoire" if country_name == "Ivory Coast"
replace country_name = "Lao People's DR" if country_name == "Laos"
replace country_name = "North Macedonia" if country_name == "Macedonia"
replace country_name = "Republic of Moldova" if country_name == "Moldova"
replace country_name = "Russian Federation" if country_name == "Russia"
replace country_name = "Slovakia" if country_name == "Slovak Republic"
replace country_name = "Republic of Korea" if country_name == "South Korea"
replace country_name = "Eswatini" if country_name == "Swaziland"
replace country_name = "Syrian Arab Republic" if country_name == "Syria"
replace country_name = "Venezuela (Bolivarian Republic of)" if country_name == "Venezuala"
replace country_name = "Viet Nam" if country_name == "Vietnam"

replace country_name = "Congo" if country_name == "Republic of the Congo"
replace country_name = "D.R. of the Congo" if country_name == "Democratic Republic of the Congo"

save "chat_clean.dta", replace

//Prepare PWT and merge
use "pwt1001.dta", clear
keep if inrange(year, 1970, 2000)
rename country country_name

merge 1:1 country_name year using "chat_clean.dta"
keep if _merge == 3

//Create growth variables
local tech ag_tractor elecprod telephone tv vehicle_car
local growth g_gdppc g_ag_tractor g_elecprod g_telephone g_tv g_vehicle_car

gen double gdppc = rgdpna / pop if pop > 0 & pop < .
keep countrycode year pop gdppc hc `tech'

reshape wide pop gdppc hc `tech', i(countrycode) j(year)

foreach x in gdppc `tech' {
    forvalues t = 1970/1999 {
        local next = `t' + 1
        gen double g_`x'`t' = 100 * (`x'`next' / `x'`t' - 1) ///
            if `x'`t' > 0 & `x'`t' < .
    }
}

reshape long pop gdppc hc `tech' `growth', i(countrycode) j(year)

keep if inrange(year, 1970, 1999)

count if !missing(g_gdppc, g_ag_tractor, g_elecprod, ///
    g_telephone, g_tv, g_vehicle_car)

summarize `growth'

* Identify developed countries
gen byte developed = inlist(countrycode, "FRA", "DEU", "ITA", "JPN", "GBR", "USA")
label define devlbl 0 "Non-developed" 1 "Developed"
label values developed devlbl

* Check which countries are in the developed group
tab countrycode if developed == 1

* Calculate population-weighted average growth by group and year
preserve
collapse (mean) g_gdppc g_ag_tractor g_elecprod g_telephone g_tv ///
    g_vehicle_car [aw=pop], by(developed year)

list developed year g_gdppc g_ag_tractor g_elecprod g_telephone g_tv ///
    g_vehicle_car, sepby(developed)
	
collapse (mean) g_gdppc g_ag_tractor g_elecprod g_telephone g_tv ///
    g_vehicle_car, by(developed)

label variable developed     "Development group"
label variable g_gdppc       "Real GDP per capita growth (%)"
label variable g_ag_tractor  "Agricultural tractor growth (%)"
label variable g_elecprod    "Electricity production growth (%)"
label variable g_telephone   "Fixed telephone line growth (%)"
label variable g_tv          "Television set growth (%)"
label variable g_vehicle_car "Passenger car growth (%)"

table (var) (developed), ///
    statistic(mean g_gdppc g_ag_tractor g_elecprod g_telephone g_tv g_vehicle_car) ///
    nototals nformat(%9.2f)
restore

//Data part of the writeup
sum

dtable g_gdppc g_ag_tractor g_elecprod g_telephone g_tv ///
    g_vehicle_car hc, ///
    nosample ///
    continuous(, statistics(count mean sd min max)) ///
    title("Summary Statistics")
collect layout (var) (result[count mean sd min max])
collect label levels result ///
    count "N" mean "Mean" sd "Standard deviation" ///
    min "Minimum" max "Maximum", modify
collect style header result, level(label)
collect style cell result[count], nformat(%9.0f)
collect style cell result[mean sd min max], nformat(%9.2f)
collect export "summary_statistics.pdf", replace

//Plots 
preserve

collapse (mean) g_gdppc [aw=pop], by(developed year)

twoway ///
    (line g_gdppc year if developed == 0, sort lcolor(navy) lwidth(medthick)) ///
    (line g_gdppc year if developed == 1, sort lcolor(maroon) lpattern(dash) lwidth(medthick)), ///
    title("GDP per capita growth by development group") ///
    xtitle("Year") ///
    ytitle("Population-weighted growth rate (%)") ///
    legend(order(1 "Non-developed" 2 "Developed") rows(1)) ///
    note("Each year's growth rate is from year t to t+1.")

restore

local techgrowth g_ag_tractor g_elecprod g_telephone g_tv g_vehicle_car
local scatterlist

foreach x of local techgrowth {
    twoway scatter g_gdppc `x', ///
        title("GDP per capita growth vs. `x' growth") ///
        xtitle("`x' growth (%)") ///
        ytitle("GDP per capita growth (%)") ///
        name(scatter_`x', replace)

    local scatterlist `scatterlist' scatter_`x'
}

graph combine `scatterlist', ///
    cols(2) ///
    title("GDP per capita and technology growth")



//Analysis 
encode countrycode, gen(country_id)
reg g_gdppc g_ag_tractor g_elecprod g_telephone g_tv g_vehicle_car hc i.country_id i.year
test g_ag_tractor g_elecprod g_telephone g_tv g_vehicle_car




log close 