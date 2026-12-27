SET search_path TO health;

-- Q1. Which diseases drop out after 2021? (coverage check before any total)
SELECT year, COUNT(DISTINCT disease_id) AS diseases_reported, SUM(cases) AS total_cases
FROM fact_disease_cases WHERE year >= 2018 GROUP BY year ORDER BY year;

-- Q2. Year-on-year change in sexually transmitted infections
SELECT disease_name, year, cases,
       ROUND(100.0 * (cases - LAG(cases) OVER w) / NULLIF(LAG(cases) OVER w, 0), 1) AS yoy_pct
FROM v_state_disease
WHERE disease_group = 'Sexually transmitted' AND year BETWEEN 2015 AND 2021
WINDOW w AS (PARTITION BY disease_name ORDER BY year)
ORDER BY disease_name, year;

-- Q3. Top 5 counties by gonorrhoea rate in 2019
SELECT county_name, cases, rate_per_100k,
       RANK() OVER (ORDER BY rate_per_100k DESC NULLS LAST) AS rate_rank
FROM v_county_disease WHERE disease_name = 'Gonorrhea' AND year = 2019
ORDER BY rate_rank LIMIT 5;

-- Q4. Ten-year growth: fastest-rising diseases (2009 to 2019, at least 500 cases)
WITH t AS (
  SELECT disease_name,
         SUM(cases) FILTER (WHERE year = 2009) AS c2009,
         SUM(cases) FILTER (WHERE year = 2019) AS c2019
  FROM v_state_disease GROUP BY disease_name)
SELECT *, ROUND(100.0 * (c2019 - c2009) / c2009, 1) AS growth_pct
FROM t WHERE c2009 >= 500 ORDER BY growth_pct DESC;

-- Q5. 2020 compared with 2019 (possible pandemic disruption to testing and reporting)
WITH t AS (
  SELECT disease_name,
         SUM(cases) FILTER (WHERE year = 2019) AS c2019,
         SUM(cases) FILTER (WHERE year = 2020) AS c2020
  FROM v_state_disease GROUP BY disease_name)
SELECT *, ROUND(100.0 * (c2020 - c2019) / c2019, 1) AS change_pct
FROM t WHERE c2019 >= 500 ORDER BY change_pct;

-- Q6. Counties rising fastest: 3-year average rate, 2017-19 against 2014-16
WITH r AS (
  SELECT county_name,
         AVG(rate_per_100k) FILTER (WHERE year BETWEEN 2014 AND 2016) AS before_rate,
         AVG(rate_per_100k) FILTER (WHERE year BETWEEN 2017 AND 2019) AS after_rate
  FROM v_county_disease
  WHERE disease_name = 'Early Syphilis' AND population >= 50000
  GROUP BY county_name)
SELECT county_name, ROUND(before_rate, 1) AS before_rate, ROUND(after_rate, 1) AS after_rate,
       ROUND(after_rate - before_rate, 1) AS change
FROM r ORDER BY change DESC NULLS LAST LIMIT 10;

-- Q7. Missing-data audit: how often are death counts hidden?
SELECT cause, COUNT(*) AS county_years,
       COUNT(*) FILTER (WHERE is_suppressed) AS suppressed,
       ROUND(100.0 * COUNT(*) FILTER (WHERE is_suppressed) / COUNT(*), 1) AS suppressed_pct
FROM fact_mortality GROUP BY cause ORDER BY suppressed_pct DESC;

-- Q8. Drug overdose deaths by year, with bounds (inspect 2001 before trusting it)
SELECT year, observed_deaths, deaths_lower_bound, deaths_upper_bound, rate_per_100k
FROM v_state_mortality WHERE cause = 'drug_od' ORDER BY year;

-- Q9. Share of 2019 cases coming from the five largest counties
WITH big AS (SELECT fips FROM fact_population WHERE year = 2019 ORDER BY population DESC LIMIT 5)
SELECT ROUND(100.0 * SUM(cases) FILTER (WHERE fips IN (SELECT fips FROM big)) / SUM(cases), 1)
       AS top5_share_pct
FROM fact_disease_cases WHERE year = 2019;

-- Q10. Did extra data help the model? (all diseases together)
SELECT analysis, threshold, model_name, ROUND(delta_auc, 3) AS delta_auc,
       ROUND(lo, 3) AS ci_low, ROUND(hi, 3) AS ci_high, verdict
FROM v_model_results WHERE scope = 'all' ORDER BY analysis, threshold, model;
