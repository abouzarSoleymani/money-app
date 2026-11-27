import { BrowserManager } from '../browser/browser-manager';
import { EvidenceDatabase } from '../storage/database';
import * as fs from 'node:fs';
import * as path from 'node:path';

async function explorePagesAndForms() {
  console.log('--- STARTING SYSTEMATIC PAGE & FORM EXPLORATION ---');
  const db = new EvidenceDatabase();
  const bm = new BrowserManager(db);

  const targetUrl = 'https://rizkharj.com/app/?lang=fa';
  const page = await bm.init({ viewport: { width: 1440, height: 900 } });

  await page.goto(targetUrl, { waitUntil: 'networkidle', timeout: 45000 });
  await page.waitForTimeout(1000);

  const screenshotDir = path.join(__dirname, '../../artifacts/screenshots');
  const domDir = path.join(__dirname, '../../artifacts/dom');
  const pagesDir = path.join(__dirname, '../../docs/pages');

  if (!fs.existsSync(screenshotDir)) fs.mkdirSync(screenshotDir, { recursive: true });
  if (!fs.existsSync(domDir)) fs.mkdirSync(domDir, { recursive: true });
  if (!fs.existsSync(pagesDir)) fs.mkdirSync(pagesDir, { recursive: true });

  const tabs = [
    { name: 'dashboard', label: 'خانه', selector: 'button.tab:has-text("خانه")' },
    { name: 'transactions', label: 'تراکنش‌ها', selector: 'button.tab:has-text("تراکنش‌ها")' },
    { name: 'reports', label: 'گزارش', selector: 'button.tab:has-text("گزارش")' },
    { name: 'settings', label: 'تنظیمات', selector: 'button.tab:has-text("تنظیمات")' },
  ];

  for (const tab of tabs) {
    console.log(`\nNavigating to Tab: ${tab.label} (${tab.name})...`);
    try {
      const tabBtn = page.locator(tab.selector).first();
      await tabBtn.click();
      await page.waitForTimeout(1200);

      const pageShotDesktop = path.join(screenshotDir, `page_${tab.name}_desktop_1440x900.png`);
      await page.screenshot({ path: pageShotDesktop, fullPage: true });

      // Save page details
      const pageInfo = await page.evaluate((tabName) => {
        const title = document.title;
        const mainContent = document.querySelector('main, #app, body')?.innerHTML || '';
        const buttons = Array.from(document.querySelectorAll('button, a')).map(b => (b.textContent || '').trim()).filter(Boolean);
        const headings = Array.from(document.querySelectorAll('h1, h2, h3, h4, .title, .header')).map(h => (h.textContent || '').trim()).filter(Boolean);
        const cards = Array.from(document.querySelectorAll('.card, [class*="card"], [class*="item"], .row')).map(c => (c.textContent || '').trim().replace(/\s+/g, ' ')).filter(Boolean);
        return { title, buttons, headings, cards, innerHtmlSnippet: mainContent.substring(0, 10000) };
      }, tab.name);

      fs.writeFileSync(path.join(domDir, `${tab.name}_dom_snippet.html`), pageInfo.innerHtmlSnippet);

      // Register route in DB
      db.insertRoute({
        id: `route_${tab.name}`,
        project_id: 'rizkharj_web',
        url: `https://rizkharj.com/app/#${tab.name}`,
        path: `/${tab.name}`,
        title: tab.label,
        status: 'COMPLETED'
      });

      db.insertPage({
        id: `page_${tab.name}`,
        route_id: `route_${tab.name}`,
        title: `${tab.label} - ریزخرج`,
        layout_type: 'Single Page App View with Bottom TabBar',
        dom_summary: JSON.stringify({ headings: pageInfo.headings, buttons: pageInfo.buttons.slice(0, 20) }),
        status: 'COMPLETED'
      });

      db.insertScreenshot({
        id: `sc_${tab.name}_desktop`,
        page_id: `page_${tab.name}`,
        file_path: pageShotDesktop,
        viewport: '1440x900',
        caption: `View for tab: ${tab.label}`
      });

      // Write Page specification markdown
      const specMd = `# 📄 Page Specification: ${tab.label} (${tab.name})

- **Route:** \`/${tab.name}\`
- **View Title:** ${tab.label}
- **Layout Structure:** Header Navigation + Main Viewport Content + Sticky Bottom Navigation Bar
- **Observed Headings:**
${pageInfo.headings.map(h => `  - ${h}`).join('\n') || '  - None'}
- **Interactive Elements (${pageInfo.buttons.length}):**
${pageInfo.buttons.slice(0, 25).map(b => `  - \`${b}\``).join('\n')}
- **Observed Cards/Sections:**
${pageInfo.cards.slice(0, 15).map(c => `  - ${c}`).join('\n')}
- **Visual Evidence:** \`artifacts/screenshots/page_${tab.name}_desktop_1440x900.png\`
`;
      fs.writeFileSync(path.join(pagesDir, `${tab.name}.md`), specMd);
      console.log(`Saved page spec for ${tab.name}.md`);
    } catch (e) {
      console.error(`Error exploring tab ${tab.name}:`, e);
    }
  }

  // Explore FAB Form: New Transaction (تراکنش جدید)
  console.log('\n--- EXPLORING FAB: NEW TRANSACTION FORM ---');
  try {
    const fab = page.locator('button.fab, [aria-label*="تراکنش جدید"]').first();
    await fab.click();
    await page.waitForTimeout(1500);

    const fabShot = path.join(screenshotDir, 'form_new_transaction_modal.png');
    await page.screenshot({ path: fabShot });

    const formDetails = await page.evaluate(() => {
      // Find modal / drawer / form elements
      const inputs = Array.from(document.querySelectorAll('input, select, textarea')).map(inp => ({
        tag: inp.tagName.toLowerCase(),
        type: inp.getAttribute('type') || 'text',
        name: inp.getAttribute('name') || '',
        id: inp.id || '',
        placeholder: inp.getAttribute('placeholder') || '',
        value: (inp as HTMLInputElement).value || '',
        classes: inp.className
      }));

      const buttons = Array.from(document.querySelectorAll('dialog button, .modal button, .drawer button, .sheet button, [class*="modal"] button, [class*="sheet"] button, [class*="dialog"] button')).map(b => ({
        text: (b.textContent || '').trim(),
        classes: b.className,
        id: b.id
      }));

      const activeModal = document.querySelector('dialog[open], .modal, .drawer, .sheet, [class*="dialog"], [class*="sheet"]');
      const modalText = activeModal ? (activeModal.textContent || '').trim().replace(/\s+/g, ' ') : '';

      return { inputs, buttons, modalText };
    });

    console.log('Discovered Form Inputs:', formDetails.inputs);
    console.log('Discovered Form Buttons:', formDetails.buttons);

    // Register Form in DB
    const formId = 'form_new_transaction';
    db.insertForm({
      id: formId,
      page_id: 'page_dashboard',
      title: 'فرم ثبت تراکنش جدید (New Transaction)',
      business_purpose: 'ثبت درآمد، هزینه یا انتقال وجه بین حساب‌ها با پشتیبانی از تاریخ شمسی و دسته‌بندی',
      selector: '.sheet, .modal, dialog',
      submit_action: 'ثبت / ذخیره تراکنش',
      is_destructive: 0,
      validation_type: 'Client-side reactive validation',
      status: 'COMPLETED'
    });

    for (const inp of formDetails.inputs) {
      db.insertFormField({
        id: `field_${inp.id || inp.name || Math.random().toString(36).substring(2, 6)}`,
        form_id: formId,
        name: inp.name || inp.id || 'input_field',
        field_type: inp.type,
        placeholder: inp.placeholder,
        default_value: inp.value,
        is_required: 1
      });
    }

    // Write Form documentation
    const formsDir = path.join(__dirname, '../../docs/forms');
    const formSpecMd = `# 📝 Form Specification: New Transaction (فرم تراکنش جدید)

- **Form ID:** \`form_new_transaction\`
- **Target Purpose:** ثبت دریافت، پرداخت و انتقال وجه بین حساب‌های مالی
- **Observed Container:** Bottom Sheet / Modal Dialog
- **Discovered Fields:**
${formDetails.inputs.map(i => `  - **${i.name || i.id || 'Field'}** (Type: \`${i.type}\`, Placeholder: "${i.placeholder}", Default: "${i.value}")`).join('\n')}
- **Observed Action Buttons:**
${formDetails.buttons.map(b => `  - \`${b.text}\` (Class: \`${b.classes}\`)`).join('\n')}
- **Modal Text Content:**
${formDetails.modalText.substring(0, 500)}...
- **Evidence Reference:** \`artifacts/screenshots/form_new_transaction_modal.png\`
`;
    fs.writeFileSync(path.join(formsDir, 'form-new-transaction.md'), formSpecMd);

  } catch (e) {
    console.error('Error exploring FAB form:', e);
  }

  await bm.close();
  db.close();
  console.log('\n--- COMPLETED EXPLORATION OF PAGES & FORMS ---');
}

explorePagesAndForms().catch(err => {
  console.error('Exploration error:', err);
  process.exit(1);
});

