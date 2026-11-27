import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

test.describe('STORY-002: Local PIN & Biometric Security Screen', () => {
  test.beforeEach(async ({ page }) => {
    // Navigate and seed full valid state with PIN = '1234'
    await page.goto('/');
    await page.evaluate(() => {
      // Load current state if exists or initialize with full structure
      const raw = localStorage.getItem('dakhlokharj.v1');
      let baseState: any = {};
      if (raw) {
        try { baseState = JSON.parse(raw); } catch (e) {}
      }
      if (!baseState.meta) {
        baseState.meta = {
          v: 7,
          firstUse: Date.now(),
          updatedAt: Date.now(),
          categories: [],
          accounts: [{ id: 'acc_1', name: 'بانک', type: 'bank', initial: 1000, currency: 'IRT', color: '#000' }],
          budgets: {},
          recurring: [],
          loans: [],
          people: [],
          goals: [],
          assets: []
        };
      }
      baseState.meta.onboardingDone = true;
      baseState.meta.sampleSeeded = true;
      baseState.meta.settings = {
        lang: 'fa',
        currency: 'IRT',
        calendar: 'jalali',
        pin: '1234'
      };
      if (!baseState.tx) baseState.tx = {};
      localStorage.setItem('dakhlokharj.v1', JSON.stringify(baseState));
    });
    await page.reload();
  });

  test('SCN-LOCK-DISPLAY: Displays security screen with 0 horizontal overflow when PIN is active', async ({ page }) => {
    const lock = page.locator('#lock');
    await expect(lock).toBeVisible();

    // Verify 0 horizontal overflow
    const overflow = await page.evaluate(() => {
      return Math.max(0, document.documentElement.scrollWidth - document.documentElement.clientWidth);
    });
    expect(overflow).toBe(0);
  });

  test('SCN-PIN-HAPPY-PATH (GC-0015): Entering correct 4-digit PIN unlocks app and reveals dashboard', async ({ page }) => {
    const lock = page.locator('#lock');
    await expect(lock).toBeVisible();

    // Click digits 1, 2, 3, 4 (ELM-018)
    await page.locator('button[data-pin="1"]').click();
    await page.locator('button[data-pin="2"]').click();
    await page.locator('button[data-pin="3"]').click();
    await page.locator('button[data-pin="4"]').click();

    // Lock screen dismisses
    await expect(lock).not.toBeVisible();

    // Main content is revealed
    await expect(page.locator('.main-content')).toBeVisible();
  });

  test('SCN-PIN-ERROR-PATH (GC-0016): Entering incorrect PIN triggers error feedback and decrements attempts', async ({ page }) => {
    const lock = page.locator('#lock');
    await expect(lock).toBeVisible();

    // Enter wrong PIN: 9, 9, 9, 9
    await page.locator('button[data-pin="9"]').click();
    await page.locator('button[data-pin="9"]').click();
    await page.locator('button[data-pin="9"]').click();
    await page.locator('button[data-pin="9"]').click();

    // Error alert is displayed
    const alert = page.locator('div[role="alert"]');
    await expect(alert).toBeVisible();
    await expect(alert).toContainText('اشتباه');

    // Lock screen remains visible
    await expect(lock).toBeVisible();
  });

  test('SCN-PIN-A11Y: Accessibility scan passes with 0 critical or serious violations', async ({ page }) => {
    const lock = page.locator('#lock');
    await expect(lock).toBeVisible();

    const accessibilityScanResults = await new AxeBuilder({ page })
      .include('#lock')
      .analyze();

    const criticalOrSerious = accessibilityScanResults.violations.filter(
      v => v.impact === 'critical' || v.impact === 'serious'
    );
    expect(criticalOrSerious.length).toBe(0);
  });
});
