import { BrowserManager } from '../browser/browser-manager';
import { EvidenceDatabase } from '../storage/database';

async function checkDesktopNav() {
  const db = new EvidenceDatabase();
  const bm = new BrowserManager(db);
  const page = await bm.init({ viewport: { width: 1440, height: 900 } });
  await page.goto('https://rizkharj.com/app/?lang=fa', { waitUntil: 'networkidle' });

  const navElements = await page.evaluate(() => {
    // Check all visible buttons, links, or sidebar items
    const all = Array.from(document.querySelectorAll('*')).filter(el => {
      const style = window.getComputedStyle(el);
      if (style.display === 'none' || style.visibility === 'hidden' || style.opacity === '0') return false;
      const rect = el.getBoundingClientRect();
      if (rect.width === 0 || rect.height === 0) return false;
      return true;
    });

    const visibleClickables = Array.from(document.querySelectorAll('a, button, [data-action], [data-tab]')).filter(el => {
      const style = window.getComputedStyle(el);
      return style.display !== 'none' && style.visibility !== 'hidden';
    }).map(el => ({
      tag: el.tagName.toLowerCase(),
      text: (el.textContent || '').trim().replace(/\s+/g, ' '),
      dataTab: el.getAttribute('data-tab'),
      dataAction: el.getAttribute('data-action'),
      classes: el.className,
      ariaLabel: el.getAttribute('aria-label')
    }));

    return { visibleClickables };
  });

  console.log('Desktop Visible Clickable Items:', JSON.stringify(navElements, null, 2));

  await bm.close();
  db.close();
}

checkDesktopNav();

