# 🏟️ Sports Complex Booking System — SQL Project

A complete, production-style relational database project built in **MySQL**, covering database design, querying, views, stored procedures, triggers, functions, and advanced analytics.

> Built as a portfolio project to demonstrate end-to-end SQL skills for **Data Analyst** and **SQL Developer** roles.

---

## 📌 Project Overview

A database system to manage sports room bookings — tracking members, rooms, reservations, payments, and cancellations with automated fine calculation.

**Tech Stack:** MySQL 8.0+

---

## 🗂️ Database Schema

Three core tables with referential integrity:

```
Members ──< Bookings >── Rooms
```

| Table | Description |
|---|---|
| `Members` | Member profiles, membership type, status |
| `Rooms` | Sports courts/halls, sport type, pricing |
| `Bookings` | Reservations linking members to rooms, with payment & booking status |
| `Cancellation_Log` | Audit table — auto-populated via trigger on every cancellation |

---

## 🚀 Features Built

### Phase 1 — Schema Design
- 3 normalized tables with primary keys, foreign keys, and CHECK constraints
- ENUM columns for controlled vocabulary (membership type, payment status, booking status)
- `ON DELETE RESTRICT` to prevent orphaned records

### Phase 2 — Data & Queries
- Sample dataset: 5 members, 5 rooms, 7 bookings
- INNER JOIN and LEFT JOIN queries across all 3 tables
- Aggregate queries: total bookings per member, total spend, last booking date
- Classic LEFT JOIN null-check pattern to find members with zero bookings

### Phase 3 — Views & Analytics
- **`vw_booking_details`** — full denormalized booking view with calculated hours
- **`vw_active_bookings`** — confirmed bookings only
- **`vw_member_summary`** — per-member booking count, total spend, cancellation count
- Revenue by room, revenue by payment status with percentage share
- Busiest hours of day using `HOUR()` extraction
- `CASE WHEN` segmentation — customer value tiers (High / Mid / Low)

### Phase 4 — Stored Procedures
- **`sp_make_booking`** — validates room availability (overlap check), calculates cost, inserts booking; returns success/error message via OUT parameter
- **`sp_cancel_booking`** — cancels a confirmed booking, calculates fine, updates status; returns fine amount via OUT parameter
- **`sp_check_availability`** — returns all rooms free for a requested time slot with estimated cost

### Phase 5 — Triggers & Functions
- **`fn_calculate_fine`** — reusable scalar function; returns 50% fine within 2 hrs, 20% within 24 hrs, 0% otherwise
- **`trg_after_booking_insert`** — auto-marks room as `booked` on confirmed INSERT
- **`trg_after_booking_update`** — auto-marks room as `available` when booking is cancelled
- **`trg_log_cancellation`** — auto-inserts into `Cancellation_Log` on every cancellation, calling `fn_calculate_fine` inline

### Phase 6 — Advanced Analytics
- `RANK()` and `DENSE_RANK()` — member leaderboard by total spend
- `SUM() OVER (ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)` — running revenue total
- `LAG()` with `PARTITION BY` — per-member booking amount change vs previous booking
- `ROW_NUMBER()` — numbered booking history per member; used to isolate first/latest booking
- CTEs — multi-step revenue report with room contribution percentages using `CROSS JOIN` on aggregate CTE
- Cohort analysis — members grouped by join month with lifetime value (LTV) and average bookings
- Churn segmentation — Active / At risk / Churned labels using `DATEDIFF` and `CASE WHEN`
- Month-over-month revenue growth using `LAG()` on a monthly CTE

---

## 📁 File Structure

```
sports-complex-sql/
├── README.md
├── schema/
│   └── 01_create_tables.sql        # Phase 1 — DDL
├── data/
│   └── 02_insert_data.sql          # Phase 2 — sample data
├── queries/
│   ├── 03_join_queries.sql         # Phase 2 — SELECT & JOIN
│   ├── 04_views.sql                # Phase 3 — CREATE VIEW
│   └── 05_analytics.sql            # Phase 3 — GROUP BY, CASE WHEN
├── procedures/
│   ├── 06_sp_make_booking.sql      # Phase 4
│   ├── 07_sp_cancel_booking.sql    # Phase 4
│   └── 08_sp_check_availability.sql# Phase 4
├── triggers/
│   ├── 09_function_fine.sql        # Phase 5 — fn_calculate_fine
│   ├── 10_trigger_insert.sql       # Phase 5 — trg_after_booking_insert
│   ├── 11_trigger_update.sql       # Phase 5 — trg_after_booking_update
│   └── 12_trigger_cancel_log.sql   # Phase 5 — trg_log_cancellation
└── analytics/
    └── 13_advanced_analytics.sql   # Phase 6 — window functions, CTEs, cohort
```

---

## ⚙️ How to Run

```sql
-- 1. Create and select database
CREATE DATABASE sports_complex;
USE sports_complex;

-- 2. Run files in order
SOURCE schema/01_create_tables.sql;
SOURCE data/02_insert_data.sql;
SOURCE queries/03_join_queries.sql;
-- ... and so on
```

Or run all at once:
```bash
mysql -u root -p sports_complex < schema/01_create_tables.sql
```

---

## 🧪 Key SQL Concepts Demonstrated

| Concept | Where Used |
|---|---|
| DDL — CREATE, ALTER, DROP | Phase 1 |
| DML — INSERT, UPDATE, DELETE | Phase 2 |
| INNER JOIN, LEFT JOIN | Phase 2 |
| Aggregate functions — COUNT, SUM, AVG, MAX | Phase 2–3 |
| GROUP BY, HAVING | Phase 3 |
| CREATE VIEW | Phase 3 |
| CASE WHEN segmentation | Phase 3, 6 |
| Stored Procedures, IN/OUT params | Phase 4 |
| Time overlap detection logic | Phase 4 |
| Scalar Functions | Phase 5 |
| BEFORE/AFTER Triggers, NEW/OLD | Phase 5 |
| Audit log pattern | Phase 5 |
| Window functions — RANK, DENSE_RANK, ROW_NUMBER, LAG, SUM OVER | Phase 6 |
| PARTITION BY, ORDER BY in window | Phase 6 |
| CTEs — WITH clause, chained CTEs | Phase 6 |
| Cohort analysis, LTV calculation | Phase 6 |
| Month-over-month growth | Phase 6 |

---

## 💡 Business Questions This Database Can Answer

- Which rooms generate the most revenue?
- Who are our highest-value members?
- What time slots are most popular?
- Which members are at risk of churning?
- How much revenue did we collect vs how much is still pending?
- What is the month-over-month booking growth?
- Which membership tier cancels the most?

---

## 👤 Author

**[Your Name]**
Aspiring Data Analyst | SQL Developer
[LinkedIn](https://linkedin.com/in/yourprofile) · [GitHub](https://github.com/yourusername)
