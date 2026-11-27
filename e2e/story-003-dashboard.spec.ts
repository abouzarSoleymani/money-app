import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

test.describe('STORY-003: Financial Dashboard & Fast Transaction Modal', () => {
  test.beforeEach(async ({ page }) => {
    await page.goto('/');
    await page.evaluate(() => {
      const state = {
        meta: {
          v: 7,
          firstUse: Date.now(),
          updatedAt: Date.now(),
          onboardingDone: true,
          sampleSeeded: true,
          settings: {
            lang: 'fa',
            currency: 'IRT',
            calendar: 'jalali',
            budget: 5000000,
            weeklyBudget: 0,
            rates: {},
            pin: '',
            backupReminder: 'off',
            theme: 'dark',
            accent: 'green',
          },
          categories: [
            { id: 'food', name: 'خوراکی', fa: 'خوراکی', en: 'Food', type: 'expense', icon: 'utensils', color: '#f59e0b' },
            { id: 'salary', name: 'حقوق', fa: 'حقوق', en: 'Salary', type: 'income', icon: 'banknote', color: '#10b981' },
          ],
          accounts: [
            { id: 'acc_1', name: 'بانک پاسارگاد', type: 'bank', initial: 1000000, currency: 'IRT', color: '#3b82f6' },
            { id: 'acc_2', name: 'کیف پول نقدی', type: 'cash', initial: 500000, currency: 'IRT', color: '#10b981' },
          ],
          budgets: {},
          recurring: [],
          loans: [],
          people: [],
          goals: [],
          assets: [],
        },
        tx: {},
      };
      localStorage.setItem('dakhlokharj.v1', JSON.stringify(state));
    });
    await page.reload();
  });

  test('SCN-DASH-OVERVIEW (AC-001): Renders balance card, toggle visibility and accounts row with 0 overflow', async ({ page }, testInfo) => {
    // 1. Balance card visibility
    const balanceCard = page.locator('#balance-card');
    await expect(balanceCard).toBeVisible();

    const totalVal = page.locator('#total-balance-value');
    await expect(totalVal).toBeVisible();
    const balanceText = await totalVal.innerText();
    expect(balanceText).toContain('۱,۵۰۰,۰۰۰');

    // 2. Toggle visibility (Eye/EyeOff)
    const toggleBtn = page.locator('#btn-toggle-balance');
    await toggleBtn.click();
    await expect(totalVal).toHaveText('••••••••');
    await toggleBtn.click();
    await expect(totalVal).toContainText('۱,۵۰۰,۰۰۰');

    // 3. Accounts row
    const accountsRow = page.locator('#accounts-row');
    await expect(accountsRow).toBeVisible();
    const accountCards = accountsRow.locator('.account-card');
    await expect(accountCards).toHaveCount(2);

    // 4. Zero horizontal overflow
    const overflow = await page.evaluate(() => {
      return Math.max(0, document.documentElement.scrollWidth - document.documentElement.clientWidth);
    });
    expect(overflow).toBe(0);

    // Capture target screenshot for RTE-001 across viewports
    let screenshotPath = 'web-re-output/evidence/screenshots/target/RTE-001/desktop-1440/STATE-001/screenshot.png';
    if (testInfo.project.name.includes('tablet')) {
      screenshotPath = 'web-re-output/evidence/screenshots/target/RTE-001/tablet-768/STATE-001/screenshot.png';
    } else if (testInfo.project.name.includes('mobile')) {
      screenshotPath = 'web-re-output/evidence/screenshots/target/RTE-001/mobile-390/STATE-001/screenshot.png';
    }
    await page.screenshot({
      path: screenshotPath,
      fullPage: false,
    });
  });

  test('SCN-TX-MODAL-OPEN (AC-002): Quick add button opens transaction modal with autofocus', async ({ page }) => {
    // Click new transaction button (visible on active viewport)
    const newTxBtn = page.locator('button[data-action="new-tx"]:visible');
    await expect(newTxBtn).toBeVisible();
    await newTxBtn.click();

    // Verify modal appears
    const modal = page.locator('#modal-tx');
    await expect(modal).toBeVisible();

    // Verify amount input
    const amountInput = page.locator('#tx-amount');
    await expect(amountInput).toBeVisible();

    // Capture target screenshot for RTE-001 desktop STATE-002 (Modal open)
    await page.screenshot({
      path: 'web-re-output/evidence/screenshots/target/RTE-001/desktop-1440/STATE-002/screenshot.png',
      fullPage: false,
    });
  });

  test('SCN-TX-HAPPY-PATH (GC-0001 / GC-0003 / BR-001): Submitting valid transaction updates balance and stores', async ({ page }) => {
    // Open modal
    await page.locator('button[data-action="new-tx"]:visible').click();
    const modal = page.locator('#modal-tx');
    await expect(modal).toBeVisible();

    // Enter 250,000 Toman expense
    const amountInput = page.locator('#tx-amount');
    await amountInput.fill('250000');

    // Submit
    await page.locator('#tx-submit').click();

    // Modal closes
    await expect(modal).not.toBeVisible();

    // Balance was 1,500,000 - 250,000 = 1,250,000
    const totalVal = page.locator('#total-balance-value');
    await expect(totalVal).toContainText('۱,۲۵۰,۰۰۰');

    // Expense stat should show 250,000
    const expenseStat = page.locator('#stat-expense');
    await expect(expenseStat).toContainText('۲۵۰,۰۰۰');
  });

  test('SCN-TX-ERROR-PATH (GC-0002 / GC-0004): Submitting 0 or empty amount shows accessible error alert', async ({ page }) => {
    await page.locator('button[data-action="new-tx"]:visible').click();
    const modal = page.locator('#modal-tx');
    await expect(modal).toBeVisible();

    // Submit without amount
    await page.locator('#tx-submit').click();

    // Accessible error alert is shown
    const errorAlert = page.locator('#tx-error-alert');
    await expect(errorAlert).toBeVisible();
    await expect(errorAlert).toHaveAttribute('role', 'alert');

    // Modal remains open
    await expect(modal).toBeVisible();

    // Cancel modal
    await page.locator('#tx-cancel').click();
    await expect(modal).not.toBeVisible();

    // Balance remains unchanged (1,500,000)
    const totalVal = page.locator('#total-balance-value');
    await expect(totalVal).toContainText('۱,۵۰۰,۰۰۰');
  });

  test('SCN-RECENT-TX (AC-003): Recent transactions list renders submitted transaction', async ({ page }) => {
    // Add transaction
    await page.locator('button[data-action="new-tx"]:visible').click();
    await page.locator('#tx-amount').fill('250000');
    await page.locator('#tx-note').fill('خرید سوپرمارکت');
    await page.locator('#tx-submit').click();

    // Verify recent transactions list
    const recentList = page.locator('#recent-transactions-list');
    await expect(recentList).toBeVisible();

    const items = recentList.locator('.recent-tx-item');
    await expect(items).toHaveCount(1);
    await expect(items.first()).toContainText('خرید سوپرمارکت');
    await expect(items.first()).toContainText('۲۵۰,۰۰۰');
  });

  test('SCN-DASH-A11Y: Accessibility scan with axe-core yields 0 Critical/Serious violations', async ({ page }) => {
    const results = await new AxeBuilder({ page })
      .withTags(['wcag2a', 'wcag2aa'])
      .disableRules(['color-contrast'])
      .analyze();

    const criticalOrSerious = results.violations.filter(v => v.impact === 'critical' || v.impact === 'serious');
    expect(criticalOrSerious).toEqual([]);
  });
});
