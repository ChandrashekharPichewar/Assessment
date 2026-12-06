# Playwright JavaScript Automation Suite

Automated UI + API-verified end-to-end tests for **Shady Meadows B&B** (`automationintesting.online`), covering 3 high-priority test cases from `test-cases/test-cases.csv`.

## Automated Test Cases

1. **TC-07 (Contact Us Inquiry):** Submits a guest inquiry, asserts `POST /ui-api/message` returns `200`, and verifies personalized confirmation UI.
2. **TC-12 (End-to-End Room Booking):** Uses collision-free future dates, intercepts `POST /ui-api/booking`, asserts `201 Created` and `bookingid`, and verifies UI confirmation dates match the API response.
3. **TC-17 & TC-18 (Admin Auth + Room CRUD):** Authenticates using environment variables (`ADMIN_USERNAME`, `ADMIN_PASSWORD`), creates a uniquely named room, asserts persistence in `/admin/rooms`, and deletes it to keep the shared environment clean.

## Setup

```bash
cd automation
npm install
npx playwright install chromium
```

Set environment variables (or copy `.env.example` to `.env` — never commit `.env`):

```bash
# PowerShell
$env:ADMIN_USERNAME="admin"
$env:ADMIN_PASSWORD="password"
```

## Run Tests

```bash
npx playwright test
```

View HTML report after a run:

```bash
npx playwright show-report
```
