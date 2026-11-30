INSERT INTO commerce.customers VALUES
(1, 'ava.chen@example.test', 'Ava Chen', '2024-01-04'),
(2, 'noah.patel@example.test', 'Noah Patel', '2024-01-12'),
(3, 'mia.jones@example.test', 'Mia Jones', '2024-02-03'),
(4, 'leo.taylor@example.test', 'Leo Taylor', '2024-02-18')
ON CONFLICT DO NOTHING;

INSERT INTO commerce.addresses VALUES
(1, '10 Example Street', 'Sydney', 'NSW', '2000', 'AU'),
(2, '8 Sample Road', 'Melbourne', 'VIC', '3000', 'AU'),
(3, '22 Demo Lane', 'Brisbane', 'QLD', '4000', 'AU')
ON CONFLICT DO NOTHING;

INSERT INTO commerce.customer_addresses VALUES
(1, 1, 'billing', TRUE), (1, 1, 'shipping', TRUE),
(2, 2, 'billing', TRUE), (2, 2, 'shipping', TRUE),
(3, 3, 'billing', TRUE), (3, 3, 'shipping', TRUE),
(4, 1, 'billing', TRUE), (4, 3, 'shipping', TRUE)
ON CONFLICT DO NOTHING;

INSERT INTO commerce.categories VALUES
(1, 'Home'), (2, 'Outdoor'), (3, 'Stationery')
ON CONFLICT DO NOTHING;

INSERT INTO commerce.products VALUES
(1, 'HOME-MUG', 'Ceramic Travel Mug', 24.00, TRUE),
(2, 'HOME-LAMP', 'Desk Lamp', 49.00, TRUE),
(3, 'OUT-BAG', 'Everyday Daypack', 72.00, TRUE),
(4, 'OUT-BOTTLE', 'Steel Water Bottle', 28.00, TRUE),
(5, 'STAT-NOTE', 'Notebook Set', 15.00, TRUE),
(6, 'STAT-PEN', 'Gel Pen Pack', 9.00, TRUE)
ON CONFLICT DO NOTHING;

INSERT INTO commerce.product_categories VALUES
(1, 1), (2, 1), (3, 2), (4, 2), (5, 3), (6, 3), (1, 2)
ON CONFLICT DO NOTHING;

INSERT INTO commerce.orders VALUES
(5001, 1, '2025-01-04 10:15:00+11', 'shipped', 'AUD'),
(5002, 2, '2025-01-10 13:30:00+11', 'paid', 'AUD'),
(5003, 1, '2025-02-08 08:05:00+11', 'paid', 'AUD'),
(5004, 3, '2025-02-15 16:45:00+11', 'cancelled', 'AUD'),
(5005, 4, '2025-03-02 12:10:00+11', 'shipped', 'AUD'),
(5006, 2, '2025-03-18 09:20:00+11', 'paid', 'AUD')
ON CONFLICT DO NOTHING;

INSERT INTO commerce.order_items VALUES
(5001, 1, 1, 1, 24.00, 0), (5001, 2, 5, 2, 15.00, 0),
(5002, 1, 3, 1, 72.00, 10), (5003, 1, 2, 1, 49.00, 0),
(5003, 2, 6, 2, 9.00, 0), (5004, 1, 4, 1, 28.00, 0),
(5005, 1, 3, 1, 72.00, 0), (5005, 2, 4, 1, 28.00, 0),
(5006, 1, 5, 3, 15.00, 5)
ON CONFLICT DO NOTHING;

INSERT INTO commerce.payments VALUES
(9001, 5001, '2025-01-04 10:17:00+11', 54.00, 'card', 'captured'),
(9002, 5002, '2025-01-10 13:33:00+11', 64.80, 'wallet', 'captured'),
(9003, 5003, '2025-02-08 08:07:00+11', 67.00, 'card', 'captured'),
(9004, 5004, NULL, 28.00, 'card', 'failed'),
(9005, 5005, '2025-03-02 12:12:00+11', 100.00, 'bank_transfer', 'captured'),
(9006, 5006, '2025-03-18 09:22:00+11', 42.75, 'card', 'captured')
ON CONFLICT DO NOTHING;

INSERT INTO commerce.shipments VALUES
(7001, 5001, 1, '2025-01-05 09:00:00+11', 'Parcel Post', 'DEMO-AU-5001', 'delivered'),
(7002, 5005, 1, '2025-03-03 11:00:00+11', 'Parcel Post', 'DEMO-AU-5005', 'in_transit')
ON CONFLICT DO NOTHING;