* CExternas: original Stata estimation and period contrasts.
* Run Construccion_Salidas.do first.
clear all
set more off
capture log close
log using "CExternas.log", text replace
use "CExternas.dta", clear
replace Salidas = . if Salidas < 0

/* # Consultas externas */

xtset HES Trend

/* Salidas de de la lista de espera */

* ============================================================
* 1. ESTIMACION DEL MODELO DID
* ============================================================

xtdidregress (Salidas) (treated) if Espe_ID != 3, group(HES) time(Trend)

estimates store DID_Cexterna

estat ptrends
estat granger

* Modelo dinamico incluyendo enero de 2021
estat grangerplot, nleads(26) nlags(21) verbose post
graph export "Figure_1_Stata.png", width(3600) replace

estimates store Figure1_Export_Model
* Export the newly estimated Figure 1 coefficients and intervals.
* The archived Excel export is retained only for an independent comparison.
tempname fig
postfile `fig' str12 term double estimate ci_low ci_high using "Figure_data_recalculated.dta", replace
forvalues j = 26(-1)2 {
    quietly lincom _lead`j', level(95)
    post `fig' ("_lead`j'") (r(estimate)) (r(lb)) (r(ub))
}
forvalues j = 0/21 {
    quietly lincom _lag`j', level(95)
    post `fig' ("_lag`j'") (r(estimate)) (r(lb)) (r(ub))
}
postclose `fig'
preserve
use "Figure_data_recalculated.dta", clear
assert _N == 47
export delimited using "Figure_data_recalculated.csv", replace
restore
estimates restore Figure1_Export_Model


estimates store EventStudy_Cexterna


* ============================================================
* 2. CONSTRUIR COMBINACIONES LINEALES POR PERIODOS
* ============================================================

local pre2021
local pre2022
local post2023
local post2024

local test2021
local test2022
local test2023
local test2024

* Enero-diciembre de 2021
forvalues j = 26(-1)15 {
    local pre2021 `pre2021' + _b[_lead`j']
    local test2021 `test2021' _lead`j'
}

* Enero-diciembre de 2022
forvalues j = 14(-1)3 {
    local pre2022 `pre2022' + _b[_lead`j']
    local test2022 `test2022' _lead`j'
}

* Marzo-diciembre de 2023
forvalues j = 0/9 {
    local post2023 `post2023' + _b[_lag`j']
    local test2023 `test2023' _lag`j'
}

* Enero-diciembre de 2024
forvalues j = 10/21 {
    local post2024 `post2024' + _b[_lag`j']
    local test2024 `test2024' _lag`j'
}


* ============================================================
* 3. CONTRASTES DE LOS COEFICIENTES MEDIOS
* H0: coeficiente medio del periodo = 0
* ============================================================

display "ENERO-DICIEMBRE 2021"
lincom (0 `pre2021') / 12, level(95)

display "ENERO-DICIEMBRE 2022"
lincom (0 `pre2022') / 12, level(95)

display "ENERO-FEBRERO 2023"
lincom _b[_lead2] / 2, level(95)

display "MARZO-DICIEMBRE 2023"
lincom (0 `post2023') / 10, level(95)

display "ENERO-DICIEMBRE 2024"
lincom (0 `post2024') / 12, level(95)


* ============================================================
* 4. CONTRASTES CONJUNTOS DE WALD POR PERIODOS
* H0: todos los coeficientes del periodo son iguales a cero
* ============================================================

local wald2021
local wald2022
local wald2023
local wald2024

* Enero-diciembre de 2021
forvalues j = 26(-1)15 {
    local wald2021 `wald2021' (_b[_lead`j'] = 0)
}

* Enero-diciembre de 2022
forvalues j = 14(-1)3 {
    local wald2022 `wald2022' (_b[_lead`j'] = 0)
}

* Marzo-diciembre de 2023
forvalues j = 0/9 {
    local wald2023 `wald2023' (_b[_lag`j'] = 0)
}

* Enero-diciembre de 2024
forvalues j = 10/21 {
    local wald2024 `wald2024' (_b[_lag`j'] = 0)
}


* CONTRASTES CONJUNTOS

display "CONTRASTE CONJUNTO 2021"
test `wald2021'

display "CONTRASTE CONJUNTO 2022"
test `wald2022'

display "CONTRASTE ENERO-FEBRERO 2023"
test (_b[_lead2] = 0)

display "CONTRASTE CONJUNTO MARZO-DICIEMBRE 2023"
test `wald2023'

display "CONTRASTE CONJUNTO 2024"
test `wald2024'


* ============================================================
* 5. CONTRASTES DE IGUALDAD ENTRE PERIODOS
* ============================================================

display "DIFERENCIA: 2022 - 2021"

lincom (0 `pre2022') / 12 - ///
       (0 `pre2021') / 12, level(95)


display "DIFERENCIA: POST2023 - 2022"

lincom (0 `post2023') / 10 - ///
       (0 `pre2022') / 12, level(95)


display "DIFERENCIA: 2024 - 2022"

lincom (0 `post2024') / 12 - ///
       (0 `pre2022') / 12, level(95)


display "DIFERENCIA: 2024 - POST2023"

lincom (0 `post2024') / 12 - ///
       (0 `post2023') / 10, level(95)


* ============================================================
* 6. PERIODO PREINTERVENCION COMPLETO
* Enero 2021 - febrero 2023 (26 meses)
* ============================================================

display "COEFICIENTE MEDIO PREINTERVENCION"

lincom (0 `pre2021' `pre2022' + _b[_lead2]) / 26, ///
    level(95)

display "CONTRASTE CONJUNTO PREINTERVENCION"

test `wald2021' `wald2022' (_b[_lead2] = 0)


* ============================================================
* 7. PERIODO POSTINTERVENCION COMPLETO
* Marzo 2023 - diciembre 2024 (22 meses)
* ============================================================

display "COEFICIENTE MEDIO POSTINTERVENCION"

lincom (0 `post2023' `post2024') / 22, level(95)

display "CONTRASTE CONJUNTO POSTINTERVENCION"

test `wald2023' `wald2024'


* ============================================================
* 8. DIFERENCIAS MEDIAS POST - PREINTERVENCION
* ============================================================

display "DIFERENCIA MEDIA POST2023 - PRE"

lincom (0 `post2023') / 10 - ///
       (0 `pre2021' `pre2022' + _b[_lead2]) / 26, ///
       level(95)


display "DIFERENCIA MEDIA 2024 - PRE"

lincom (0 `post2024') / 12 - ///
       (0 `pre2021' `pre2022' + _b[_lead2]) / 26, ///
       level(95)


display "DIFERENCIA MEDIA POST - PRE"

lincom (0 `post2023' `post2024') / 22 - ///
       (0 `pre2021' `pre2022' + _b[_lead2]) / 26, ///
       level(95)

/*********************************************************************/	   
	   
/* Total pacientes en lista de espera */

* ============================================================
* 1. ESTIMACION DEL MODELO DID
* ============================================================

xtdidregress (Pacientes) (treated) if Espe_ID != 3, group(HES) time(Trend)

estimates store DID_Cexterna

estat ptrends
estat granger

* Modelo dinamico incluyendo enero de 2021
estat grangerplot, nleads(26) nlags(21) verbose post

estimates store EventStudy_Cexterna


* ============================================================
* 2. CONSTRUIR COMBINACIONES LINEALES POR PERIODOS
* ============================================================

local pre2021
local pre2022
local post2023
local post2024

local test2021
local test2022
local test2023
local test2024

* Enero-diciembre de 2021
forvalues j = 26(-1)15 {
    local pre2021 `pre2021' + _b[_lead`j']
    local test2021 `test2021' _lead`j'
}

* Enero-diciembre de 2022
forvalues j = 14(-1)3 {
    local pre2022 `pre2022' + _b[_lead`j']
    local test2022 `test2022' _lead`j'
}

* Marzo-diciembre de 2023
forvalues j = 0/9 {
    local post2023 `post2023' + _b[_lag`j']
    local test2023 `test2023' _lag`j'
}

* Enero-diciembre de 2024
forvalues j = 10/21 {
    local post2024 `post2024' + _b[_lag`j']
    local test2024 `test2024' _lag`j'
}


* ============================================================
* 3. CONTRASTES DE LOS COEFICIENTES MEDIOS
* H0: coeficiente medio del periodo = 0
* ============================================================

display "ENERO-DICIEMBRE 2021"
lincom (0 `pre2021') / 12, level(95)

display "ENERO-DICIEMBRE 2022"
lincom (0 `pre2022') / 12, level(95)

display "ENERO-FEBRERO 2023"
lincom _b[_lead2] / 2, level(95)

display "MARZO-DICIEMBRE 2023"
lincom (0 `post2023') / 10, level(95)

display "ENERO-DICIEMBRE 2024"
lincom (0 `post2024') / 12, level(95)


* ============================================================
* 4. CONTRASTES CONJUNTOS DE WALD POR PERIODOS
* H0: todos los coeficientes del periodo son iguales a cero
* ============================================================

local wald2021
local wald2022
local wald2023
local wald2024

* Enero-diciembre de 2021
forvalues j = 26(-1)15 {
    local wald2021 `wald2021' (_b[_lead`j'] = 0)
}

* Enero-diciembre de 2022
forvalues j = 14(-1)3 {
    local wald2022 `wald2022' (_b[_lead`j'] = 0)
}

* Marzo-diciembre de 2023
forvalues j = 0/9 {
    local wald2023 `wald2023' (_b[_lag`j'] = 0)
}

* Enero-diciembre de 2024
forvalues j = 10/21 {
    local wald2024 `wald2024' (_b[_lag`j'] = 0)
}


* CONTRASTES CONJUNTOS

display "CONTRASTE CONJUNTO 2021"
test `wald2021'

display "CONTRASTE CONJUNTO 2022"
test `wald2022'

display "CONTRASTE ENERO-FEBRERO 2023"
test (_b[_lead2] = 0)

display "CONTRASTE CONJUNTO MARZO-DICIEMBRE 2023"
test `wald2023'

display "CONTRASTE CONJUNTO 2024"
test `wald2024'


* ============================================================
* 5. CONTRASTES DE IGUALDAD ENTRE PERIODOS
* ============================================================

display "DIFERENCIA: 2022 - 2021"

lincom (0 `pre2022') / 12 - ///
       (0 `pre2021') / 12, level(95)


display "DIFERENCIA: POST2023 - 2022"

lincom (0 `post2023') / 10 - ///
       (0 `pre2022') / 12, level(95)


display "DIFERENCIA: 2024 - 2022"

lincom (0 `post2024') / 12 - ///
       (0 `pre2022') / 12, level(95)


display "DIFERENCIA: 2024 - POST2023"

lincom (0 `post2024') / 12 - ///
       (0 `post2023') / 10, level(95)


* ============================================================
* 6. PERIODO PREINTERVENCION COMPLETO
* Enero 2021 - febrero 2023 (26 meses)
* ============================================================

display "COEFICIENTE MEDIO PREINTERVENCION"

lincom (0 `pre2021' `pre2022' + _b[_lead2]) / 26, ///
    level(95)

display "CONTRASTE CONJUNTO PREINTERVENCION"

test `wald2021' `wald2022' (_b[_lead2] = 0)


* ============================================================
* 7. PERIODO POSTINTERVENCION COMPLETO
* Marzo 2023 - diciembre 2024 (22 meses)
* ============================================================

display "COEFICIENTE MEDIO POSTINTERVENCION"

lincom (0 `post2023' `post2024') / 22, level(95)

display "CONTRASTE CONJUNTO POSTINTERVENCION"

test `wald2023' `wald2024'


* ============================================================
* 8. DIFERENCIAS MEDIAS POST - PREINTERVENCION
* ============================================================

display "DIFERENCIA MEDIA POST2023 - PRE"

lincom (0 `post2023') / 10 - ///
       (0 `pre2021' `pre2022' + _b[_lead2]) / 26, ///
       level(95)


display "DIFERENCIA MEDIA 2024 - PRE"

lincom (0 `post2024') / 12 - ///
       (0 `pre2021' `pre2022' + _b[_lead2]) / 26, ///
       level(95)


display "DIFERENCIA MEDIA POST - PRE"

lincom (0 `post2023' `post2024') / 22 - ///
       (0 `pre2021' `pre2022' + _b[_lead2]) / 26, ///
       level(95)
	   
	   
/*********************************************************************/	   
	   
/* Tiempo medio en lista de espera */

* ============================================================
* 1. ESTIMACION DEL MODELO DID
* ============================================================

xtdidregress (Temps) (treated) if Espe_ID != 3, group(HES) time(Trend)

estimates store DID_Cexterna

estat ptrends
estat granger

* Modelo dinamico incluyendo enero de 2021
estat grangerplot, nleads(26) nlags(21) verbose post

estimates store EventStudy_Cexterna


* ============================================================
* 2. CONSTRUIR COMBINACIONES LINEALES POR PERIODOS
* ============================================================

local pre2021
local pre2022
local post2023
local post2024

local test2021
local test2022
local test2023
local test2024

* Enero-diciembre de 2021
forvalues j = 26(-1)15 {
    local pre2021 `pre2021' + _b[_lead`j']
    local test2021 `test2021' _lead`j'
}

* Enero-diciembre de 2022
forvalues j = 14(-1)3 {
    local pre2022 `pre2022' + _b[_lead`j']
    local test2022 `test2022' _lead`j'
}

* Marzo-diciembre de 2023
forvalues j = 0/9 {
    local post2023 `post2023' + _b[_lag`j']
    local test2023 `test2023' _lag`j'
}

* Enero-diciembre de 2024
forvalues j = 10/21 {
    local post2024 `post2024' + _b[_lag`j']
    local test2024 `test2024' _lag`j'
}


* ============================================================
* 3. CONTRASTES DE LOS COEFICIENTES MEDIOS
* H0: coeficiente medio del periodo = 0
* ============================================================

display "ENERO-DICIEMBRE 2021"
lincom (0 `pre2021') / 12, level(95)

display "ENERO-DICIEMBRE 2022"
lincom (0 `pre2022') / 12, level(95)

display "ENERO-FEBRERO 2023"
lincom _b[_lead2] / 2, level(95)

display "MARZO-DICIEMBRE 2023"
lincom (0 `post2023') / 10, level(95)

display "ENERO-DICIEMBRE 2024"
lincom (0 `post2024') / 12, level(95)


* ============================================================
* 4. CONTRASTES CONJUNTOS DE WALD POR PERIODOS
* H0: todos los coeficientes del periodo son iguales a cero
* ============================================================

local wald2021
local wald2022
local wald2023
local wald2024

* Enero-diciembre de 2021
forvalues j = 26(-1)15 {
    local wald2021 `wald2021' (_b[_lead`j'] = 0)
}

* Enero-diciembre de 2022
forvalues j = 14(-1)3 {
    local wald2022 `wald2022' (_b[_lead`j'] = 0)
}

* Marzo-diciembre de 2023
forvalues j = 0/9 {
    local wald2023 `wald2023' (_b[_lag`j'] = 0)
}

* Enero-diciembre de 2024
forvalues j = 10/21 {
    local wald2024 `wald2024' (_b[_lag`j'] = 0)
}


* CONTRASTES CONJUNTOS

display "CONTRASTE CONJUNTO 2021"
test `wald2021'

display "CONTRASTE CONJUNTO 2022"
test `wald2022'

display "CONTRASTE ENERO-FEBRERO 2023"
test (_b[_lead2] = 0)

display "CONTRASTE CONJUNTO MARZO-DICIEMBRE 2023"
test `wald2023'

display "CONTRASTE CONJUNTO 2024"
test `wald2024'


* ============================================================
* 5. CONTRASTES DE IGUALDAD ENTRE PERIODOS
* ============================================================

display "DIFERENCIA: 2022 - 2021"

lincom (0 `pre2022') / 12 - ///
       (0 `pre2021') / 12, level(95)


display "DIFERENCIA: POST2023 - 2022"

lincom (0 `post2023') / 10 - ///
       (0 `pre2022') / 12, level(95)


display "DIFERENCIA: 2024 - 2022"

lincom (0 `post2024') / 12 - ///
       (0 `pre2022') / 12, level(95)


display "DIFERENCIA: 2024 - POST2023"

lincom (0 `post2024') / 12 - ///
       (0 `post2023') / 10, level(95)


* ============================================================
* 6. PERIODO PREINTERVENCION COMPLETO
* Enero 2021 - febrero 2023 (26 meses)
* ============================================================

display "COEFICIENTE MEDIO PREINTERVENCION"

lincom (0 `pre2021' `pre2022' + _b[_lead2]) / 26, ///
    level(95)

display "CONTRASTE CONJUNTO PREINTERVENCION"

test `wald2021' `wald2022' (_b[_lead2] = 0)


* ============================================================
* 7. PERIODO POSTINTERVENCION COMPLETO
* Marzo 2023 - diciembre 2024 (22 meses)
* ============================================================

display "COEFICIENTE MEDIO POSTINTERVENCION"

lincom (0 `post2023' `post2024') / 22, level(95)

display "CONTRASTE CONJUNTO POSTINTERVENCION"

test `wald2023' `wald2024'


* ============================================================
* 8. DIFERENCIAS MEDIAS POST - PREINTERVENCION
* ============================================================

display "DIFERENCIA MEDIA POST2023 - PRE"

lincom (0 `post2023') / 10 - ///
       (0 `pre2021' `pre2022' + _b[_lead2]) / 26, ///
       level(95)


display "DIFERENCIA MEDIA 2024 - PRE"

lincom (0 `post2024') / 12 - ///
       (0 `pre2021' `pre2022' + _b[_lead2]) / 26, ///
       level(95)


display "DIFERENCIA MEDIA POST - PRE"

lincom (0 `post2023' `post2024') / 22 - ///
       (0 `pre2021' `pre2022' + _b[_lead2]) / 26, ///
       level(95)

log close
