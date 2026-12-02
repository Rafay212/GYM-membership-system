# GYM-membership-system
<p align="center"><img src="assets/linkedin-banner.png" alt="Gym Membership Management System banner" width="100%"></p>

<h1 align="center">Gym Membership Management System</h1>

<p align="center">
  <img alt="MySQL 8.0+" src="https://img.shields.io/badge/MySQL-8.0%2B-0F8B8D?logo=mysql&logoColor=white">
  <img alt="Tables" src="https://img.shields.io/badge/tables-17-3B5B92">
  <img alt="Queries" src="https://img.shields.io/badge/queries%20%26%20reports-41-B7791F">
  <img alt="License MIT" src="https://img.shields.io/badge/license-MIT-6B7785">
</p>

A relational database for running a gym: members, plans, payments, attendance, trainers, workout and diet plans, classes, equipment and expenses. One SQL script creates the schema, loads realistic sample data and walks through 41 queries and reports, from basic `SELECT` to CTEs and window functions. An interactive dashboard shows the kind of questions the data can answer.

**[Open the live dashboard](https://<your-username>.github.io/gym-membership-management-system/dashboard/)** (enable GitHub Pages first, see [docs/GITHUB_SETUP.md](docs/GITHUB_SETUP.md))

![Dashboard preview](assets/dashboard-preview.png)

## What this project shows

| Skill | Where to look in `sql/gym_membership_management.sql` |
|---|---|
| Schema design and normalization (3NF) | Section 1 and the design notes in section 15 |
| Data integrity: PK, FK, UNIQUE, CHECK, ENUM, cascade rules | Section 1 |
| Filtering, sorting, aggregation, `GROUP BY` / `HAVING` | Q1 to Q13 |
| All major joins, anti-joins, self and cross joins | Q14 to Q19 |
| Subqueries, `CASE`, `UNION`, date and string functions | Q20 to Q27 |
| CTEs and window functions (`RANK`, `LAG`, running totals) | Q28 to Q31 |
| Views, stored procedures, triggers, audit logging | Sections 9 to 11 |
| Transactions, indexing, `EXPLAIN` | Sections 12 and 13 |
| Business reporting for owners and managers | R1 to R10 |

## Entity relationship diagram

![ER diagram](assets/er-diagram.png)

The diagram is also available as [SVG](assets/er-diagram.svg) and as a GitHub-rendered [Mermaid version](docs/ER_DIAGRAM.md). Column-level detail is in the [data dictionary](docs/DATA_DICTIONARY.md).

## Quick start

Requires MySQL 8.0.16 or newer (earlier versions parse but ignore `CHECK` constraints).

```bash
git clone https://github.com/<your-username>/gym-membership-management-system.git
cd gym-membership-management-system
mysql -u <user> -p < sql/gym_membership_management.sql
```

Or open the file in MySQL Workbench and run it. The script contains `DELIMITER` blocks, so use Workbench or the `mysql` CLI rather than a client that does not support them.

> **Warning:** the script starts with `DROP DATABASE IF EXISTS gym_management`. Do not run it on a server that has a database with that name you want to keep.

Try the programmable objects once the script has run:

```sql
USE gym_management;
SELECT * FROM v_monthly_revenue;
CALL sp_member_attendance_report(1);
UPDATE members SET status = 'Inactive' WHERE member_id = 10;
SELECT * FROM audit_log;          -- the trigger recorded the change
```

## Repository structure

```
gym-membership-management-system/
├── README.md
├── LICENSE
├── sql/
│   └── gym_membership_management.sql   # schema + data + queries + programmable objects
├── dashboard/
│   └── index.html                      # interactive dashboard, no build step, no libraries
├── assets/
│   ├── er-diagram.png / .svg / .dot    # entity relationship diagram
│   ├── dashboard-preview.png           # static dashboard snapshot
│   └── linkedin-banner.png             # 1200x627 social image
├── docs/
│   ├── DATA_DICTIONARY.md
│   ├── ER_DIAGRAM.md                   # Mermaid version
│   ├── QUERY_CATALOG.md                # every query, what it answers, concepts used
│   ├── BUSINESS_INSIGHTS.md            # findings from the sample data
│   ├── GITHUB_SETUP.md                 # repo settings, topics, Pages
│   └── LINKEDIN_POST.md                # post, hashtags, featured blurb
└── scripts/
    ├── build_er_diagram.py             # regenerates the ER diagram (needs Graphviz)
    └── build_visuals.py                # regenerates PNG assets (needs matplotlib)
```

## Schema at a glance

| Domain | Tables |
|---|---|
| Membership and billing | `members`, `membership_plans`, `memberships`, `payments` |
| Training and nutrition | `trainers`, `trainer_assignments`, `workout_plans`, `workout_details`, `exercises`, `diet_plans` |
| Floor operations | `attendance`, `fitness_classes`, `class_bookings` |
| Standalone | `employees`, `equipment`, `expenses`, `audit_log` |

Many-to-many relationships are resolved with junction tables: `trainer_assignments` (trainers and members), `workout_details` (workout plans and exercises) and `class_bookings` (classes and members).

## Sample insights

Figures below come from the bundled sample data, using a snapshot date of 2 Dec 2026. See [BUSINESS_INSIGHTS.md](docs/BUSINESS_INSIGHTS.md) for the full list.

- Paid revenue is 185,500 across 10 payments. One 5,000 payment was refunded and is excluded.
- Card and bank transfer bring in 83% of revenue (153,500 of 185,500).
- 7 memberships are running today; 5 of them end within 30 days.
- 2 members have never checked in.
- Upcoming classes have 9 of 52 seats booked.

## Design decisions

- **Plans are separate from memberships**, so a price change never rewrites history.
- **`ON DELETE RESTRICT`** on member, plan and payment links protects financial history; **`CASCADE`** is used only where children cannot exist alone (workout details, class bookings).
- **`ON DELETE SET NULL`** on trainer links keeps plans and classes when a trainer leaves.
- **`CHECK` constraints and a `BEFORE INSERT` trigger** guard date ranges and amounts at the database level.
- **Composite indexes** match the common lookups: member and date range, status and end date, payment date and status.

## Known limitations

- Date-based queries (Q24, Q25, R3) use `CURDATE()`. The sample data is dated Nov to Dec 2026, so their output depends on the day you run the script.
- R2 subtracts November-only expenses from all-time revenue. Treat it as a demonstration of the pattern, not as a profit figure.
- The dashboard holds the sample figures in the page itself; it does not connect to a live database.
- Authentication, roles and card handling are out of scope. See the production notes at the end of the SQL file.

## Roadmap

- [ ] Split the SQL into `schema`, `seed` and `queries` files
- [ ] Add a REST API (FastAPI or Express) over the schema
- [ ] Automate expiry with a scheduled event and a renewal procedure
- [ ] Add automated tests that run the script against a MySQL container in CI

## Author

**[Your Name]** · [LinkedIn](https://www.linkedin.com/in/<your-handle>) · [Email](mailto:you@example.com)

Released under the [MIT License](LICENSE).
