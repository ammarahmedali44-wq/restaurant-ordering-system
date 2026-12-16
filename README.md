# Restaurant Ordering System

Individual project for **B103 Databases & Big Data**, Gisma University of Applied Sciences.

**Author:** Ammar Hassaan (GH1050816)
**Video demo:** https://youtu.be/N2-llubub4A

A relational database for a fast-food style restaurant: customers, staff, menu,
orders and the items inside each order. Built with MariaDB 13.1 and DBeaver.

---

## Project structure

```
restaurant-ordering-system/
├── sql/
│   ├── 01_schema.sql            creates the database, 6 tables, constraints, index
│   ├── 02_sample_data2.sql       sample data (re-runnable)
│   ├── 03_queries.sql           CRUD operations and reports
│   └── 04_constraint_tests.sql  statements that are supposed to fail
├── docs/
│   └── er_diagram.drawio.jpeg
├── screenshots/
└── README.md
```

## How to run

1. Install MariaDB and connect to it (I used DBeaver).
2. Run `sql/01_schema.sql`. This drops and rebuilds the `ammar_foodgisma` database.
3. Run `sql/02_sample_data2.sql`.
4. Run the queries in `sql/03_queries.sql` one by one.
5. Optional: run the statements in `sql/04_constraint_tests.sql` one at a time. Each one should be rejected.

Part A of `03_queries.sql` changes some data. Run `02_sample_data.sql` again to reset.

## Tables

| Table | Holds |
|---|---|
| `categories` | menu groups (Burgers, Pizza, ...) |
| `products` | menu items, price, and whether they are still on the menu |
| `customers` | registered customers |
| `employees` | staff and their role |
| `orders` | one row per order: who ordered, cashier, type, status, payment |
| `order_items` | the products inside each order, with quantity and price paid |

## Main design decisions

- **Price snapshot:** `order_items.unit_price` stores the price at the moment of the order, so a later price change does not rewrite old sales.
- **Products are hidden, not deleted:** a product that appears in orders is protected by `ON DELETE RESTRICT`. It is taken off the menu with `is_available = FALSE`.
- **Order type rules in the database:** a `CHECK` constraint makes dine-in orders need a table number, and delivery orders need an address and phone.
- **One payment per order:** payment method is a column in `orders`, because there are no split payments.
- **Cancelled orders do not count:** all sales reports only use `status = 'completed'`.
- **Index:** `idx_orders_status_date` on `orders(status, order_date)` supports the sales reports.
