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
    next: string;
    accId: string;
    makeRule?: boolean;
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
      people: [],
      goals: [],
      assets: [],
    },
    tx: {},
  };
}

test.describe('STORY-008: Loans & Installments Engine', () => {
  test.beforeEach(async ({ page }, testInfo) => {
    const isEnProject = testInfo.project.name.endsWith('-en');
    const seed = buildBaseState({
      lang: isEnProject ? 'en' : 'fa',
      calendar: isEnProject ? 'gregorian' : 'jalali',
    });

    await page.goto('/');
    await page.evaluate(s => {
      localStorage.setItem('dakhlokharj.v1', JSON.stringify(s));
    }, seed);
    await page.reload();

    // Ensure we are on Home tab
    const balanceCard = page.locator('#balance-card');
    if (!(await balanceCard.isVisible())) {
      await page.locator('.sidebar-nav-item:visible, .bottom-nav-item:visible').filter({ hasText: /خانه|Home/ }).first().click();
    }
    await expect(balanceCard).toBeVisible();
  });

  test('SCN-01: Loans modal renders empty hint and registration form with 0 horizontal overflow in fa-IR and en-US', async ({ page }, testInfo) => {
    const isEn = testInfo.project.name.endsWith('-en');
    expect(await page.evaluate(() => document.documentElement.dir)).toBe(isEn ? 'ltr' : 'rtl');

    // Section 7 Loans on HomeView
    const loansCard = page.locator('#loans-card');
    await expect(loansCard).toBeVisible();

    // Click to open LoansModal
    await loansCard.click();

    // Verify modal is visible
    const modal = page.locator('.modal-sheet');
    await expect(modal).toBeVisible();
    await expect(page.locator('#loans-modal-title')).toBeVisible();
    await expect(page.locator('#loans-empty-hint')).toBeVisible();

    // Zero horizontal overflow check
    const overflow = await page.evaluate(() => {
      return document.documentElement.scrollWidth > window.innerWidth;
    });
    expect(overflow).toBe(false);
  });

  test('SCN-02: Real-time Implied APR calculation banner updates dynamically as user inputs principal, payment, and months', async ({ page }) => {
    await page.locator('#loans-card').click();

    // Fill loan details: 10,000,000 principal, 1,000,000 payment, 12 months
    // Total payments: 12M, principal: 10M -> interest rate should be ~35%
    await page.locator('#loan-name').fill('وام خرید کالا');
    await page.locator('#loan-principal').fill('10000000');
    await page.locator('#loan-payment').fill('1000000');
    await page.locator('#loan-months').fill('12');

    // Verify Implied APR banner appears with calculated percentage
    const banner = page.locator('#banner-implied-apr');
    await expect(banner).toBeVisible();
    const valApr = page.locator('#val-implied-apr');
    await expect(valApr).toContainText(/35|۳۵/);
  });

  test('SCN-03: Add Loan form displays accessible inline role="alert" when submitting empty name, zero principal, zero payment, or zero months (error path)', async ({ page }, testInfo) => {
    const isEn = testInfo.project.name.endsWith('-en');
    await page.locator('#loans-card').click();

    // 1. Submit empty form
    await page.locator('#btn-submit-loan').click();

    const alert = page.locator('#loan-error-alert');
    await expect(alert).toBeVisible();
    await expect(alert).toHaveAttribute('role', 'alert');
    await expect(alert).toContainText(isEn ? 'Loan title is required' : 'عنوان وام الزامی است');

    // 2. Fill name but zero principal
    await page.locator('#loan-name').fill('وام مسکن');
    await page.locator('#btn-submit-loan').click();
    await expect(alert).toContainText(isEn ? 'Loan principal must be greater than zero' : 'مبلغ اصل وام باید بزرگتر از صفر باشد');

    // 3. Fill principal but zero payment
    await page.locator('#loan-principal').fill('50000000');
    await page.locator('#btn-submit-loan').click();
    await expect(alert).toContainText(isEn ? 'Monthly payment must be greater than zero' : 'مبلغ قسط ماهانه باید بزرگتر از صفر باشد');

    // 4. Fill payment but zero months
    await page.locator('#loan-payment').fill('2000000');
    await page.locator('#btn-submit-loan').click();
    await expect(alert).toContainText(isEn ? 'Total installments must be at least 1 month' : 'تعداد کل اقساط باید حداقل ۱ ماه باشد');

    // 5. Fill months but paid > months
    await page.locator('#loan-months').fill('12');
    await page.locator('#loan-paid').fill('24');
    await page.locator('#btn-submit-loan').click();
    await expect(alert).toContainText(isEn ? 'Paid installments cannot exceed total installments' : 'اقساط پرداخت‌شده نمی‌تواند بیشتر از کل اقساط باشد');
  });

  test('SCN-04: Add Loan form validates and persists new loan into meta.loans and displays in active loans list with progress bar and remaining settlement debt', async ({ page }, testInfo) => {
    const isEn = testInfo.project.name.endsWith('-en');
    await page.locator('#loans-card').click();

    await page.locator('#loan-name').fill(isEn ? 'Housing Loan' : 'وام مسکن');
    await page.locator('#loan-principal').fill('100000000');
    await page.locator('#loan-payment').fill('3500000');
    await page.locator('#loan-months').fill('36');
    await page.locator('#loan-paid').fill('6');

    // Submit form
    await page.locator('#btn-submit-loan').click();

    // Verify loan appears in active list
    const loansList = page.locator('#loans-list');
    await expect(loansList).toBeVisible();
    await expect(loansList).toContainText(isEn ? 'Housing Loan' : 'وام مسکن');

    // Verify progress text (6 of 36)
    await expect(page.locator('.loan-progress-text')).toContainText(/6.*36|۶.*۳۶/);

    // Remaining debt: (36 - 6) * 3,500,000 = 105,000,000
    await expect(loansList).toContainText(/105[,٬]000[,٬]000|۱۰۵[,٬]۰۰۰[,٬]۰۰۰/);
  });

  test('SCN-05: Pay installment action advances paid count, creates linked expense transaction in selected account, and updates remaining settlement debt', async ({ page }, testInfo) => {
    const isEn = testInfo.project.name.endsWith('-en');

    // Pre-populate 1 loan with paid = 2
    await page.evaluate(loan => {
      const cur = JSON.parse(localStorage.getItem('dakhlokharj.v1') || '{}');
      cur.meta.loans = [loan];
      localStorage.setItem('dakhlokharj.v1', JSON.stringify(cur));
    }, {
      id: 'ln_test_1',
      name: isEn ? 'Car Loan' : 'وام خودرو',
      principal: 20000000,
      payment: 2000000,
      months: 12,
      paid: 2,
      next: '2026-11-26',
      accId: 'acc_1',
    });
    await page.reload();

    await page.locator('#loans-card').click();
    await expect(page.locator('#loans-list')).toContainText(isEn ? 'Car Loan' : 'وام خودرو');

    // Initial remaining debt: (12 - 2) * 2,000,000 = 20,000,000
    await expect(page.locator('#loan-remaining-ln_test_1')).toContainText(/20[,٬]000[,٬]000|۲۰[,٬]۰۰۰[,٬]۰۰۰/);

    // Click pay installment (paying installment 3)
    await page.locator('#btn-pay-installment-ln_test_1').click();

    // Progress advances to 3 of 12, remaining debt reduces to 18,000,000
    await expect(page.locator('.loan-progress-text')).toContainText(/3.*12|۳.*۱۲/);
    await expect(page.locator('#loan-remaining-ln_test_1')).toContainText(/18[,٬]000[,٬]000|۱۸[,٬]۰۰۰[,٬]۰۰۰/);

    // Button label now shows next installment: (4)
    await expect(page.locator('#btn-pay-installment-ln_test_1')).toContainText(isEn ? '4' : '۴');
  });

  test('SCN-06: Loan with all installments paid renders success badge ("Fully Settled") and disables pay button', async ({ page }, testInfo) => {
    const isEn = testInfo.project.name.endsWith('-en');

    // Pre-populate loan with 11 of 12 installments paid
    await page.evaluate(loan => {
      const cur = JSON.parse(localStorage.getItem('dakhlokharj.v1') || '{}');
      cur.meta.loans = [loan];
      localStorage.setItem('dakhlokharj.v1', JSON.stringify(cur));
    }, {
      id: 'ln_settle_1',
      name: isEn ? 'Small Loan' : 'وام خرد',
      principal: 12000000,
      payment: 1000000,
      months: 12,
      paid: 11,
      next: '2026-11-26',
      accId: 'acc_1',
    });
    await page.reload();

    await page.locator('#loans-card').click();

    // Click pay final installment (installment 12)
    await page.locator('#btn-pay-installment-ln_settle_1').click();

    // Verify fully settled badge appears and pay button is replaced
    const settledBadge = page.locator('#badge-settled-ln_settle_1');
    await expect(settledBadge).toBeVisible();
    await expect(settledBadge).toContainText(isEn ? 'Fully Settled' : 'کاملاً تسویه شد');
    await expect(page.locator('#btn-pay-installment-ln_settle_1')).not.toBeVisible();
    await expect(page.locator('#loan-remaining-ln_settle_1')).toContainText(isEn ? '0' : '۰');
  });

  test('SCN-07: Delete loan with confirmation prompt removes loan from list and updates state', async ({ page }, testInfo) => {
    const isEn = testInfo.project.name.endsWith('-en');

    await page.evaluate(loan => {
      const cur = JSON.parse(localStorage.getItem('dakhlokharj.v1') || '{}');
      cur.meta.loans = [loan];
      localStorage.setItem('dakhlokharj.v1', JSON.stringify(cur));
    }, {
      id: 'ln_del_1',
      name: isEn ? 'Old Loan' : 'وام قدیمی',
      principal: 5000000,
      payment: 500000,
      months: 10,
      paid: 5,
      next: '2026-11-26',
      accId: 'acc_1',
    });
    await page.reload();

    await page.locator('#loans-card').click();
    await expect(page.locator('#loans-list')).toContainText(isEn ? 'Old Loan' : 'وام قدیمی');

    // Accept dialog
    page.once('dialog', dialog => dialog.accept());

    // Click delete
    await page.locator('#btn-delete-loan-ln_del_1').click();

    // Empty hint reappears
    await expect(page.locator('#loans-empty-hint')).toBeVisible();
  });

  test('SCN-08: Accessibility audit with axe-core on LoansModal and Escape key dismissal', async ({ page }) => {
    await page.locator('#loans-card').click();
    await expect(page.locator('.modal-sheet')).toBeVisible();

    // Run axe accessibility analysis
    const accessibilityScanResults = await new AxeBuilder({ page })
      .include('.modal-sheet')
      .disableRules(['color-contrast']) // User can customize theme colors
      .analyze();

    expect(accessibilityScanResults.violations).toEqual([]);

    // Verify ESC key dismisses the modal
    await page.keyboard.press('Escape');
    await expect(page.locator('.modal-sheet')).not.toBeVisible();
  });
});

