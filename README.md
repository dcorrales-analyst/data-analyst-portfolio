# Daniel Corrales · Data analytics portfolio

**Power BI · SQL · Python** &nbsp; / &nbsp; Madrid, Spain &nbsp; / &nbsp; [LinkedIn](https://www.linkedin.com/in/daniel-corrales-analyst/) · [Español](#en-español)

I build Power BI reports for a banking client at ALTEN Spain. The question I come back to when two reports disagree is **which records were available when each figure was calculated?** These projects use synthetic data to explore that question, from source records to the dashboard.

## What did we know on 30 September?

A control reports zero incidents. Another has yet to report. Replacing the gap with zero would make a report with 75% coverage look complete. The [quarter-end case](https://github.com/dcorrales-analyst/data-analyst-portfolio/tree/main/04-quarter-end-reporting) shows how a late submission and a correction change the picture while keeping the original close reproducible.

[![Q3 reporting with synthetic data. Coverage rises from 75% to 100% on 1 October. Control C remains above its limit.](./04-quarter-end-reporting/snapshots.svg)](https://github.com/dcorrales-analyst/data-analyst-portfolio/tree/main/04-quarter-end-reporting)

[Read the two-page brief in English or Spanish](./04-quarter-end-reporting/quarter-end-report.pdf) · [Inspect the SQL](./04-quarter-end-reporting/quarter_end.sql) · [See the eight tests](./04-quarter-end-reporting/verify.py)

## Explore the projects

| Business question | What to look for | Go straight to the work |
| --- | --- | --- |
| [Can we reproduce a quarter-end report?](https://github.com/dcorrales-analyst/data-analyst-portfolio/tree/main/04-quarter-end-reporting) | SQLite separates observation dates from arrival dates. A left join keeps missing controls visible. | [Query](./04-quarter-end-reporting/quarter_end.sql) · [Tests](./04-quarter-end-reporting/verify.py) |
| [Did sales grow at the expense of margin?](https://github.com/dcorrales-analyst/data-analyst-portfolio/tree/main/03-powerbi-sales-dashboard) | A Power BI design with a star schema, a dashboard mock-up and 12 DAX measures for sales, margin and customer activity. | [Mock-up](./03-powerbi-sales-dashboard/dashboard_mockup.png) · [Model](./03-powerbi-sales-dashboard/data_model.md) · [DAX](./03-powerbi-sales-dashboard/dax_measures.md) |
| [Which customers come back?](https://github.com/dcorrales-analyst/data-analyst-portfolio/tree/main/01-sql-retail-analytics) | PostgreSQL groups customers by their first completed order. Compare retention by month and segment customers by recency, frequency and spend. | [Cohorts](./01-sql-retail-analytics/queries/03_cohort_retention.sql) · [RFM](./01-sql-retail-analytics/queries/02_segmentacion_rfm.sql) · [Checks](./01-sql-retail-analytics/queries/04_data_quality.sql) |
| [Can we trust the customer file?](https://github.com/dcorrales-analyst/data-analyst-portfolio/tree/main/02-python-etl-pipeline) | A Python pipeline normalises email addresses, removes duplicates and parses inconsistent sign-up dates before exploratory analysis. | [ETL](./02-python-etl-pipeline/02_etl_pipeline.py) · [Analysis](./02-python-etl-pipeline/03_eda_analysis.py) |

## Run the reporting case

From the repository root, run the following command with Python 3.8+ and SQLite 3.25+. The example runs in memory using the Python standard library.

~~~sh
python3 04-quarter-end-reporting/verify.py
~~~

The first report contains three of four expected values and one breach. After the late submission, coverage reaches 100% and the breach remains. One test rolls the cut-off back to 30 September and checks every selected revision.

## En español

Trabajo en ALTEN Spain desarrollando informes de riesgo y liquidez en Power BI para el sector bancario. Cuando dos cifras no cuadran, reviso la fecha de corte y sigo cada dato hasta su origen.

El [caso de cierre trimestral](https://github.com/dcorrales-analyst/data-analyst-portfolio/tree/main/04-quarter-end-reporting#cierre-trimestral) permite comprobar qué cambia al recibir un dato tarde. También puedes revisar [las medidas DAX de ventas](./03-powerbi-sales-dashboard/dax_measures.md), [la retención por cohortes](./01-sql-retail-analytics/queries/03_cohort_retention.sql) y [la limpieza de datos en Python](./02-python-etl-pipeline/02_etl_pipeline.py).

Todos los ejemplos utilizan datos ficticios. El proyecto de Power BI incluye la maqueta, las medidas y el modelo documentado para reproducirlo en Power BI Desktop.

[Daniel Corrales](https://github.com/dcorrales-analyst) · [LinkedIn en español](https://www.linkedin.com/in/daniel-corrales-analyst/?locale=es-ES) · [LinkedIn in English](https://www.linkedin.com/in/daniel-corrales-analyst/?locale=en-US)
