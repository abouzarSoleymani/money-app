import { BrowserManager } from '../browser/browser-manager';
import { EvidenceDatabase } from '../storage/database';
import * as path from 'node:path';
import * as fs from 'node:fs';

async function captureAllSubsections() {
  console.log('--- STARTING COMPREHENSIVE SUBSECTION CAPTURE ---');
  const screenshotDir = path.join(__dirname, '../../artifacts/screenshots');
  if (!fs.existsSync(screenshotDir)) fs.mkdirSync(screenshotDir, { recursive: true });

  const db = new EvidenceDatabase();
  const bm = new BrowserManager(db);
  const page = await bm.init({ viewport: { width: 1440, height: 900 } });

  console.log('Navigating to https://rizkharj.com/app/?lang=fa ...');
  await page.goto('https://rizkharj.com/app/?lang=fa', { waitUntil: 'domcontentloaded', timeout: 30000 });
  await page.waitForTimeout(2500);

  // Skip onboarding tour if visible
  try {
    const obStart = page.locator('button[data-action="ob-start"]').first();
    if (await obStart.isVisible()) {
      await obStart.click();
      await page.waitForTimeout(600);
    }
  } catch {}

  try {
    const tourSkip = page.locator('button[data-action="tour-skip"]').first();
    if (await tourSkip.isVisible()) {
      await tourSkip.click();
      await page.waitForTimeout(600);
    }
  } catch {}

  // 1. Transactions - Calendar View
  try {
    console.log('Capturing Transactions - Calendar View...');
    await page.locator('button[data-tab="tx"]').first().click();
    await page.waitForTimeout(800);
    const calBtn = page.locator('button[data-action="txview"]:has-text("تقویم"), button:has-text("تقویم")').first();
    if (await calBtn.isVisible()) {
      await calBtn.click();
      await page.waitForTimeout(800);
      await page.screenshot({ path: path.join(screenshotDir, 'view_tx_calendar.png') });
      console.log('✓ Captured view_tx_calendar.png');
    }
  } catch (e) {
    console.error('Error capturing tx calendar:', e);
  }

  // 2. Reports - Table View
  try {
    console.log('Capturing Reports - Table View...');
    await page.locator('button[data-tab="reports"]').first().click();
    await page.waitForTimeout(800);
    const tableBtn = page.locator('button[data-action="repview"]:has-text("جدول"), button:has-text("جدول")').first();
    if (await tableBtn.isVisible()) {
      await tableBtn.click();
      await page.waitForTimeout(800);
      await page.screenshot({ path: path.join(screenshotDir, 'view_reports_table.png') });
      console.log('✓ Captured view_reports_table.png');
    }
  } catch (e) {
    console.error('Error capturing reports table:', e);
  }

  // 3. Settings Sub-pages
  const settingsSections = [
    { name: 'general', label: 'عمومی', selector: 'button[data-action="spush"]:has-text("عمومی")' },
    { name: 'accounts_budget', label: 'حساب‌ها و بودجه', selector: 'button[data-action="spush"]:has-text("حساب")' },
    { name: 'categories_people_goals', label: 'دسته‌ها، افراد و اهداف', selector: 'button[data-action="spush"]:has-text("دسته")' },
    { name: 'recurring_reminders', label: 'تکراری‌ها و یادآوری', selector: 'button[data-action="spush"]:has-text("تکراری")' },
    { name: 'security', label: 'امنیت', selector: 'button[data-action="spush"]:has-text("امنیت")' },
    { name: 'data_backup', label: 'داده‌ها و پشتیبان', selector: 'button[data-action="spush"]:has-text("پشتیبان")' },
    { name: 'about', label: 'درباره', selector: 'button[data-action="spush"]:has-text("درباره")' },
  ];

  for (const sec of settingsSections) {
    try {
      console.log(`Navigating to Settings -> ${sec.label}...`);
      await page.locator('button[data-tab="settings"]').first().click();
      await page.waitForTimeout(600);

      const targetBtn = page.locator(sec.selector).first();
      if (await targetBtn.isVisible()) {
        await targetBtn.click();
        await page.waitForTimeout(800);
        await page.screenshot({ path: path.join(screenshotDir, `settings_sub_${sec.name}.png`) });
        console.log(`✓ Captured settings_sub_${sec.name}.png`);

        // Go back (look for back button or spop)
        const backBtn = page.locator('button[data-action="spop"], button.back, [aria-label*="بازگشت"], .head-back').first();
        if (await backBtn.isVisible()) {
          await backBtn.click();
          await page.waitForTimeout(500);
        }
      }
    } catch (e) {
      console.error(`Error capturing settings ${sec.name}:`, e);
    }
  }

  // 4. Support Modal
  try {
    console.log('Capturing Support Modal...');
    await page.locator('button[data-tab="settings"]').first().click();
    await page.waitForTimeout(600);
    const supBtn = page.locator('button[data-action="sup-open"], button:has-text("حمایت")').first();
    if (await supBtn.isVisible()) {
      await supBtn.click();
      await page.waitForTimeout(800);
      await page.screenshot({ path: path.join(screenshotDir, 'modal_support_donation.png') });
      console.log('✓ Captured modal_support_donation.png');
      await page.keyboard.press('Escape');
      await page.waitForTimeout(400);
    }
  } catch (e) {
    console.error('Error capturing support modal:', e);
  }

  await bm.close();
  db.close();
  console.log('--- COMPREHENSIVE SUBSECTION CAPTURE FINISHED ---');
}

captureAllSubsections().catch(err => {
  console.error(err);
  process.exit(1);
});
