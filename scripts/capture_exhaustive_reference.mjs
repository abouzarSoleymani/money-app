import { chromium } from 'playwright';
import path from 'path';
import fs from 'fs';

(async () => {
  console.log('🚀 Starting Exhaustive Reference UI Capture...');
  const browser = await chromium.launch({ headless: true });

  const rawPath = 'file://' + path.resolve('web-re-output/evidence/dom/raw_app_shell.html');
  const baseDir = path.resolve('web-re-output/evidence/screenshots/reference');

  const captureHelper = async (page, relPath) => {
    const fullPath = path.join(baseDir, relPath);
    fs.mkdirSync(path.dirname(fullPath), { recursive: true });
    await page.waitForTimeout(350);
    await page.screenshot({ path: fullPath, animations: 'disabled' });
    console.log('  ✅ Captured:', relPath);
  };

  // ==========================================
  // 1. RTE-001 (Dashboard & Modal Tab Variations)
  // ==========================================
  console.log('\n--- Capturing RTE-001 (Dashboard & Modal Tabs) ---');
  {
    const page = await browser.newPage({ viewport: { width: 1440, height: 900 }, locale: 'fa-IR' });
    await page.goto(rawPath, { waitUntil: 'load' });
    await page.evaluate(() => {
      const ob = document.getElementById('onboard'); if (ob) ob.remove();
      const tour = document.getElementById('tour'); if (tour) tour.remove();
    });

    // Open New Tx Modal
    await page.locator('[data-action="new-tx"]').first().click();
    await page.waitForTimeout(400);

    // Tab 1: Expense (Default)
    await captureHelper(page, 'RTE-001/modal-new-transaction-expense.png');

    // Tab 2: Income
    const incomeTab = page.locator('[data-action="f-type"]').filter({ hasText: /درآمد|Income/i }).first();
    if (await incomeTab.count() > 0) {
      await incomeTab.click();
      await captureHelper(page, 'RTE-001/modal-new-transaction-income.png');
    }

    // Tab 3: Transfer
    const transferTab = page.locator('[data-action="f-type"]').filter({ hasText: /انتقال|Transfer/i }).first();
    if (await transferTab.count() > 0) {
      await transferTab.click();
      await captureHelper(page, 'RTE-001/modal-new-transaction-transfer.png');
    }

    // Close modal
    await page.keyboard.press('Escape');
    await page.close();

    // Mobile Bottom Sheet
    const mobilePage = await browser.newPage({ viewport: { width: 390, height: 844 }, isMobile: true, hasTouch: true, locale: 'fa-IR' });
    await mobilePage.goto(rawPath, { waitUntil: 'load' });
    await mobilePage.evaluate(() => {
      const ob = document.getElementById('onboard'); if (ob) ob.remove();
      const tour = document.getElementById('tour'); if (tour) tour.remove();
    });
    await mobilePage.locator('[data-action="new-tx"]').first().click();
    await mobilePage.waitForTimeout(400);
    await captureHelper(mobilePage, 'RTE-001/mobile-390-modal.png');
    await mobilePage.close();
  }

  // ==========================================
  // 2. RTE-002 (Transactions & Solar Calendar Grid Mode)
  // ==========================================
  console.log('\n--- Capturing RTE-002 (Calendar Grid & Filters) ---');
  for (const [vpName, width, height] of [['desktop-1440', 1440, 900], ['tablet-768', 768, 1024], ['mobile-390', 390, 844]]) {
    const page = await browser.newPage({ viewport: { width, height }, isMobile: width < 1000, locale: 'fa-IR' });
    await page.goto(rawPath, { waitUntil: 'load' });
    await page.evaluate(() => {
      const ob = document.getElementById('onboard'); if (ob) ob.remove();
      const tour = document.getElementById('tour'); if (tour) tour.remove();
    });

    await page.locator('[data-action="tab"][data-tab="tx"]').first().click();
    await page.waitForTimeout(300);

    // Switch to Calendar Grid
    const calBtn = page.locator('[data-action="txview"]').nth(1);
    if (await calBtn.count() > 0) {
      await calBtn.click();
      await captureHelper(page, `RTE-002/${vpName}-calendar.png`);
    }

    if (vpName === 'desktop-1440') {
      // Filter Expense
      const expFilter = page.locator('[data-action="txtype"]').filter({ hasText: /هزینه|Expense/i }).first();
      if (await expFilter.count() > 0) {
        await expFilter.click();
        await captureHelper(page, 'RTE-002/desktop-1440-filter-expense.png');
      }

      // Filter Income
      const incFilter = page.locator('[data-action="txtype"]').filter({ hasText: /درآمد|Income/i }).first();
      if (await incFilter.count() > 0) {
        await incFilter.click();
        await captureHelper(page, 'RTE-002/desktop-1440-filter-income.png');
      }
    }
    await page.close();
  }

  // ==========================================
  // 3. RTE-003 (Reports Table View & 12 Months)
  // ==========================================
  console.log('\n--- Capturing RTE-003 (Reports Table & Range) ---');
  for (const [vpName, width, height] of [['desktop-1440', 1440, 900], ['tablet-768', 768, 1024], ['mobile-390', 390, 844]]) {
    const page = await browser.newPage({ viewport: { width, height }, isMobile: width < 1000, locale: 'fa-IR' });
    await page.goto(rawPath, { waitUntil: 'load' });
    await page.evaluate(() => {
      const ob = document.getElementById('onboard'); if (ob) ob.remove();
      const tour = document.getElementById('tour'); if (tour) tour.remove();
    });

    await page.locator('[data-action="tab"][data-tab="reports"]').first().click();
    await page.waitForTimeout(300);

    // 12 Months Range
    const r12 = page.locator('[data-action="range"]').filter({ hasText: '12' }).first();
    if (await r12.count() > 0) {
      await r12.click();
      if (vpName === 'desktop-1440') {
        await captureHelper(page, 'RTE-003/desktop-1440-range-12m.png');
      }
    }

    // Table Mode
    const repTbl = page.locator('[data-action="repview"]').nth(1);
    if (await repTbl.count() > 0) {
      await repTbl.click();
      await captureHelper(page, `RTE-003/${vpName}-table.png`);
    }
    await page.close();
  }

  // ==========================================
  // 4. RTE-004 (Settings Sub-views & Sub-modals)
  // ==========================================
  console.log('\n--- Capturing RTE-004 (Settings Sub-views & Modals) ---');
  {
    const page = await browser.newPage({ viewport: { width: 1440, height: 900 }, locale: 'fa-IR' });
    await page.goto(rawPath, { waitUntil: 'load' });
    await page.evaluate(() => {
      const ob = document.getElementById('onboard'); if (ob) ob.remove();
      const tour = document.getElementById('tour'); if (tour) tour.remove();
    });

    await page.locator('[data-action="tab"][data-tab="settings"]').first().click();
    await page.waitForTimeout(300);

    // Subview 1: Accounts & Budget
    const spushAccounts = page.locator('[data-action="spush"]').filter({ hasText: /حساب|Accounts/i }).first();
    if (await spushAccounts.count() > 0) {
      await spushAccounts.click();
      await captureHelper(page, 'RTE-004/subview-accounts.png');
      
      // Check if add account button inside accounts list exists
      const addAcc = page.locator('[data-action="acc-add"]').first();
      if (await addAcc.count() > 0 && await addAcc.isVisible()) {
        await addAcc.click();
        await captureHelper(page, 'RTE-004/modal-add-account-from-list.png');
        await page.keyboard.press('Escape');
      }
      // Back to settings
      const backBtn = page.locator('[data-action="spop"]').first();
      if (await backBtn.count() > 0) await backBtn.click();
    }

    // Subview 2: Categories, People & Goals
    const spushCat = page.locator('[data-action="spush"]').filter({ hasText: /دسته‌ها|Categories/i }).first();
    if (await spushCat.count() > 0) {
      await spushCat.click();
      await captureHelper(page, 'RTE-004/subview-categories.png');

      // Click Add Category button if present
      const addCat = page.locator('button').filter({ hasText: /\+.*دسته|\+.*Category|افزودن دسته/i }).first();
      if (await addCat.count() > 0 && await addCat.isVisible()) {
        await addCat.click();
        await captureHelper(page, 'RTE-004/modal-add-category.png');
        await page.keyboard.press('Escape');
      }
      const backBtn = page.locator('[data-action="spop"]').first();
      if (await backBtn.count() > 0) await backBtn.click();
    }

    // Subview 3: Recurring & Reminders
    const spushRec = page.locator('[data-action="spush"]').filter({ hasText: /تکراری|Recurring/i }).first();
    if (await spushRec.count() > 0) {
      await spushRec.click();
      await captureHelper(page, 'RTE-004/subview-recurring.png');
      const backBtn = page.locator('[data-action="spop"]').first();
      if (await backBtn.count() > 0) await backBtn.click();
    }

    // Subview 4: Security
    const spushSec = page.locator('[data-action="spush"]').filter({ hasText: /امنیت|Security/i }).first();
    if (await spushSec.count() > 0) {
      await spushSec.click();
      await captureHelper(page, 'RTE-004/subview-security.png');
      const backBtn = page.locator('[data-action="spop"]').first();
      if (await backBtn.count() > 0) await backBtn.click();
    }

    // Subview 5: Data & Backup
    const spushBak = page.locator('[data-action="spush"]').filter({ hasText: /داده|پشتیبان|Backup/i }).first();
    if (await spushBak.count() > 0) {
      await spushBak.click();
      await captureHelper(page, 'RTE-004/subview-backup.png');
      const backBtn = page.locator('[data-action="spop"]').first();
      if (await backBtn.count() > 0) await backBtn.click();
    }

    // Subview 6: About
    const spushAbout = page.locator('[data-action="spush"]').filter({ hasText: /درباره|About/i }).first();
    if (await spushAbout.count() > 0) {
      await spushAbout.click();
      await captureHelper(page, 'RTE-004/subview-about.png');
      const backBtn = page.locator('[data-action="spop"]').first();
      if (await backBtn.count() > 0) await backBtn.click();
    }

    await page.close();
  }

  // ==========================================
  // 5. RTE-006 (PIN Security Keypad Entry State)
  // ==========================================
  console.log('\n--- Capturing RTE-006 (PIN Keypad State) ---');
  {
    const page = await browser.newPage({ viewport: { width: 1440, height: 900 }, locale: 'fa-IR' });
    await page.goto(rawPath, { waitUntil: 'load' });
    // Trigger lock overlay if available, or capture lock sheet
    const lockEl = page.locator('#lock, .lock-view, [data-view="lock"]').first();
    if (await lockEl.count() > 0) {
      await page.evaluate(() => {
        const lk = document.getElementById('lock');
        if (lk) lk.style.display = 'flex';
      });
      await captureHelper(page, 'RTE-006/pin-entered-state.png');
    }
    await page.close();
  }

  await browser.close();
  console.log('\n🎉 All Exhaustive Reference Details Captured Successfully!');
})();

