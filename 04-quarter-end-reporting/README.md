# What did we know at quarter-end?

**SQL · SQLite · Python · Data quality**  
[Resumen en español](#cierre-trimestral) · [Two-page brief / Informe ES–EN](./quarter-end-report.pdf) · [SQL](./quarter_end.sql) · [Tests](./verify.py)

A September figure arrives on 1 October. Should it appear in the September report? It belongs in a **revised** report. A faithful copy of what the team saw on 30 September must still show the gap.

![Three views of Q3 2026. Coverage moves from 75% to 100% after a late submission. One breach remains in all three views.](./snapshots.svg)

## Reading the result

Four controls are expected. The example uses nine fictional observations and revisions. The reporting period stays fixed at 1 July through 30 September 2026.

| Control | Limit | 30 Sep | 1 Oct | 2 Oct | Why it matters |
| --- | ---: | ---: | ---: | ---: | --- |
| A · Open incidents | 3 | 0 | 0 | 0 | Zero is a reported value. |
| B · Pending reviews | 6 | Missing | 5 | 5 | The previous value is from June. The September submission arrives late. |
| C · Unmatched records | 2 | **4** | **4** | **4** | The lower October observation belongs to Q4. Using it would hide the breach. |
| D · Delayed batches | 4 | 4 | 4 | 3 | The latest same-day revision equals the limit. A later correction reduces it. |

**Decision at close.** Follow up on B and investigate C. When B arrives, the follow-up on missing data can close. The breach on C still needs attention.

## Reproduce the report

From this directory, run the following command using Python 3.8+ with SQLite 3.25+.

~~~sh
python3 verify.py
~~~

The script uses the standard library and an in-memory database. It prints three snapshots and runs eight tests, including a return to the original close, an unreported control and an empty inventory.

To inspect the SQL yourself, start a fresh SQLite shell in this directory and run the following commands.

~~~sql
.read quarter_end.sql
UPDATE report_dates SET known_by = '2026-10-01' WHERE id = 1;
SELECT * FROM quarter_end ORDER BY check_id;
SELECT * FROM summary;
~~~

## Why the order of operations matters

1. Filter by both the observation period and the receipt date **before** ranking. Otherwise an October record can displace a valid September observation.
2. Use `ROW_NUMBER()` per control, ordered by observation date, receipt date and revision ID, all descending. The example assumes that a higher ID breaks same-day ties.
3. Start with the inventory and keep the rank condition inside the `LEFT JOIN`. A missing control stays in the denominator. The numerator counts non-null values, including zero.
4. Flag only values strictly above their limit. A missing value has its own status. Coverage is undefined if the inventory is empty.

Dates are inclusive and use a single time zone. This example requires one eligible observation per control in the quarter. A production report would also need a definition of freshness for each control.

## Cierre trimestral

El 30 de septiembre hay cuatro controles previstos y tres recibidos. A registra cero incidencias y B sigue pendiente. Si se sustituyera la ausencia por otro cero, la cobertura aparente pasaría del 75 % al 100 % y nadie reclamaría el dato.

El 1 de octubre llega el dato de B. El día 2 se corrige D. En las tres versiones, C sigue por encima de su límite. Su nuevo valor corresponde al trimestre siguiente. Para reproducir el cierre original basta con volver a fijar `known_by` en `2026-09-30`.

[Volver al portfolio / Back to portfolio](../) · Caso de práctica con datos sintéticos. No contiene datos ni código de clientes.
