-- 1. Revenue by seller state
SELECT s.seller_state,
        COUNT(*) AS items_sold,
        SUM(price) AS revenue
FROM order_items AS oi 
JOIN sellers AS s ON s.seller_id = oi.seller_id
GROUP BY s.seller_state
ORDER BY revenue DESC
LIMIT 5;

SELECT SUM(oi.price) FROM order_items AS oi JOIN sellers AS s ON s.seller_id = oi.seller_id;

SELECT SUM(price) FROM order_items;
LIMIT 5;

-- самая большая выручка у штата SP. выручка этого штата 8753396.21, а общая выручка 13591643.70, т.е. доля штат SP в общей выручке 64%


-- 2. Orderd and real people by custimer state
SELECT c.customer_state,
    COUNT(*) AS orders_cnt,
    COUNT(DISTINCT c.customer_unique_id) AS people,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM orders), 1) AS share_pct
FROM orders AS o 
JOIN customers AS c ON c.customer_id = o.customer_id
GROUP BY c.customer_state
ORDER BY orders_cnt DESC
LIMIT 5;

SELECT COUNT(*) FROM orders AS o JOIN customers AS c ON c.customer_id = o.customer_id;


-- 3. Average delivery time by product category (delivered orders only)
SELECT t.product_category_name_english AS category,
        COUNT(*) AS items,
        ROUND(AVG(EXTRACT(EPOCH FROM (o.order_delivered_customer_date - o.order_purchase_timestamp)) / 86400), 1) AS avg_delivery_days
FROM orders AS o  
JOIN order_items AS oi ON oi.order_id = o.order_id
JOIN products AS p ON p.product_id = oi.product_id
JOIN product_category_name_translation AS t ON t.product_category_name = p.product_category_name
WHERE o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL
GROUP BY t.product_category_name_english
HAVING COUNT(*) >= 100
ORDER BY avg_delivery_days DESC
LIMIT 5;

SELECT ROUND(AVG(EXTRACT(EPOCH FROM (order_delivered_customer_date - order_purchase_timestamp)) / 86400), 1) AS avg_days
FROM orders
WHERE order_status = 'delivered' AND order_delivered_customer_date IS NOT NULL;

-- Офисную мебель везут в среднем 20,8 дня, примерно в 1,7 раза дольше среднего (12,6 дня): крупногабаритные товары медленнее доставлять, и это кандидат на отдельные условия логистики

-- 4. Late delivery vs review score
SELECT CASE
    WHEN o.order_delivered_customer_date > o.order_estimated_delivery_date THEN 'late'
        ELSE 'on time'
    END AS delivery,
    COUNT(*) AS reviews,
    ROUND(AVG(r.review_score), 2) AS avg_score
FROM orders AS o   
JOIN order_reviews AS r ON r.order_id = o.order_id
WHERE o.order_status = 'delivered'
    AND o.order_delivered_customer_date IS NOT NULL
GROUP BY delivery
ORDER BY avg_score;

SELECT COUNT(*)
FROM order_reviews AS r
JOIN orders AS o ON o.order_id = r.order_id
WHERE o.order_status = 'delivered' AND o.order_delivered_customer_date IS NOT NULL;

-- Опаздывает 8% доставленных заказов, и их средняя оценка на 1,7 балла ниже (2,57 против 4,29), то есть примерно на 40%

-- 5. Payments by payment type (delivered orders only)
SELECT p.payment_type,
    COUNT(DISTINCT p.order_id) AS orders_cnt,
    SUM(p.payment_value) AS paid,
    ROUND(AVG(p.payment_installments), 1) AS avg_installments
FROM order_payments AS p    
JOIN orders AS o ON o.order_id = p.order_id
WHERE o.order_status = 'delivered'
GROUP BY p.payment_type
ORDER BY paid DESC;

SELECT SUM(p.payment_value)
FROM order_payments AS p
JOIN orders AS o ON o.order_id = p.order_id
WHERE o.order_status = 'delivered';

-- 78,5% денег проходит через кредитные карты, причём в среднем в рассрочку на 3,5 платежа: покупателям важно платить частями, и если убрать или удорожить рассрочку, продажи могут заметно упасть