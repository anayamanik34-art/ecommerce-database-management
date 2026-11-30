CREATE SCHEMA IF NOT EXISTS commerce;

CREATE TABLE IF NOT EXISTS commerce.customers (
    customer_id INTEGER PRIMARY KEY,
    email TEXT NOT NULL UNIQUE,
    full_name TEXT NOT NULL,
    created_at DATE NOT NULL
);

CREATE TABLE IF NOT EXISTS commerce.addresses (
    address_id INTEGER PRIMARY KEY,
    line_1 TEXT NOT NULL,
    suburb TEXT NOT NULL,
    state_region TEXT NOT NULL,
    postal_code TEXT NOT NULL,
    country_code CHAR(2) NOT NULL
);

CREATE TABLE IF NOT EXISTS commerce.customer_addresses (
    customer_id INTEGER NOT NULL REFERENCES commerce.customers(customer_id),
    address_id INTEGER NOT NULL REFERENCES commerce.addresses(address_id),
    address_type TEXT NOT NULL CHECK (address_type IN ('billing', 'shipping')),
    is_default BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (customer_id, address_id, address_type)
);

CREATE TABLE IF NOT EXISTS commerce.categories (
    category_id INTEGER PRIMARY KEY,
    category_name TEXT NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS commerce.products (
    product_id INTEGER PRIMARY KEY,
    sku TEXT NOT NULL UNIQUE,
    product_name TEXT NOT NULL,
    unit_price NUMERIC(10, 2) NOT NULL CHECK (unit_price >= 0),
    active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE IF NOT EXISTS commerce.product_categories (
    product_id INTEGER NOT NULL REFERENCES commerce.products(product_id),
    category_id INTEGER NOT NULL REFERENCES commerce.categories(category_id),
    PRIMARY KEY (product_id, category_id)
);

CREATE TABLE IF NOT EXISTS commerce.orders (
    order_id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES commerce.customers(customer_id),
    placed_at TIMESTAMPTZ NOT NULL,
    status TEXT NOT NULL CHECK (status IN ('pending', 'paid', 'shipped', 'cancelled', 'refunded')),
    currency_code CHAR(3) NOT NULL
);

CREATE TABLE IF NOT EXISTS commerce.order_items (
    order_id INTEGER NOT NULL REFERENCES commerce.orders(order_id),
    line_number SMALLINT NOT NULL,
    product_id INTEGER NOT NULL REFERENCES commerce.products(product_id),
    quantity INTEGER NOT NULL CHECK (quantity > 0),
    unit_price_at_purchase NUMERIC(10, 2) NOT NULL CHECK (unit_price_at_purchase >= 0),
    discount_pct NUMERIC(5, 2) NOT NULL DEFAULT 0 CHECK (discount_pct BETWEEN 0 AND 100),
    PRIMARY KEY (order_id, line_number)
);

CREATE TABLE IF NOT EXISTS commerce.payments (
    payment_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES commerce.orders(order_id),
    paid_at TIMESTAMPTZ,
    amount NUMERIC(12, 2) NOT NULL CHECK (amount > 0),
    method TEXT NOT NULL CHECK (method IN ('card', 'wallet', 'bank_transfer')),
    status TEXT NOT NULL CHECK (status IN ('authorized', 'captured', 'failed', 'refunded'))
);

CREATE TABLE IF NOT EXISTS commerce.shipments (
    shipment_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL REFERENCES commerce.orders(order_id),
    address_id INTEGER NOT NULL REFERENCES commerce.addresses(address_id),
    shipped_at TIMESTAMPTZ,
    carrier TEXT NOT NULL,
    tracking_reference TEXT UNIQUE,
    status TEXT NOT NULL CHECK (status IN ('label_created', 'in_transit', 'delivered', 'returned'))
);

CREATE INDEX IF NOT EXISTS idx_orders_customer_placed ON commerce.orders(customer_id, placed_at DESC);
CREATE INDEX IF NOT EXISTS idx_order_items_product ON commerce.order_items(product_id);
CREATE INDEX IF NOT EXISTS idx_payments_order_status ON commerce.payments(order_id, status);
CREATE INDEX IF NOT EXISTS idx_shipments_order_status ON commerce.shipments(order_id, status);