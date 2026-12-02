-- B1-старый. Клиенты, потратившие больше среднего клиента (подзапросы)
SELECT CustomerID,
       ROUND(total, 2) AS total
FROM (
    SELECT CustomerID,
           SUM(Quantity * UnitPrice) AS total
    FROM retail
    WHERE CustomerID IS NOT NULL
      AND Quantity > 0
    GROUP BY CustomerID
) AS t
WHERE total > (
    SELECT AVG(total)
    FROM (
        SELECT CustomerID,
               SUM(Quantity * UnitPrice) AS total
        FROM retail
        WHERE CustomerID IS NOT NULL
          AND Quantity > 0
        GROUP BY CustomerID
    ) AS t2
)
ORDER BY total DESC;

-- B1-CTE. То же самое через WITH
WITH customer_totals AS (
    SELECT CustomerID,
           SUM(Quantity * UnitPrice) AS total
    FROM retail
    WHERE CustomerID IS NOT NULL
      AND Quantity > 0
    GROUP BY CustomerID
),
avg_total AS (
    SELECT AVG(total) AS avg_value
    FROM customer_totals
)
SELECT CustomerID,
       ROUND(total, 2) AS total
FROM customer_totals
WHERE total > (SELECT avg_value FROM avg_total)
ORDER BY total DESC;

-- B2-старый. Доля возвратов по товарам (подзапросы)
SELECT s.StockCode,
       s.sold,
       r.returned,
       ROUND(100.0 * r.returned / s.sold, 1) AS return_pct
FROM (
    SELECT StockCode, SUM(Quantity) AS sold
    FROM retail
    WHERE Quantity > 0
    GROUP BY StockCode
) AS s
JOIN (
    SELECT StockCode, -SUM(Quantity) AS returned
    FROM retail
    WHERE Quantity < 0
    GROUP BY StockCode
) AS r
  ON s.StockCode = r.StockCode
WHERE s.sold >= 1000
ORDER BY return_pct DESC;

-- B2-CTE. То же самое через WITH
WITH sales AS (
    SELECT StockCode, SUM(Quantity) AS sold
    FROM retail
    WHERE Quantity > 0
    GROUP BY StockCode
),
returned_items AS (
    SELECT StockCode, -SUM(Quantity) AS returned
    FROM retail
    WHERE Quantity < 0
    GROUP BY StockCode
)
SELECT s.StockCode,
       s.sold,
       r.returned,
       ROUND(100.0 * r.returned / s.sold, 1) AS return_pct
FROM sales AS s
JOIN returned_items AS r
  ON s.StockCode = r.StockCode
WHERE s.sold >= 1000
ORDER BY return_pct DESC;