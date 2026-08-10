# ShopSphere — MySQL E-Commerce SQL Project

**ShopSphere** is a practical MySQL database and analytics project based on a fictional e-commerce platform. It demonstrates how SQL can be used to solve realistic business problems across **Sales, Finance, Marketing, Operations, and HR**.

## 📌 Project Overview

The project covers the complete SQL workflow — from database design and data manipulation to advanced analytics and automated database operations.

Key areas include:

- E-commerce database design
- Customer and order management
- Product and category analysis
- Sales and revenue analytics
- Employee hierarchy analysis
- Payment and data-integrity checks
- Customer segmentation
- Trigger-based automation and audit logging

## 🛠️ SQL Concepts

- DDL & DML
- Primary & Foreign Keys
- Constraints
- `INSERT`, `UPDATE`, `DELETE`, `ALTER TABLE`
- `JOIN`, `LEFT JOIN`, `CROSS JOIN`
- `UNION`, `UNION ALL`
- `INTERSECT`, `EXCEPT`
- Subqueries & Correlated Subqueries
- `EXISTS` / `NOT EXISTS`
- `ANY` / `ALL`
- CTEs & Recursive CTEs
- Window Functions:
  - `ROW_NUMBER()`
  - `RANK()`
  - `DENSE_RANK()`
  - `NTILE()`
  - `LAG()`
  - `SUM() OVER`
  - `AVG() OVER`
- Running totals
- Rolling averages
- Month-over-month growth
- Customer segmentation
- Top-N analysis
- Triggers & audit logging

## 🗂️ Repository Structure

```text
ShopSphere/
├── Readme.md
├── Capstone/
│   └── capstone.sql
├── Product/
│   └── Analysis.sql
├── sql/
│   ├── Schema.sql
│   └── Triggers.sql
├── support tables/
│   └── seed_data.sql
├── 05_triggers_solutions.sql
└── ERD.png
```

## 🗄️ Database Architecture

The database follows a relational e-commerce model:

```text
Customers
    ├── Orders ── Order_Items ── Products ── Categories
    │       └── Payments
    ├── Reviews
    └── Wishlist ── Wishlist_Items ── Products

Employees
    └── Manager Hierarchy
```

The schema also contains hierarchical relationships between:

- Employees → Managers
- Categories → Parent Categories

## 📊 Business Problems Covered

| Department     | Examples                                                |
| -------------- | ------------------------------------------------------- |
| **Sales**      | Order analysis, sales-rep workload, product performance |
| **Finance**    | Revenue, payment mismatches, customer spending          |
| **Marketing**  | Customer segmentation, cross-category shoppers          |
| **Operations** | Order status, delivery validation, product repricing    |
| **HR**         | Employee hierarchy, salary changes, audit logging       |
| **Management** | Revenue trends, rolling averages, capstone analytics    |

## ⚙️ Requirements

- **MySQL 8.0.31+**
- MySQL Workbench, DataGrip, or MySQL CLI

> `INTERSECT` and `EXCEPT` require MySQL 8.0.31 or later.

## 🚀 Setup

### 1. Create the database

```bash
mysql -u root -p -e "CREATE DATABASE shopsphere;"
```

### 2. Load the schema

Run from the root `ShopSphere` directory:

```bash
mysql -u root -p shopsphere < sql/Schema.sql
```

### 3. Load the seed data

```bash
mysql -u root -p shopsphere < "support tables/seed_data.sql"
```

### 4. Run product analysis

```bash
mysql -u root -p shopsphere < Product/Analysis.sql
```

### 5. Run the capstone

```bash
mysql -u root -p shopsphere < Capstone/capstone.sql
```

## 📈 ERD

The database structure and relationships are documented in:

**`ERD.png`**

## 🎯 Project Objective

The objective of ShopSphere is to demonstrate practical **MySQL, database management, and data analytics skills** by translating real-world business requirements into efficient and maintainable SQL solutions.

## 👨‍💻 Author

**Rudra Mandal**
