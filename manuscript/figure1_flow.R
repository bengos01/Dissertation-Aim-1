# Figure 1: Cohort flow diagram (Aim 1)
#
# Draws the flow diagram from aggregate counts only; no registry data needed.
# Check every number against the "Numbers for the cohort flow diagram" table
# in the real-data 05 output, edit the values below if they differ, and re-run.
#
# Usage (from the project folder):  source("manuscript/figure1_flow.R")
# Output: manuscript/figure1_flow.png and manuscript/figure1_flow.pdf

library(ggplot2)

# ---- Counts (edit here) ---------------------------------------------------
n_records       <- 53611   # registry records
n_people        <- 49839   # unique people
n_confirmed     <- 22471   # people with a confirmed, non-discarded record (earliest kept)
n_excl_year     <- 636     # outside 2005–2023 only
n_excl_age      <- 1403    # outside ages 15–65 only
n_excl_age_u15  <- 966     #   of whom younger than 15
n_excl_age_o65  <- 437     #   of whom older than 65
n_excl_both     <- 44      # outside both
n_cohort        <- 20388   # analytic cohort

# Consistency checks
stopifnot(n_excl_age_u15 + n_excl_age_o65 == n_excl_age,
          n_confirmed - n_excl_year - n_excl_age - n_excl_both == n_cohort)

fmt <- function(x) format(x, big.mark = ",")
n_excl_total <- n_excl_year + n_excl_age + n_excl_both

# ---- Boxes ----------------------------------------------------------------
main <- data.frame(
  x = 0,
  y = c(4, 3, 2, 0),
  label = c(
    sprintf("Records in the FEP Registry\n(n = %s)", fmt(n_records)),
    sprintf("Individuals in the registry\n(n = %s)", fmt(n_people)),
    sprintf("Individuals with a confirmed, non-discarded case\n(earliest such record used as index record)\n(n = %s)", fmt(n_confirmed)),
    sprintf("Analytic cohort\n(n = %s)", fmt(n_cohort))
  )
)

side <- data.frame(
  x = 1.55, y = 1,
  label = sprintf(paste0(
    "Excluded (n = %s)\n",
    "Index record outside 2005 to 2023: %s\n",
    "Age outside 15 to 65 years: %s\n",
    "   younger than 15: %s\n",
    "   older than 65: %s\n",
    "Outside both: %s"),
    fmt(n_excl_total), fmt(n_excl_year), fmt(n_excl_age),
    fmt(n_excl_age_u15), fmt(n_excl_age_o65), fmt(n_excl_both))
)

box_w <- 2.4; box_h <- 0.7

p <- ggplot() +
  # vertical arrows between main boxes
  geom_segment(aes(x = 0, xend = 0, y = c(4, 3, 2) - box_h / 2,
                   yend = c(3, 2, 0) + box_h / 2),
               arrow = arrow(length = unit(0.18, "cm"), type = "closed")) +
  # side arrow to exclusions
  geom_segment(aes(x = 0, xend = side$x - 1.05, y = 1, yend = 1),
               arrow = arrow(length = unit(0.18, "cm"), type = "closed")) +
  geom_tile(data = main, aes(x, y), width = box_w, height = box_h,
            fill = "white", colour = "black", linewidth = 0.4) +
  geom_text(data = main, aes(x, y, label = label), size = 3.3, lineheight = 0.95) +
  geom_tile(data = side, aes(x, y), width = 2.1, height = 1.15,
            fill = "white", colour = "black", linewidth = 0.4) +
  geom_text(data = side, aes(x, y, label = label), size = 3.1, hjust = 0,
            nudge_x = -0.98, lineheight = 0.95) +
  coord_cartesian(xlim = c(-1.4, 2.7), ylim = c(-0.5, 4.5)) +
  theme_void()

out_dir <- "manuscript"
ggsave(file.path(out_dir, "figure1_flow.png"), p, width = 8, height = 6.5, dpi = 300, bg = "white")
ggsave(file.path(out_dir, "figure1_flow.pdf"), p, width = 8, height = 6.5, bg = "white")
message("Saved figure1_flow.png and figure1_flow.pdf in ", out_dir)
