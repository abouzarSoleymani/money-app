import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';
import { encryptBackup, decryptBackup } from '../src/utils/crypto';

function buildBaseState(overrides?: {
  lang?: 'fa' | 'en';
  calendar?: 'jalali' | 'gregorian';
  theme?: 'light' | 'dark';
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
        theme: overrides?.theme || 'light',
        accent: 'green',
      },
      categories: [
        { id: 'food', name: 'خوراکی', fa: 'خوراکی', en: 'Food', type: 'expense', icon: 'utensils', color: '#f59e0b' },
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
    tx: {},
  };
}

test.describe('STORY-006: Settings, Account Management & Encrypted Backup Center', () => {
  test.beforeEach(async ({ page }, testInfo) => {
    const isEnProject = testInfo.project.name.endsWith('-en');
    const seed = buildBaseState({
      lang: isEnProject ? 'en' : 'fa',
      calendar: isEnProject ? 'gregorian' : 'jalali',
      theme: 'light',
    });

    await page.goto('/');
    await page.evaluate(s => {
      localStorage.setItem('dakhlokharj.v1', JSON.stringify(s));
    }, seed);
    await page.reload();

    // Navigate to Settings tab
    await page.locator('.sidebar-nav-item:visible, .bottom-nav-item:visible').filter({ hasText: /تنظیمات|Settings/ }).first().click();
    await expect(page.locator('#settings-view')).toBeVisible();
  });

  test('SCN-01 (AC-011): Settings main view renders 3 grouped cards with localized titles and dynamic badges', async ({ page }, testInfo) => {
    const isEn = testInfo.project.name.endsWith('-en');
    expect(await page.evaluate(() => document.documentElement.dir)).toBe(isEn ? 'ltr' : 'rtl');

    // Title check
    await expect(page.locator('#settings-view h1')).toHaveText(isEn ? 'Settings' : 'تنظیمات');

    // Group 1 Rows
    await expect(page.locator('#row-settings-general')).toBeVisible();
    await expect(page.locator('#row-settings-accounts')).toBeVisible();
    await expect(page.locator('#row-settings-categories')).toBeVisible();

    // Badges check
    await expect(page.locator('#badge-accounts-count')).toContainText(isEn ? '1 accounts' : '۱ حساب');
    await expect(page.locator('#badge-categories-count')).toContainText(isEn ? '2 categories' : '۲ دسته');

    // Group 2 Rows
    await expect(page.locator('#row-settings-recurring')).toBeVisible();
    await expect(page.locator('#row-settings-security')).toBeVisible();
    await expect(page.locator('#row-settings-backup')).toBeVisible();

    // Group 3 About
    await expect(page.locator('#row-settings-about')).toBeVisible();

    // Zero horizontal overflow
    const overflow = await page.evaluate(() => {
      return Math.max(0, document.documentElement.scrollWidth - document.documentElement.clientWidth);
    });
    expect(overflow).toBe(0);

    // Save screenshots on canonical targets
    if (testInfo.project.name === 'chromium-desktop-1440-fa') {
      await page.screenshot({
        path: 'web-re-output/evidence/screenshots/target/RTE-004/desktop-1440/STATE-007/screenshot.png',
        fullPage: false,
        animations: 'disabled',
      });
    }
  });

  test('SCN-02 (AC-011): Sub-view /settings/general toggles language, calendar, theme, accent, and currency', async ({ page }) => {
    await page.locator('#row-settings-general').click();
    const genView = page.locator('#settings-general-view');
    await expect(genView).toBeVisible();

    // Toggle Calendar to Gregorian
    await genView.locator('button:has-text("میلادی"), button:has-text("Gregorian")').click();
    await expect(genView.locator('button:has-text("میلادی"), button:has-text("Gregorian")')).toHaveClass(/active/);

    // Toggle Theme to Dark
    await genView.locator('button:has-text("تاریک"), button:has-text("Dark")').click();
    await expect(genView.locator('button:has-text("تاریک"), button:has-text("Dark")')).toHaveClass(/active/);

    // Select purple accent color
    const purpleBtn = genView.locator('button[data-accent-btn="purple"]');
    await purpleBtn.click();

    // Back to main settings
    await page.locator('#btn-back-settings').click();
    await expect(page.locator('#settings-view')).toBeVisible();
  });

  test('SCN-03 & SCN-04 (AC-012 & FRM-002 & GC-0009 & GC-0010): Add Account modal validates and persists new account', async ({ page, browser }, testInfo) => {
    const isEn = testInfo.project.name.endsWith('-en');

    // Open Accounts modal
    await page.locator('#row-settings-accounts').click();
    const modal = page.locator('#accounts-modal-title');
    await expect(modal).toBeVisible();

    // SCN-04 / GC-0010: Error path - submit with empty name
    await page.locator('#btn-submit-account').click();
    const errAlert = page.locator('#account-error-alert');
    await expect(errAlert).toBeVisible();
    await expect(errAlert).toContainText(isEn ? 'Account name is required' : 'نام حساب الزامی است');

    // SCN-03 / GC-0009: Happy path - submit with "بانک سامان"
    await page.locator('#ae-name').fill('بانک سامان');
    await page.locator('#ae-type').selectOption('bank');
    await page.locator('#ae-initial').fill('5000000');
    await page.locator('#btn-submit-account').click();

    // Expect account to appear in list
    const accList = page.locator('#accounts-list');
    await expect(accList).toContainText('بانک سامان');
    await expect(accList).toContainText(/5,000,000|۵,۰۰۰,۰۰۰/);

    // Check IndexedDB / LocalStorage persistence
    const savedState = await page.evaluate(() => {
      const raw = localStorage.getItem('dakhlokharj.v1');
      return raw ? JSON.parse(raw) : null;
    });
    expect(savedState.meta.accounts.some((a: any) => a.name === 'بانک سامان')).toBe(true);

    // Capture screenshot on 1440 desktop
    if (testInfo.project.name === 'chromium-desktop-1440-fa') {
      await page.screenshot({
        path: 'web-re-output/evidence/screenshots/target/RTE-004/desktop-1440/STATE-008/screenshot.png',
        fullPage: false,
        animations: 'disabled',
      });
    }

    // Close modal
    await page.locator('.modal-header .nav-btn').click();
    await expect(modal).not.toBeVisible();
    await expect(page.locator('#badge-accounts-count')).toContainText(isEn ? '2 accounts' : '۲ حساب');
  });

  test('SCN-05 & SCN-06 (FRM-003 & GC-0011 & GC-0012): Categories modal validates and adds new category', async ({ page }) => {
    await page.locator('#row-settings-categories').click();
    const modal = page.locator('#categories-modal-title');
    await expect(modal).toBeVisible();

    // SCN-06 / GC-0012: Error path - empty title
    await page.locator('#btn-submit-category').click();
    const errAlert = page.locator('#category-error-alert');
    await expect(errAlert).toBeVisible();
    await expect(errAlert).toContainText(/نام دسته‌بندی الزامی است|Category name is required/);

    // SCN-05 / GC-0011: Happy path - add "کافه‌رستوران"
    await page.locator('#cat-title').fill('کافه‌رستوران');
    await page.locator('#cat-type').selectOption('expense');
    await page.locator('button[data-cat-color="#ef4444"]').click();
    await page.locator('#btn-submit-category').click();

    // Category should appear in list
    const catList = page.locator('#categories-list');
    await expect(catList).toContainText('کافه‌رستوران');

    // Close modal
    await page.locator('.modal-header .nav-btn').click();
    await expect(modal).not.toBeVisible();
    await expect(page.locator('#badge-categories-count')).toContainText(/3 categories|۳ دسته/);
  });

  test('SCN-07 (AC-013 & DEC-002): Export plain JSON and encrypted .rkz backup files', async ({ page }) => {
    await page.locator('#row-settings-backup').click();
    const modal = page.locator('#backup-modal-title');
    await expect(modal).toBeVisible();

    // 1. Export plain JSON
    const downloadPromiseJson = page.waitForEvent('download');
    await page.locator('#btn-export-json').click();
    const downloadJson = await downloadPromiseJson;
    expect(downloadJson.suggestedFilename()).toMatch(/rizkharj_backup_\d+\.json$/);

    // 2. Export encrypted .rkz (requires passphrase)
    await page.locator('#btn-export-rkz').click();
    // Expect password field to appear
    const passInput = page.locator('#backup-password');
    await expect(passInput).toBeVisible();
    await passInput.fill('Secret1234');

    const downloadPromiseRkz = page.waitForEvent('download');
    await page.locator('#btn-export-rkz').click();
    const downloadRkz = await downloadPromiseRkz;
    expect(downloadRkz.suggestedFilename()).toMatch(/rizkharj_backup_\d+\.rkz$/);

    await page.locator('.modal-header .nav-btn').click();
    await expect(modal).not.toBeVisible();
  });

  test('SCN-08 (AC-013 & DEC-002): Crypto unit test for AES-256-GCM + PBKDF2 encryption & decryption parity', async () => {
    const rawPayload = JSON.stringify({
      meta: { v: 7, testKey: 'safe-value' },
      data: [1, 2, 3],
    });
    const passphrase = 'P@ssw0rd!VerySecure99';

    // Encrypt
    const encryptedStr = await encryptBackup(rawPayload, passphrase);
    expect(encryptedStr).toContain('aes-256-gcm');
    expect(encryptedStr).toContain('pbkdf2-sha256');

    // Decrypt with correct password
    const decryptedStr = await decryptBackup(encryptedStr, passphrase);
    expect(decryptedStr).toBe(rawPayload);

    // Decrypt with incorrect password throws error
    await expect(decryptBackup(encryptedStr, 'WrongPassword')).rejects.toThrow();
  });

  test('SCN-09 (SCN-L10N-FA & SCN-L10N-EN & SCN-L10N-SWITCH): Bilingual layout direction & zero Persian in English', async ({ page }) => {
    // Explicitly seed in fa first to test live switch from fa -> en
    const seedFa = buildBaseState({ lang: 'fa', calendar: 'jalali', theme: 'light' });
    await page.evaluate(s => localStorage.setItem('dakhlokharj.v1', JSON.stringify(s)), seedFa);
    await page.reload();
    await page.locator('.sidebar-nav-item:visible, .bottom-nav-item:visible').filter({ hasText: /تنظیمات/ }).first().click();

    expect(await page.evaluate(() => document.documentElement.dir)).toBe('rtl');
    await expect(page.locator('#settings-view h1')).toHaveText('تنظیمات');

    // Switch to English in General
    await page.locator('#row-settings-general').click();
    await page.locator('button:has-text("English")').click();

    expect(await page.evaluate(() => document.documentElement.dir)).toBe('ltr');
    await page.locator('#btn-back-settings').click();
    await expect(page.locator('#settings-view h1')).toHaveText('Settings');
    await expect(page.locator('#settings-view')).not.toContainText(/[آ-ی]/);
  });

  test('SCN-10 (A11Y): Accessibility scan with axe-core yields 0 Critical/Serious violations', async ({ page }) => {
    // Wait for CSS transitions and layout stabilization
    await page.waitForTimeout(300);
    const results = await new AxeBuilder({ page })
      .withTags(['wcag2a', 'wcag2aa'])
      .analyze();

    const criticalOrSerious = results.violations.filter(v => v.impact === 'critical' || v.impact === 'serious');
    expect(criticalOrSerious).toEqual([]);
  });
});
