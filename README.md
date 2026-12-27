# California County Public Health Analytics

![Cover](portfolio_cover.png)

An interactive Power BI dashboard on infectious disease and mortality trends across California's 58 counties.

**Tools:** Python (pandas) · PostgreSQL · SQL · Power BI (DAX)

## Background
This project continues my earlier research internship project at IIT Tirupati, [project3](https://github.com/pranoti711/project3), which tested whether mortality data helps predict rises in infectious disease. That project focused on modelling. This one turns its data and results into a data analyst solution: a clean data model, SQL analysis and a dashboard.

## Questions
1. Where are disease rates high, and how have they changed?
2. How many death counts are hidden, and what does that limit?
3. Did adding mortality data improve prediction?

## Dashboard

### Home
![Home page](images/01_home.png)

### County Overview
Cases, rates, year-on-year change, a county map and the highest-rate counties.
![County Overview](images/02_county_overview.png)

### Disease Trends
Long-term movement in cases and rates.
![Disease Trends](images/03_disease_trends.png)

### Mortality and Data Quality
Deaths, death rates and hidden counts.
![Mortality and Data Quality](images/04_mortality_quality.png)

### Did Mortality Help?
Comparison of model results.
![Model result](images/05_model_result.png)

## Key findings
- From 2009 to 2019, early syphilis cases rose 344%, coccidioidomycosis 279% and gonorrhoea 236%.
- The five most populous counties had 55% of reported cases in 2019.
- Homicide counts are hidden in 45% of county-year records, overdose in 25% and suicide in 24%.
- No model comparison showed a clear improvement from the added data.

## Data handling
- Chlamydia, gonorrhoea and early syphilis files end in 2021, so later totals are not comparable.
- Hidden (suppressed) counts are kept empty, not treated as zero.
- Only total rows are used, to avoid counting female, male and total together.
- The statewide overdose figure for 2001 looks unusually low and has not been verified.
- Results describe patterns and predictions. They do not show cause.

## Repository structure
    data/       cleaned star-schema tables (CSV)
    sql/        schema, load, views and analysis queries
    powerbi/    dashboard.pbix, DAX measures and theme
    images/     dashboard screenshots, charts and design assets

## Run it
From the project folder:

    createdb ca_health
    psql -d ca_health -f sql/01_schema.sql
    psql -d ca_health -f sql/02_load.sql
    psql -d ca_health -f sql/03_views.sql
    psql -d ca_health -f sql/04_analysis.sql

To explore the dashboard, open `powerbi/dashboard.pbix` in Power BI Desktop.

## Data sources
California county infectious disease and STD files, CDC WONDER mortality data and HRSA Area Health Resources Files. Model results come from the research project linked above.

**Author:** Pranoti Ashok Munjankar · [Portfolio](https://pranotiportfolio.vercel.app)
