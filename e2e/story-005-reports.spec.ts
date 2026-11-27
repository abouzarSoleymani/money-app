import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';
import {
  computeCategoryPercentage,
  computeCategoryBreakdown,
  calculateMonthForecast,
  computeRecurringForecastContext,
  computeMonthComparison,
  computeNetWorthSeries,
  computeYearReview,
} from '../src/utils/financial';
import { getCurrentYearMonth, getMonthRange, jalaliToISO, todayISO } from '../src/utils/jalali';

function buildBaseState(overrides?: { lang?: 'fa' | 'en'; calendar?: 'jalali' | 'gregorian'; theme?: 'light' | 'dark'; tx?: Record<string, any> }) {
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
        theme: overrides?.theme || 'light',
        accent: 'green',
      },
      categories: [
        { id: 'food', name: 'خوراکی', fa: 'خوراکی', en: 'Food', type: 'expense', icon: 'utensils', color: '#f59e0b' },
        { id: 'transport', name: 'حمل و نقل', fa: 'حمل و نقل', en: 'Transport', type: 'expense', icon: 'car', color: '#3b82f6' },
        { id: 'salary', name: 'حقوق', fa: 'حقوق', en: 'Salary', type: 'income', icon: 'banknote', color: '#10b981' },
      ],
      accounts: [
        { id: 'acc_1', name: 'بانک پاسارگاد', type: 'bank', initial: 1000000, currency: 'IRT', color: '#3b82f6' },
      ],
      budgets: {},
      recurring: [],
      loans: [],
      people: [],
      goals: [],
      assets: [],
    },
    tx: overrides?.tx || {},
  };
}

test.describe('STORY-005: Financial Analytics, Cashflow Trends & Reports', () => {
  test.beforeEach(async ({ page }, testInfo) => {
    const isEnProject = testInfo.project.name.endsWith('-en');
    const seed = buildBaseState({
      lang: isEnProject ? 'en' : 'fa',
      calendar: isEnProject ? 'gregorian' : 'jalali',
      theme: 'light',
    });

    await page.goto('/');
    await page.evaluate((state) => {
      localStorage.setItem('dakhlokharj.v1', JSON.stringify(state));
    }, seed);
    await page.reload();

    // Navigate to Reports tab
    await page.locator('.sidebar-nav-item:visible, .bottom-nav-item:visible').filter({ hasText: /گزارش|Reports/ }).first().click();
    await expect(page.locator('#reports-view')).toBeVisible();
  });

  test('SCN-01 & SCN-09 (AC-007 / DEC-003): SVG Cashflow chart renders 6/12 months, loads local fonts without Google CDN, 0 overflow', async ({ page, browser }, testInfo) => {
    const isEn = testInfo.project.name.endsWith('-en');
    expect(await page.evaluate(() => document.documentElement.dir)).toBe(isEn ? 'ltr' : 'rtl');
    if (isEn) {
      await expect(page.locator('#reports-view')).not.toContainText(/[آ-ی]/);
    }

    const externalFontRequests: string[] = [];
    page.on('request', req => {
      if (req.url().includes('fonts.googleapis.com') || req.url().includes('fonts.gstatic.com')) {
        externalFontRequests.push(req.url());
      }
    });

    await page.evaluate(() => document.fonts.ready);
    const loadedVazir = await page.evaluate(() => {
      return Array.from(document.fonts).some(f => f.family.includes('Vazirmatn') && f.status === 'loaded');
    });
    expect(loadedVazir).toBe(true);
    expect(externalFontRequests).toEqual([]);

    const cashflowCard = page.locator('#cashflow-card');
    await expect(cashflowCard).toBeVisible();

    const barChart = page.locator('#cashflow-bar-chart');
    await expect(barChart).toBeVisible();
    await expect(barChart.locator('svg')).toBeVisible();
    await expect(barChart.locator('[data-month-col]')).toHaveCount(6);

    // Zero horizontal overflow
    const overflow = await page.evaluate(() => {
      return Math.max(0, document.documentElement.scrollWidth - document.documentElement.clientWidth);
    });
    expect(overflow).toBe(0);

    // Capture canonical target screenshots
    if (testInfo.project.name === 'chromium-desktop-1440-fa') {
      await page.screenshot({
        path: 'web-re-output/evidence/screenshots/target/RTE-003/desktop-1440/STATE-005/screenshot.png',
        fullPage: false,
        animations: 'disabled',
      });
    } else if (testInfo.project.name === 'chromium-tablet-768') {
      await page.screenshot({
        path: 'web-re-output/evidence/screenshots/target/RTE-003/tablet-768/STATE-005/screenshot.png',
        fullPage: false,
        animations: 'disabled',
      });
    } else if (testInfo.project.name === 'chromium-mobile-390-fa') {
      // Capture at 1x DPR (390px width) to match reference mobile PNG dimensions
      const ctx = await browser.newContext({ viewport: { width: 390, height: 844 }, deviceScaleFactor: 1, locale: 'fa-IR' });
      const mobPage = await ctx.newPage();
      const seed = buildBaseState({ lang: 'fa', calendar: 'jalali', theme: 'light' });
      await mobPage.goto(testInfo.project.use.baseURL || 'http://localhost:4200');
      await mobPage.evaluate(s => localStorage.setItem('dakhlokharj.v1', JSON.stringify(s)), seed);
      await mobPage.reload();
      await mobPage.locator('.bottom-nav-item:visible').filter({ hasText: /گزارش/ }).first().click();
      await expect(mobPage.locator('#reports-view')).toBeVisible();
      await mobPage.evaluate(() => document.fonts.ready);
      await mobPage.screenshot({
        path: 'web-re-output/evidence/screenshots/target/RTE-003/mobile-390/STATE-005/screenshot.png',
        fullPage: true,
        animations: 'disabled',
      });
      await ctx.close();
    }

    // Toggle to 12 months and back to 6 months
    const btn12m = page.locator('button[data-range-btn="12m"]');
    await btn12m.click();
    await expect(btn12m).toHaveAttribute('aria-checked', 'true');
    await expect(barChart.locator('[data-month-col]')).toHaveCount(12);

    const btn6m = page.locator('button[data-range-btn="6m"]');
    await btn6m.click();
    await expect(btn6m).toHaveAttribute('aria-checked', 'true');
    await expect(barChart.locator('[data-month-col]')).toHaveCount(6);
  });

  test('SCN-02 (AC-008 & BR-003 & INT-010): Multi-category Donut, expense/income share toggle, and zero-data empty state', async ({ page }, testInfo) => {
    const isEn = testInfo.project.name.endsWith('-en');
    await expect(page.locator('#category-share-empty')).toBeVisible();

    // Add 300,000 food expense + 100,000 transport expense + 1,000,000 salary income
    await page.locator('button[data-action="new-tx"]:visible').first().click();
    await page.locator('#tx-amount').fill('300000');
    await page.locator('#tx-category').selectOption('food');
    await page.locator('#tx-submit').click();
    await expect(page.locator('#modal-tx')).not.toBeVisible();

    await page.locator('button[data-action="new-tx"]:visible').first().click();
    await page.locator('#tx-amount').fill('100000');
    await page.locator('#tx-category').selectOption('transport');
    await page.locator('#tx-submit').click();
    await expect(page.locator('#modal-tx')).not.toBeVisible();

    await page.locator('button[data-action="new-tx"]:visible').first().click();
    await page.locator('#modal-tx button[data-tx-type="income"]').click();
    await page.locator('#tx-category').selectOption('salary');
    await page.locator('#tx-amount').fill('1000000');
    await page.locator('#tx-submit').click();
    await expect(page.locator('#modal-tx')).not.toBeVisible();

    // Verify 2 donut slices (75% food, 25% transport)
    const donut = page.locator('#category-share-donut');
    await expect(donut).toBeVisible();
    await expect(donut.locator('[data-donut-slice="food"]')).toBeVisible();
    await expect(donut.locator('[data-donut-slice="transport"]')).toBeVisible();

    const shareList = page.locator('#category-share-list');
    await expect(shareList.locator('.category-share-item')).toHaveCount(2);
    await expect(shareList).toContainText(isEn ? '75%' : '۷۵٪');
    await expect(shareList).toContainText(isEn ? '25%' : '۲۵٪');

    // Toggle to Income share (INT-010)
    await page.locator('button[data-share-btn="income"]').click();
    await expect(page.locator('button[data-share-btn="income"]')).toHaveAttribute('aria-checked', 'true');
    await expect(donut.locator('[data-donut-slice="salary"]')).toBeVisible();
    await expect(shareList).toContainText(isEn ? '100%' : '۱۰۰٪');
  });

  test('SCN-04 & SCN-05 (AC-009): Custom date range validates invalid range (error path) and re-aggregates valid range', async ({ page }) => {
    await page.locator('button[data-range-btn="custom"]').click();
    const panel = page.locator('#date-range-panel');
    await expect(panel).toBeVisible();

    // Error path: from > to shows accessible alert and keeps panel open
    await page.locator('#range-from').fill('2026-12-20');
    await page.locator('#range-to').fill('2026-12-01');
    await page.locator('#btn-apply-range').click();
    const errAlert = page.locator('#range-error-alert');
    await expect(errAlert).toBeVisible();
    await expect(panel).toBeVisible();

    // Valid 10-day range: daily buckets (10 columns)
    await page.locator('#range-from').fill('2026-11-01');
    await page.locator('#range-to').fill('2026-11-10');
    await page.locator('#btn-apply-range').click();
    await expect(panel).not.toBeVisible();

    await expect(page.locator('#cashflow-bar-chart [data-month-col]')).toHaveCount(10);
  });

  test('SCN-06 (AC-010 & INT-009): Switching view toggles between SVG chart and native HTML table', async ({ page }, testInfo) => {
    await expect(page.locator('#cashflow-chart-container')).toBeVisible();
    await expect(page.locator('#reports-data-table')).not.toBeVisible();

    await page.locator('#btn-report-table').click();
    await expect(page.locator('#cashflow-chart-container')).not.toBeVisible();

    const table = page.locator('#reports-data-table');
    await expect(table).toBeVisible();
    await expect(table.locator('th')).toHaveCount(4);
    await expect(table.locator('tbody tr')).toHaveCount(6);

    if (testInfo.project.name === 'chromium-desktop-1440-fa') {
      await page.screenshot({
        path: 'web-re-output/evidence/screenshots/target/RTE-003/desktop-1440/STATE-006/screenshot.png',
        fullPage: false,
        animations: 'disabled',
      });
    }

    await page.locator('#btn-report-chart').click();
    await expect(page.locator('#cashflow-chart-container')).toBeVisible();
    await expect(table).not.toBeVisible();
  });

  test('SCN-07 & SCN-08 (AC-007 & RTE-003 Sec 7): Past month forecast, real MoM comparison, Net Worth SVG & Year in Review', async ({ page }, testInfo) => {
    const isEn = testInfo.project.name.endsWith('-en');
    const isJalali = !isEn;
    const cur = getCurrentYearMonth(isJalali);
    const prevM = cur.m === 1 ? { y: cur.y - 1, m: 12 } : { y: cur.y, m: cur.m - 1 };
    const curRange = getMonthRange(cur.y, cur.m, isJalali);
    const prevRange = getMonthRange(prevM.y, prevM.m, isJalali);

    const txData = {
      [`${prevM.y}-${String(prevM.m).padStart(2, '0')}`]: {
        items: [
          { id: 't_prev_1', type: 'expense', amount: 200000, date: prevRange.from, note: 'Prev', accId: 'acc_1', catId: 'food' },
          { id: 't_prev_2', type: 'income', amount: 1000000, date: prevRange.from, note: 'Sal', accId: 'acc_1', catId: 'salary' },
        ],
      },
      [`${cur.y}-${String(cur.m).padStart(2, '0')}`]: {
        items: [
          { id: 't_cur_1', type: 'expense', amount: 300000, date: curRange.from, note: 'Cur', accId: 'acc_1', catId: 'food' },
        ],
      },
    };

    const seed = buildBaseState({
      lang: isEn ? 'en' : 'fa',
      calendar: isJalali ? 'jalali' : 'gregorian',
      theme: 'light',
      tx: txData,
    });

    await page.evaluate(s => localStorage.setItem('dakhlokharj.v1', JSON.stringify(s)), seed);
    await page.reload();
    await page.locator('.sidebar-nav-item:visible, .bottom-nav-item:visible').filter({ hasText: /گزارش|Reports/ }).first().click();

    // Real MoM comparison (+50%)
    await expect(page.locator('#prev-month-comparison-card')).toBeVisible();
    await expect(page.locator('#prev-month-delta')).toContainText(isEn ? '+50%' : '+۵۰٪');

    // Net Worth SVG line chart
    await expect(page.locator('#net-worth-chart svg path').first()).toBeVisible();

    // Year in Review card
    await expect(page.locator('#year-review-card')).toBeVisible();

    // Past month forecast check: navigate to Home, go to previous month, return to Reports -> 0 days left
    await page.locator('.sidebar-nav-item:visible, .bottom-nav-item:visible').filter({ hasText: /خانه|Home/ }).first().click();
    await page.locator('button[title="ماه قبل"], button[title="Previous Month"]').first().click();
    await page.locator('.sidebar-nav-item:visible, .bottom-nav-item:visible').filter({ hasText: /گزارش|Reports/ }).first().click();
    await expect(page.locator('#month-end-forecast-section')).toContainText(isEn ? '0 days left' : '۰ روز مانده');
  });

  test('SCN-11 & SCN-12 (SCN-L10N-EN & SCN-L10N-SWITCH): English LTR mode & live locale switch without crash', async ({ page }) => {
    const seedFa = buildBaseState({ lang: 'fa', calendar: 'jalali', theme: 'light' });
    await page.evaluate(s => localStorage.setItem('dakhlokharj.v1', JSON.stringify(s)), seedFa);
    await page.reload();
    await page.locator('.sidebar-nav-item:visible, .bottom-nav-item:visible').filter({ hasText: /گزارش/ }).first().click();

    expect(await page.evaluate(() => document.documentElement.dir)).toBe('rtl');
    await expect(page.locator('#reports-view h1')).toHaveText('گزارش');

    // Switch live via Settings -> General -> English + Gregorian, then back to Reports
    await page.locator('.sidebar-nav-item:visible, .bottom-nav-item:visible').filter({ hasText: /تنظیمات/ }).first().click();
    await page.locator('.card-clickable', { hasText: 'عمومی' }).first().click();
    await page.locator('button:has-text("English")').click();
    await page.locator('button:has-text("میلادی")').click();

    expect(await page.evaluate(() => document.documentElement.dir)).toBe('ltr');
    await page.locator('.sidebar-nav-item:visible, .bottom-nav-item:visible').filter({ hasText: /Reports/ }).first().click();
    await expect(page.locator('#reports-view h1')).toHaveText('Reports');
    await expect(page.locator('#reports-view')).not.toContainText(/[آ-ی]/);
  });

  test('SCN-03 (GC-0007 & GC-0008 & Pure Domain): Unit verification for financial pure helpers', async () => {
    // GC-0007
    const gc007 = computeCategoryPercentage(1000000, 250000, true);
    expect(gc007.percentage).toBe(25);
    expect(gc007.formatted_share).toBe('۲۵٪');

    // GC-0008
    expect(() => computeCategoryPercentage(0, 0)).toThrow('No expense recorded for this period');
    try {
      computeCategoryPercentage(0, 0);
    } catch (err: any) {
      expect(err.error_code).toBe('NO_EXPENSE_DATA');
    }

    // Negative / NaN guard
    expect(() => computeCategoryPercentage(100, -10)).toThrow();

    // Split transaction breakdown
    const splitRes = computeCategoryBreakdown(
      [
        {
          id: 'tx_s',
          type: 'expense',
          amount: 1000,
          date: todayISO(),
          note: 'Split',
          accId: 'acc_1',
          catId: 'food',
          split: [
            { catId: 'food', amount: 750 },
            { catId: 'transport', amount: 250 },
          ],
        },
      ],
      [
        { id: 'food', fa: 'خوراکی', en: 'Food', icon: 'u', color: '#111' },
        { id: 'transport', fa: 'حمل', en: 'Transport', icon: 'c', color: '#222' },
      ],
      'expense',
      false
    );
    expect(splitRes.total).toBe(1000);
    expect(splitRes.items[0].pct).toBe(75);
    expect(splitRes.items[1].pct).toBe(25);

    // Future month forecast guard (dayOfMonth=0 must not divide by 1 and multiply by 30)
    const fut = calculateMonthForecast({
      dayOfMonth: 0,
      totalDaysInMonth: 30,
      totalSpent: 100000,
      recurringSpent: 0,
      upcomingBillsRemaining: 50000,
      totalIncome: 500000,
      monthlyBudget: 0,
    });
    expect(fut.dailyVariableAverage).toBe(0);
    expect(fut.projectedExpense).toBe(150000);

    // Recurring forecast context
    const recCtx = computeRecurringForecastContext(
      [{ id: 'r1', type: 'expense', amount: 400000, accId: 'acc_1', freq: 'monthly', day: 25, leadDays: 3, confirmBefore: true, paused: false, last: '' }],
      [],
      1405,
      9,
      10,
      false,
      true,
      true
    );
    expect(recCtx.upcomingBillsRemaining).toBe(400000);

    // MoM, Net Worth, Year Review pure smoke
    const jDate = jalaliToISO(1405, 8, 5);
    const mom = computeMonthComparison(
      [
        { id: '1', type: 'expense', amount: 200, date: jDate, note: '', accId: 'acc_1', catId: 'food' },
        { id: '2', type: 'expense', amount: 300, date: jalaliToISO(1405, 9, 5), note: '', accId: 'acc_1', catId: 'food' },
      ],
      [{ id: 'food', fa: 'خوراکی', en: 'Food', icon: 'u', color: '#111' }],
      1405,
      9,
      true,
      false
    );
    expect(mom.hasPrevExpenses).toBe(true);
    expect(mom.deltaPct).toBe(50);

    const nw = computeNetWorthSeries(
      [{ id: 'acc_1', name: 'Bank', type: 'bank', initial: 1000, currency: 'IRT', color: '#000' }],
      [],
      [{ id: '1', type: 'expense', amount: 200, date: jDate, note: '', accId: 'acc_1' }],
      [{ y: 1405, m: 7, short: 'Mehr' }, { y: 1405, m: 8, short: 'Aban' }],
      true
    );
    expect(nw[0].value).toBe(1000);
    expect(nw[1].value).toBe(800);

    const yr = computeYearReview(
      [{ id: '1', type: 'income', amount: 1000, date: jDate, note: '', accId: 'acc_1', catId: 'salary' }],
      [{ id: 'salary', fa: 'حقوق', en: 'Salary', icon: 'b', color: '#0f0' }],
      1405,
      true,
      false
    );
    expect(yr.hasData).toBe(true);
    expect(yr.totalIncome).toBe(1000);
  });

  test('SCN-12 (A11Y): Accessibility scan WITH color-contrast enabled passes with 0 critical or serious violations', async ({ page }) => {
    const results = await new AxeBuilder({ page })
      .withTags(['wcag2a', 'wcag2aa'])
      .analyze();

    const criticalOrSerious = results.violations.filter(v => v.impact === 'critical' || v.impact === 'serious');
    expect(criticalOrSerious).toEqual([]);
  });
});
