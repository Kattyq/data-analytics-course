-- Optional: clustering demo on Olist
-- 1) Clustered copy of orders_wide: partitioned by month AND sorted by customer_state inside each partition
CREATE TABLE olist.orders_wide_clustered
PARTITION BY RANGE_BUCKET(purchase_ym, GENERATE_ARRAY(201601, 201901, 1))
CLUSTER BY customer_state
AS
SELECT * FROM olist.orders_wide;

-- 2) Check: no rows lost (expected 98666)
SELECT COUNT(*) AS n_rows FROM olist.orders_wide_clustered;

-- 3) Same report, NOT clustered table: Aug 2018, only SP
SELECT customer_state, COUNT(order_id) AS total_orders, ROUND(SUM(items_value), 2) AS total_revenue
FROM olist.orders_wide
WHERE purchase_ym = 201808
  AND customer_state = 'SP'
GROUP BY customer_state;

-- 4) Same report, CLUSTERED table
SELECT customer_state, COUNT(order_id) AS total_orders, ROUND(SUM(items_value), 2) AS total_revenue
FROM olist.orders_wide_clustered
WHERE purchase_ym = 201808
  AND customer_state = 'SP'
GROUP BY customer_state;
