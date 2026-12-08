# Builds data.js for the website from the authors' raw data.
# Run from this folder: Rscript build_data.R   (expects AERtables1-5.dta in data/)
suppressMessages({library(haven); library(sandwich); library(jsonlite)})

raw <- zap_labels(read_dta("data/AERtables1-5.dta"))
d <- as.data.frame(raw[!is.na(raw$treatment), ])            # drop 47 empty rows

samples <- list(
  all     = list(label = "All prior donors",              keep = rep(TRUE, nrow(d))),
  red     = list(label = "Red states (Bush won 2004)",    keep = !is.na(d$red0) & d$red0 == 1),
  blue    = list(label = "Blue states (Kerry won 2004)",  keep = !is.na(d$red0) & d$red0 == 0),
  gave05  = list(label = "Already gave in 2005",          keep = d$dormant == 1),
  notyet  = list(label = "Had not given yet in 2005",     keep = d$dormant == 0))

controls <- c("HPA", "freq", "years", "MRM2", "dormant", "female", "couple", "red0")
f1 <- c("treatment")
f2 <- c("treatment", "ratio2", "ratio3", "size25", "size50", "size100", "askd2", "askd3")

# probit marginal effects as in Stata dprobit (discrete change at means for dummies)
dprobit_me <- function(y, xvars, data) {
  m <- glm(reformulate(xvars, y), family = binomial("probit"), data = data)
  X <- model.matrix(m); xb <- colMeans(X); b <- coef(m); V <- vcov(m)
  out <- lapply(xvars, function(k) {
    if (!k %in% names(b) || is.na(b[k])) return(NULL)
    dummy <- all(X[, k] %in% c(0, 1))
    if (dummy) {
      x1 <- xb; x0 <- xb; x1[k] <- 1; x0[k] <- 0
      me <- pnorm(sum(x1 * b)) - pnorm(sum(x0 * b))
      g  <- dnorm(sum(x1 * b)) * x1 - dnorm(sum(x0 * b)) * x0
    } else {
      z <- sum(xb * b); e <- as.numeric(names(b) == k)
      me <- dnorm(z) * b[k]; g <- dnorm(z) * (e - z * b[k] * xb)
    }
    se <- sqrt(as.numeric(t(g) %*% V %*% g))
    data.frame(term = k, est = unname(me), se = se)
  })
  list(coef = do.call(rbind, out), n = nobs(m))
}
lpm <- function(y, xvars, data) {
  m <- lm(reformulate(xvars, y), data = data)
  V <- vcovHC(m, type = "HC1")
  list(coef = data.frame(term = xvars, est = unname(coef(m)[xvars]), se = sqrt(diag(V))[xvars]),
       n = nobs(m))
}
pval <- function(est, se) 2 * pnorm(-abs(est / se))

results <- list(); arms <- list()
for (s in names(samples)) {
  ds <- d[samples[[s]]$keep, ]
  # ------------------------------------------------ chart data by treatment arm
  arm <- ifelse(ds$control == 1, "Control", paste0(ds$ratio, ":1"))
  arms[[s]] <- lapply(c("Control", "1:1", "2:1", "3:1"), function(a) {
    g <- ds$gave[arm == a]; m <- ds$amount[arm == a]; n <- length(g)
    list(arm = a, n = n, donors = sum(g),
         rate = mean(g), rate_se = sd(g) / sqrt(n),
         dollars = mean(m), dollars_se = sd(m) / sqrt(n))
  })
  # ------------------------------------------------ table data (Table 3, cols 1-2)
  ctrl_s <- controls[sapply(controls, function(v) length(unique(na.omit(ds[[v]]))) > 1)]
  cc <- ds[complete.cases(ds[, ctrl_s]), ]
  specs <- list(
    probit_nocontrols = function(x) dprobit_me("gave", x, ds),
    probit_controls   = function(x) dprobit_me("gave", c(x, ctrl_s), cc),
    lpm_nocontrols    = function(x) lpm("gave", x, ds),
    lpm_controls      = function(x) lpm("gave", c(x, ctrl_s), cc))
  results[[s]] <- lapply(specs, function(fun) {
    lapply(list(col1 = f1, col2 = f2), function(x) {
      r <- fun(x); co <- r$coef[r$coef$term %in% x, ]
      list(n = r$n, coef = lapply(seq_len(nrow(co)), function(i)
        list(term = co$term[i], est = co$est[i], se = co$se[i], p = pval(co$est[i], co$se[i]))))
    })
  })
}

out <- list(
  samples = lapply(samples, function(x) x$label),
  arms = arms, table = results,
  meta = list(source = "Karlan and List (2007), AER 97(5); replication data openICPSR 113224",
              n_total = nrow(d), built = format(Sys.Date())))
writeLines(paste0("const DATA = ", toJSON(out, auto_unbox = TRUE, digits = 8, pretty = FALSE), ";"),
           "data.js")
cat("data.js written\n")
# quick check against the report
a <- results$all
cat("Probit col1 treatment:", a$probit_nocontrols$col1$coef[[1]]$est, "\n")
cat("LPM col1 treatment:", a$lpm_nocontrols$col1$coef[[1]]$est, a$lpm_nocontrols$col1$coef[[1]]$se, "\n")
cat("Probit col2 ratio2:", a$probit_nocontrols$col2$coef[[2]]$est, "\n")
cat("Rates:", sapply(arms$all, `[[`, "rate"), "\n")
