import { BrowserManager } from '../browser/browser-manager';
import { EvidenceDatabase } from '../storage/database';
import * as fs from 'node:fs';
import * as path from 'node:path';

async function runFullSystematicExploration() {
  console.log('=== STARTING FULL AUTONOMOUS WEBSITE REVERSE ENGINEERING ===');
  const db = new EvidenceDatabase();
  const bm = new BrowserManager(db);

  const targetUrl = 'https://rizkharj.com/app/?lang=fa';
  const projectId = 'rizkharj_web';

  const screenshotDir = path.join(__dirname, '../../artifacts/screenshots');
  const domDir = path.join(__dirname, '../../artifacts/dom');
  const pagesDir = path.join(__dirname, '../../docs/pages');
  const formsDir = path.join(__dirname, '../../docs/forms/form-specifications');
  const componentsDir = path.join(__dirname, '../../docs/components');

  [screenshotDir, domDir, pagesDir, formsDir, componentsDir].forEach(d => {
    if (!fs.existsSync(d)) fs.mkdirSync(d, { recursive: true });
  });

  // 1. Initial Desktop Viewport
  const page = await bm.init({ viewport: { width: 1440, height: 900 } });
  console.log(`Navigating to ${targetUrl}...`);
  await page.goto(targetUrl, { waitUntil: 'networkidle', timeout: 45000 });
  await page.waitForTimeout(1000);

  // Handle onboarding banner
  try {
    const obStart = page.locator('button[data-action="ob-start"]').first();
    if (await obStart.isVisible()) {
      console.log('Detected onboarding banner, clicking start...');
      await obStart.click();
      await page.waitForTimeout(800);
    }
  } catch {}

  // Handle and document Tour Dialog
  try {
    const tour = page.locator('#tour, [data-action="tour-skip"]').first();
    if (await tour.isVisible()) {
      console.log('Detected 8-step Interactive Tour Dialog, capturing evidence...');
      const tourShot = path.join(screenshotDir, 'component_onboarding_tour_dialog.png');
      await page.screenshot({ path: tourShot });

      const tourText = await page.locator('#tour').textContent();
      const tourDoc = `# 🧭 مؤلفه تور راهنمای تعاملی (8-Step Onboarding Tour)

- **شناسه مؤلفه:** \`#tour\`
- **نقش معنایی:** \`role="dialog"\`, \`aria-modal="true"\`
- **محتوای گام اول:**
> ${tourText?.trim().replace(/\s+/g, ' ')}
- **دکمه‌های اقدام:**
  - \`بعدی\` (\`data-action="tour-next"\`)
  - \`رد کردن\` (\`data-action="tour-skip"\`)
- **شاهد تصویری:** \`artifacts/screenshots/component_onboarding_tour_dialog.png\`
`;
      fs.writeFileSync(path.join(componentsDir, 'onboarding-tour.md'), tourDoc);

      console.log('Skipping tour to enable full page exploration...');
      await page.locator('button[data-action="tour-skip"]').click();
      await page.waitForTimeout(800);
    }
  } catch (e) {
    console.log('Tour handling note:', e);
  }

  const tabs = [
    { id: 'home', label: 'پیشخوان (خانه)', path: '/home' },
    { id: 'tx', label: 'تراکنش‌ها', path: '/tx' },
    { id: 'reports', label: 'گزارش‌ها', path: '/reports' },
    { id: 'settings', label: 'تنظیمات', path: '/settings' }
  ];

  // ==========================================
  // PHASE: TAB & PAGE EXPLORATION
  // ==========================================
  for (const tab of tabs) {
    console.log(`\n--- Exploring Tab: ${tab.label} (${tab.id}) ---`);
    const tabSelector = `button.sn[data-tab="${tab.id}"], button[data-tab="${tab.id}"]`;
    await page.locator(tabSelector).first().click();
    await page.waitForTimeout(1200);

    // Desktop screenshot
    const shotDesktop = path.join(screenshotDir, `page_${tab.id}_desktop.png`);
    await page.screenshot({ path: shotDesktop, fullPage: true });

    db.insertScreenshot({
      id: `sc_${tab.id}_desktop`,
      file_path: shotDesktop,
      viewport: '1440x900',
      caption: `صفحه ${tab.label} - دسکتاپ`
    });

    // Mobile screenshot
    await bm.setViewport(390, 844);
    await page.waitForTimeout(800);
    const shotMobile = path.join(screenshotDir, `page_${tab.id}_mobile.png`);
    await page.screenshot({ path: shotMobile, fullPage: true });

    db.insertScreenshot({
      id: `sc_${tab.id}_mobile`,
      file_path: shotMobile,
      viewport: '390x844',
      caption: `صفحه ${tab.label} - موبایل`
    });

    // Reset back to Desktop for analysis
    await bm.setViewport(1440, 900);
    await page.waitForTimeout(500);

    // Extract DOM & interactive elements
    const pageData = await page.evaluate((tabId) => {
      const headings = Array.from(document.querySelectorAll('h1, h2, h3, h4, .title, .subhead')).map(h => (h.textContent || '').trim()).filter(Boolean);
      const buttons = Array.from(document.querySelectorAll('button, a')).filter(b => {
        const style = window.getComputedStyle(b);
        return style.display !== 'none' && style.visibility !== 'hidden';
      }).map(b => ({
        text: (b.textContent || '').trim().replace(/\s+/g, ' '),
        action: b.getAttribute('data-action') || '',
        classes: b.className
      })).filter(b => b.text.length > 0);

      const cards = Array.from(document.querySelectorAll('.card, [class*="card"], .setbudget, .acc-card, .hstat')).map(c => (c.textContent || '').trim().replace(/\s+/g, ' ')).filter(Boolean);

      return { headings, buttons, cards };
    }, tab.id);

    // Register Page & Route
    db.insertRoute({
      id: `route_${tab.id}`,
      project_id: projectId,
      url: `${targetUrl}#${tab.id}`,
      path: tab.path,
      title: tab.label,
      status: 'COMPLETED'
    });

    db.insertPage({
      id: `page_${tab.id}`,
      route_id: `route_${tab.id}`,
      title: `${tab.label} - ریزخرج`,
      layout_type: 'Responsive View (Mobile Tabbar / Desktop Sidebar)',
      dom_summary: JSON.stringify({ headings: pageData.headings, cardsCount: pageData.cards.length }),
      status: 'COMPLETED'
    });

    // Save Page Markdown
    const pageDoc = `# صفحه: ${tab.label}

- **شناسه روت:** \`${tab.path}\`
- **نوع چیدمان:** Responsive View (سایدبار ناوبری در دسکتاپ، تب‌بار در موبایل)
- **عناوین مشاهده‌شده:**
${pageData.headings.map(h => `  - ${h}`).join('\n') || '  - بدون عنوان صریح'}
- **کارت‌ها و بخش‌های اصلی:**
${pageData.cards.slice(0, 15).map(c => `  - ${c}`).join('\n') || '  - خالی'}
- **دکمه‌ها و عناصر تعاملی فعال (${pageData.buttons.length}):**
${pageData.buttons.slice(0, 25).map(b => `  - \`${b.text}\` (data-action: \`${b.action}\`)`).join('\n')}
- **شواهد تصویری:**
  - دسکتاپ: \`artifacts/screenshots/page_${tab.id}_desktop.png\`
  - موبایل: \`artifacts/screenshots/page_${tab.id}_mobile.png\`
`;
    fs.writeFileSync(path.join(pagesDir, `${tab.id}.md`), pageDoc);
    console.log(`Saved page spec: docs/pages/${tab.id}.md`);
  }

  // ==========================================
  // PHASE: MODAL & FORM EXPLORATION
  // ==========================================
  // Return to home tab
  await page.locator('button.sn[data-tab="home"]').first().click();
  await page.waitForTimeout(800);

  const modalTriggers = [
    { action: 'new-tx', name: 'new_transaction', title: 'تراکنش جدید (New Transaction)' },
    { action: 'acc-add', name: 'add_account', title: 'افزودن حساب (Add Account)' },
    { action: 'person-add', name: 'add_person', title: 'افزودن شخص / قرض و طلب (Add Person)' },
    { action: 'as-add', name: 'add_asset', title: 'افزودن دارایی (Add Asset)' },
    { action: 'goal-add', name: 'add_goal', title: 'افزودن هدف مالی (Add Financial Goal)' },
    { action: 'open-settings-budget', name: 'set_budget', title: 'تعیین بودجه ماهانه (Monthly Budget)' }
  ];

  for (const trigger of modalTriggers) {
    console.log(`\n--- Exploring Modal/Form: ${trigger.title} ---`);
    try {
      const triggerBtn = page.locator(`button[data-action="${trigger.action}"], [data-action="${trigger.action}"]`).first();
      if (await triggerBtn.isVisible()) {
        await triggerBtn.click();
        await page.waitForTimeout(1000);

        // Screenshot of the open modal
        const modalShot = path.join(screenshotDir, `modal_${trigger.name}.png`);
        await page.screenshot({ path: modalShot });

        // Extract form details
        const formAnalysis = await page.evaluate((formName) => {
          const inputs = Array.from(document.querySelectorAll('dialog[open] input, .modal input, .sheet input, .drawer input, input:not([type="hidden"])')).filter(inp => {
            const style = window.getComputedStyle(inp);
            return style.display !== 'none' && style.visibility !== 'hidden';
          }).map(inp => ({
            tag: inp.tagName.toLowerCase(),
            type: inp.getAttribute('type') || 'text',
            name: inp.getAttribute('name') || inp.id || '',
            placeholder: inp.getAttribute('placeholder') || '',
            value: (inp as HTMLInputElement).value || '',
            className: inp.className
          }));

          const selects = Array.from(document.querySelectorAll('dialog[open] select, .modal select, .sheet select, select')).map(s => ({
            name: s.getAttribute('name') || s.id || '',
            options: Array.from(s.querySelectorAll('option')).map(o => o.textContent?.trim() || '')
          }));

          const actionButtons = Array.from(document.querySelectorAll('dialog[open] button, .modal button, .sheet button, .drawer button, [class*="modal"] button, [class*="sheet"] button, .sheet-head button')).map(b => ({
            text: (b.textContent || '').trim().replace(/\s+/g, ' '),
            action: b.getAttribute('data-action') || '',
            classes: b.className
          })).filter(b => b.text.length > 0);

          return { inputs, selects, actionButtons };
        }, trigger.name);

        db.insertForm({
          id: `form_${trigger.name}`,
          page_id: 'page_home',
          title: trigger.title,
          business_purpose: `فرم و پنجره تعاملی جهت عملیات: ${trigger.title}`,
          selector: `[data-action="${trigger.action}"] dialog, .sheet, .modal`,
          submit_action: 'ثبت و تایید',
          is_destructive: 0,
          validation_type: 'Client-side reactive validation',
          status: 'COMPLETED'
        });

        // Form Markdown
        const formDoc = `# 📋 مشخصات فرم: ${trigger.title}

- **شناسه فرم:** \`form_${trigger.name}\`
- **اکشن بازکننده:** \`data-action="${trigger.action}"\`
- **هدف عملیاتی:** ${trigger.title}
- **فیلدهای ورودی کشف‌شده (${formAnalysis.inputs.length}):**
${formAnalysis.inputs.map(i => `  - **${i.name || 'ورودی'}** (نوع: \`${i.type}\`، نگهدارنده: "${i.placeholder}"، مقدار پیش‌فرض: "${i.value}")`).join('\n') || '  - فیلد متنی صریح در این سطح ندارد'}
- **انتخابگرها (Select/Dropdown):**
${formAnalysis.selects.map(s => `  - **${s.name}**: [${s.options.join(', ')}]`).join('\n') || '  - ندارد'}
- **دکمه‌های اقدام و سوئیچ‌ها (${formAnalysis.actionButtons.length}):**
${formAnalysis.actionButtons.map(b => `  - \`${b.text}\` (اکشن: \`${b.action}\`)`).join('\n') || '  - دکمه صریح ندارد'}
- **شاهد تصویری:** \`artifacts/screenshots/modal_${trigger.name}.png\`
`;
        fs.writeFileSync(path.join(formsDir, `${trigger.name}.md`), formDoc);
        console.log(`Saved form spec: docs/forms/form-specifications/${trigger.name}.md`);

        // Close modal safely
        await page.keyboard.press('Escape');
        await page.waitForTimeout(400);

        // Click close button if visible
        try {
          const closeBtn = page.locator('button[data-action="sheet-close"], button.close, [data-action="close"], button:has-text("انصراف")').first();
          if (await closeBtn.isVisible()) {
            await closeBtn.click();
            await page.waitForTimeout(400);
          }
        } catch {}
      } else {
        console.log(`Trigger button for ${trigger.name} not visible on home tab.`);
      }
    } catch (e) {
      console.error(`Error exploring modal ${trigger.name}:`, e);
      try { await page.keyboard.press('Escape'); } catch {}
    }
  }

  // Close browser
  await bm.close();
  db.close();
  console.log('=== FULL SYSTEMATIC EXPLORATION FINISHED SUCCESSFULLY ===');
}

runFullSystematicExploration().catch(err => {
  console.error('Full exploration failed:', err);
  process.exit(1);
});
