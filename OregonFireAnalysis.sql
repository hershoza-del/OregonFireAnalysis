-- previewing the csv and a query

SELECT * FROM data.oregonfireanalysis;

SELECT `Serial #`, `Year`, `Human/Lightning/Unknown?`, `General Cause`
FROM data.oregonfireanalysis
WHERE `Human/Lightning/Unknown?` != "Unknown";

-- question 1: Has the number of wildfires per year gone up, gone down, or stayed about the same from 2000 to 2022?

SELECT `Year`, COUNT(*) AS fires_per_year
FROM data.oregonfireanalysis
GROUP BY `Year`
ORDER BY `Year`;

-- question 2: What are the most common recorded causes, and do those same causes burn the most land?

SELECT `General Cause`, 
ROUND(SUM(`Protected Acres`), 0) AS protected_acres
FROM data.oregonfireanalysis
GROUP BY `General Cause`
ORDER BY protected_acres DESC;

-- question 3: Which counties have had the most fires, and do the causes differ from place to place?

SELECT
  `County`, 
  COUNT(*) 				               AS fire_count,
  RANK() OVER (ORDER BY COUNT(*) DESC) AS county_rank
FROM data.oregonfireanalysis
GROUP BY `County`
ORDER BY county_rank;

-- question 4: Are fires burning more land than they used to, even if there aren't more of them?

WITH yearly AS (
  SELECT
    `Year`, 
    COUNT(*) 													 AS fire_count, 
    SUM(`Protected Acres`) 										 AS total_acres, 
    SUM(CASE WHEN `Protected Acres` >= 1000 THEN 1 ELSE 0 END)   AS large_fires
  FROM data.oregonfireanalysis
  GROUP BY `Year`
)
SELECT
  CASE WHEN `Year` <= 2010 THEN "2000-2010" ELSE "2011-2022" END AS period,
  ROUND(AVG(fire_count), 0) 									 AS avg_fires_per_year, 
  ROUND(AVG(total_acres), 0) 									 AS avg_acres_per_year,
  ROUND(SUM(total_acres) / SUM(fire_count), 0) 					 AS acres_per_fire, 
  ROUND(AVG(large_fires), 0) 									 AS avg_large_fires_per_year,
  ROUND(AVG(CASE WHEN `Year` <> 2020 THEN total_acres END), 0) 	 AS avg_acres_per_year_exc_2020
FROM yearly
GROUP BY period
ORDER BY period;