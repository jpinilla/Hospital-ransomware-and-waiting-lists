* Tables S5 and S6, using the supplied input data.
clear all
set more off
capture log close
log using "Descriptive_tables.log", text replace

* S5: December cumulative exits at the affected hospital across all categories.
import delimited using "source_snapshot.csv", clear case(preserve) encoding("utf-8")
keep if domain == "outpatient" & provider_id == 2 & mod(Trend,12)==0
generate year = 2020 + Trend/12
collapse (sum) catsalut_completed=source_cumulative, by(year)
merge 1:1 year using "annual_hospital_activity.dta", assert(3) nogen
generate wl_ratio = 100*catsalut_completed/first_outpatient
generate followup_ratio = followup_outpatient/first_outpatient
list, noobs
export delimited using "Table_S5_annual_values.csv", replace
* Use unrounded values to calculate changes (ratio in percentage points).
foreach y in first_outpatient catsalut_completed wl_ratio followup_outpatient scheduled_surgery urgent_surgery emergency_visits conventional_discharges day_hospital_activity {
    quietly summarize `y' if year == 2022
    local v22 = r(mean)
    quietly summarize `y' if year == 2024
    local v24 = r(mean)
    if "`y'" == "wl_ratio" {
        display "`y' (pp): " `v24' - `v22'
    }
    else {
        display "`y' (%): " 100*(`v24'/`v22'-1)
    }
}

* S6: unadjusted means in the corresponding main outpatient samples.
use "CExternas.dta", clear
keep if Espe_ID != 3
replace Salidas = . if Salidas < 0
generate byte clinic = Hosp_ID == 2
generate byte period = cond(Trend <= 26, 1, cond(Trend <= 36, 2, 3))
collapse (mean) Salidas Pacientes Temps (count) N_exits=Salidas N_patients=Pacientes N_wait=Temps, by(clinic period)
assert _N == 6
list, noobs
export delimited using "Table_S6_unadjusted_means.csv", replace
log close
