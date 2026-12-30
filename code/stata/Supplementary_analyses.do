* Comment 2: outpatient trajectories and leave-one-control-provider-out estimates
* Run Construccion_Salidas.do first.
clear all
set more off
capture log close
log using "Supplementary_analyses.log", text replace
use "CExternas.dta", clear
keep if Espe_ID != 3
replace Salidas = . if Salidas < 0
isid HES Trend
xtset HES Trend

* Reproduce full-sample point estimates and omission checks.
* OLS with HES and Trend fixed effects gives the same point estimates as
* xtdidregress in this common-treatment-date design. No inference is reported.
tempname out
postfile `out' int omitted_provider double exits patients waitdays using "Comment2_omission_results.dta", replace
foreach h in 0 1 3 4 5 6 7 8 {
    quietly regress Salidas treated i.HES i.Trend if Hosp_ID != `h'
    local b1 = _b[treated]
    quietly regress Pacientes treated i.HES i.Trend if Hosp_ID != `h'
    local b2 = _b[treated]
    quietly regress Temps treated i.HES i.Trend if Hosp_ID != `h'
    local b3 = _b[treated]
    post `out' (`h') (`b1') (`b2') (`b3')
}
postclose `out'
preserve
use "Comment2_omission_results.dta", clear
format exits patients waitdays %10.3f
list, noobs
export delimited using "Comment2_omission_results.csv", replace
restore

* Figure S2: observed trajectories using the complete outpatient dataset
* (all available specialties, including general surgery).
* These descriptive means are not restricted to the main model sample.
use "CExternas.dta", clear
replace Salidas = . if Salidas < 0
generate byte clinic = Hosp_ID == 2
collapse (mean) Valor=Salidas (count) n_categories=Salidas, by(clinic Trend)
generate Fecha = dofm(tm(2021m1) + Trend - 1)
format Fecha %tdCCYY-NN-DD
generate str17 Serie = cond(clinic==1, "Hospital treated", "Control providers")
gsort -clinic Trend
* Recalculated Excel input for checking against the original Figura_S2.xlsx.
* The original Excel file supplied with the R script is left unchanged.
export excel Fecha Valor Serie using "Figura_S2_recalculated.xlsx", ///
    firstrow(variables) replace


* ============================================================
* Table S3: hospital-level DiD and synthetic DiD
* ============================================================

use "CExternas.dta", clear
drop if Hosp_ID == 1

* Equivalent to calculating tabstat (mean) by Trend separately for each
* provider, as in the original analysis. Use all available specialties.
collapse (mean) Salidas Pacientes Temps, by(Hosp_ID Trend)
generate byte treated = Hosp_ID == 2 & Trend >= 27
isid Hosp_ID Trend
assert _N == 336
assert !missing(Salidas,Pacientes,Temps)
xtset Hosp_ID Trend

xtdidregress (Salidas) (treated), group(Hosp_ID) time(Trend)
xtdidregress (Pacientes) (treated), group(Hosp_ID) time(Trend)
xtdidregress (Temps) (treated), group(Hosp_ID) time(Trend)


* Reproduce hospital-level SDID and report outcome-specific weights and series.
* Install sdid once before running (ssc install sdid).
which sdid
foreach outcome in Salidas Pacientes Temps {
    sdid `outcome' Hosp_ID Trend treated, method(sdid) vce(placebo) seed(12345) reps(1000)
    matrix list e(omega)
    matrix list e(lambda)
    matrix list e(series)
}

* Fixed-composition sensitivity requested during revision:
* retain provider-specialty combinations complete in all three outcomes
* during all 48 months. The original aggregation includes general surgery.
use "CExternas.dta", clear
drop if Hosp_ID == 1
isid Hosp_ID Espe_ID Trend
assert inrange(Trend,1,48)
bysort Hosp_ID Espe_ID: egen n_complete = total(!missing(Salidas,Pacientes,Temps))
keep if n_complete == 48
tabulate Hosp_ID Espe_ID if Trend == 1
collapse (mean) Salidas Pacientes Temps (count) n_specialties=Salidas, by(Hosp_ID Trend)
generate byte treated = Hosp_ID == 2 & Trend >= 27
isid Hosp_ID Trend
assert _N == 336
assert !missing(Salidas,Pacientes,Temps)
tabstat n_specialties, by(Hosp_ID) statistics(min max)
xtset Hosp_ID Trend
foreach outcome in Salidas Pacientes Temps {
    xtdidregress (`outcome') (treated), group(Hosp_ID) time(Trend)
    sdid `outcome' Hosp_ID Trend treated, method(sdid) vce(noinference)
}

* ============================================================
* Table S4: original and restrictive construction of monthly exits
* ============================================================

use "CExternas.dta", clear
replace Salidas = . if Salidas < 0
xtset HES Trend
xtdidregress (Salidas) (treated) if Espe_ID != 3, group(HES) time(Trend)
xtdidregress (Salidas_estricto) (treated) if Espe_ID != 3, group(HES) time(Trend)

use "Pdiagnos.dta", clear
xtset HPD Trend
xtdidregress (Salidas) (treated), group(HPD) time(Trend)
xtdidregress (Salidas_estricto) (treated), group(HPD) time(Trend)

use "Cirugias.dta", clear
xtset HES Trend
xtdidregress (Salidas) (treated) ///
    if !inlist(Grup_ID,41,87,90) & HES != 200086, group(HES) time(Trend)
xtdidregress (Salidas_estricto) (treated) ///
    if !inlist(Grup_ID,41,87,90) & HES != 200086, group(HES) time(Trend)

log close
