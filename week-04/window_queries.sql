-- A1. Ранг клиента по сумме покупок внутри своей страны
SELECT Country,
       CustomerID,
       ROUND(SUM(Quantity * UnitPrice), 2) AS total,
       RANK() OVER (
            PARTITION BY Country 
            ORDER BY SUM(Quantity * UnitPrice) DESC
       ) AS rank_in_country
FROM retail
WHERE CustomerID IS NOT NULL
    AND Quantity > 0
GROUP BY Country, CustomerID
ORDER BY Country, rank_in_country;

-- А2. Топ-3 клиента в каждой стране
WITH ranked AS (
    SELECT Country,
    CustomerID,
    ROUND(SUM(Quantity * UnitPrice), 2) AS total,
    ROW_NUMBER() OVER (
        PARTITION BY Country
        ORDER BY SUM(Quantity * UnitPrice) DESC
    ) AS rn
    FROM retail
    WHERE CustomerID IS NOT NULL
        AND Quantity > 0
    GROUP BY Country, CustomerID
)
SELECT *
FROM ranked
WHERE rn <= 3
ORDER BY Country, rn;

-- A3. Выручка по месяцам и накопительный итог
WITH monthly AS (
    SELECT strftime('%Y-%m', InvoiceDate) AS month,
        SUM(Quantity * UnitPrice) AS revenue
    FROM retail
    WHERE Quantity > 0
    GROUP BY month
)
SELECT month,
    ROUND(revenue, 2) AS revenue,
    ROUND(SUM(revenue) OVER (
        ORDER BY month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW    
    ), 2) AS running_total
FROM monthly
ORDER BY month;

-- А3-проверка: вся выручка без возвратов
SELECT ROUND(SUM(Quantity * UnitPrice), 2) AS total_revenue
FROM retail
WHERE Quantity > 0;

-- А4. Разница суммы заказа с предыдущим заказом клиента
WITH orders AS (
    SELECT CustomerID,
           InvoiceNo,
           MIN(InvoiceDate) AS order_date,
           SUM(Quantity * UnitPrice) AS order_total
    FROM retail
    WHERE CustomerID IS NOT NULL
        AND Quantity > 0
    GROUP BY CustomerID, InvoiceNo
),
with_prev AS (
    SELECT CustomerID,
           InvoiceNo,
           order_date,
           order_total,
           LAG(order_total) OVER (
                PARTITION BY CustomerID
                ORDER BY order_date
           ) AS prev_total
    FROM orders
)

SELECT CustomerID,
    InvoiceNo,
    order_date,
    ROUND(order_total, 2) AS order_total,
    ROUND(prev_total, 2) AS prev_total,
    ROUND(order_total - prev_total, 2) AS diff 
FROM with_prev
ORDER BY CustomerID, order_date;