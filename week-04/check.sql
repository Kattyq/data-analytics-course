-- Проверка 1: сколько всего строк
SELECT COUNT(*) AS rows_total
FROM retail;

-- Проверка 2: первая и последняя дата
SELECT MIN(InvoiceDate) AS first_date,
       MAX(InvoiceDate) AS last_date
FROM retail;

-- Проверка 3: строки без клиента и строки возвратов
SELECT SUM(CustomerID IS NULL) AS no_customer,
       SUM(InvoiceNo LIKE 'C%') AS RETURNS
FROM retail;

-- Проверка 5: самые дорогие строки
SELECT StockCode, Description, UnitPrice
FROM retail
WHERE Quantity > 0
ORDER BY UnitPrice DESC
LIMIT 10;

