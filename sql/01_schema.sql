DROP SCHEMA IF EXISTS health CASCADE;
CREATE SCHEMA health;
SET search_path TO health;

CREATE TABLE dim_county (
  fips int PRIMARY KEY, county_name text NOT NULL,
  land_area_sqmi numeric, urban_pct numeric, median_age numeric);
CREATE TABLE dim_disease (
  disease_id int PRIMARY KEY, disease_name text NOT NULL UNIQUE, disease_group text NOT NULL);
CREATE TABLE fact_population (
  fips int REFERENCES dim_county, year int, population bigint NOT NULL,
  PRIMARY KEY (fips, year));
CREATE TABLE fact_disease_cases (
  fips int REFERENCES dim_county, year int, disease_id int REFERENCES dim_disease,
  cases int CHECK (cases >= 0), is_suppressed boolean NOT NULL,
  PRIMARY KEY (fips, year, disease_id));
CREATE TABLE fact_mortality (
  cause text, fips int REFERENCES dim_county, year int,
  deaths int, deaths_lo int, deaths_hi int, population bigint, is_suppressed boolean NOT NULL,
  PRIMARY KEY (cause, fips, year));
CREATE TABLE fact_model_results (
  analysis text, threshold numeric, scope text, model text,
  delta_auc numeric, lo numeric, hi numeric,
  PRIMARY KEY (analysis, threshold, scope, model));
