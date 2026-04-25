<div align="center">

# 🛍️ E-Commerce SQL Database

### *A clean, production-style MySQL schema that powers a miniature online store.*

[![MySQL](https://img.shields.io/badge/MySQL-8.x-4479A1?style=for-the-badge&logo=mysql&logoColor=white)](https://www.mysql.com/)
[![SQL](https://img.shields.io/badge/SQL-Standard-CC2927?style=for-the-badge&logo=microsoftsqlserver&logoColor=white)](https://en.wikipedia.org/wiki/SQL)
[![Status](https://img.shields.io/badge/status-complete-success?style=for-the-badge)]()
[![License](https://img.shields.io/badge/license-Educational-blue?style=for-the-badge)]()

*Schema design · Seed data · 10 business queries · Normalized model — all in one runnable script.*

---

</div>

## 📖 Overview

This project models a small e-commerce system in **MySQL** — customers browse a catalogue, place orders, and every order can contain many products. Everything needed to stand it up lives in a single, self-contained, idempotent script.

The work goes a step beyond the bare assignment: after the initial schema is built and seeded, it's **normalized** with a dedicated `order_items` table so orders can hold multiple line items, and totals are recalculated to stay consistent.

</br>

## 🗂️ Schema at a Glance

```
     ┌──────────────┐             ┌──────────────┐             ┌──────────────┐
     │  customers   │             │    orders    │             │ order_items  │
     ├──────────────┤   1    ∞   ├──────────────┤   1    ∞   ├──────────────┤
     │  id   (PK)   │ ─────────► │  id   (PK)   │ ─────────► │  id   (PK)   │
     │  name        │             │  customer_id │             │  order_id    │
     │  email       │             │  order_date  │             │  product_id  │──┐
     │  address     │             │  total_amount│             │  quantity    │  │
     └──────────────┘             └──────────────┘             │  unit_price  │  │
                                                               └──────────────┘  │
                                                                                 │
                                                        ┌──────────────┐         │
                                                        │   products   │ ◄───────┘
                                                        ├──────────────┤
                                                        │  id   (PK)   │
                                                        │  name        │
                                                        │  price       │
                                                        │  discount    │
                                                        │  description │
                                                        └──────────────┘
```

| Table | Purpose |
|:--|:--|
| **customers** | One row per shopper (name, email, address) |
| **products** | Catalogue of items — `discount` column added later via `ALTER TABLE` |
| **orders** | Header record for each purchase, linked to a customer |
| **order_items** | Introduced during normalization — links orders to products with quantity and captured unit price |

</br>

## ⚡ Quick Start

**Prerequisite** — MySQL 8.x installed and running *(5.7 works too, though `CHECK` constraints only take effect from 8.0.16+).*

```bash
# Option 1 — from the command line
mysql -u root -p < ecommerce.sql
```

```sql
-- Option 2 — inside any MySQL client (Workbench / DBeaver / TablePlus)
SOURCE /path/to/ecommerce.sql;
```

That's it. The `ecommerce` database now exists, is populated, and every query has executed inline.

</br>

## 🎯 Queries Answered

Every required question is numbered in the script to match the task list exactly.

| # | Business Question | Technique |
|:-:|:--|:--|
| **Q1** | Who placed an order in the last 30 days? | Subquery with `IN` |
| **Q2** | Total amount spent by each customer | `GROUP BY` + `HAVING` |
| **Q3** | Update Product C's price to 45.00 | `UPDATE` |
| **Q4** | Add a `discount` column to products | `ALTER TABLE ... ADD COLUMN` |
| **Q5** | Top 3 priciest products | `ORDER BY ... LIMIT` |
| **Q6** | Customers who bought Product A | `EXISTS` + multi-table join |
| **Q7** | Customer name + order date for every order | `INNER JOIN` |
| **Q8** | Orders above 150.00 | `WHERE` filter |
| **Q9** | Average order total | `AVG` aggregate |
| **⭐** | Normalize with an `order_items` table | Schema refactor |

</br>

## 🧠 Design Highlights

> *A few decisions that make the script a bit sharper than the minimum.*

- **🔁 Idempotent** — starts with `DROP DATABASE IF EXISTS`, so re-running is always safe.
- **📅 Relative dates** — orders use `CURDATE() - INTERVAL n DAY`, so the 30-day filter stays meaningful no matter when you run it.
- **🧩 Variety of SQL idioms** — mixes subqueries, `EXISTS`, `JOIN`, and `HAVING` across queries to show range.
- **♻️ Self-healing totals** — after `order_items` is introduced, `orders.total_amount` is recomputed from the line items for internal consistency.
- **🔐 Referential integrity** — foreign keys use thoughtful `ON DELETE` behaviour (`CASCADE` where safe, `RESTRICT` to prevent orphaned products).
- **🌍 UTF-8 friendly** — built on `utf8mb4`, so accented names and emojis work out of the box.

</br>

## 📁 Project Structure

```
.
├── 📄 ecommerce.sql    # Full solution: schema + seed data + 10 queries + normalization
├── 📄 README.md        # You're reading it
└── 📄 .gitignore
```

</br>

## 🛠️ Requirements

| Tool | Version |
|:--|:--|
| **MySQL** | 8.x recommended · 5.7 supported |
| **Client** | MySQL CLI, Workbench, DBeaver, TablePlus — any works |

</br>

## 👤 Author

Crafted by **Lokesh** as part of an SQL learning assignment.

</br>

## 📝 License

Free to use for educational purposes. Adapt it however helps you learn.

<div align="center">

---

*If this helped you, feel free to ⭐ the repo.*

</div>
