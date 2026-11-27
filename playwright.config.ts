import { defineConfig } from '@playwright/test';

/**
 * Playwright Multi-Viewport & Bilingual Configuration for Web RE & Parity Protocol (v2.2.0)
 * Covers Desktop (1440x900, 1366x768), Tablet (768x1024), and Mobile (390x844, 375x812)
 * across both Persian (fa-IR) and English (en-US) locales.
 * Never hardcode credentials or production mutations here; use `.env` and approved AUTH-XXX.
 */
const BASE_URL = process.env.TARGET_BASE_URL || 'http://localhost:4200';
const LOCALE = process.env.TARGET_LOCALE || 'fa-IR';
const COLOR_SCHEME = (process.env.TARGET_COLOR_SCHEME as 'light' | 'dark' | 'no-preference') || 'light';

export default defineConfig({
  testDir: './e2e',
  fullyParallel: false, // Deterministic replay & rate-limit friendly by default
  retries: 0,
  workers: 1,
  timeout: 45_000,
  reporter: [['list'], ['json', { outputFile: 'web-re-output/evidence/logs/playwright-report.json' }]],
  use: {
    baseURL: BASE_URL,
    locale: LOCALE,
    colorScheme: COLOR_SCHEME,
    trace: 'retain-on-failure',
    screenshot: 'only-on-failure',
    ignoreHTTPSErrors: false,
  },
  projects: [
    {
      name: 'chromium-desktop-1440-fa',
      use: { browserName: 'chromium', viewport: { width: 1440, height: 900 }, deviceScaleFactor: 1, locale: 'fa-IR' },
    },
    {
      name: 'chromium-desktop-1440-en',
      use: { browserName: 'chromium', viewport: { width: 1440, height: 900 }, deviceScaleFactor: 1, locale: 'en-US' },
    },
    {
      name: 'chromium-desktop-1366',
      use: { browserName: 'chromium', viewport: { width: 1366, height: 768 }, deviceScaleFactor: 1 },
    },
    {
      name: 'chromium-tablet-768',
      use: { browserName: 'chromium', viewport: { width: 768, height: 1024 }, deviceScaleFactor: 2 },
    },
    {
      name: 'chromium-mobile-390-fa',
      use: { browserName: 'chromium', viewport: { width: 390, height: 844 }, deviceScaleFactor: 2, isMobile: true, hasTouch: true, locale: 'fa-IR' },
    },
    {
      name: 'chromium-mobile-390-en',
      use: { browserName: 'chromium', viewport: { width: 390, height: 844 }, deviceScaleFactor: 2, isMobile: true, hasTouch: true, locale: 'en-US' },
    },
    {
      name: 'chromium-mobile-375',
      use: { browserName: 'chromium', viewport: { width: 375, height: 812 }, deviceScaleFactor: 2, isMobile: true, hasTouch: true },
    },
  ],
  webServer: {
    command: 'npm run preview -- --port 4200',
    port: 4200,
    reuseExistingServer: true,
  },
});
