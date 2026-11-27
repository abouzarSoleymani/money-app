import { BrowserManager } from '../browser/browser-manager';
import { EvidenceDatabase } from '../storage/database';

async function inspectLayout() {
  const db = new EvidenceDatabase();
  const bm = new BrowserManager(db);
  const page = await bm.init({ viewport: { width: 1440, height: 900 } });
  await page.goto('https://rizkharj.com/app/?lang=fa', { waitUntil: 'networkidle' });

  const desktopInfo = await page.evaluate(() => {
    const tabbar = document.querySelector('.tabbar') as HTMLElement;
    const nav = document.querySelector('nav') as HTMLElement;
    const body = document.body;
    return {
      tabbarDisplay: tabbar ? window.getComputedStyle(tabbar).display : 'null',
      tabbarVisibility: tabbar ? window.getComputedStyle(tabbar).visibility : 'null',
      tabbarRect: tabbar ? tabbar.getBoundingClientRect() : null,
      topNavButtons: Array.from(document.querySelectorAll('header button, .top button, .nav-btn, .sidebar button')).map(b => b.textContent?.trim())
    };
  });

  console.log('Desktop Layout Info:', desktopInfo);

  // Now check 420px mobile viewport
  await bm.setViewport(420, 890);
  await page.waitForTimeout(1000);

  const mobileInfo = await page.evaluate(() => {
    const tabbar = document.querySelector('.tabbar') as HTMLElement;
    return {
      tabbarDisplay: tabbar ? window.getComputedStyle(tabbar).display : 'null',
      tabbarRect: tabbar ? tabbar.getBoundingClientRect() : null,
      tabs: Array.from(document.querySelectorAll('.tabbar .tab, .tabbar button')).map(b => ({
        text: b.textContent?.trim(),
        action: b.getAttribute('data-action') || b.getAttribute('data-tab'),
        rect: b.getBoundingClientRect()
      }))
    };
  });

  console.log('Mobile Layout Info:', mobileInfo);

  await bm.close();
  db.close();
}

inspectLayout();

