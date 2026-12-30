* Monthly completed cases (Salidas), January 2021-December 2024
* Run from the directory containing the CSV files.

clear all
set more off
capture log close
log using "Construccion_Salidas.log", text replace

* Source extract compiled from the original CatSalut monthly workbooks.
* The source row and immediately preceding month's source row are identified
* in source_snapshot.csv, independently of the prepared analytical panel.
import delimited using "source_snapshot.csv", clear case(preserve) encoding("utf-8")
isid domain panel_id Trend
tempfile fuente
save `fuente'

* Register of the original exceptional values retained after review.
import delimited using "exit_reconstruction_exceptions.csv", clear case(preserve) encoding("utf-8")
keep domain panel_id Trend Salidas
rename Salidas Salidas_excepcion
isid domain panel_id Trend
tempfile excepciones
save `excepciones'

foreach dominio in outpatient diagnostic surgical {

    if "`dominio'" == "outpatient" {
        import delimited using "CExternas.csv", clear case(preserve) encoding("utf-8")
        local id HES
        local fichero CExternas
    }
    else if "`dominio'" == "diagnostic" {
        import delimited using "Pdiagnos.csv", clear case(preserve) encoding("utf-8")
        local id HPD
        local fichero Pdiagnos
    }
    else {
        import delimited using "Cirugias.csv", clear case(preserve) encoding("utf-8")
        local id HES
        local fichero Cirugias
    }

    isid `id' Trend
    generate str10 domain = "`dominio'"
    generate long panel_id = `id'
    rename Salidas Salidas_preparadas

    merge 1:1 domain panel_id Trend using `fuente', ///
        keepusing(source_cumulative source_prev_cumulative) ///
        assert(2 3) keep(3) nogen

    * January: activity accumulated since January equals monthly activity.
    generate double Salidas_estricto = source_cumulative if mod(Trend-1,12)==0

    * February-December: subtract the preceding calendar month's cumulative
    * count. A missing cumulative count produces a missing monthly value.
    replace Salidas_estricto = source_cumulative - source_prev_cumulative ///
        if mod(Trend-1,12)!=0

    * Negative differences reflect possible retrospective corrections:
    * treat them as missing in the restrictive reconstruction.
    replace Salidas_estricto = . if Salidas_estricto < 0

    * Reproduce the analytical series using the original recorded exceptions.
    * This preserves prior case-by-case decisions; no new imputation is made.
    merge 1:1 domain panel_id Trend using `excepciones', ///
        assert(1 2 3) keep(1 3) generate(excepcion)
    generate double Salidas = Salidas_estricto
    replace Salidas = Salidas_excepcion if excepcion==3

    * Check exact agreement with the originally prepared analysis file.
    assert Salidas == Salidas_preparadas
    count if excepcion==3
    display "Domain: `dominio' -- retained exceptional records: " r(N)
    drop domain panel_id Salidas_excepcion excepcion
    xtset `id' Trend
    save "`fichero'.dta", replace
}

log close
