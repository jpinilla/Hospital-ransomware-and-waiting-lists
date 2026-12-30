# Hospital ransomware attack and waiting-list indicators

This package accompanies the manuscript **Hospital ransomware attack and waiting-list indicators in surgical, diagnostic, and outpatient care**. The package contains only aggregate provider–care-category–month data, scripts, reference figures/tables and diagnostic inputs; it contains no patient-level records.

### Layout

| Directory or file | Contents |
|---|---|
| `data/` | Prepared analytical CSVs, source snapshot and its literal cumulative-value tokens, original reconstruction exceptions, source discrepancies, annual hospital counts and diagram fonts. |
| `code/stata/` | Original Stata domain analyses and reconstruction, plus supplementary and descriptive analyses. |
| `code/R/` | Figure 1 and Figures S1–S2. |
| `reference/tables/` | Readable CSV reference display values for Table 1 and Tables S1–S6. These are comparison targets, not inputs to the statistical estimators. |
| `reference/figures/` | The figures embedded in the manuscript. |
| `reference/diagnostics/` | Archived Stata figure inputs, SDID weights and series, and the 207-row exception audit. |

### Requirements

1. **Stata** with `xtdidregress`, `estat ptrends`, `estat granger` and `estat grangerplot`. Install the user-written SDID command if required:
   ```stata
   ssc install sdid
   which sdid
   ```
   The master script records the installed Stata and SDID versions. The current revision uses `method(sdid) vce(placebo) seed(12345) reps(1000)` in the all-specialty hospital-level SDID models. The fixed-composition sensitivity is point estimates only (`vce(noinference)`).
2. **R** with `ggplot2`, `readxl`, and `lubridate`; base R's `grid` is used for the conceptual diagram. Install once if needed:
   ```r
   install.packages(c("ggplot2", "readxl", "lubridate"))
   ```
   Cairo graphics must be available. Install the supplied DejaVu Sans regular and bold fonts for Figure S1. Their licence is in `data/FigureS1_fonts/LICENSE.txt`.

### Run the analyses in order

Extract this directory or clone the eventual repository. Change Stata's working directory to the directory containing this README,

Runs the following do-files, in this order:

1. `Construccion_Salidas.do` — reconstruct prepared monthly exits from the source snapshot and recorded exceptional values; assert exact agreement with the analytical CSVs; construct the analysis datasets and the restrictive comparison series.
2. `Nuevo_Cexter.do` — outpatient DiD, preattack diagnostics, event-study coefficients and linear contrasts; exports the newly estimated Figure 1 data.
3. `Nuevo_Pdiagnos.do` — diagnostic-test models, diagnostics and contrasts.
4. `Nuevo_cirug.do` — elective-surgery models, diagnostics and contrasts.
5. `Table1_sample_summary.do` — outcome-specific observation and panel-unit counts, and preattack means for Table 1.
6. `Supplementary_analyses.do` — Table S2 (control-provider omission), Figure S2 data, Table S3 (hospital-level and synthetic DiD, weights, fixed-composition sensitivity), and Table S4 (restrictive reconstruction).
7. `Descriptive_tables.do` — Table S5 (annual activity and waiting-list completions) and Table S6 (unadjusted outpatient means by provider group and study period).

Table 1 and Table S1 estimates and nominal intervals, diagnostic tests and the more extensive exploratory contrasts appear in the three domain-specific Stata logs. The other results appear in `Supplementary_analyses.log` and `Descriptive_tables.log`.

Run the R scripts from the same **repository root**, after successful completion of Stata:

### Source data and definitions

CatSalut monthly waiting-list reports (January 2021–December 2024):
- https://catsalut.gencat.cat/ca/coneix-catsalut/acces-sistema-salut/llistes-espera/
- Reporting quality: https://catsalut.gencat.cat/ca/coneix-catsalut/acces-sistema-salut/llistes-espera/qualitat-de-la-informacio/

The supplied `source_snapshot.csv` identifies 31,886 matched records from the 144 published original workbooks by source workbook name and Excel row number, including the preceding calendar month's cumulative value where available. `source_cumulative_tokens.csv` preserves the literal entries in the original cumulative columns, including nonnumeric suppression/missing markers. The original reports are not duplicated in this candidate package. Researchers who obtain the 144 monthly workbooks can check all indexed source rows using:

Hospital-wide annual activity counts for 2021–2024 are supplied in `annual_hospital_activity.csv` and were transcribed from the author's supplied annual-report table. Source: Hospital Clínic de Barcelona, annual activity reports, https://www.clinicbarcelona.org/asistencia/memoria. The CatSalut annual totals are computed from the December cumulative values at the affected hospital over all reported specialty categories; the two sources have different reporting scopes.

- `Salidas`: completed cases per month, derived from the within-year cumulative series; not all waiting-list removals.
- `Baixes`: prepared cumulative activity count; raw cumulative values are separately documented.
- `Pacientes`: patients on the waiting list; `Temps`: reported mean elapsed waiting days.
- `Trend`: 1 = January 2021, 26 = February 2023 (reference month), 27 = March 2023 (first treated month), 48 = December 2024.
- `Hosp_ID`: hospital/provider identifier; 2 = affected hospital.
- `HES` or `HPD`: provider-category panel identifier. The main exclusions are general surgery in outpatient care (`Espe_ID == 3`); surgical categories 41, 87 and 90 and panel HES 200086.

The restrictive construction takes January cumulative values directly, differences consecutive monthly cumulative values otherwise, and sets missing or negative differences to missing. The original `exit_reconstruction_exceptions.csv` is the recorded full-data reconstruction register (118 exceptional decisions, including categories excluded from the models), **not** a uniform imputation algorithm. The script applies those recorded values and asserts exact agreement with the original prepared `Salidas` variable. `source_value_differences.csv` records five discrepancies between prepared values and source values across the complete datasets.

The updated audit (207 rows) is restricted to the categories eligible for the main estimation samples and includes 111 available exits recovered by the case-specific reconstruction, one differing nonmissing monthly exit, and 95 observations missing under both approaches. The first two groups total 112 observed exit values (0.36% of 31,321 original available exit observations); the 95 unresolved values are recorded separately. All 18 audit columns regenerate exactly from the supplied data.

The hospital-level analysis uses all reported outpatient specialties, including general surgery, and excludes provider 1, which has no pre-intervention observations. It uses outcome-specific means for hospital IDs 2–8 over all 48 months, 336 hospital-months. The fixed-composition check instead retains 70 provider-specialty combinations with complete observations for all three indicators across all months, including 10 at the affected hospital. Figure S2 includes all available outpatient specialty categories; Table S6 is restricted to the main outpatient estimation samples. This distinction is intentional.

All confidence intervals are nominal given the single affected hospital; the estimates and exploratory contrasts should be understood as descriptive adjusted relative differences rather than causal effects.

