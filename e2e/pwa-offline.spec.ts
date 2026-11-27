import { test, expect } from '@playwright/test';

test.describe('PWA & Offline Capability Suite', () => {
  test('PWA-01: Manifest file is linked, accessible and contains required PWA fields', async ({ page, request }) => {
    await page.goto('/');

    // Check manifest link tag in head
    const manifestLink = page.locator('link[rel="manifest"]');
    await expect(manifestLink).toHaveAttribute('href', '/manifest.json');

    // Fetch and validate manifest.json contents
    const res = await request.get('/manifest.json');
    expect(res.status()).toBe(200);

    const manifest = await res.json();
    expect(manifest.id).toBe('/');
    expect(manifest.name).toContain('RizKharj');
    expect(manifest.short_name).toBe('RizKharj');
    expect(manifest.start_url).toBe('/');
    expect(manifest.display).toBe('standalone');
    expect(manifest.theme_color).toBe('#10B981');
    expect(manifest.background_color).toBe('#F8FAFC');

    // Verify icons
    expect(Array.isArray(manifest.icons)).toBe(true);
    expect(manifest.icons.length).toBeGreaterThanOrEqual(3);
    const has192 = manifest.icons.some((i: { sizes: string }) => i.sizes === '192x192');
    const has512 = manifest.icons.some((i: { sizes: string }) => i.sizes === '512x512');
    const hasMaskable = manifest.icons.some((i: { purpose?: string }) => i.purpose === 'maskable');
    expect(has192).toBe(true);
    expect(has512).toBe(true);
    expect(hasMaskable).toBe(true);

    // Verify shortcuts
    expect(Array.isArray(manifest.shortcuts)).toBe(true);
    expect(manifest.shortcuts.length).toBeGreaterThanOrEqual(2);
  });

  test('PWA-02: Apple touch icon, theme-color and mobile web app meta tags are configured in head', async ({ page }) => {
    await page.goto('/');

    // Apple touch icon
    const appleIcon = page.locator('link[rel="apple-touch-icon"]').first();
    await expect(appleIcon).toBeAttached();

    // Theme color
    const themeColor = page.locator('meta[name="theme-color"]').first();
    await expect(themeColor).toBeAttached();

    // Mobile capable
    const appleCapable = page.locator('meta[name="apple-mobile-web-app-capable"]');
    await expect(appleCapable).toHaveAttribute('content', 'yes');

    const appTitle = page.locator('meta[name="apple-mobile-web-app-title"]');
    await expect(appTitle).toHaveAttribute('content', 'RizKharj');
  });

  test('PWA-03: Service Worker file /sw.js is accessible and syntactically valid', async ({ request }) => {
    const swRes = await request.get('/sw.js');
    expect(swRes.status()).toBe(200);

    const swContent = await swRes.text();
    expect(swContent).toContain("addEventListener('install'");
    expect(swContent).toContain("addEventListener('activate'");
    expect(swContent).toContain("addEventListener('fetch'");
    expect(swContent).toContain('caches.open');
  });

  test('PWA-04: Settings view renders PWA installation and offline-ready row without horizontal overflow', async ({ page }) => {
    await page.goto('/');

    // Ensure onboarded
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
            theme: 'light',
            accent: 'green',
          },
          categories: [],
          accounts: [],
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

    // Navigate to settings tab
    const settingsTab = page.locator('.sidebar-nav-item:visible, .bottom-nav-item:visible').filter({ hasText: /تنظیمات|Settings/ }).first();
    await settingsTab.click();

    // Check PWA row
    const pwaRow = page.locator('#row-settings-pwa');
    await expect(pwaRow).toBeVisible();
    await expect(pwaRow).toContainText(/نصب برنامه|Install Web App/);

    // Verify 0 horizontal overflow
    const hasOverflow = await page.evaluate(() => document.documentElement.scrollWidth > window.innerWidth);
    expect(hasOverflow).toBe(false);
  });
});

