INSERT INTO `YOUR_PROJECT.support_demo.orders`
(order_id, customer_name, order_status, estimated_delivery_date, last_updated)
VALUES
('12345', 'Jane Doe', 'Shipped', DATE '2026-04-14', CURRENT_TIMESTAMP()),
('23456', 'John Smith', 'Processing', DATE '2026-04-16', CURRENT_TIMESTAMP()),
('34567', 'Ava Brown', 'Delivered', DATE '2026-04-10', CURRENT_TIMESTAMP());