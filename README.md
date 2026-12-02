# E-commerce Database Management

A PostgreSQL database design exercise for a small online shop. It demonstrates relational modelling, keys and constraints, normalization, and practical reporting queries. All sample people, products, and orders are fictional.

## Design

The core model separates customers, addresses, products, categories, orders, payments, and shipments. A junction table handles the many-to-many relationship between products and categories. Order line items preserve the price and discount at the time of purchase.

This keeps repeating facts in their own tables, uses foreign keys to protect relationships, and avoids storing derived totals that can become inconsistent. The design targets third normal form for the modeled entities.

```mermaid
erDiagram
  CUSTOMERS ||--o{ CUSTOMER_ADDRESSES : has
  ADDRESSES ||--o{ CUSTOMER_ADDRESSES : linked
  CUSTOMERS ||--o{ ORDERS : places
  ORDERS ||--|{ ORDER_ITEMS : contains
  PRODUCTS ||--o{ ORDER_ITEMS : sold_as
  PRODUCTS ||--o{ PRODUCT_CATEGORIES : classified
  CATEGORIES ||--o{ PRODUCT_CATEGORIES : groups
  ORDERS ||--o{ PAYMENTS : paid_by
  ORDERS ||--o{ SHIPMENTS : fulfilled_by
```

## Run it

Requires PostgreSQL 14 or newer and an empty database:

```sh
psql -d ecommerce_lab -f sql/01_schema.sql
psql -d ecommerce_lab -f sql/02_sample_data.sql
psql -d ecommerce_lab -f sql/03_queries.sql
```

The sample-data file uses `ON CONFLICT DO NOTHING`, so it can be rerun. Use a disposable database for learning. To reset only this project schema, run `DROP SCHEMA commerce CASCADE;` before setup.

## Example queries

The query file includes an order detail join, customer lifetime spend, product/category reporting, monthly revenue, payment reconciliation, and checks for orders without a payment or shipment.

## Structure

- `sql/01_schema.sql` — normalized tables, constraints, and indexes
- `sql/02_sample_data.sql` — fictional shop records
- `sql/03_queries.sql` — commented SQL examples

## Screenshots and sample output

This database-design project has no application screenshot. The Mermaid entity-relationship diagram above and the commented queries in sql/03_queries.sql show the model and example reporting workflow.

## Tech stack

PostgreSQL 14+ · relational modeling · SQL constraints, indexes, and reporting queries.

## Business value

Separating customers, orders, payments, shipments, and order items provides a foundation for consistent operational records and sales reporting while preserving order-time prices and discounts.
