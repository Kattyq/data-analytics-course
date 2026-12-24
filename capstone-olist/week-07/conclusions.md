# Week 7 conclusions: PostgreSQL vs BigQuery

## Which tool for which task

**A. Order management for a small growing online shop → PostgreSQL.**
The application constantly inserts and updates single rows (new orders, status changes), which is an OLTP workload.
PostgreSQL enforces primary keys, UNIQUE and foreign keys, so duplicates and broken links are rejected; in BigQuery these constraints are not enforced, and frequent row-level updates are not what it is built for.

**B. Monthly analytical reports for management → BigQuery.**
At the very start reports could run in PostgreSQL if the load is tiny, but it is better to separate analytics so heavy queries never slow down or block customers' orders.
BigQuery stores data by columns and bills by bytes read, so a report reads only the columns and partitions it needs: in my test, the Aug 2018 orders query read about 14x less data on the partitioned table (6512 rows in both cases).

## Review: why denormalization fits BigQuery

The normalized week-6 schema (9 linked tables) is ideal for PostgreSQL, where data changes often and each fact must be updated in one place.
In BigQuery the data is loaded in batches and then only read, so duplicated values are not a risk; the source of truth stays in PostgreSQL, and changes are made there and reloaded.
Joining tables in every report is expensive in a distributed warehouse (rows have to be shuffled between machines), so it is cheaper to join once at load time and query one wide table.
Extra columns in a wide table cost almost nothing, because columnar storage reads and bills only the columns a query uses; storage is cheap, reading is what we pay for.