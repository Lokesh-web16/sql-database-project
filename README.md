# 🛒 E-Commerce SQL Assignment

> A MySQL project that models a small online store — customers, products, orders — and answers real business questions with clean, commented queries.

---

## 📌 What's This About?

This repository is the solution to a classic SQL assignment: build a small e-commerce database from scratch, seed it with believable data, and write queries that answer day-to-day business questions like *"who ordered what?"* and *"which products bring in the most money?"*.

Everything lives in a single self-contained script — `ecommerce.sql` — that you can drop into MySQL and run end to end.

---

## 🧱 What's Inside the Database

```
┌─────────────┐         ┌──────────────┐         ┌───────────────┐
│  customers  │ 1 ──── ∞│   orders     │ 1 ──── ∞│  order_items  │∞ ──── 1 ┌──────────┐
│             │         │              │         │               │         │ products │
│  id         │         │  id          │         │  id           │         │          │
│  name       │         │  customer_id │         │  order_id     │         │  id      │
│  email      │         │  order_date  │         │  product_id   │         │  name    │
│  address    │         │  total_amount│         │  quantity     │         │  price   │
└─────────────┘         └──────────────┘         │  unit_price   │         │  discount│
                                                 └───────────────┘         │  description
                                                                           └──────────┘
```

- **customers** — one row per shopper
- **products** — the catalogue, with a `discount` column added later via `ALTER TABLE`
- **orders** — one row per checkout event
- **order_items** — introduced during the normalization step; lets one order hold many products

---

## ⚡ Quick Start

**1.** Make sure MySQL is installed and running. You can check with:
```bash
mysql --version
```

**2.** Run the script:
```bash
mysql -u root -p < ecommerce.sql
```

Or open it in **MySQL Workbench** and hit the ⚡ execute button.

**3.** Done. The `ecommerce` database now exists, is populated, and the queries have executed inline.

---

## 🎯 Questions Answered (Query Index)

The script is divided into clearly labeled sections. Here's the cheat sheet:

| # | Business Question | Section in SQL |
|---|---|---|
| 1 | Who placed an order in the last 30 days? | Q1 |
| 2 | How much has each customer spent in total? | Q2 |
| 3 | Bump Product C's price to 45.00 | Q3 |
| 4 | Add a `discount` column to products | Q4 |
| 5 | What are the 3 priciest products? | Q5 |
| 6 | Which customers bought Product A? | Q6 |
| 7 | Join orders with customer names and dates | Q7 |
| 8 | Show orders above ₹150 | Q8 |
| 9 | What's the average order value? | Q9 |
| ⭐ | Normalize with an `order_items` table | Section 5 |

---

## 🧠 Interesting Technique Choices

A few design decisions that make this script a bit more robust than a bare-minimum solution:

- **Idempotent** — script starts with `DROP DATABASE IF EXISTS`, so re-running it is always safe.
- **Relative dates** — orders use `CURDATE() - INTERVAL n DAY` so the 30-day filter always produces meaningful rows no matter when you run it.
- **Mixed query styles** — uses subqueries, `EXISTS`, `JOIN`, and `HAVING` at different points to show different SQL idioms.
- **Self-healing totals** — after creating `order_items`, the `orders.total_amount` column is recalculated from the line items so the data stays internally consistent.
- **Referential integrity** — foreign keys use appropriate `ON DELETE` behaviour (`CASCADE` where safe, `RESTRICT` to prevent orphaned products).
- **UTF-8 friendly** — database is created with `utf8mb4` so customer names with accents or emojis work fine.

---

## 📂 Files

```
.
├── ecommerce.sql   ← the full solution (schema + data + 10 queries)
├── README.md       ← this file
└── .gitignore
```

---

## 🔧 Requirements

- MySQL 8.x (5.7 should also work, though `CHECK` constraints only took effect in 8.0.16+)
- Any MySQL client: Workbench, DBeaver, TablePlus, or the plain `mysql` CLI

---

## 📝 License

Free to use for educational purposes. Adapt it however helps you learn.
