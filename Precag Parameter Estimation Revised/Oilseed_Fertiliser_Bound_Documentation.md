# Oilseed Fertiliser Bound: Model Documentation

Implemented in `Oilseed_Fertiliser_Bound.Rmd`. Outputs: `oilseed_fert_bound_parameters.csv`, `oilseed_fert_bound_coefficients.csv`, `oilseed_fert_bound_p_values.csv`, `Oilseed_Fertiliser_Bound_Table.tex`.

## Model type

This is **inequality-constrained ordinary least squares (ICLS)**, solved with `limSolve::lsei`. It is **not** a GLS or SUR estimator: there is no error-covariance weighting and no cross-equation estimation. (The SUR/GLS-style specification in this folder is `SUR_Adding_Up.Rmd`.)

## Specification

For each sector $c$, the outcome is log production and the regressors $X_c$ are `lnPA`, the six logged input costs, the six PA-by-input interactions $\rho_{k,c}$, farm income, producer covariates, acreage, and state fixed effects (see `crop_formula()` in `data_prep.R`).

- All sectors except oilseeds (`osd`): OLS.
- Oilseeds: 

$$
\hat\beta_{osd} = \arg\min_{\beta} \lVert y_{osd} - X_{osd}\beta \rVert^2
\quad \text{s.t.} \quad \rho_{fert,osd} \le \hat\rho_{fert,gro}^{OLS}
$$

where $\hat\rho_{fert,gro}^{OLS}$ is the unconstrained OLS PA-by-fertiliser coefficient from the grains (`gro`) equation (`-0.0397`). All other oilseed coefficients are unconstrained.

Result: the unconstrained oilseed estimate (`+0.098`) violates the bound, so the constraint binds and the oilseed fertiliser coefficient equals `-0.0397`.

## Inference

- Oilseeds: case (nonparametric) bootstrap, B = 999, of the constrained fit with the grains bound **held fixed**. This ignores sampling uncertainty in the grains estimate.
- Other sectors: HC3 heteroskedasticity-robust t-test p-values (not the wild-bootstrap p-values in `Parameter Estimation.Rmd`).
- Caveat: when an estimate sits on the constraint boundary its distribution is non-standard, and the standard bootstrap is not generally consistent there (Andrews 2000). Treat the oilseed fertiliser p-value as indicative only.

## Mathematical description of all models used

Notation: sector $c \in \{AGR, pdr, c\_b, v\_f, osd, ocr, pfb, gro, wht\}$; observation $i = 1,\dots,n_c$ (county-state records in the master file); $n_c$ and $k_c$ are the complete-case sample size and number of non-aliased regressors for sector $c$.

### 1. Production regression with PA-input interactions (OLS)

$$
\ln Q_{ic} = \alpha_c + \gamma_c \ln PA_i + \sum_{j=1}^{6} \beta_{jc} \ln x_{ij}
+ \sum_{j=1}^{6} \rho_{jc} \,(\ln PA_i \cdot \ln x_{ij}) + z_{ic}'\delta_c + s_{s(i)}' \theta_c + \varepsilon_{ic}
$$

- $Q_{ic}$: sector production (aggregate or crop-group sum); $PA_i$: PA usage; $x_{ij}$: the six input expenditures $j \in \{$labour, fuel (oil and gas), chemical, seed, fertiliser, capital$\}$. Capital is machinery value plus depreciation plus interest.
- $z_{ic}$: log average farm income, producer experience, age, sex and race composition, owned land acres, and sector-specific acreage; $s_{s(i)}$: state fixed effects (omitted for `gro`).
- Logs of non-positive values are set to $0$ in the code, which is a data-handling assumption that affects inference.
- The coefficient of interest is $\rho_{jc}$, the PA-input interaction. The implied elasticity of output with respect to PA is

$$
\varepsilon^{PA}_{ic} = \gamma_c + \sum_j \rho_{jc} \ln x_{ij}.
$$

Estimator, with $\theta = (\alpha,\gamma,\beta,\rho,\delta,\theta)'$ stacked:

$$
\hat\theta_c^{OLS} = (X_c'X_c)^{-1}X_c'y_c, \qquad y_{ic} = \ln Q_{ic}.
$$

The reported point estimates $\hat\rho_{jc}$ for all sectors except oilseeds are $\hat\theta_c^{OLS}$ entries. Exported parameter tables are $\hat\rho$ and $1+\hat\rho$.

### 2. HC3 robust covariance (analytic inference, non-oilseed sectors in the bound file)

With residuals $\hat u_i$ and leverages $h_i = x_i'(X'X)^{-1}x_i$:

$$
\widehat V_{HC3} = (X'X)^{-1}\Big(\sum_i \frac{\hat u_i^2}{(1-h_i)^2} x_i x_i'\Big)(X'X)^{-1}, \qquad
t_{jc} = \frac{\hat\rho_{jc}}{\sqrt{[\widehat V_{HC3}]_{jj}}}, \quad p = 2\,\Pr\big(t_{n_c-k_c} > |t_{jc}|\big).
$$

### 3. Wild bootstrap of the OLS interactions (`Parameter Estimation.Rmd`)

For $b = 1,\dots,B$ ($B=999$), with $v_i^{(b)} \sim N(0,1)$ i.i.d. and HC3-rescaled residuals $\tilde u_i = \hat u_i/(1-h_i)$ (leverage capped at $1-10^{-4}$):

$$
y_i^{*(b)} = x_i'\hat\theta^{OLS} + v_i^{(b)}\,\tilde u_i, \qquad
\hat\theta^{*(b)} = (X'X)^{-1}X'y^{*(b)}.
$$

Standard error and p-value of each interaction:

$$
\widehat{se}_{boot}(\rho_j) = \mathrm{sd}_b\big(\hat\rho_j^{*(b)}\big), \qquad
p_j = \min\Big\{1,\; 2\min\big(\tfrac1B\textstyle\sum_b \mathbf 1[\hat\rho_j^{*(b)}\le 0],\; \tfrac1B\sum_b \mathbf 1[\hat\rho_j^{*(b)}\ge 0]\big)\Big\}.
$$

The bootstrap is centred on $\hat\theta^{OLS}$, so it characterises sampling variability around the OLS estimate; it is used for significance only and does not change the point estimate. It assumes the conditional mean is correctly specified and treats observations as independent (no clustering by state or county).

### 4. Inequality-constrained least squares (oilseed fertiliser bound)

Let $\rho_{fert,c}$ be the PA-by-fertiliser coefficient and $\bar\rho = \hat\rho^{OLS}_{fert,gro}$ the grains OLS value, treated as a fixed constant. The oilseed estimator is

$$
\hat\theta_{osd}^{C} = \arg\min_{\theta}\; (y_{osd} - X_{osd}\theta)'(y_{osd} - X_{osd}\theta)
\quad \text{s.t.} \quad e_{fert}'\theta \le \bar\rho,
$$

where $e_{fert}$ selects the fertiliser interaction. Equivalently, with $\hat\theta^{OLS}_{osd}$ the unconstrained solution and $\lambda \ge 0$ the multiplier:

$$
\hat\theta^{C}_{osd} = \hat\theta^{OLS}_{osd} - \lambda\,(X'X)^{-1}e_{fert}, \qquad
\lambda = \max\Big\{0,\; \frac{e_{fert}'\hat\theta^{OLS}_{osd} - \bar\rho}{e_{fert}'(X'X)^{-1}e_{fert}}\Big\}.
$$

Kuhn-Tucker conditions: $\lambda(\bar\rho - e_{fert}'\theta)=0$, $\lambda\ge0$, $e_{fert}'\theta\le\bar\rho$. In this application $e_{fert}'\hat\theta^{OLS}_{osd}=+0.098 > \bar\rho=-0.0397$, so $\lambda>0$ and the constraint binds: $\hat\rho^{C}_{fert,osd}=\bar\rho$. Because the other oilseed coefficients are correlated with the fertiliser interaction through $(X'X)^{-1}$, they shift too; they are not simply equal to OLS.

### 5. Case bootstrap of the constrained oilseed fit

For $b=1,\dots,B$: draw $n$ row indices with replacement, form $(X^{(b)}, y^{(b)})$, and re-solve the problem in Section 4 with $\bar\rho$ held fixed:

$$
\hat\theta^{C(b)} = \arg\min_\theta \lVert y^{(b)} - X^{(b)}\theta\rVert^2 \ \text{s.t.}\ e_{fert}'\theta \le \bar\rho .
$$

P-values use the same sign-proportion rule as Section 3. In the fertiliser dimension the draws pile up at $\bar\rho$, so the distribution has a point mass on the boundary.

## Uncertainty section: points to carry forward

1. **Sampling uncertainty (all sectors):** HC3 or wild-bootstrap standard errors for $\hat\rho_{jc}$ (Sections 2-3). For the bound sector, use the case-bootstrap distribution (Section 5).
2. **Bound uncertainty (not yet propagated):** $\bar\rho$ is itself estimated, with variance $\mathrm{Var}(\hat\rho_{fert,gro})$. A coherent treatment re-estimates grains and oilseeds jointly in each bootstrap replicate, redrawing $\bar\rho^{(b)}$ from the grains fit. The current file does not do this, so its oilseed uncertainty is understated. Note grains has far fewer observations ($n=496$) than oilseeds ($n\approx2{,}542$), and a different regressor set, so its estimate is the noisier one.
3. **Boundary inference:** the bootstrap is not generally consistent for a parameter on a boundary (Andrews 2000), so report the constrained oilseed fertiliser p-value as approximate and consider showing the unconstrained estimate and the bound alongside it.
4. **Specification uncertainty:** the sign of the unconstrained oilseed fertiliser interaction changes across the alternative specifications in this folder, which indicates the sign is weakly identified; the bound is an economic assumption, not data-driven.
5. **Interpretation:** $\hat\rho_{jc}$ is a conditional association in a production regression. The output elasticity with respect to PA depends on input levels (Section 1), so quote uncertainty for $\varepsilon^{PA}$ at stated input levels if the total effect is needed.

## Limitations

- The bound is a maintained assumption, not a finding. The data on their own gave a positive sign.
- Using another sector's *estimated* coefficient as the bound is an ad hoc cross-equation restriction. The literature below supports imposing inequality restrictions in general; I did not find a source supporting this particular choice of bound.
- Coefficients are conditional associations in a production regression, so the sign restriction is a modelling choice for theoretical consistency, not an estimated causal effect on emissions.

## Literature

Cited from memory without a live search. Verify details (volume, pages) before citing.

**Inequality-constrained least squares**
- Judge, G. G., and Takayama, T. (1966). Inequality restrictions in regression analysis. *Journal of the American Statistical Association*, 61, 166-181.
- Liew, C. K. (1976). Inequality constrained least-squares estimation. *Journal of the American Statistical Association*, 71, 746-751.
- Lawson, C. L., and Hanson, R. J. (1974). *Solving Least Squares Problems*. Prentice-Hall. (Algorithm family behind constrained least-squares solvers such as `lsei`.)

**Inference with inequality constraints or boundary estimates**
- Gourieroux, C., Holly, A., and Monfort, A. (1982). Likelihood ratio test, Wald test, and Kuhn-Tucker test in linear models with inequality constraints on the regression parameters. *Econometrica*, 50, 63-80.
- Wolak, F. A. (1989). Testing inequality constraints in linear econometric models. *Journal of Econometrics*, 41, 205-235.
- Andrews, D. W. K. (1999). Estimation when a parameter is on a boundary. *Econometrica*, 67, 1341-1383.
- Andrews, D. W. K. (2000). Inconsistency of the bootstrap when a parameter is on the boundary of the parameter space. *Econometrica*, 68, 399-405.

**Imposing theoretical regularity in production and demand systems**
- Diewert, W. E., and Wales, T. J. (1987). Flexible functional forms and global curvature conditions. *Econometrica*, 55, 43-68.
- Ryan, D. L., and Wales, T. J. (2000). Imposing local concavity in the translog and generalized Leontief cost functions. *Economics Letters*, 67, 253-260.

**Bayesian alternative (sign restrictions as truncated priors)**
- Geweke, J. (1986). Exact inference in the inequality constrained normal linear regression model. *Journal of Applied Econometrics*, 1, 127-141.

## Citations by model

Cited from memory without a live search; verify details before use. Section numbers refer to "Mathematical description of all models used".

**1. Production regression with interactions (OLS)**
- Christensen, L. R., Jorgenson, D. W., and Lau, L. J. (1973). Transcendental logarithmic production frontiers. *Review of Economics and Statistics*, 55, 28-45. (Log-log production functions with second-order interaction terms.)
- Wooldridge, J. M. (2010). *Econometric Analysis of Cross Section and Panel Data* (2nd ed.). MIT Press. (OLS, state fixed effects.)
- Greene, W. H. *Econometric Analysis*. Pearson/Prentice Hall. (OLS and delta-method standard errors; use the edition you cite elsewhere.)
- Brambor, T., Clark, W. R., and Golder, M. (2006). Understanding interaction models: improving empirical analyses. *Political Analysis*, 14, 63-82. (Constituent terms such as `lnPA` are conditional effects at zero values of the interacting variables.)
- Aiken, L. S., and West, S. G. (1991). *Multiple Regression: Testing and Interpreting Interactions*. Sage. (Centring and interpretation.)
- Oehlert, G. W. (1992). A note on the delta method. *The American Statistician*, 46, 27-29. (Variance of the PA elasticity $\gamma + \sum_j \rho_j \ln x_j$.)
- Bellemare, M. F., and Wichman, C. J. (2020). Elasticities and the inverse hyperbolic sine transformation. *Oxford Bulletin of Economics and Statistics*, 82, 50-61. (Relevant to setting logs of zero to zero, which is a data-handling choice.)

**2. HC3 heteroskedasticity-robust covariance**
- White, H. (1980). A heteroskedasticity-consistent covariance matrix estimator and a direct test for heteroskedasticity. *Econometrica*, 48, 817-838.
- MacKinnon, J. G., and White, H. (1985). Some heteroskedasticity-consistent covariance matrix estimators with improved finite sample properties. *Journal of Econometrics*, 29, 305-325. (Introduces HC1-HC3.)
- Long, J. S., and Ervin, L. H. (2000). Using heteroscedasticity consistent standard errors in the linear regression model. *The American Statistician*, 54, 217-224. (Recommends HC3 in small to moderate samples.)
- Zeileis, A. (2004). Econometric computing with HC and HAC covariance matrix estimators. *Journal of Statistical Software*, 11(10). (R `sandwich::vcovHC`, the implementation used.)

**3. Wild bootstrap**
- Wu, C. F. J. (1986). Jackknife, bootstrap and other resampling methods in regression analysis. *Annals of Statistics*, 14, 1261-1295.
- Liu, R. Y. (1988). Bootstrap procedures under some non-i.i.d. models. *Annals of Statistics*, 16, 1696-1708. (Wild bootstrap with mean-zero, unit-variance multipliers, which covers the N(0,1) draws used here.)
- Mammen, E. (1993). Bootstrap and wild bootstrap for high dimensional linear models. *Annals of Statistics*, 21, 255-285.
- Davidson, R., and Flachaire, E. (2008). The wild bootstrap, tamed at last. *Journal of Econometrics*, 146, 162-169. (Multiplier choice and leverage-rescaled residuals.)
- Cameron, A. C., Gelbach, J. B., and Miller, D. L. (2008). Bootstrap-based improvements for inference with clustered errors. *Review of Economics and Statistics*, 90, 414-427. (Wild bootstrap practice; also motivates considering clustering.)
- Efron, B., and Tibshirani, R. J. (1993). *An Introduction to the Bootstrap*. Chapman and Hall. (Standard error from bootstrap draws and percentile-type p-values.)
- Davidson, R., and MacKinnon, J. G. The `Parameter Estimation.Rmd` code comment attributes the HC3 rescaling to "Davidson and MacKinnon 2021"; I could not verify that reference, so confirm it before citing.

**4. Inequality-constrained least squares**
- Judge and Takayama (1966); Liew (1976); Lawson and Hanson (1974); Gourieroux, Holly and Monfort (1982); Wolak (1989); see the Literature section above.
- Karush, W. (1939). *Minima of functions of several variables with inequalities as side conditions*. Master's thesis, University of Chicago; and Kuhn, H. W., and Tucker, A. W. (1951). Nonlinear programming. *Proceedings of the Second Berkeley Symposium on Mathematical Statistics and Probability*, 481-492. (KKT conditions used in the closed-form solution.)
- Soetaert, K., Van den Meersche, K., and van Oevelen, D. (2009). *limSolve: Solving Linear Inverse Models*. R package. (Implements `lsei`.)

**5. Case bootstrap of the constrained fit**
- Efron, B. (1979). Bootstrap methods: another look at the jackknife. *Annals of Statistics*, 7, 1-26.
- Freedman, D. A. (1981). Bootstrapping regression models. *Annals of Statistics*, 9, 1218-1228. (Case/pairs resampling.)
- Andrews, D. W. K. (2000). Inconsistency of the bootstrap when a parameter is on the boundary of the parameter space. *Econometrica*, 68, 399-405. (Limitation for the oilseed fertiliser p-value.)
- Andrews, D. W. K. (1999). Estimation when a parameter is on a boundary. *Econometrica*, 67, 1341-1383. (Non-standard asymptotics for constrained estimators.)

**Using a related equation's estimate as a bound**
- I found no source for this specific device. It is a cross-equation restriction on a related sector's estimated coefficient, so it is closest in spirit to the constrained-estimation references in Section 4 above and to hierarchical shrinkage across sectors, for example Gelman, A., and Hill, J. (2007). *Data Analysis Using Regression and Multilevel/Hierarchical Models*. Cambridge University Press. Present it as an assumption, not as an established method.

## Possible alternatives

- Hierarchical or shrinkage estimation across crops, which would let grains inform oilseeds through partial pooling instead of a hard bound (see `Hierarchical_Model.Rmd`).
- Constrain oilseeds using a literature-based bound instead of the grains estimate.
