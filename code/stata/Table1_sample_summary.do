* Supplemental Table 1 sample summary; main estimates and diagnostics
* are in the three original domain-specific logs.
clear all
set more off
capture log close
log using "Table1_sample_summary.log", text replace
tempname out
postfile `out' str12 domain str16 outcome long observations panels treated_panels control_panels double treated_pre control_pre using "Table1_sample_summary.dta", replace
foreach domain in outpatient diagnostic surgical {
    if "`domain'" == "outpatient" {
        use "CExternas.dta", clear
        keep if Espe_ID != 3
        replace Salidas = . if Salidas < 0
        local id HES
    }
    else if "`domain'" == "diagnostic" {
        use "Pdiagnos.dta", clear
        local id HPD
    }
    else {
        use "Cirugias.dta", clear
        keep if !inlist(Grup_ID,41,87,90) & HES != 200086
        local id HES
    }
    xtset `id' Trend
    foreach y in Salidas Pacientes Temps {
        quietly xtdidregress (`y') (treated), group(`id') time(Trend)
        generate byte es = e(sample)
        bysort `id': egen byte ever_treated = max(treated*es)
        egen byte tag = tag(`id') if es
        quietly count if es
        local n = r(N)
        quietly count if tag == 1
        local panels = r(N)
        quietly count if tag == 1 & ever_treated == 1
        local treated = r(N)
        local untreated = `panels' - `treated'
        quietly summarize `y' if es & Trend <= 26 & ever_treated == 1
        local m1 = r(mean)
        quietly summarize `y' if es & Trend <= 26 & Hosp_ID != 2
        local m0 = r(mean)
        post `out' ("`domain'") ("`y'") (`n') (`panels') (`treated') (`untreated') (`m1') (`m0')
        drop es ever_treated tag
    }
}
postclose `out'
use "Table1_sample_summary.dta", clear
list, noobs
export delimited using "Table1_sample_summary.csv", replace
log close
