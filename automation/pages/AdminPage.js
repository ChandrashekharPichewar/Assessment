class AdminPage {
  constructor(page) {
    this.page = page;
    this.usernameInput = page.locator('#username');
    this.passwordInput = page.locator('#password');
    this.loginButton = page.locator('#doLogin');
    this.roomNameInput = page.getByTestId('roomName');
    this.roomTypeSelect = page.locator('#type');
    this.accessibleSelect = page.locator('#accessible');
    this.roomPriceInput = page.locator('#roomPrice');
    this.wifiCheckbox = page.locator('#wifiCheckbox');
    this.createRoomButton = page.locator('#createRoom');
    this.roomListings = page.getByTestId('roomlisting');
  }

  async goto() {
    await this.page.goto('/admin');
  }

  async login(username, password) {
    await this.usernameInput.fill(username);
    await this.passwordInput.fill(password);
    await this.loginButton.click();
    await this.page.waitForURL('**/admin/rooms');
  }

  async createRoom({ roomName, type, accessible, price }) {
    await this.roomNameInput.fill(roomName);
    await this.roomTypeSelect.selectOption(type);
    await this.accessibleSelect.selectOption(String(accessible));
    await this.roomPriceInput.fill(String(price));
    await this.wifiCheckbox.check();
    await this.createRoomButton.click();
  }

  async deleteRoomByName(roomName) {
    const row = this.roomListings.filter({ hasText: roomName }).first();
    await row.locator('.roomDelete').click();
  }
}

module.exports = { AdminPage };
