import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

test.describe('STORY-001: First-Time User Onboarding & Currency/Calendar Setup', () => {
  test.beforeEach(async ({ page }) => {
    // Clear storage to guarantee uninitialized onboarding state
    await page.goto('/');
    await page.evaluate(() => localStorage.clear());
    await page.reload();
  });

  test('SCN-ONBOARD-INIT: Renders onboarding modal when uninitialized with 0 horizontal overflow', async ({ page }) => {
    const onboard = page.locator('#onboard');
    await expect(onboard).toBeVisible();

    // Assert zero horizontal overflow
    const overflow = await page.evaluate(() => {
      return Math.max(0, document.documentElement.scrollWidth - document.documentElement.clientWidth);
    });
    expect(overflow).toBe(0);
  });

  test('SCN-L10N-FA: Default Persian layout has dir=rtl and localized strings', async ({ page }) => {
    const onboard = page.locator('#onboard');
    await expect(onboard).toBeVisible();

    const dir = await page.evaluate(() => document.documentElement.dir);
    expect(dir).toBe('rtl');

    // Title should be Persian
    await expect(page.locator('h1')).toHaveText('خوش آمدید');
    await expect(page.locator('#ob-start')).toHaveText('شروع');
  });

  test('SCN-L10N-EN & SCN-L10N-SWITCH: Live locale switch updates dir=ltr and English strings immediately', async ({ page }) => {
    const onboard = page.locator('#onboard');
    await expect(onboard).toBeVisible();

    // Switch to English
    await page.locator('button:has-text("English")').click();

    // Immediate document dir sync
    const dirEn = await page.evaluate(() => document.documentElement.dir);
    expect(dirEn).toBe('ltr');

    // Text updates to English
    await expect(page.locator('h1')).toHaveText('Welcome');
    await expect(page.locator('#ob-start')).toHaveText('Start');

    // Switch back to Persian without state loss
    await page.locator('button:has-text("فارسی")').click();
    const dirFa = await page.evaluate(() => document.documentElement.dir);
    expect(dirFa).toBe('rtl');
    await expect(page.locator('h1')).toHaveText('خوش آمدید');
  });

  test('SCN-START-ACTION: Clicking Start initializes preferences and reveals app shell', async ({ page }) => {
    const onboard = page.locator('#onboard');
    await expect(onboard).toBeVisible();

    // Click Start button (ELM-016)
    await page.locator('#ob-start').click();

    // Onboarding overlay should dismiss
    await expect(onboard).not.toBeVisible();

    // Verify main financial shell is visible
    await expect(page.locator('.main-content')).toBeVisible();
  });

  test('SCN-A11Y: Accessibility scan passes with 0 critical or serious violations', async ({ page }) => {
    const onboard = page.locator('#onboard');
    await expect(onboard).toBeVisible();

    const accessibilityScanResults = await new AxeBuilder({ page })
      .include('#onboard')
      .analyze();

    const criticalOrSerious = accessibilityScanResults.violations.filter(
      v => v.impact === 'critical' || v.impact === 'serious'
    );
    if (criticalOrSerious.length > 0) {
      console.log('AXE_VIOLATIONS:', JSON.stringify(criticalOrSerious, null, 2));
    }
    expect(criticalOrSerious.length).toBe(0);
  });
});
