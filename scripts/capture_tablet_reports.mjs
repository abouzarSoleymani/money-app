import { chromium } from 'playwright';
import path from 'path';

(async () => {
  const browser = await chromium.launch({ headless: true });
  const context = await browser.newContext({
    viewport: { width: 768, height: 1024 },
    deviceScaleFactor: 2.0,
    locale: 'fa-IR',
  });
  const page = await context.newPage();
  const filePath = 'file://' + path.resolve('web-re-output/evidence/dom/raw_app_shell.html');
  await page.goto(filePath, { waitUntil: 'load' });
  await page.waitForTimeout(600);

  // Dismiss onboarding overlay
  await page.evaluate(() => {
    const ob = document.getElementById('onboard');
    if (ob) ob.remove();
    const tour = document.getElementById('tour');
    if (tour) tour.remove();
  });

  // Navigate to reports view
  const tab = page.locator('[data-action="tab"]').filter({ hasText: 'گزارش' }).first();
  if (await tab.count() > 0) {
    await tab.click();
    await page.waitForTimeout(600);
  }

  const outPath = path.resolve('web-re-output/evidence/screenshots/reference/RTE-003/tablet-768.png');
  await page.screenshot({ path: outPath });
  console.log('Saved tablet-768 reports screenshot successfully to:', outPath);
  await browser.close();
})();
