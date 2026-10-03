## Shared data loading, variable construction, and output-writing helpers for
## the PA input-cost parameter estimation (eq:PA_input_cost_reg). Sourced by
## each alternative-specification .Rmd so the data pipeline is defined once.
## NOTE: kept in sync with the "Data in" / "Data Visualisation" chunks of
## Parameter Estimation.Rmd -- that file is left untouched.

library(readxl)
library(dplyr)

precag <- read_excel("C:/Users/SwansonC/OneDrive - EC-EC/Precag Parameter Estimation/Master.xlsx", sheet="Sheet1")

precag$lnagprod <- log(precag$`Aggregate Production`)
precag$lnlabex <- log(precag$`Hired Farm Labour`)
precag$lncapex <- log(precag$`Value of Machinery (1000$)`)
precag$lndepex <- log(precag$`Depreciation (1000$)`)
precag$lndepex[!is.finite(precag$lndepex)] <- 0
precag$lnintex <- log(precag$`Interest (1000$)`)
precag$lnintex[!is.finite(precag$lnintex)] <- 0
precag$lnchemex <- log(precag$`Chemical Expenses`)
precag$lnagrex <- log(precag$`Seeds`)
precag$OGex <- log(precag$`Oil & Gas`)
precag$lnPA <- log(precag$`PA usage`)
precag$lnfertex <- log(precag$`Fertiliser Expenses`)
precag$lnfertex[!is.finite(precag$lnfertex)] <- 0

## Grain production
precag$groprod <- precag$`Grains, oilseeds, dry beans, dry peas` + precag$Corn + precag$Soybeans + precag$`Other grains, oilseeds, dry beans, production`
precag$lngroprod <- log(precag$groprod)

## Plant based fibres production
precag$pfbprod <- precag$`Cotton and cottonseed production`
precag$lnpfbprod <- log(precag$pfbprod)
precag$lnpfbprod[!is.finite(precag$lnpfbprod)] <- 0

## Wheat Production
precag$whtprod <- precag$Wheat
precag$lnwhtprod <- log(precag$whtprod)
precag$lnwhtprod[!is.finite(precag$lnwhtprod)] <- 0

## Vegetables and Fruits Production
precag$v_fprod <- precag$`Vegetables, melons, potatoes, and sweet potatotes production` + precag$`Fruits and Nuts production`
precag$lnv_fprod <- log(precag$v_fprod)
precag$lnv_fprod[!is.finite(precag$lnv_fprod)] <- 0

## Other Crop Production
precag$ocrprod <- precag$`Other Crops nec production`
precag$lnocrprod <- log(precag$ocrprod)
precag$lnocrprod[!is.finite(precag$lnocrprod)] <- 0

## Oilseed Production
precag$osdprod <- precag$`Grains, oilseeds, dry beans, dry peas` + precag$`Other grains, oilseeds, dry beans, production`
precag$lnosdprod <- log(precag$osdprod)
precag$lnosdprod[!is.finite(precag$lnosdprod)] <- 0

## Rice Production
precag$pdrprod <- precag$`Rice production`
precag$lnpdrprod <- log(precag$pdrprod)
precag$lnpdrprod[!is.finite(precag$lnpdrprod)] <- 0

## Sugarcrop production
precag$c_bprod <- precag$Corn + precag$Soybeans
precag$lnc_bprod <- log(precag$c_bprod)
precag$lnc_bprod[!is.finite(precag$lnc_bprod)] <- 0

precag$lnintex <- 0
precag$lndepex <- 0
precag$lncapex <- log(precag$`Value of Machinery (1000$)` + precag$`Depreciation (1000$)` + precag$`Interest (1000$)`)
precag$lncapex[!is.finite(precag$lncapex)] <- 0

precag$lnlabexlnPA <- precag$lnPA * precag$lnlabex
precag$lnOGexlnPA <- precag$lnPA * precag$OGex
precag$lnfertexlnPA <- precag$lnPA * precag$lnfertex
precag$lnchemexlnPA <- precag$lnPA * precag$lnchemex
precag$lnagrexlnPA <- precag$lnPA * precag$lnagrex
precag$lncapexlnPA <- precag$lnPA * precag$lncapex

precag$lnavfarminc <- log(precag$`Average Farm income`)
precag$lnavfarminc[!is.finite(precag$lnavfarminc)] <- 0

## Composite crop-specific acreage, used by the pooled/long-format specs
## (hierarchical, PCA) that need one common "acreage" covariate across crops.
precag$AcresAGR <- precag$`Acres Harvested`
precag$Acrespdr <- precag$`Rice Acres`
precag$Acresc_b <- precag$Sugarbeets
precag$Acresv_f <- precag$`Vegetables Acres` + precag$`Fruits (Orchards) Acres` + precag$`Peanuts Acres`
precag$Acresosd <- precag$`Acres Harvested`
precag$Acresocr <- precag$`Crops nec Acres` + precag$`Sunflower Acres`
precag$Acrespfb <- precag$`Cotton Acres`
precag$Acresgro <- precag$`Corn Acres` + precag$`Soybeans Acres` + precag$`Sorghum Acres` + precag$`Oats Acres`
precag$Acreswht <- precag$`Wheat Acres`

## Input-cost block used throughout (order matches Labour, Fuel, Chemical, Seed, Fertiliser, Capital)
vafm_vars <- c("lnlabex", "OGex", "lnchemex", "lnagrex", "lnfertex", "lncapex")
vafm_pa_vars <- c("lnlabexlnPA", "lnOGexlnPA", "lnchemexlnPA", "lnagrexlnPA", "lnfertexlnPA", "lncapexlnPA")
input_labels <- c("Labour", "Fuel", "Chemical", "Seed", "Fertiliser", "Capital")
msmragsectors <- c("AGR", "pdr", "c_b", "v_f", "osd", "ocr", "pfb", "gro", "wht")
msmragsectors_display <- c("AGR", "pdr", "cb", "vf", "osd", "ocr", "pfb", "gro", "wht")

crop_depvar <- c(
  AGR = "lnagprod", pdr = "lnpdrprod", c_b = "lnc_bprod", v_f = "lnv_fprod",
  osd = "lnosdprod", ocr = "lnocrprod", pfb = "lnpfbprod", gro = "lngroprod", wht = "lnwhtprod"
)

## Per-crop RHS covariate sets, matching Parameter Estimation.Rmd (typos in
## the original formula strings, e.g. duplicated "+ +" and the stray
## `(Average Experience of Producer)^2` term that does not actually square
## anything outside I(), are cleaned up here since these are new/comparison
## specifications rather than edits to the original file).
crop_rhs <- list(
  AGR = "lnlabex + OGex + lnchemex + lnagrex + lnfertex + lncapex + lnlabexlnPA + lnOGexlnPA + lnfertexlnPA + lnchemexlnPA + lnagrexlnPA + lncapexlnPA + `Average Farm income` + `Average Experience of Producer` + `Average Age of Producer` + `Acres Harvested` + `Farms with Female Producers` + `Farms with Male Producers` + `White Producers` + `Farms with Hispanic Producers` + `Black Producers` + `Owned Land Acres` + factor(State)",
  pdr = "lnlabex + OGex + lnchemex + lnagrex + lnfertex + lncapex + lnlabexlnPA + lnOGexlnPA + lnfertexlnPA + lnchemexlnPA + lnagrexlnPA + lncapexlnPA + lnavfarminc + `Rice Acres` + `Average Experience of Producer` + `Average Age of Producer` + `Farms with Female Producers` + `Farms with Male Producers` + `White Producers` + `Farms with Hispanic Producers` + `Black Producers` + `Owned Land Acres` + factor(State)",
  c_b = "lnlabex + OGex + lnchemex + lnagrex + lnfertex + lncapex + lnlabexlnPA + lnOGexlnPA + lnfertexlnPA + lnchemexlnPA + lnagrexlnPA + lncapexlnPA + lnavfarminc + `Sugarbeets` + `Average Experience of Producer` + `Average Age of Producer` + `Farms with Female Producers` + `Farms with Male Producers` + `White Producers` + `Farms with Hispanic Producers` + `Black Producers` + `Owned Land Acres` + factor(State)",
  v_f = "lnlabex + OGex + lnchemex + lnagrex + lnfertex + lncapex + lnlabexlnPA + lnOGexlnPA + lnfertexlnPA + lnchemexlnPA + lnagrexlnPA + lncapexlnPA + lnavfarminc + `Vegetables Acres` + `Fruits (Orchards) Acres` + `Peanuts Acres` + `Average Experience of Producer` + `Average Age of Producer` + `Farms with Female Producers` + `Farms with Male Producers` + `White Producers` + `Farms with Hispanic Producers` + `Black Producers` + `Owned Land Acres` + factor(State)",
  osd = "lnlabex + OGex + lnchemex + lnagrex + lnfertex + lncapex + lnlabexlnPA + lnOGexlnPA + lnfertexlnPA + lnchemexlnPA + lnagrexlnPA + lncapexlnPA + lnavfarminc + `Acres Harvested` + `Average Experience of Producer` + `Average Age of Producer` + `Farms with Female Producers` + `Farms with Male Producers` + `White Producers` + `Farms with Hispanic Producers` + `Black Producers` + `Owned Land Acres` + factor(State)",
  ocr = "lnlabex + OGex + lnchemex + lnagrex + lnfertex + lncapex + lnlabexlnPA + lnOGexlnPA + lnfertexlnPA + lnchemexlnPA + lnagrexlnPA + lncapexlnPA + lnavfarminc + `Crops nec Acres` + `Sunflower Acres` + `Average Experience of Producer` + `Average Age of Producer` + `Farms with Female Producers` + `Farms with Male Producers` + `White Producers` + `Farms with Hispanic Producers` + `Black Producers` + `Owned Land Acres` + factor(State)",
  pfb = "lnlabex + OGex + lnchemex + lnagrex + lnfertex + lncapex + lnlabexlnPA + lnOGexlnPA + lnfertexlnPA + lnchemexlnPA + lnagrexlnPA + lncapexlnPA + lnavfarminc + `Cotton Acres` + `Average Experience of Producer` + `Average Age of Producer` + `Farms with Female Producers` + `Farms with Male Producers` + `White Producers` + `Farms with Hispanic Producers` + `Black Producers` + `Owned Land Acres` + factor(State)",
  gro = "lnlabex + OGex + lnchemex + lnagrex + lnfertex + lncapex + lnlabexlnPA + lnOGexlnPA + lnfertexlnPA + lnchemexlnPA + lnagrexlnPA + lncapexlnPA + lnavfarminc + `Corn Acres` + `Soybeans Acres` + `Sorghum Acres` + `Oats Acres` + `Average Experience of Producer` + `Average Age of Producer` + `Farms with Female Producers` + `Farms with Male Producers` + `White Producers` + `Farms with Hispanic Producers` + `Black Producers` + `Owned Land Acres` + factor(State)",
  wht = "lnlabex + OGex + lnchemex + lnagrex + lnfertex + lncapex + lnlabexlnPA + lnOGexlnPA + lnfertexlnPA + lnchemexlnPA + lnagrexlnPA + lncapexlnPA + lnavfarminc + `Wheat Acres` + `Average Experience of Producer` + `Average Age of Producer` + `Farms with Female Producers` + `Farms with Male Producers` + `White Producers` + `Farms with Hispanic Producers` + `Black Producers` + `Owned Land Acres` + factor(State)"
)

## Full formula (with lnPA + VAFM*PA terms) for a given crop, as used by the
## original per-crop OLS in Parameter Estimation.Rmd.
crop_formula <- function(crop) {
  as.formula(paste0(crop_depvar[[crop]], " ~ lnPA + ", crop_rhs[[crop]]))
}

## Baseline (pre-PA) expenditure shares of the six inputs for a given crop,
## used by the adding-up-constrained SUR specification.
crop_input_shares <- function(crop, data = precag) {
  cost_vars <- c("Hired Farm Labour", "Oil & Gas", "Chemical Expenses", "Seeds", "Fertiliser Expenses")
  cap_cost <- data$`Value of Machinery (1000$)` + data$`Depreciation (1000$)` + data$`Interest (1000$)`
  costs <- cbind(sapply(cost_vars, function(v) data[[v]]), Capital = cap_cost)
  costs[!is.finite(costs)] <- 0
  shares <- colMeans(costs, na.rm = TRUE)
  shares <- shares / sum(shares)
  names(shares) <- input_labels
  shares
}

## Build a stacked long-format data set (one block of rows per crop) sharing a
## common covariate set, for the pooled hierarchical / PCA specifications.
build_long_data <- function(data = precag) {
  common_covariates <- c(
    "lnPA", vafm_vars, vafm_pa_vars, "lnavfarminc",
    "Average Experience of Producer", "Average Age of Producer",
    "Farms with Female Producers", "Farms with Male Producers",
    "White Producers", "Farms with Hispanic Producers",
    "Black Producers", "Owned Land Acres", "State"
  )
  acres_var <- c(
    AGR = "AcresAGR", pdr = "Acrespdr", c_b = "Acresc_b", v_f = "Acresv_f",
    osd = "Acresosd", ocr = "Acresocr", pfb = "Acrespfb", gro = "Acresgro", wht = "Acreswht"
  )
  blocks <- lapply(msmragsectors, function(crop) {
    df <- data[, common_covariates]
    df$y <- data[[crop_depvar[[crop]]]]
    df$CropAcres <- log1p(data[[acres_var[[crop]]]])
    df$crop <- crop
    df
  })
  long <- do.call(rbind, blocks)
  long$crop <- factor(long$crop, levels = msmragsectors)
  long
}

## Write the six-input by nine-sector coefficient tables (raw rho and 1+rho),
## in the same layout as precag_parameters.csv / precag_coefficients.csv.
write_precag_csvs <- function(rho_mat, prefix) {
  rownames(rho_mat) <- input_labels
  colnames(rho_mat) <- msmragsectors_display
  write.csv(rho_mat, paste0(prefix, "_parameters.csv"))
  write.csv(1 + rho_mat, paste0(prefix, "_coefficients.csv"))
}

## Write a threeparttable LaTeX table of PA input-cost coefficients with
## significance stars, in the same layout as Precag_Table.tex.
write_precag_tex_table <- function(rho_mat, p_mat, caption, label, filename) {
  stars <- function(p) {
    ifelse(is.na(p), "", ifelse(p < 0.01, "***", ifelse(p < 0.05, "**", ifelse(p < 0.10, "*", ""))))
  }
  body_lines <- character(nrow(rho_mat))
  for (i in seq_len(nrow(rho_mat))) {
    cells <- sprintf("%.3f%s", rho_mat[i, ], stars(p_mat[i, ]))
    body_lines[i] <- paste0(input_labels[i], " & ", paste(cells, collapse = " & "), " \\\\")
  }
  header <- paste0(" & ", paste(msmragsectors_display, collapse = " & "), " \\\\")
  align <- paste0("l", strrep("c", length(msmragsectors_display)))
  writeLines(c(
    "\\begin{table*}[!htbp]",
    "\\centering",
    paste0("\\caption{", caption, "}"),
    paste0("\\label{", label, "}"),
    "\\scriptsize",
    "\\setlength{\\tabcolsep}{3pt}",
    "\\begin{threeparttable}",
    "\\resizebox{\\textwidth}{!}{%",
    paste0("\\begin{tabular}{", align, "}"),
    "\\hline\\hline",
    header,
    "\\hline",
    body_lines,
    "\\hline\\hline",
    "\\end{tabular}",
    "}%",
    "\\begin{tablenotes}",
    "\\footnotesize",
    "\\item Coefficients are $\\hat{\\rho}_{ik,c}$, the PA-input-cost interaction from \\autoref{eq:PA_input_cost_reg}.",
    "\\item Significance is assessed as noted in the accompanying .Rmd (bootstrap or model-based p-values).",
    "\\item[*] $p<0.10$, ** $p<0.05$, *** $p<0.01$",
    "\\end{tablenotes}",
    "\\end{threeparttable}",
    "\\end{table*}"
  ), filename)
}

## Two-sided empirical bootstrap p-value: proportion of replicates on the
## opposite side of zero from the estimate, doubled, capped at 1.
boot_p_value <- function(boot_draws) {
  p <- 2 * min(mean(boot_draws <= 0), mean(boot_draws >= 0))
  min(p, 1)
}
