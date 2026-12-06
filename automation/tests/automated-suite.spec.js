const { test, expect } = require('@playwright/test');
const { HomePage } = require('../pages/HomePage');
const { AdminPage } = require('../pages/AdminPage');

// Helper to generate collision-free future dates in a shared resetting environment
function getUniqueFutureDates() {
  const offsetDays = 30 + (Date.now() % 180);
  const checkinDate = new Date();
  checkinDate.setDate(checkinDate.getDate() + offsetDays);
  const checkoutDate = new Date(checkinDate);
  checkoutDate.setDate(checkinDate.getDate() + 2);

  const fmt = (d) => d.toISOString().split('T')[0];
  return { checkin: fmt(checkinDate), checkout: fmt(checkoutDate) };
}

test.describe('Shady Meadows B&B - Automated Regression Suite', () => {
  test('TC-07: Guest can submit Contact Us inquiry and see personalized confirmation', async ({ page }) => {
    const home = new HomePage(page);
    await home.goto();

    const uniqueSubject = `QA Inquiry ${Date.now()}`;
    const responsePromise = page.waitForResponse(
      (res) => res.url().includes('/ui-api/message') && res.request().method() === 'POST'
    );

    await home.submitContactMessage({
      name: 'Meera QA',
      email: 'meera.qa@example.com',
      phone: '98765432101',
      subject: uniqueSubject,
      description: 'Automated verification of contact inquiry persistence.',
    });

    const response = await responsePromise;
    expect(response.status()).toBe(200);
    const body = await response.json();
    expect(body.success).toBe(true);

    await expect(home.contactSection).toContainText('Thanks for getting in touch Meera QA!');
    await expect(home.contactSection).toContainText(uniqueSubject);
  });

  test('TC-12: Guest can complete end-to-end room reservation with UI and API date agreement', async ({ page }) => {
    const { checkin, checkout } = getUniqueFutureDates();
    await page.goto(`/reservation/1?checkin=${checkin}&checkout=${checkout}`);

    const reserveBtn = page.getByRole('button', { name: 'Reserve Now' });
    await expect(reserveBtn).toBeVisible();
    await reserveBtn.click();

    await page.locator('input[name="firstname"]').fill('Rohan');
    await page.locator('input[name="lastname"]').fill('Tester');
    await page.locator('input[name="email"]').fill('rohan.tester@example.com');
    await page.locator('input[name="phone"]').fill('98765432102');

    const bookingResponsePromise = page.waitForResponse(
      (res) => res.url().includes('/ui-api/booking') && res.request().method() === 'POST'
    );

    await page.getByRole('button', { name: 'Reserve Now' }).click();

    const bookingRes = await bookingResponsePromise;
    expect(bookingRes.status()).toBe(201);
    const resJson = await bookingRes.json();
    expect(resJson.bookingid).toEqual(expect.any(Number));
    expect(resJson.bookingdates).toEqual({ checkin, checkout });

    const bookingCard = page.locator('.booking-card');
    await expect(bookingCard).toContainText('Booking Confirmed');
    await expect(bookingCard).toContainText(`${checkin} - ${checkout}`);
  });

  test('TC-17 & TC-18: Admin can authenticate via env credentials, create a room, and clean it up', async ({ page }) => {
    const username = process.env.ADMIN_USERNAME;
    const password = process.env.ADMIN_PASSWORD;
    test.skip(!username || !password, 'ADMIN_USERNAME and ADMIN_PASSWORD env vars must be set');

    const admin = new AdminPage(page);
    await admin.goto();
    await admin.login(username, password);

    const uniqueRoom = String(500 + (Date.now() % 400));
    const createPromise = page.waitForResponse(
      (res) => res.url().includes('/ui-api/room') && res.request().method() === 'POST'
    );

    await admin.createRoom({
      roomName: uniqueRoom,
      type: 'Suite',
      accessible: true,
      price: 275,
    });

    const createRes = await createPromise;
    expect(createRes.status()).toBe(200);

    const createdRow = admin.roomListings.filter({ hasText: uniqueRoom });
    await expect(createdRow).toBeVisible();
    await expect(createdRow).toContainText('Suite');
    await expect(createdRow).toContainText('275');

    // Clean up created room so shared environment stays tidy
    await admin.deleteRoomByName(uniqueRoom);
    await expect(admin.roomListings.filter({ hasText: uniqueRoom })).toHaveCount(0);
  });
});
