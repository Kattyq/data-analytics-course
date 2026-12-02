--  InvoiceNo StockCode Description  Quantity InvoiceDate  UnitPrice  CustomerID Country

-- Вывод: обычно возвраты составляют меньше 10% выручки месяца.
-- Выделяются декабрь 2011 (32.1%) и январь 2011 (19%): в каждом из них один крупный
-- возврат целого заказа; в декабре ещё и неполный месяц (данные до 9 декабря).
-- Это разовые случаи, а не рост возвратов: их стоит проверить отдельно, а не делать вывод о качестве товаров.
WITH monthly AS (
    SELECT 
        strftime('%Y-%m', InvoiceDate) AS month,
        SUM(Quantity * UnitPrice) AS revenue
    FROM retail
    WHERE Quantity > 0
    GROUP BY month
),

returns AS (
    SELECT 
        strftime('%Y-%m', InvoiceDate) AS month,
        -SUM(Quantity * UnitPrice) AS returned
    FROM retail
    WHERE Quantity < 0
    GROUP BY month
)

SELECT 
       monthly.month AS month,
       ROUND(monthly.revenue, 2) AS revenue,
       ROUND(returns.returned, 2) AS returned,
       ROUND((100.0 * returns.returned / monthly.revenue), 1) AS returned_pct
FROM monthly
LEFT JOIN returns
    ON monthly.month = returns.month
ORDER BY monthly.month;

