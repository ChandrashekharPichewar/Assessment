# QA Engineer Take-Home Assessment — Algohire Technologies

Comprehensive quality assurance assessment covering **Shady Meadows B&B** (`https://automationintesting.online`), **Restful-Booker API** (`https://restful-booker.herokuapp.com`), and the **Booking PostgreSQL Dataset**.

## Scope & Environment

- **Scope:** Product understanding, 3 exploratory testing sessions, 35 manual test cases, Postman/Newman API collection (20 requests + 8-step chained E2E flow), PostgreSQL data verification & audit (13 queries), 10 verified bug reports, test strategy, and Playwright (JavaScript) bonus automation.
- **Environment:** Windows 11 (`win32 x64`), Chromium `159.0.8154.6` (`1280x800`), Node.js `v20.15.1`, Playwright `@playwright/test`, Newman CLI, PostgreSQL (`PGlite`).
- **Tested On:** `6 Dec 2026, 18:24–20:00 IST` (live public environments; `restful-booker-platform` source inspected only as reference).
- **Walkthrough Video (<= 3 min):** `[ADD_YOUR_GOOGLE_DRIVE_OR_LOOM_LINK_HERE]` *(ensure view access is enabled before submitting)*
- **Resume:** https://drive.google.com/file/d/19PzhZaOsDTpTI0Ru0WySMMlly5EDtvDp/view?usp=sharing

## Repository Index

| Deliverable | Path | Description |
| :--- | :--- | :--- |
| **Main Report** | [`report/report.pdf`](report/report.pdf) | Parts 1, 2, 4 (written findings), 5 (audit & data bug), 6 (10 bug reports), and 7 (test strategy) |
| **Test Cases** | [`test-cases/test-cases.csv`](test-cases/test-cases.csv) | 35 test cases across UI, UX, Functional, Negative/Edge, Integration, Non-functional + top 8 automation picks |
| **API Collection** | [`api/collection.json`](api/collection.json) | 20-request Postman v2.1 collection (8-request chained flow + auth/negative/edge/permission), tokens removed |
| **API Environment** | [`api/environment.json`](api/environment.json) | Postman environment template with secrets/tokens blanked |
| **SQL Queries** | [`sql/queries.sql`](sql/queries.sql) | 4 required PostgreSQL queries + 9 data audit queries with one-line explanations |
| **Evidence** | [`evidence/`](evidence/) | Live screenshots, network/API probe JSONs, Newman CLI output, Playwright run output, and SQL query outputs |
| **Automation (Bonus)** | [`automation/`](automation/) | Playwright + JavaScript POM suite automating 3 test cases using env-var credentials + [`automation/README.md`](automation/README.md) |

## AI Usage Note

AI coding assistance (Antigravity) was used to scaffold test scripts, structure the Postman collection, and format the report. Every finding, bug, API response, and SQL output was verified by running them live against `automationintesting.online`, `restful-booker.herokuapp.com` (via Newman CLI: 20/20 requests, 42/42 assertions passed), Playwright (`3 passed`), and PostgreSQL (`PGlite`, 13/13 queries executed—which caught and fixed a `LEFT JOIN` `NULL` edge case in Query 1.4).
