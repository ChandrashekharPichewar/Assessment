class HomePage {
  constructor(page) {
    this.page = page;
    this.contactName = page.getByTestId('ContactName');
    this.contactEmail = page.getByTestId('ContactEmail');
    this.contactPhone = page.getByTestId('ContactPhone');
    this.contactSubject = page.getByTestId('ContactSubject');
    this.contactDescription = page.getByTestId('ContactDescription');
    this.contactSubmit = page.locator('#contact').getByRole('button', { name: 'Submit' });
    this.contactSection = page.locator('#contact');
  }

  async goto() {
    await this.page.goto('/');
  }

  async submitContactMessage({ name, email, phone, subject, description }) {
    await this.contactName.fill(name);
    await this.contactEmail.fill(email);
    await this.contactPhone.fill(phone);
    await this.contactSubject.fill(subject);
    await this.contactDescription.fill(description);
    await this.contactSubmit.click();
  }
}

module.exports = { HomePage };
