-- Window function review: number each person's orders by date
WITH person_orders AS (
    SELECT c.customer_unique_id,
           o.order_id,
           o.order_purchase_timestamp,
           SUM(oi.price) AS order_total,
           ROW_NUMBER() OVER (PARTITION BY c.customer_unique_id ORDER BY o.order_purchase_timestamp) AS order_n
    FROM orders AS o   
    JOIN customers AS c ON c.customer_id = o.customer_id
    JOIN order_items AS oi ON oi.order_id = o.order_id
    GROUP BY c.customer_unique_id, o.order_id, o.order_purchase_timestamp
)
SELECT order_n,
    COUNT(*) AS orders_cnt,
    ROUND(AVG(order_total), 2) AS avg_order_total
FROM person_orders
WHERE order_n <= 3
GROUP BY order_n
ORDER BY order_n;

-- С каждым следующим заказом чек снижается: 2-й на 10%, 3-й на 14% дешевле первого
-- нормализация убирает дубли и защищает данные, но аналитику за это приходится «собирать» нужную картину обратно через JOIN, а иногда и GROUP BY, прежде чем считать.
