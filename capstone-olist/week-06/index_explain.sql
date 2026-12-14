EXPLAIN ANALYZE
SELECT order_id, order_status, order_purchase_timestamp
FROM orders
WHERE customer_id = '06b8999e2fba1a1fbc88172c00ba8bc7';

CREATE INDEX idx_orders_customer_id ON orders(customer_id);