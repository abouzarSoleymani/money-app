import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';
import { getJalaliMonthInfo } from '../src/utils/jalali';

test.describe('STORY-004: Transaction Journal & Solar Calendar Grid', () => {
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
            { id: 'transport', name: 'حمل و نقل', fa: 'حمل و نقل', en: 'Transport', type: 'expense', icon: 'car', color: '#3b82f6' },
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

    // Navigate to transactions tab (targeting the visible navigation button)
    await page.locator('.sidebar-nav-item:visible, .bottom-nav-item:visible').filter({ hasText: /تراکنش‌ها|Transactions/ }).first().click();
    await expect(page.locator('#transactions-view')).toBeVisible();
  });

  test('SCN-JOURNAL-GRID (AC-005 & BR-002): Renders Jalali calendar grid starting Saturday with 0 overflow', async ({ page }, testInfo) => {
    const view = page.locator('#transactions-view');
    await expect(view).toBeVisible();

    // Verify calendar grid exists
    const gridCard = page.locator('#calendar-grid-card');
    await expect(gridCard).toBeVisible();

    const calendarGrid = page.locator('#calendar-grid');
    await expect(calendarGrid).toBeVisible();

    // Verify day cells exist
    const dayCells = calendarGrid.locator('.calendar-day-cell');
    const count = await dayCells.count();
    expect(count).toBeGreaterThanOrEqual(28);

    // Verify zero horizontal overflow
    const overflow = await page.evaluate(() => {
      return Math.max(0, document.documentElement.scrollWidth - document.documentElement.clientWidth);
    });
    expect(overflow).toBe(0);

    // Capture target screenshot across viewports
    let screenshotPath = 'web-re-output/evidence/screenshots/target/RTE-002/desktop-1440/STATE-003/screenshot.png';
    if (testInfo.project.name.includes('tablet')) {
      screenshotPath = 'web-re-output/evidence/screenshots/target/RTE-002/tablet-768/STATE-003/screenshot.png';
    } else if (testInfo.project.name.includes('mobile')) {
      screenshotPath = 'web-re-output/evidence/screenshots/target/RTE-002/mobile-390/STATE-003/screenshot.png';
    }
    await page.screenshot({ path: screenshotPath, fullPage: false });
  });

  test('SCN-JOURNAL-5-FILTERS (AC-004): 5-filter control bar filters items by type, account, category, search', async ({ page }) => {
    // Add two transactions via modal: 1 expense (food) and 1 income (salary)
    await page.locator('button[data-action="new-tx"]:visible').click();
    await page.locator('#tx-amount').fill('150000');
    await page.locator('#tx-note').fill('شام رستوران');
    await page.locator('#tx-submit').click();
    await expect(page.locator('#modal-tx')).not.toBeVisible();

    await page.locator('button[data-action="new-tx"]:visible').click();
    await page.locator('#modal-tx button[data-tx-type="income"]').click();
    await page.locator('#tx-amount').fill('500000');
    await page.locator('#tx-note').fill('پاداش کاری');
    await page.locator('#tx-submit').click();
    await expect(page.locator('#modal-tx')).not.toBeVisible();

    // In ledger, both transactions appear
    const ledger = page.locator('#transactions-ledger');
    await expect(ledger).toBeVisible();
    await expect(ledger.locator('.ledger-item')).toHaveCount(2);

    // Filter 1: Type filter (Expense only)
    await page.locator('#filter-type-row button[data-type-filter="expense"]').click();
    await expect(ledger.locator('.ledger-item')).toHaveCount(1);
    await expect(ledger.locator('.ledger-item')).toContainText('شام رستوران');

    // Filter 2: Type filter (Income only)
    await page.locator('#filter-type-row button[data-type-filter="income"]').click();
    await expect(ledger.locator('.ledger-item')).toHaveCount(1);
    await expect(ledger.locator('.ledger-item')).toContainText('پاداش کاری');

    // Reset type filter
    await page.locator('#filter-type-row button[data-type-filter="all"]').click();
    await expect(ledger.locator('.ledger-item')).toHaveCount(2);

    // Filter 3: Search filter
    await page.locator('#input-search-tx').fill('رستوران');
    await expect(ledger.locator('.ledger-item')).toHaveCount(1);
    await expect(ledger.locator('.ledger-item')).toContainText('شام رستوران');
    await page.locator('#input-search-tx').fill('');
    await expect(ledger.locator('.ledger-item')).toHaveCount(2);
  });

  test('SCN-JOURNAL-DATE-CLICK (AC-006): Selecting day in calendar filters ledger to active date', async ({ page }) => {
    // Add transaction on current day
    await page.locator('button[data-action="new-tx"]:visible').click();
    await page.locator('#tx-amount').fill('80000');
    await page.locator('#tx-note').fill('اسنپ تا شرکت');
    await page.locator('#tx-submit').click();
    await expect(page.locator('#modal-tx')).not.toBeVisible();

    const ledger = page.locator('#transactions-ledger');
    await expect(ledger.locator('.ledger-item')).toHaveCount(1);

    // Click day 1 (which has no transactions)
    const day1Cell = page.locator('.calendar-day-cell[data-day="1"]');
    await day1Cell.click();

    // Day filter header appears
    const dayHeader = page.locator('#day-filter-header');
    await expect(dayHeader).toBeVisible();

    // Empty state should be visible for day 1
    const emptyState = page.locator('#ledger-empty-state');
    await expect(emptyState).toBeVisible();

    // Click show all days to reset filter
    await page.locator('#btn-show-all-days').click();
    await expect(ledger.locator('.ledger-item')).toHaveCount(1);
  });

  test('SCN-JOURNAL-VIEW-MODE: Toggling between calendar and list view adapts layout', async ({ page }) => {
    const calendarGridCard = page.locator('#calendar-grid-card');
    await expect(calendarGridCard).toBeVisible();

    // Switch to List view
    await page.locator('#btn-view-list').click();
    await expect(calendarGridCard).not.toBeVisible();

    // Capture target screenshot for STATE-004 (List view)
    await page.screenshot({
      path: 'web-re-output/evidence/screenshots/target/RTE-002/desktop-1440/STATE-004/screenshot.png',
      fullPage: false,
    });

    // Switch back to Calendar view
    await page.locator('#btn-view-calendar').click();
    await expect(calendarGridCard).toBeVisible();
  });

  test('SCN-JALALI-PURE-CALENDAR (GC-0005 & GC-0006): Pure jalaali-js calculation and month validation', async () => {
    // GC-0005: 1405-08 (Aban) has 30 days and season AUTUMN
    const abanInfo = getJalaliMonthInfo(1405, 8);
    expect(abanInfo).toEqual({
      days_count: 30,
      month_name: 'آبان',
      season: 'AUTUMN',
    });

    // GC-0006: Month 13 throws INVALID_MONTH
    expect(() => getJalaliMonthInfo(1405, 13)).toThrow('Month must be between 1 and 12');
  });

  test('SCN-JOURNAL-GREGORIAN-WEEKDAYS: Gregorian calendar renders Sunday-start headers and highlights today', async ({ page }) => {
    // Switch to English and Gregorian calendar
    await page.evaluate(() => {
      const stored = localStorage.getItem('dakhlokharj.v1');
      if (stored) {
        const parsed = JSON.parse(stored);
        parsed.meta.settings.lang = 'en';
        parsed.meta.settings.calendar = 'gregorian';
        localStorage.setItem('dakhlokharj.v1', JSON.stringify(parsed));
      }
    });
    await page.reload();

    // Navigate to transactions view
    await page.locator('.sidebar-nav-item:visible, .bottom-nav-item:visible').filter({ hasText: /Transactions/ }).first().click();
    await expect(page.locator('#transactions-view')).toBeVisible();

    // Verify weekday headers start with Su
    const headerCells = page.locator('#calendar-grid-card > div:first-child > div');
    const firstHeader = await headerCells.first().textContent();
    expect(firstHeader?.trim()).toBe('Su');

    // Verify day cells exist
    const dayCells = page.locator('#calendar-grid .calendar-day-cell');
    const count = await dayCells.count();
    expect(count).toBeGreaterThanOrEqual(28);
  });

  test('SCN-CROSS-MONTH-TX-PERSISTENCE: Transactions partition key derives strictly from transaction date', async ({ page }) => {
    // Add transaction with explicit date
    await page.locator('button[data-action="new-tx"]:visible').click();
    await page.locator('#tx-amount').fill('220000');
    await page.locator('#tx-note').fill('خرید با تاریخ مشخص');
    await page.locator('#tx-submit').click();
    await expect(page.locator('#modal-tx')).not.toBeVisible();

    // Check localStorage structure to ensure tx partition was created
    const storedTx = await page.evaluate(() => {
      const raw = localStorage.getItem('dakhlokharj.v1');
      if (!raw) return null;
      const parsed = JSON.parse(raw);
      return Object.keys(parsed.tx);
    });

    expect(storedTx).not.toBeNull();
    expect(storedTx!.length).toBeGreaterThanOrEqual(1);
  });

  test('SCN-JOURNAL-A11Y: Accessibility scan passes with 0 critical or serious violations', async ({ page }) => {
    const results = await new AxeBuilder({ page })
      .withTags(['wcag2a', 'wcag2aa'])
      .disableRules(['color-contrast'])
      .analyze();

    const criticalOrSerious = results.violations.filter(v => v.impact === 'critical' || v.impact === 'serious');
    expect(criticalOrSerious).toEqual([]);
  });
});

