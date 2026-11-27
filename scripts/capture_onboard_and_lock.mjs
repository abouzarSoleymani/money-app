import { chromium } from 'playwright';
import path from 'path';

(async () => {
  const browser = await chromium.launch({ headless: true });

  // 1. Capture RTE-005 Desktop (Onboarding overlay)
  {
    const context = await browser.newContext({
      viewport: { width: 1440, height: 900 },
      deviceScaleFactor: 1.0,
      locale: 'fa-IR',
    });
    const page = await context.newPage();
    const filePath = 'file://' + path.resolve('web-re-output/evidence/dom/raw_app_shell.html');
    await page.goto(filePath, { waitUntil: 'load' });
    await page.waitForTimeout(600);
    const outPath = path.resolve('web-re-output/evidence/screenshots/reference/RTE-005/desktop-1440.png');
    await page.screenshot({ path: outPath });
    console.log('Saved RTE-005 desktop:', outPath);
    await context.close();
  }

  // 2. Capture RTE-005 Tablet
  {
    const context = await browser.newContext({
      viewport: { width: 768, height: 1024 },
      deviceScaleFactor: 2.0,
      locale: 'fa-IR',
    });
    const page = await context.newPage();
    const filePath = 'file://' + path.resolve('web-re-output/evidence/dom/raw_app_shell.html');
    await page.goto(filePath, { waitUntil: 'load' });
    await page.waitForTimeout(600);
    const outPath = path.resolve('web-re-output/evidence/screenshots/reference/RTE-005/tablet-768.png');
    await page.screenshot({ path: outPath });
    console.log('Saved RTE-005 tablet:', outPath);
    await context.close();
  }

  // 3. Capture RTE-005 Mobile
  {
    const context = await browser.newContext({
      viewport: { width: 390, height: 844 },
      deviceScaleFactor: 3.0,
      locale: 'fa-IR',
    });
    const page = await context.newPage();
    const filePath = 'file://' + path.resolve('web-re-output/evidence/dom/raw_app_shell.html');
    await page.goto(filePath, { waitUntil: 'load' });
    await page.waitForTimeout(600);
    const outPath = path.resolve('web-re-output/evidence/screenshots/reference/RTE-005/mobile-390.png');
    await page.screenshot({ path: outPath });
    console.log('Saved RTE-005 mobile:', outPath);
    await context.close();
  }

  await browser.close();
  console.log('All RTE-005 screenshots captured successfully!');
})();
