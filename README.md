# COVID-19 in SQL, without falling into the traps

Five questions about the pandemic, answered in SQL. The data is public and simple, and it's still surprisingly easy to get wrong.

[**See the queries**](queries.sql)

## Trap 1: adding up running totals

`total_deaths` already includes every earlier day. Add it up over time and you count the same people again and again:

| Country | Wrong: `SUM` | Right: `MAX` | Too high by |
|---|---|---|---|
| Canada | 57,278,070 | 55,282 | 1,036 times |
| India | 636,656,068 | 533,623 | 1,193 times |
| United States | 1,302,221,334 | 1,193,165 | 1,091 times |

The wrong answer for Canada is more people than live there. I know this trap well, because an earlier version of this project fell into it.

## Trap 2: doses aren't people

| Country | Doses per 100 people | People with at least one dose |
|---|---|---|
| Canada | 267.5 | 90.3% |
| United States | 200.0 | 79.9% |
| India | 155.7 | 72.5% |
| Nigeria | 60.9 | 42.9% |

## Which continent was hit hardest?

| Continent | Reported deaths per million people |
|---|---|
| South America | 3,104 |
| North America | 2,784 |
| Europe | 2,581 |
| Oceania | 731 |
| Asia | 347 |
| Africa | 182 |

These are *reported* deaths. Countries counted and tested very differently, so low numbers don't always mean fewer deaths.

## Run it

```bash
pip install -r requirements.txt
python run.py
```

The queries use grouping, common table expressions and window functions. They run in [DuckDB](https://duckdb.org), so there's no database to set up.

Data: [Our World in Data](https://github.com/owid/covid-19-data), up to August 2024 (CC BY 4.0). I kept only the columns and rows these queries need.
