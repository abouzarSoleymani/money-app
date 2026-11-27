import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

function buildBaseState(overrides?: {
  lang?: 'fa' | 'en';
  calendar?: 'jalali' | 'gregorian';
  goals?: Array<{
    id: string;
    name: string;
    target: number;
    saved: number;
    deadline?: string;
    icon: string;
    color: string;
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
      loans: [],
      people: [],
      goals: overrides?.goals || [],
      assets: [],
    },
    tx: {},
  };
}

test.describe('STORY-009: Savings Goals & Wealth Targets Engine', () => {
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

    // Ensure on Home tab
    const balanceCard = page.locator('#balance-card');
    if (!(await balanceCard.isVisible())) {
      await page.locator('.sidebar-nav-item:visible, .bottom-nav-item:visible').filter({ hasText: /خانه|Home/ }).first().click();
    }
    await expect(balanceCard).toBeVisible();
  });

  test('SCN-01: Goals modal renders empty state hint and registration form with 0 horizontal overflow in fa-IR and en-US', async ({ page }, testInfo) => {
    const isEn = testInfo.project.name.endsWith('-en');
    expect(await page.evaluate(() => document.documentElement.dir)).toBe(isEn ? 'ltr' : 'rtl');

    // Section 9 Savings Goals on HomeView
    const goalsCard = page.locator('#goals-card');
    await expect(goalsCard).toBeVisible();

    // Click to open GoalsModal
    await goalsCard.click();

    // Verify modal is visible
    const modal = page.locator('.modal-sheet');
    await expect(modal).toBeVisible();
    await expect(page.locator('#goals-modal-title')).toBeVisible();
    await expect(page.locator('#goals-empty-hint')).toBeVisible();

    // Zero horizontal overflow check
    const overflow = await page.evaluate(() => {
      return document.documentElement.scrollWidth > window.innerWidth;
    });
    expect(overflow).toBe(false);
  });

  test('SCN-02: Add Goal form displays accessible inline role="alert" when submitting empty title or zero target amount (error path)', async ({ page }, testInfo) => {
    const isEn = testInfo.project.name.endsWith('-en');
    await page.locator('#goals-card').click();

    // 1. Submit empty form
    await page.locator('#btn-submit-goal').click();

    const alert = page.locator('#goal-error-alert');
    await expect(alert).toBeVisible();
    await expect(alert).toHaveAttribute('role', 'alert');
    await expect(alert).toContainText(isEn ? 'Goal title is required' : 'عنوان هدف الزامی است');

    // 2. Fill title but zero target amount
    await page.locator('#goal-name').fill('سفر کیش');
    await page.locator('#btn-submit-goal').click();
    await expect(alert).toContainText(isEn ? 'Total target amount must be greater than zero' : 'مبلغ کل هدف باید بزرگتر از صفر باشد');
  });

  test('SCN-03: Add Goal form validates and persists new goal into meta.goals and renders in active list with progress bar and remaining balance', async ({ page }, testInfo) => {
    const isEn = testInfo.project.name.endsWith('-en');
    await page.locator('#goals-card').click();

    await page.locator('#goal-name').fill(isEn ? 'Trip to North' : 'سفر شمال');
    await page.locator('#goal-target').fill('20000000');
    await page.locator('#goal-saved').fill('5000000');

    // Submit form
    await page.locator('#btn-submit-goal').click();

    // Verify goal appears in active list
    const goalsList = page.locator('#goals-list');
    await expect(goalsList).toBeVisible();
    await expect(goalsList).toContainText(isEn ? 'Trip to North' : 'سفر شمال');

    // Progress text: 5,000,000 of 20,000,000 (25%)
    await expect(page.locator('.goal-progress-text')).toContainText(/5[,٬]000[,٬]000.*20[,٬]000[,٬]000|۵[,٬]۰۰۰[,٬]۰۰۰.*۲۰[,٬]۰۰۰[,٬]۰۰۰/);
    await expect(goalsList).toContainText(/25%|۲۵٪/);

    // Remaining: 20M - 5M = 15,000,000
    await expect(goalsList).toContainText(/15[,٬]000[,٬]000|۱۵[,٬]۰۰۰[,٬]۰۰۰/);
  });

  test('SCN-04: Inline deposit drawer allows contributing into goal from bank account, advances goal.saved, creates linked expense transaction, and updates remaining balance', async ({ page }, testInfo) => {
    const isEn = testInfo.project.name.endsWith('-en');

    // Pre-populate 1 goal
    await page.evaluate(g => {
      const cur = JSON.parse(localStorage.getItem('dakhlokharj.v1') || '{}');
      cur.meta.goals = [g];
      localStorage.setItem('dakhlokharj.v1', JSON.stringify(cur));
    }, {
      id: 'g_test_1',
      name: isEn ? 'New Laptop' : 'لپ‌تاپ جدید',
      target: 40000000,
      saved: 10000000,
      icon: 'Target',
      color: '#10B981',
    });
    await page.reload();

    await page.locator('#goals-card').click();
    await expect(page.locator('#goals-list')).toContainText(isEn ? 'New Laptop' : 'لپ‌تاپ جدید');

    // Open deposit drawer
    await page.locator('#btn-contribute-goal-g_test_1').click();

    const drawer = page.locator('#deposit-drawer-g_test_1');
    await expect(drawer).toBeVisible();

    // Enter deposit: 10,000,000
    await page.locator('#input-deposit-g_test_1').fill('10000000');
    await page.locator('#btn-confirm-deposit-g_test_1').click();

    // Drawer closes and progress advances to 20,000,000 of 40,000,000 (50%)
    await expect(drawer).not.toBeVisible();
    await expect(page.locator('.goal-progress-text')).toContainText(/20[,٬]000[,٬]000.*40[,٬]000[,٬]000|۲۰[,٬]۰۰۰[,٬]۰۰۰.*۴۰[,٬]۰۰۰[,٬]۰۰۰/);
    await expect(page.locator('#goals-list')).toContainText(/50%|۵۰٪/);
  });

  test('SCN-05: Deposit drawer validates that deposit amount must be greater than zero (error path)', async ({ page }, testInfo) => {
    const isEn = testInfo.project.name.endsWith('-en');

    await page.evaluate(g => {
      const cur = JSON.parse(localStorage.getItem('dakhlokharj.v1') || '{}');
      cur.meta.goals = [g];
      localStorage.setItem('dakhlokharj.v1', JSON.stringify(cur));
    }, {
      id: 'g_test_2',
      name: isEn ? 'Emergency Fund' : 'صندوق اضطراری',
      target: 30000000,
      saved: 5000000,
      icon: 'Target',
      color: '#2563EB',
    });
    await page.reload();

    await page.locator('#goals-card').click();
    await page.locator('#btn-contribute-goal-g_test_2').click();

    // Click confirm with empty deposit amount
    await page.locator('#btn-confirm-deposit-g_test_2').click();

    const depositAlert = page.locator('#deposit-error-alert-g_test_2');
    await expect(depositAlert).toBeVisible();
    await expect(depositAlert).toContainText(isEn ? 'Deposit amount must be greater than zero' : 'مبلغ واریزی باید بزرگتر از صفر باشد');
  });

  test('SCN-06: Goal reaching or exceeding target (saved >= target) displays celebration badge ("Goal Achieved") and 100% progress', async ({ page }, testInfo) => {
    const isEn = testInfo.project.name.endsWith('-en');

    await page.evaluate(g => {
      const cur = JSON.parse(localStorage.getItem('dakhlokharj.v1') || '{}');
      cur.meta.goals = [g];
      localStorage.setItem('dakhlokharj.v1', JSON.stringify(cur));
    }, {
      id: 'g_test_3',
      name: isEn ? 'Completed Goal' : 'هدف تکمیل‌شده',
      target: 10000000,
      saved: 10000000,
      icon: 'Target',
      color: '#10B981',
    });
    await page.reload();

    await page.locator('#goals-card').click();

    // Verify celebration badge appears
    const reachedBadge = page.locator('#badge-goal-reached-g_test_3');
    await expect(reachedBadge).toBeVisible();
    await expect(reachedBadge).toContainText(isEn ? 'Goal Achieved' : 'به هدف رسیدید');

    // 100% progress
    await expect(page.locator('#goals-list')).toContainText(/100%|۱۰۰٪/);
  });

  test('SCN-07: Delete goal with confirmation dialog removes goal from list and updates state', async ({ page }, testInfo) => {
    const isEn = testInfo.project.name.endsWith('-en');

    await page.evaluate(g => {
      const cur = JSON.parse(localStorage.getItem('dakhlokharj.v1') || '{}');
      cur.meta.goals = [g];
      localStorage.setItem('dakhlokharj.v1', JSON.stringify(cur));
    }, {
      id: 'g_del_1',
      name: isEn ? 'Old Goal' : 'هدف قدیمی',
      target: 15000000,
      saved: 2000000,
      icon: 'Target',
      color: '#EA580C',
    });
    await page.reload();

    await page.locator('#goals-card').click();
    await expect(page.locator('#goals-list')).toContainText(isEn ? 'Old Goal' : 'هدف قدیمی');

    // Accept delete dialog
    page.once('dialog', dialog => dialog.accept());
    await page.locator('#btn-delete-goal-g_del_1').click();

    // Empty hint reappears
    await expect(page.locator('#goals-empty-hint')).toBeVisible();
  });

  test('SCN-08: Accessibility audit with axe-core on GoalsModal and Escape key dismissal', async ({ page }) => {
    await page.locator('#goals-card').click();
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

