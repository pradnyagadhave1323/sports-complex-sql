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

## 💡 Business Questions This Database Can Answer

- Which rooms generate the most revenue?
- Who are our highest-value members?
- What time slots are most popular?
- Which members are at risk of churning?
- How much revenue did we collect vs how much is still pending?
- What is the month-over-month booking growth?
- Which membership tier cancels the most?

---
