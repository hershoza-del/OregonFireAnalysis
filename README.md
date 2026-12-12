# Oregon Fire Analysis

Oregon is known for its forests, but it's also a state where wildfires can occur.
This project looks at more than 23,000 wildfires recorded by the Oregon Department of Forestry (ODF) between 2000 and 2022. It asks four questions about how often fires happen, what starts them, where they happen, and how much land they burn. Each question has a graph and a statistical test that checks whether the pattern is real or could just be chance.

## Data and Disclaimers

- **Source:** ODF fire occurrence records, 2000–2022. Original dataset can be found from Kaggle: https://www.kaggle.com/datasets/mattop/fire-occurrence-and-cause-data-2000-2022 
- **Coverage:** Only fires on land that ODF protects (mostly state and private forest land). Fires on federal land, such as national forests, are **not included**. That means these numbers don't cover every wildfire in Oregon.
- **"Protected acres"** means the acres burned on ODF-protected land.
- For Questions 2 and 3, fires listed as "Under Investigation" (cause not yet known) were left out because there's no cause to compare.
- A **"large fire"** here means one that burned 100 acres or more.
- **MOST IMPORTANTLY:** Based on my discretion, not all categorical/numerical values from the original dataset were taken into account. Also, the statistical results down below are solely based from my altered dataset. 

## Approach

- **Python (pandas/matplotlib):** cleaned and rearranged the data and a chart for each question (charts can also be found on my LinkedIn page)
- **SQL and Excel:** cross-checking and summarizing the data
- **R:** running a statistical test for each question

## Q1. Has the number of wildfires per year gone up, gone down, or stayed the same since 2000?

![Number of fires per year](figures/q1_graph.png)

**What the graph shows:** Oregon has had roughly 700 to 1,350 fires a year. Notably, there was a low stretch from 2010 to 2012 (about 700 a year) and a peak in 2006 (about 1,350). Overall, the line goes up and down without a steady climb or drop.

**The test:** Mann-Kendall trend test 

- This test checks whether later years tend to have higher (or lower) values than earlier years. Its score, *tau*, runs from −1 (always going down) to +1 (always going up). A score near 0 means no trend.

**Result:** tau = −0.16, p = 0.29

**What it means:** This isn't statistically significant. The number of fires per year has not clearly gone up or down since 2000. While some years have more fires than others, there's no long-term trend.

---

## Q2. What causes the most fires, and do those causes burn the most land?

![Share of fires and acres burned by cause](figures/q2_graph.png)

**TO AVOID CONFUSION:** The blue bars show each cause's share of fires. The orange bars show its share of acres burned.

**What the graph shows:** 

- **Lightning:** This starts about 27% of fires but burns about 50% of the acres. It starts more fires than any other cause *and* those fires burn much more than their share of land.
- **Equipment use and debris burnings:** These causes together start almost 40% of fires but burn less than 10% of the acres. These fires happen often but usually stay small.
- **"Under Investigation"** is less than 1% of fires but about 37% of acres. This information was as of 2022, so a small number of very large fires didn't have a known cause, so it's hard to say for sure which cause burns the most land overall.

**How often each cause produces a large fire (100+ acres):**

| Cause | Fires | Large fires | % large |
|---|---:|---:|---:|
| Lightning | 6,266 | 194 | **3.1%** |
| Railroad | 136 | 4 | 2.9% |
| Arson | 846 | 14 | 1.7% |
| Equipment Use | 4,768 | 67 | 1.4% |
| Juveniles | 570 | 7 | 1.2% |
| Debris Burning | 4,466 | 47 | 1.1% |
| Miscellaneous | 2,300 | 13 | 0.6% |
| Recreation | 2,950 | 14 | 0.5% |
| Smoking | 1,047 | 2 | 0.2% |

**The test:** Fisher's exact test 

- This test checks whether some causes produce large fires more often than others, or whether the differences in the table could be random. Since the table is big, the p-value was estimated by running 100,000 simulations.

**Result:** p < 0.0001 (no simulated table was as extreme as the real one)

**What it means:** This is statistically significant. Some causes are much more likely to produce large fires than others. For instance, a lightning fire is about 15 times more likely than a smoking fire to grow past 100 acres. Railroad fires also grow large fairly often, but there are so few of them (136) that this rate is less reliable.

---

## Q3. Which counties have the most fires, and do the causes differ by place?

![Fire causes by county](figures/q3_graph.png)

**Top 10 counties by number of fires (known cause only):**

| Rank | County | Fires | | Rank | County | Fires |
|---|---|---:|---|---|---|---:|
| 1 | Jackson | 3,337 | | 6 | Coos | 926 |
| 2 | Josephine | 2,611 | | 7 | Grant | 883 |
| 3 | Douglas | 2,369 | | 8 | Clackamas | 871 |
| 4 | Klamath | 2,106 | | 9 | Deschutes | 804 |
| 5 | Lane | 1,977 | | 10 | Linn | 633 |

The southwestern counties in Oregon (Jackson, Josephine, Douglas) have the most fires.

**What the graph shows:** Each row is a county, and each square shows what percent of that county's fires came from that cause. Darker squares mean a bigger share.

- **Grant** (eastern Oregon): about 70% of fires are caused by lightning.
- **Klamath** (eastern Oregon): lightning is also the leading cause, at roughly 40%.
- **Clackamas** (near Portland): the leading cause is debris burning (about 45%), and lightning causes almost none.
- **Jackson, Josephine, Douglas, Lane, Linn**: equipment use is a major cause.
- **Coos** (coast): debris burning leads.

Fires in rural, high-elevation, and eastern counties are mostly started by lightning. Fires in more populated western counties are mostly started by people.

**The test:** chi-square test of independence 

This test checks whether the mix of causes is the same in every county, or whether it changes from place to place.

**Result:** X² = 3,841, df = 72, p < 0.0001

**What it means:** This would be statistically significant. The causes of fires from county to county are very different. For instance, preventing fires would look different in Grant County (eastern Oregon) than in Clackamas County (near Portland).

*Technical note:* about 6% of the cells in the table had small expected counts (below 5). That is under the usual 20% limit, so the test is still reliable.

---

## Q4. Are fires burning more land than they used to?

![Protected acres burned by year](figures/q4_graph.png)

**What the graph shows:** The graph shows total acres burned each year, on a log scale, so each step up the axis means 10 times more land (10^4 = 10000). Most years before 2012 burned under 15,000 acres. Since 2012, many years have burned 50,000 to 100,000+ acres, and 2020 was by far the worst year, at more than 500,000 acres.

**The test:** Mann-Kendall trend test

- This test is about acres burned per fire (total acres ÷ number of fires) for each year and asks whether the *average fire* is getting bigger, separate from whether there are more fires.

**Result:** tau = 0.27, p = 0.068

**What it means:** This isn't significant at the 0.05 level, but close. While there are some signs that fires are getting bigger on average, but from the 2022 dataset, the evidence isn't strong enough to be sure. As Question 1 found no change in the *number* of fires, as it fluctuates, any growth in acres burned would come from fires getting larger, not from there being more of them.
