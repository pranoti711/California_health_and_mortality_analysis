SET search_path TO health;

-- One row per county, year and disease, with rate per 100,000
CREATE VIEW v_county_disease AS
SELECT f.year, c.fips, c.county_name, d.disease_name, d.disease_group,
       f.cases, f.is_suppressed, p.population,
       ROUND(f.cases * 100000.0 / NULLIF(p.population, 0), 2) AS rate_per_100k
FROM fact_disease_cases f
JOIN dim_county c USING (fips)
JOIN dim_disease d USING (disease_id)
LEFT JOIN fact_population p USING (fips, year);

-- Statewide trend. The rate only uses counties where the count is known.
CREATE VIEW v_state_disease AS
SELECT year, disease_name, disease_group,
       SUM(cases) AS cases,
       ROUND(SUM(cases) * 100000.0 /
             NULLIF(SUM(population) FILTER (WHERE cases IS NOT NULL), 0), 2) AS rate_per_100k,
       COUNT(*) FILTER (WHERE is_suppressed) AS suppressed_counties
FROM v_county_disease
GROUP BY year, disease_name, disease_group;

-- Deaths with lower and upper bounds, because small counts are hidden
CREATE VIEW v_state_mortality AS
SELECT year, cause,
       SUM(deaths) AS observed_deaths,
       SUM(deaths_lo) AS deaths_lower_bound,
       SUM(deaths_hi) AS deaths_upper_bound,
       COUNT(*) FILTER (WHERE is_suppressed) AS suppressed_counties,
       ROUND(SUM(deaths) * 100000.0 /
             NULLIF(SUM(population) FILTER (WHERE deaths IS NOT NULL), 0), 2) AS rate_per_100k
FROM fact_mortality
GROUP BY year, cause;

CREATE VIEW v_model_results AS
SELECT *,
  CASE model WHEN 'B' THEN 'Add mortality' WHEN 'C' THEN 'Add air quality and drought'
             WHEN 'D' THEN 'Add everything' END AS model_name,
  CASE WHEN lo > 0 THEN 'Better' WHEN hi < 0 THEN 'Worse' ELSE 'No clear difference' END AS verdict
FROM fact_model_results;
