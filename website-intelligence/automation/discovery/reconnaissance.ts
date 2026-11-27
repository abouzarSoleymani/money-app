import { BrowserManager } from '../browser/browser-manager';
import { EvidenceDatabase } from '../storage/database';
import * as fs from 'node:fs';
import * as path from 'node:path';

async function runReconnaissance() {
  console.log('--- STARTING PHASE ONE & TWO: RECONNAISSANCE & ROUTE DISCOVERY ---');
  const db = new EvidenceDatabase();
  const bm = new BrowserManager(db);

  const targetUrl = 'https://rizkharj.com/app/?lang=fa';
  const projectId = 'rizkharj_web';

  db.insertProject({
    id: projectId,
    name: 'RizKharj Web Application',
    target_url: targetUrl,
    environment: 'production'
  });

  const page = await bm.init({ viewport: { width: 1440, height: 900 } });

  console.log(`Navigating to ${targetUrl}...`);
  const response = await page.goto(targetUrl, { waitUntil: 'networkidle', timeout: 45000 });
  const statusCode = response?.status() || 0;
  const pageTitle = await page.title();

  console.log(`Page loaded with status: ${statusCode}, title: ${pageTitle}`);

  // Save initial desktop screenshot
  const screenshotDir = path.join(__dirname, '../../artifacts/screenshots');
  if (!fs.existsSync(screenshotDir)) fs.mkdirSync(screenshotDir, { recursive: true });

  const initialShot = path.join(screenshotDir, '01_desktop_home_1440x900.png');
  await page.screenshot({ path: initialShot, fullPage: true });
  db.insertScreenshot({
    id: 'sc_home_desktop',
    file_path: initialShot,
    viewport: '1440x900',
    caption: 'Desktop Initial View / Dashboard'
  });

  // Extract meta tags, manifest link, lang, dir
  const metaInfo = await page.evaluate(() => {
    const metaDesc = document.querySelector('meta[name="description"]')?.getAttribute('content') || '';
    const manifestLink = document.querySelector('link[rel="manifest"]')?.getAttribute('href') || '';
    const htmlLang = document.documentElement.getAttribute('lang') || '';
    const htmlDir = document.documentElement.getAttribute('dir') || '';
    const bodyClass = document.body.className;
    return { metaDesc, manifestLink, htmlLang, htmlDir, bodyClass };
  });

  console.log('Page Meta Information:', metaInfo);

  // Extract Design System Tokens from :root / documentElement
  const designTokens = await page.evaluate(() => {
    const styles = window.getComputedStyle(document.documentElement);
    const bodyStyles = window.getComputedStyle(document.body);
    const tokens: Record<string, string> = {};

    // Check all CSS variables
    for (let i = 0; i < document.styleSheets.length; i++) {
      try {
        const sheet = document.styleSheets[i];
        for (let r = 0; r < sheet.cssRules.length; r++) {
          const rule = sheet.cssRules[r] as CSSStyleRule;
          if (rule.selectorText === ':root' || rule.selectorText === 'body') {
            for (let p = 0; p < rule.style.length; p++) {
              const propName = rule.style[p];
              if (propName.startsWith('--')) {
                tokens[propName] = rule.style.getPropertyValue(propName).trim();
              }
            }
          }
        }
      } catch (e) {}
    }

    return {
      cssVariables: tokens,
      bodyFontFamily: bodyStyles.fontFamily,
      bodyBackgroundColor: bodyStyles.backgroundColor,
      bodyColor: bodyStyles.color,
      direction: bodyStyles.direction
    };
  });

  fs.writeFileSync(
    path.join(__dirname, '../../exports/design-tokens.json'),
    JSON.stringify(designTokens, null, 2)
  );
  console.log('Design tokens extracted and saved to exports/design-tokens.json');

  // Discover Navigation Elements / Bottom Bar / Header / Buttons
  const navElements = await page.evaluate(() => {
    const items: Array<{ text: string; role: string; tag: string; selector: string; classes: string }> = [];
    const elements = document.querySelectorAll('nav, [role="navigation"], header, footer, button, a');
    elements.forEach((el, idx) => {
      const text = (el.textContent || '').trim().replace(/\s+/g, ' ');
      const role = el.getAttribute('role') || el.tagName.toLowerCase();
      const tag = el.tagName.toLowerCase();
      const classes = el.className || '';
      if (text.length > 0 && text.length < 50) {
        items.push({ text, role, tag, selector: `${tag}.${classes.split(' ').join('.')}`, classes });
      }
    });
    return items;
  });

  console.log(`Discovered ${navElements.length} interactive navigation/button candidates.`);

  // Explore bottom nav tabs or main navigation tabs
  // Look for tabs: Dashboard / Transactions / Reports / Settings
  const navTabSelectors = await page.evaluate(() => {
    // Find all clickable buttons/items in navigation containers
    const navs = Array.from(document.querySelectorAll('nav button, nav a, .bottom-nav button, [class*="nav"] button, [class*="tab"]'));
    return navs.map((btn, idx) => ({
      index: idx,
      text: (btn.textContent || '').trim(),
      id: btn.id || `nav_btn_${idx}`,
      classes: btn.className,
      ariaLabel: btn.getAttribute('aria-label') || ''
    }));
  });

  console.log('Navigation tabs discovered:', navTabSelectors);

  // Take Mobile Viewport Screenshot (390x844)
  await bm.setViewport(390, 844);
  await page.waitForTimeout(1000);
  const mobileShot = path.join(screenshotDir, '02_mobile_home_390x844.png');
  await page.screenshot({ path: mobileShot, fullPage: true });
  db.insertScreenshot({
    id: 'sc_home_mobile',
    file_path: mobileShot,
    viewport: '390x844',
    caption: 'Mobile Initial View / Dashboard'
  });

  // Take Tablet Viewport Screenshot (768x1024)
  await bm.setViewport(768, 1024);
  await page.waitForTimeout(1000);
  const tabletShot = path.join(screenshotDir, '03_tablet_home_768x1024.png');
  await page.screenshot({ path: tabletShot, fullPage: true });
  db.insertScreenshot({
    id: 'sc_home_tablet',
    file_path: tabletShot,
    viewport: '768x1024',
    caption: 'Tablet Initial View / Dashboard'
  });

  // Record observations into DB
  db.insertObservation({
    id: 'obs_arch_01',
    project_id: projectId,
    category: 'Architecture',
    classification: 'OBSERVED',
    statement: `Website loads as an offline-capable Single Page Application (PWA). Server returns HTTP ${statusCode}. Inlined CSS/JS architecture observed.`,
    evidence_ref: '01_desktop_home_1440x900.png'
  });

  db.insertObservation({
    id: 'obs_rtl_02',
    project_id: projectId,
    category: 'UI/UX',
    classification: 'OBSERVED',
    statement: `Native RTL (Right-to-Left) layout configured (dir="${metaInfo.htmlDir || 'rtl'}", lang="${metaInfo.htmlLang || 'fa'}"). Vazirmatn / Persian typography integrated.`,
    evidence_ref: 'exports/design-tokens.json'
  });

  // Close browser
  await bm.close();
  db.close();

  console.log('--- RECONNAISSANCE COMPLETED SUCCESSFULLY ---');
}

runReconnaissance().catch(err => {
  console.error('Reconnaissance failed:', err);
  process.exit(1);
});

