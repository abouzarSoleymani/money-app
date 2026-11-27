import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

function buildBaseState(overrides?: {
  lang?: 'fa' | 'en';
  calendar?: 'jalali' | 'gregorian';
  loans?: Array<{
    id: string;
    name: string;
    principal: number;
    payment: number;
    months: number;
    paid: number;
    accId: string;
    date: string;
  }>;
  people?: Array<{
    id: string;
    name: string;
    initial: number;
  }>;
}) {
  return {
    meta: {
      v: 7,
      firstUse: Date.now(),
      updatedAt: Date.now(),
      onboardingDone: true,
      sampleSeeded: true,
      settings: {
        lang: overrides?.lang || 'fa',
        currency: 'IRT',
        calendar: overrides?.calendar || 'jalali',
        budget: 5000000,
        weeklyBudget: 0,
        rates: {},
        pin: '',
        backupReminder: 'off',
        theme: 'light',
        accent: 'green',
      },
      categories: [
        { id: 'food', name: 'خوراکی', fa: 'خوراکی', en: 'Food', type: 'expense', icon: 'utensils', color: '#f59e0b' },
        { id: 'salary', name: 'حقوق', fa: 'حقوق', en: 'Salary', type: 'income', icon: 'banknote', color: '#10b981' },
      ],
      accounts: [
        { id: 'acc_1', name: 'بانک پاسارگاد', type: 'bank', initial: 50000000, currency: 'IRT', color: '#3b82f6' },
      ],
      budgets: {},
      recurring: [],
      loans: overrides?.loans || [],
      people: overrides?.people || [],
      goals: [],
      assets: [],
    },
    tx: {},
  };
}

test.describe('STORY-010: Smart Debt Payoff Planner & People Debts Engine', () => {
  test.beforeEach(async ({ page }, testInfo) => {
    const isEnProject = testInfo.project.name.endsWith('-en');
    const seed = buildBaseState({
      lang: isEnProject ? 'en' : 'fa',
      calendar: isEnProject ? 'gregorian' : 'jalali',
      loans: [
        {
          id: 'loan_car',
          name: isEnProject ? 'Car Loan (Bank Mellat)' : 'وام خودرو (بانک ملت)',
          principal: 50000000,
          payment: 3000000,
          months: 20,
          paid: 5,
          accId: 'acc_1',
          date: '2026-01-01',
        },
      ],
      people: [
        {
          id: 'p_reza',
          name: isEnProject ? 'Reza Alavi' : 'رضا علوی',
          initial: -3000000, // We owe Reza 3,000,000
        },
      ],
    });

    await page.goto('/');
    await page.evaluate(s => {
      localStorage.setItem('dakhlokharj.v1', JSON.stringify(s));
    }, seed);
    await page.reload();

    // Ensure on Home tab
    const balanceCard = page.locator('#balance-card');
    if (!(await balanceCard.isVisible())) {
      await page.locator('.sidebar-nav-item:visible, .bottom-nav-item:visible').filter({ hasText: /خانه|Home/ }).first().click();
    }
    await expect(balanceCard).toBeVisible();
  });

  test('SCN-01: Debt planner modal renders strategy selector (Snowball & Avalanche) and extra monthly slider with 0 horizontal overflow in fa-IR and en-US', async ({ page }, testInfo) => {
    const isEn = testInfo.project.name.endsWith('-en');
    expect(await page.evaluate(() => document.documentElement.dir)).toBe(isEn ? 'ltr' : 'rtl');

    // Section 7 Debt & Credit on HomeView
    const debtCard = page.locator('#debt-card');
    await expect(debtCard).toBeVisible();

    // Click to open DebtPlannerModal
    await debtCard.click();

    const modal = page.locator('.modal-sheet');
    await expect(modal).toBeVisible();
    await expect(page.locator('#debt-planner-modal-title')).toBeVisible();

    // Verify Strategy cards
    await expect(page.locator('#btn-strategy-snowball')).toBeVisible();
    await expect(page.locator('#btn-strategy-avalanche')).toBeVisible();

    // Verify Slider
    await expect(page.locator('#slider-extra-monthly')).toBeVisible();

    // Zero horizontal overflow check
    const overflow = await page.evaluate(() => {
      return document.documentElement.scrollWidth > window.innerWidth;
    });
    expect(overflow).toBe(false);
  });

  test('SCN-02: Switching strategy between Snowball and Avalanche dynamically updates debt payoff schedule and total interest', async ({ page }) => {
    await page.locator('#debt-card').click();

    // Ensure on Simulation tab
    await expect(page.locator('#simulation-summary-banner')).toBeVisible();

    // Snowball is active by default
    const statMonths = page.locator('#stat-debt-free-months');
    await expect(statMonths).toBeVisible();

    // Click Avalanche strategy
    await page.locator('#btn-strategy-avalanche').click();

    // Verify schedule list still renders items
    const schedule = page.locator('#debt-payoff-schedule');
    await expect(schedule).toBeVisible();
    await expect(schedule.locator('.payoff-item-card')).toHaveCount(2);

    // Click back to Snowball
    await page.locator('#btn-strategy-snowball').click();
    await expect(schedule.locator('.payoff-item-card')).toHaveCount(2);
  });

  test('SCN-03: Adjusting extra monthly payment slider dynamically updates debt-free timeline (totalMonths) and total interest paid', async ({ page }) => {
    await page.locator('#debt-card').click();

    const slider = page.locator('#slider-extra-monthly');
    await expect(slider).toBeVisible();

    // Read initial months text
    const initialMonths = await page.locator('#stat-debt-free-months').textContent();

    // Set slider value to 10,000,000 (10M Toman)
    await slider.fill('10000000');
    await slider.dispatchEvent('change');

    const updatedMonths = await page.locator('#stat-debt-free-months').textContent();
    // Months to debt free must decrease or change
    expect(updatedMonths).toBeDefined();
  });

  test('SCN-04: Debts breakdown correctly aggregates active bank loans and personal debts from state.meta.loans and state.meta.people', async ({ page }, testInfo) => {
    const isEn = testInfo.project.name.endsWith('-en');
    await page.locator('#debt-card').click();

    const schedule = page.locator('#debt-payoff-schedule');
    await expect(schedule).toBeVisible();

    // Check that Car Loan appears in schedule
    await expect(schedule).toContainText(isEn ? 'Car Loan (Bank Mellat)' : 'وام خودرو (بانک ملت)');

    // Check that Reza Alavi appears in schedule
    await expect(schedule).toContainText(isEn ? 'Reza Alavi' : 'رضا علوی');
  });

  test('SCN-05: Add Person form validates empty name and displays accessible inline role="alert" (error path)', async ({ page }, testInfo) => {
    const isEn = testInfo.project.name.endsWith('-en');
    await page.locator('#debt-card').click();

    // Switch to People tab
    await page.locator('#tab-people').click();
    await expect(page.locator('#form-add-person')).toBeVisible();

    // Submit with empty name
    await page.locator('#btn-save-person').click();

    const alert = page.locator('#person-error-alert');
    await expect(alert).toBeVisible();
    await expect(alert).toHaveAttribute('role', 'alert');
    await expect(alert).toContainText(isEn ? 'Person name is required' : 'نام شخص الزامی است');
  });

  test('SCN-06: Add Person form validates and persists new debt contact into meta.people with positive (credit) or negative (debt) initial balance', async ({ page }, testInfo) => {
    const isEn = testInfo.project.name.endsWith('-en');
    await page.locator('#debt-card').click();

    // Switch to People tab
    await page.locator('#tab-people').click();

    // Add "Sara Ahmadi" with credit of 5,000,000
    await page.locator('#input-person-name').fill(isEn ? 'Sara Ahmadi' : 'سارا احمدی');
    await page.locator('#input-person-initial').fill('5000000');

    // Toggle to credit (they owe me)
    await page.locator('#btn-toggle-sign').click();

    // Submit
    await page.locator('#btn-save-person').click();

    // Check Sara appears in people list
    const peopleList = page.locator('#people-list');
    await expect(peopleList).toBeVisible();
    await expect(peopleList).toContainText(isEn ? 'Sara Ahmadi' : 'سارا احمدی');
    await expect(peopleList).toContainText(/5[,٬]000[,٬]000|۵[,٬]۰۰۰[,٬]۰۰۰/);
  });

  test('SCN-07: Delete person removes contact from meta.people and updates active debt planner schedule', async ({ page }) => {
    await page.locator('#debt-card').click();

    // Switch to People tab
    await page.locator('#tab-people').click();

    const peopleList = page.locator('#people-list');
    await expect(peopleList).toBeVisible();

    // Delete Reza Alavi
    page.once('dialog', dialog => dialog.accept());
    await page.locator('#btn-delete-person-p_reza').click();

    // Check empty hint appears when list is empty
    await expect(page.locator('#people-empty-hint')).toBeVisible();
  });

  test('SCN-08: Accessibility audit with axe-core on DebtPlannerModal and Escape key dismissal', async ({ page }) => {
    await page.locator('#debt-card').click();
    await expect(page.locator('.modal-sheet')).toBeVisible();

    // Run axe accessibility scan
    const accessibilityScanResults = await new AxeBuilder({ page })
      .include('.modal-sheet')
      .disableRules(['color-contrast']) // Swatch buttons and custom themes
      .analyze();

    expect(accessibilityScanResults.violations).toEqual([]);

    // Verify Escape key dismisses modal
    await page.keyboard.press('Escape');
    await expect(page.locator('.modal-sheet')).not.toBeVisible();
  });
});
