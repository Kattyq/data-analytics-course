-- Задача 1 (1 таблица). Сколько заказов в каждом статусе (order_status)? От большего к меньшему.

SELECT order_status,
        COUNT(*) AS ord_stat_count
FROM orders
GROUP BY order_status
ORDER BY ord_stat_count DESC;

-- Задача 2 (3 таблицы). Топ-5 категорий товаров по числу проданных позиций, с английскими названиями.

SELECT pr_name.product_category_name_english,
        COUNT(*) AS items_sold,
        SUM(or_it.price) AS total_revenue
FROM product_category_name_translation AS pr_name
JOIN products AS prod 
    ON pr_name.product_category_name = prod.product_category_name
JOIN order_items AS or_it 
    ON prod.product_id = or_it.product_id
GROUP BY pr_name.product_category_name_english
ORDER BY items_sold DESC
LIMIT 5;

-- Задача 3 (2 таблицы). Топ-3 продавца по выручке (SUM(price)), рядом с seller_id покажи штат продавца.

SELECT o.seller_id,
    s.seller_state,
    SUM(o.price) AS total_revenue
FROM order_items AS o  
JOIN sellers AS s
    ON o.seller_id = s.seller_id
GROUP BY o.seller_id, s.seller_state
ORDER BY total_revenue DESC
LIMIT 3;

-- Задача 4 (1 таблица, даты). В каком месяце 2017 года было больше всего заказов? Покажи топ-3 месяца.
-- Подсказка: формат 'YYYY-MM' и фильтр по году ты видела в конспекте, раздел 1.3 (TO_CHAR, DATE_TRUNC).

SELECT TO_CHAR(order_purchase_timestamp, 'YYYY-MM') AS month,
    COUNT(*) AS total_orders
FROM orders
WHERE order_purchase_timestamp >= '2017-01-01'
    AND order_purchase_timestamp < '2018-01-01'
GROUP BY TO_CHAR(order_purchase_timestamp, 'YYYY-MM')
ORDER BY total_orders DESC
LIMIT 3;

-- Задача 5 (3 таблицы). В каких штатах покупателей самая низкая средняя оценка отзывов? Только штаты, где не меньше 1000 отзывов. Покажи 3 худших.

SELECT c.customer_state,
    COUNT(*) AS total_review,
    ROUND(AVG(r.review_score), 2) AS mean_rev_score
FROM order_reviews AS r
    JOIN orders AS o 
        ON r.order_id = o.order_id
    JOIN customers AS c
        ON o.customer_id = c.customer_id
GROUP BY c.customer_state
HAVING COUNT(*) >= 1000
ORDER BY mean_rev_score
LIMIT 3;

-- Задача 6 (2 таблицы, сложная). Процент опоздавших доставок по штату покупателя, только доставленные заказы и штаты с 1000+ доставками. Топ-3 по проценту опозданий.
-- Подсказка: CASE из запроса 4 внутри SUM(...) превращает каждое опоздание в 1, а остальное в 0.

SELECT c.customer_state,
       COUNT(*) AS delivered,
       ROUND(100.0 * SUM(CASE WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 1 ELSE 0 END) / COUNT(*), 1) AS late_pct
FROM orders AS o
JOIN customers AS c ON o.customer_id = c.customer_id
WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
HAVING COUNT(*) >= 1000
ORDER BY late_pct DESC
LIMIT 3;