# =============================================================================
# Oregon Wildfire Analysis: Statistical Tests
# Data: ODF fire occurrence, 2000-2022 (ODF-protected land only)
# Significance level: 0.05
# =============================================================================

library(tidyverse)

fires <- read_csv("/Users/hershoza/Downloads/OregonFireAnalysis.csv",
                  show_col_types = FALSE)

known <- fires |>
  filter(`General Cause` != "Under Investigation") |>
  mutate(large = `Protected Acres` >= 100)

yearly <- fires |>
  group_by(Year) |>
  summarise(fires = n(), acres = sum(`Protected Acres`)) |>
  mutate(acres_per_fire = acres / fires)

# -----------------------------------------------------------------------------
# Q1. Has the number of wildfires per year gone up, gone down, or stayed
#     about the same from 2000 to 2022?
# Test: Mann-Kendall trend test
# -----------------------------------------------------------------------------

cor.test(yearly$Year, yearly$fires, method = "kendall", exact = FALSE)

# Result:
#   tau = -0.158, z = -1.06, p-value = 0.291
#   Not significant. No clear trend in the number of fires per year.


# -----------------------------------------------------------------------------
# Q2. What are the most common recorded causes of these fires, and do those
#     same causes burn the most land?
# Test: Fisher's exact test (simulated) on cause vs large fire (100+ acres)
# -----------------------------------------------------------------------------

table(known$`General Cause`, known$large)

# Result:
#                  Not large  Large (100+ acres)  % large
#   Arson              832          14             1.7%
#   Debris Burning    4419          47             1.1%
#   Equipment Use     4701          67             1.4%
#   Juveniles          563           7             1.2%
#   Lightning         6072         194             3.1%
#   Miscellaneous     2287          13             0.6%
#   Railroad           132           4             2.9%
#   Recreation        2936          14             0.5%
#   Smoking           1045           2             0.2%

set.seed(1)
fisher.test(table(known$`General Cause`, known$large),
            simulate.p.value = TRUE, B = 100000)

# Result:
#   p-value = 0.00001 (based on 100,000 simulations)
#   Significant. Causes differ in how often they produce large fires.
#   Lightning is the most common cause (6,266 fires) and has the highest
#   share of large fires (3.1%).


# -----------------------------------------------------------------------------
# Q3. Which Oregon counties have had the most fires, and do the causes differ
#     from place to place?
# Test: Chi-square test of independence (top 10 counties)
# -----------------------------------------------------------------------------

top10 <- known |>
  filter(!County %in% c("Other State", "ERROR: #N/A")) |>
  count(County, sort = TRUE) |>
  slice_head(n = 10) |>
  pull(County)

top10

# Result (fires with a known cause):
#   1. Jackson    3,337     6. Coos        926
#   2. Josephine  2,611     7. Grant       883
#   3. Douglas    2,369     8. Clackamas   871
#   4. Klamath    2,106     9. Deschutes   804
#   5. Lane       1,977    10. Linn        633

where <- filter(known, County %in% top10)
chisq.test(table(where$County, where$`General Cause`))

# Result:
#   X-squared = 3841.3, df = 72, p-value < 2.2e-16
#   Significant. The mix of causes differs by county.
#   Warning about small expected counts: about 6% of cells are below 5,
#   under the usual 20% limit, so the result holds.


# -----------------------------------------------------------------------------
# Q4. Are fires burning more land than they used to, even if there aren't
#     more of them?
# Test: Mann-Kendall trend test on acres burned per fire
# -----------------------------------------------------------------------------

cor.test(yearly$Year, yearly$acres_per_fire, method = "kendall", exact = FALSE)

# Result:
#   tau = 0.273, z = 1.82, p-value = 0.068
#   Not significant at 0.05. Acres per fire trend upward, but the evidence
#   is borderline.
