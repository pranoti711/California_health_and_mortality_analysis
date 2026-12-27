-- Run from the project folder:  psql -d ca_health -f sql/02_load.sql
SET search_path TO health;
\copy dim_county(fips,county_name,land_area_sqmi,urban_pct,median_age) FROM 'data/dim_county.csv' CSV HEADER
\copy dim_disease(disease_id,disease_name,disease_group) FROM 'data/dim_disease.csv' CSV HEADER
\copy fact_population(fips,year,population) FROM 'data/fact_population.csv' CSV HEADER
\copy fact_disease_cases(fips,year,disease_id,cases,is_suppressed) FROM 'data/fact_disease_cases.csv' CSV HEADER
\copy fact_mortality(cause,fips,year,deaths,deaths_lo,deaths_hi,population,is_suppressed) FROM 'data/fact_mortality.csv' CSV HEADER
\copy fact_model_results(analysis,threshold,scope,model,delta_auc,lo,hi) FROM 'data/fact_model_results.csv' CSV HEADER
