-- Row counts check after loading Olist into BigQuery
SELECT 'orders' AS table_name, COUNT(*) AS n_rows FROM olist.orders
UNION ALL
SELECT 'customers', COUNT(*) FROM olist.customers
UNION ALL
SELECT 'order_items', COUNT(*) FROM olist.order_items
UNION ALL
SELECT 'order_payments', COUNT(*) FROM olist.order_payments
UNION ALL
SELECT 'order_reviews', COUNT(*) FROM olist.order_reviews
UNION ALL
SELECT 'products', COUNT(*) FROM olist.products
UNION ALL
SELECT 'sellers', COUNT(*) FROM olist.sellers
UNION ALL
SELECT 'geolocation', COUNT(*) FROM olist.geolocation
UNION ALL
SELECT 'category_translation', COUNT(*) FROM olist.category_translation
ORDER BY n_rows DESC;

-- Result (2026-12-22), bytes processed: 0 B (row counts come from table metadata)
-- Row	table_name	n_rows
-- 1	geolocation	1000163
-- 2	order_items	112650
-- 3	order_payments	103886
-- 4	orders	99441
-- 5	customers	99441
-- 6	order_reviews	99224
-- 7	products	32951
-- 8	sellers	3095
-- 9	category_translation	71	