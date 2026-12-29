"""Run every query in queries.sql and print the results."""
from pathlib import Path

import duckdb

here = Path(__file__).parent
db = duckdb.connect()
db.execute("CREATE TABLE covid AS SELECT * FROM read_csv(?)", [str(here / "data" / "covid.csv.gz")])
for query in (here / "queries.sql").read_text(encoding="utf-8").split(";"):
    if "SELECT" in query:
        title = next(line for line in query.splitlines() if line.startswith("-- ") and line[3:4].isdigit())
        print("\n" + title[3:])
        print(db.sql(query))
