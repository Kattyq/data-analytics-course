-- Q-before: all orders for Aug 2018, UNPARTITIONED table
SELECT order_id, customer_id, order_purchase_timestamp
FROM olist.orders
WHERE order_purchase_timestamp >= TIMESTAMP '2018-08-01'
    AND order_purchase_timestamp < TIMESTAMP '2018-09-01'; 

-- Sandbox requires dataset default expirations under 60 days
ALTER SCHEMA olist
SET OPTIONS (
  default_table_expiration_days = 59,
  default_partition_expiration_days = 59
);

-- Partitioned copy of orders: one partition per purchase month (integer YYYYMM)
CREATE TABLE olist.orders_partitioned
PARTITION BY RANGE_BUCKET(purchase_ym, GENERATE_ARRAY(201601, 201901, 1))
AS
SELECT
    *,
    EXTRACT(YEAR FROM order_purchase_timestamp) * 100
        + EXTRACT(MONTH FROM order_purchase_timestamp) AS
    purchase_ym
FROM olist.orders;

-- Q-after: all orders for Aug 2018, PARTITIONED table (filter on partition column)
SELECT order_id, customer_id, order_purchase_timestamp
FROM olist.orders_partitioned
WHERE purchase_ym = 201808

-- Result: both queries return 6512 rows (Aug 2018)
-- Q-before (orders, no partitions):       bytes processed ~7.21 MB
-- Q-after  (orders_partitioned, 201808):  bytes processed ~ 0.5 MB
-- Partition pruning reads ~14x less data. Bytes billed = 10 MB for both (min per table).

-- Trap: partitioned table, but filter is NOT on the partition column
SELECT order_id, customer_id, order_purchase_timestamp
FROM olist.orders_partitioned
WHERE order_purchase_timestamp >= TIMESTAMP '2018-08-01'
  AND order_purchase_timestamp <  TIMESTAMP '2018-09-01';

-- Trap result: bytes processed ~7.21 MB (no pruning: filter is not on partition column purchase_ym)