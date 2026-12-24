-- Задача 1. Заказы по месяцам 2018 года, дёшево
SELECT
    purchase_ym,
    COUNT(*) AS total_orders
FROM olist.orders_partitioned
WHERE purchase_ym >= 201801
    AND purchase_ym < 201901
GROUP BY purchase_ym
ORDER BY total_orders DESC;


-- Задача 2. Где доставка дольше всего
SELECT
    c.customer_state,
    COUNT(o.order_id) AS total_orders,
    ROUND(AVG(TIMESTAMP_DIFF(o.order_delivered_customer_date, o.order_purchase_timestamp, DAY)), 1) AS avg_delivery
FROM olist.orders AS o
    JOIN olist.customers AS c
        ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
GROUP BY c.customer_state
ORDER BY avg_delivery DESC;

-- Задача 3. Месяц с самыми частыми опозданиями
SELECT
    purchase_ym,
    COUNT(order_id) AS total_orders,
    ROUND(COUNTIF(order_delivered_customer_date > order_estimated_delivery_date) * 100 / COUNT(*), 1) AS delay_rate
FROM olist.orders_partitioned
WHERE order_status = 'delivered'
    AND purchase_ym IS NOT NULL
    AND purchase_ym >= 201801
    AND purchase_ym < 201809
GROUP BY purchase_ym
ORDER BY delay_rate DESC;

-- Задача 4. Своя широкая таблица (денормализация на практике)
CREATE TABLE `olist.orders_wide` 
PARTITION BY RANGE_BUCKET(purchase_ym, GENERATE_ARRAY(201601, 201901, 1))
AS
SELECT
    EXTRACT(YEAR FROM o.order_purchase_timestamp) * 100
    + EXTRACT(MONTH FROM o.order_purchase_timestamp) AS purchase_ym,
    o.order_id,
    o.order_status,
    o.order_purchase_timestamp,
    c.customer_state,
    c.customer_city,
    COUNT(i.order_item_id) AS n_items,
    SUM(i.price) AS items_value
FROM olist.orders AS o
    JOIN olist.customers AS c
        ON o.customer_id = c.customer_id
    JOIN olist.order_items AS i
        ON o.order_id = i.order_id
GROUP BY purchase_ym, o.order_id, o.order_status, o.order_purchase_timestamp, c.customer_state, c.customer_city;

SELECT
    customer_state,
    COUNT(order_id) AS total_orders,
    ROUND(SUM(items_value), 2) AS total_revenue
FROM olist.orders_wide
WHERE purchase_ym = 201808
GROUP BY customer_state
ORDER BY total_revenue DESC;
-- 340 KB

-- Задача 5. Сколько стоит JOIN
SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(i.price), 2) AS total_revenue
FROM olist.order_items AS i
    JOIN olist.orders AS o
        ON i.order_id = o.order_id
    JOIN olist.customers AS c
        ON c.customer_id = o.customer_id
WHERE o.order_purchase_timestamp >= TIMESTAMP '2018-08-01'
    AND o.order_purchase_timestamp < TIMESTAMP '2018-09-01'
GROUP BY c.customer_state
ORDER BY total_revenue DESC;
-- 15 MB

-- Task 5 result: JOIN version 15 MB vs orders_wide (partition 201808) 340 KB, ~44x less:
-- no joins, only 3 columns read, and only one partition scanned.