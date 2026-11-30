-- 1. Order detail: customer, order, product, and line value.
SELECT o.order_id, o.placed_at::date AS order_date, c.full_name, p.product_name,
       oi.quantity, oi.unit_price_at_purchase,
       ROUND(oi.quantity * oi.unit_price_at_purchase * (1 - oi.discount_pct / 100), 2) AS line_total
FROM commerce.orders AS o
JOIN commerce.customers AS c ON c.customer_id = o.customer_id
JOIN commerce.order_items AS oi ON oi.order_id = o.order_id
JOIN commerce.products AS p ON p.product_id = oi.product_id
ORDER BY o.placed_at, o.order_id, oi.line_number;

-- 2. Customer lifetime spend (completed sales only; discounts applied).
WITH order_totals AS (
    SELECT o.order_id, o.customer_id,
           SUM(oi.quantity * oi.unit_price_at_purchase * (1 - oi.discount_pct / 100)) AS order_total
    FROM commerce.orders AS o
    JOIN commerce.order_items AS oi ON oi.order_id = o.order_id
    WHERE o.status IN ('paid', 'shipped')
    GROUP BY o.order_id, o.customer_id
)
SELECT c.full_name, COUNT(*) AS orders,
       ROUND(SUM(ot.order_total), 2) AS lifetime_spend
FROM order_totals AS ot
JOIN commerce.customers AS c ON c.customer_id = ot.customer_id
GROUP BY c.customer_id, c.full_name
ORDER BY lifetime_spend DESC;

-- 3. Product performance across many-to-many categories.
SELECT cat.category_name, p.product_name,
       SUM(oi.quantity) AS units_sold,
       ROUND(SUM(oi.quantity * oi.unit_price_at_purchase * (1 - oi.discount_pct / 100)), 2) AS revenue
FROM commerce.categories AS cat
JOIN commerce.product_categories AS pc ON pc.category_id = cat.category_id
JOIN commerce.products AS p ON p.product_id = pc.product_id
JOIN commerce.order_items AS oi ON oi.product_id = p.product_id
JOIN commerce.orders AS o ON o.order_id = oi.order_id AND o.status IN ('paid', 'shipped')
GROUP BY cat.category_name, p.product_id, p.product_name
ORDER BY cat.category_name, revenue DESC;

-- 4. Monthly revenue with a window-function running total.
WITH monthly AS (
    SELECT DATE_TRUNC('month', o.placed_at)::date AS month,
           SUM(oi.quantity * oi.unit_price_at_purchase * (1 - oi.discount_pct / 100)) AS revenue
    FROM commerce.orders AS o
    JOIN commerce.order_items AS oi ON oi.order_id = o.order_id
    WHERE o.status IN ('paid', 'shipped')
    GROUP BY 1
)
SELECT month, ROUND(revenue, 2) AS revenue,
       ROUND(SUM(revenue) OVER (ORDER BY month), 2) AS cumulative_revenue
FROM monthly ORDER BY month;

-- 5. Captured-payment reconciliation. A mismatch should be investigated.
WITH order_totals AS (
    SELECT o.order_id,
           SUM(oi.quantity * oi.unit_price_at_purchase * (1 - oi.discount_pct / 100)) AS order_total
    FROM commerce.orders AS o
    JOIN commerce.order_items AS oi ON oi.order_id = o.order_id
    WHERE o.status IN ('paid', 'shipped')
    GROUP BY o.order_id
), captured AS (
    SELECT order_id, SUM(amount) AS captured_total
    FROM commerce.payments WHERE status = 'captured' GROUP BY order_id
)
SELECT ot.order_id, ROUND(ot.order_total, 2) AS order_total,
       ROUND(COALESCE(c.captured_total, 0), 2) AS captured_total,
       ROUND(ot.order_total - COALESCE(c.captured_total, 0), 2) AS difference
FROM order_totals AS ot LEFT JOIN captured AS c ON c.order_id = ot.order_id
WHERE ABS(ot.order_total - COALESCE(c.captured_total, 0)) > 0.01
ORDER BY ot.order_id;

-- 6. Fulfilment queue: paid/shipped orders without a delivered shipment.
SELECT o.order_id, c.full_name, o.status AS order_status
FROM commerce.orders AS o
JOIN commerce.customers AS c ON c.customer_id = o.customer_id
WHERE o.status IN ('paid', 'shipped')
  AND NOT EXISTS (
      SELECT 1 FROM commerce.shipments AS s
      WHERE s.order_id = o.order_id AND s.status = 'delivered'
  )
ORDER BY o.placed_at;