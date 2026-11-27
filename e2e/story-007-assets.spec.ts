import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

function buildBaseState(overrides?: {
  lang?: 'fa' | 'en';
  calendar?: 'jalali' | 'gregorian';
  assets?: Array<{
    id: string;
    name: string;
    qty: number;
    unit: 'g' | 'mesghal' | 'coin' | 'oz' | 'sqm' | 'pc' | 'custom';
    unitName?: string;
    price: number;
    cur: string;
    color?: string;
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
        { id: 'acc_1', name: 'بانک پاسارگاد', type: 'bank', initial: 5000000, currency: 'IRT', color: '#3b82f6' },
      ],
      budgets: {},
      recurring: [],
      loans: [],
      people: [],
      goals: [],
      assets: overrides?.assets || [],
    },
    tx: {},
  };
}

test.describe('STORY-007: Assets & Net Worth Engine', () => {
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
    await page.locator('.sidebar-nav-item:visible, .bottom-nav-item:visible').filter({ hasText: /خانه|Home/ }).first().click();
    await expect(page.locator('#balance-card')).toBeVisible();
  });

  test('SCN-01: Assets entry point from HomeView renders initial empty hint and opens AssetsModal', async ({ page }, testInfo) => {
    const isEn = testInfo.project.name.endsWith('-en');
    expect(await page.evaluate(() => document.documentElement.dir)).toBe(isEn ? 'ltr' : 'rtl');

    // Section 8 Assets on HomeView
    const assetsCard = page.locator('#assets-card');
    await expect(assetsCard).toBeVisible();
    await expect(assetsCard).toContainText(isEn ? 'Add Asset' : 'افزودن دارایی');

    // Click to open AssetsModal
    await assetsCard.click();

    // Verify modal is visible
    const modal = page.locator('.modal-sheet');
    await expect(modal).toBeVisible();
    await expect(page.locator('#assets-modal-title')).toBeVisible();
    await expect(page.locator('#assets-empty-hint')).toBeVisible();
  });

  test('SCN-02: Add new Gold asset via AssetsModal updates total assets banner and registered assets list', async ({ page }, testInfo) => {
    const isEn = testInfo.project.name.endsWith('-en');
    await page.locator('#assets-card').click();

    // Fill form
    await page.locator('#ast-name').fill(isEn ? '18K Gold' : 'طلای ۱۸ عیار');
    await page.locator('#ast-qty').fill('10');
    await page.locator('#ast-price').fill('4000000');

    // Total price input should automatically calculate to 40,000,000
    await expect(page.locator('#ast-total')).toHaveValue('40000000');

    // Submit asset
    await page.locator('#btn-submit-asset').click();

    // Verify asset appears in list
    const assetsList = page.locator('#assets-list');
    await expect(assetsList).toBeVisible();
    await expect(assetsList).toContainText(isEn ? '18K Gold' : 'طلای ۱۸ عیار');

    // Verify total banner updates
    await expect(page.locator('#total-assets-val')).toContainText(/40[,٬]000[,٬]000|۴۰[,٬]۰۰۰[,٬]۰۰۰/);
    await expect(page.locator('#badge-assets-count')).toContainText(isEn ? '1' : '۱');
  });

  test('SCN-03: Real-time two-way calculation in AssetsModal between unit price and total price', async ({ page }) => {
    await page.locator('#assets-card').click();

    await page.locator('#ast-qty').fill('5');
    await page.locator('#ast-price').fill('2000000');
    await expect(page.locator('#ast-total')).toHaveValue('10000000');

    // Now modify total price to 15,000,000 -> unit price should auto-update to 3,000,000
    await page.locator('#ast-total').fill('15000000');
    await expect(page.locator('#ast-price')).toHaveValue('3000000');

    // Modify quantity to 3 -> total price should recalculate to 9,000,000
    await page.locator('#ast-qty').fill('3');
    await expect(page.locator('#ast-total')).toHaveValue('9000000');
  });

  test('SCN-04: Inline accessible validation with role="alert" prevents submitting invalid asset', async ({ page }, testInfo) => {
    const isEn = testInfo.project.name.endsWith('-en');
    await page.locator('#assets-card').click();

    // Try submitting empty form
    await page.locator('#btn-submit-asset').click();

    const alert = page.locator('#asset-error-alert');
    await expect(alert).toBeVisible();
    await expect(alert).toHaveAttribute('role', 'alert');
    await expect(alert).toContainText(isEn ? 'Asset name is required' : 'نام دارایی الزامی است');

    // Fill name but leave qty empty
    await page.locator('#ast-name').fill('سکه بهار آزادی');
    await page.locator('#btn-submit-asset').click();

    await expect(alert).toBeVisible();
    await expect(alert).toContainText(isEn ? 'Asset quantity must be greater than zero' : 'مقدار دارایی باید بزرگتر از صفر باشد');

    // Fill qty but leave price empty
    await page.locator('#ast-qty').fill('2');
    await page.locator('#btn-submit-asset').click();

    await expect(alert).toBeVisible();
    await expect(alert).toContainText(isEn ? 'Asset unit price must be greater than zero' : 'ارزش هر واحد باید بزرگتر از صفر باشد');
  });

  test('SCN-05: Edit existing asset pre-fills form and updates valuation', async ({ page }, testInfo) => {
    const isEn = testInfo.project.name.endsWith('-en');

    // Pre-populate 1 asset
    await page.evaluate(asset => {
      const cur = JSON.parse(localStorage.getItem('dakhlokharj.v1') || '{}');
      cur.meta.assets = [asset];
      localStorage.setItem('dakhlokharj.v1', JSON.stringify(cur));
    }, {
      id: 'ast_test_1',
      name: isEn ? 'Silver Coin' : 'سکه نقره',
      qty: 4,
      unit: 'coin',
      price: 500000,
      cur: 'IRT',
    });
    await page.reload();

    await page.locator('#assets-card').click();
    await expect(page.locator('#assets-list')).toContainText(isEn ? 'Silver Coin' : 'سکه نقره');

    // Click edit on the asset item
    await page.locator('.asset-item-row button[title="ویرایش"], .asset-item-row button[title="Edit"]').first().click();

    // Verify form pre-filled
    await expect(page.locator('#ast-name')).toHaveValue(isEn ? 'Silver Coin' : 'سکه نقره');
    await expect(page.locator('#ast-qty')).toHaveValue('4');
    await expect(page.locator('#ast-price')).toHaveValue('500000');

    // Update quantity to 6
    await page.locator('#ast-qty').fill('6');
    await expect(page.locator('#ast-total')).toHaveValue('3000000');

    // Save changes
    await page.locator('#btn-submit-asset').click();

    // Verify list and banner updated
    await expect(page.locator('#total-assets-val')).toContainText(/3[,٬]000[,٬]000|۳[,٬]۰۰۰[,٬]۰۰۰/);
  });

  test('SCN-06: Delete asset with confirmation dialog updates total assets valuation', async ({ page }, testInfo) => {
    const isEn = testInfo.project.name.endsWith('-en');

    // Pre-populate 1 asset
    await page.evaluate(asset => {
      const cur = JSON.parse(localStorage.getItem('dakhlokharj.v1') || '{}');
      cur.meta.assets = [asset];
      localStorage.setItem('dakhlokharj.v1', JSON.stringify(cur));
    }, {
      id: 'ast_del_1',
      name: isEn ? 'USD Cash' : 'دلار نقدی',
      qty: 100,
      unit: 'pc',
      price: 70000,
      cur: 'IRT',
    });
    await page.reload();

    await page.locator('#assets-card').click();
    await expect(page.locator('#assets-list')).toContainText(isEn ? 'USD Cash' : 'دلار نقدی');

    // Handle dialog
    page.once('dialog', dialog => dialog.accept());

    // Click delete
    await page.locator('#btn-delete-asset-ast_del_1').click();

    // Empty hint should reappear
    await expect(page.locator('#assets-empty-hint')).toBeVisible();
    await expect(page.locator('#total-assets-val')).toContainText(isEn ? '0' : '۰');
  });

  test('SCN-07: HomeView reflects live assets count, total asset valuation, and Net Worth row', async ({ page }, testInfo) => {
    const isEn = testInfo.project.name.endsWith('-en');

    // Populate cash and assets
    await page.evaluate(asset => {
      const cur = JSON.parse(localStorage.getItem('dakhlokharj.v1') || '{}');
      cur.meta.assets = [asset];
      localStorage.setItem('dakhlokharj.v1', JSON.stringify(cur));
    }, {
      id: 'ast_nw_1',
      name: isEn ? 'Apartment' : 'آپارتمان',
      qty: 1,
      unit: 'sqm',
      price: 20000000,
      cur: 'IRT',
    });
    await page.reload();

    // Verify HomeView assets card has live count and total assets value
    await expect(page.locator('[data-testid="home-assets-count-badge"]')).toContainText(isEn ? '1 items' : '۱ مورد');
    await expect(page.locator('[data-testid="home-total-assets-value"]')).toContainText(/20[,٬]000[,٬]000|۲۰[,٬]۰۰۰[,٬]۰۰۰/);

    // Verify Net Worth row on balance card (Initial cash 5,000,000 + 20,000,000 asset = 25,000,000)
    const netWorthRow = page.locator('[data-testid="net-worth-row"]');
    await expect(netWorthRow).toBeVisible();
    await expect(page.locator('[data-testid="net-worth-value"]')).toContainText(/25[,٬]000[,٬]000|۲۵[,٬]۰۰۰[,٬]۰۰۰/);
  });

  test('SCN-08: Accessibility audit with axe-core on AssetsModal and Escape key dismissal', async ({ page }) => {
    await page.locator('#assets-card').click();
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

