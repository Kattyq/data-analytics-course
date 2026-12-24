-- Q1 (week 6): revenue by seller state
-- Dialect changes: only table names (olist.<table>), logic unchanged
-- Bytes processed: 4.62 MB, billed: 20 MB (min 10 MB per table x 2 tables)
SELECT s.seller_state,
        COUNT(*) AS items_sold,
        SUM(price) AS revenue
FROM olist.order_items AS oi 
JOIN olist.sellers AS s ON s.seller_id = oi.seller_id
GROUP BY s.seller_state
ORDER BY revenue DESC
LIMIT 5;


-- Q3 (week 6): average delivery time by category
-- Dialect changes:
--   1) table name: product_category_name_translation -> category_translation (my BQ name)
--   2) EXTRACT(EPOCH FROM a - b) / 86400 -> TIMESTAMP_DIFF(a, b, SECOND) / 86400
--      (BigQuery has no EPOCH; TIMESTAMP_DIFF(..., DAY) would drop the fractional part)
-- Result matches Neon: office_furniture 20.84 days
SELECT t.product_category_name_english AS category,
        COUNT(*) AS items,
        ROUND(AVG(TIMESTAMP_DIFF(o.order_delivered_customer_date, o.order_purchase_timestamp, SECOND) / 86400), 2) AS avg_delivery_days
FROM olist.orders AS o  
JOIN olist.order_items AS oi ON oi.order_id = o.order_id
JOIN olist.products AS p ON p.product_id = oi.product_id
JOIN olist.category_translation AS t ON t.product_category_name = p.product_category_name
WHERE o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL
GROUP BY t.product_category_name_english
HAVING COUNT(*) >= 100
ORDER BY avg_delivery_days DESC
LIMIT 5;

-- Q4 (week 6): Late delivery vs review score
-- Dialect changes: only table names (olist.<table>), logic unchanged
SELECT CASE
    WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 'late'
        ELSE 'on time'
    END AS delivery,
    COUNT(*) AS reviews,
    ROUND(AVG(r.review_score), 2) AS avg_score
FROM olist.orders AS o   
JOIN olist.order_reviews AS r ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL
GROUP BY delivery
ORDER BY avg_score;