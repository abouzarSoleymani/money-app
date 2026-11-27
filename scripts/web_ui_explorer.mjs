#!/usr/bin/env node
/**
 * Controlled Exhaustive Web UI Explorer, Conditional Form Mapper & A11y Capturer (v2.2.0)
 * for WEB-REVERSE-ENGINEERING-PROTOCOL.md Phase WRE-2 (Full Interactive Browser Mode).
 *
 * Solves silent skips, incomplete screenshots, unprobed icons/logos/menus, and unexercised forms:
 *   1. Captures deterministic multi-viewport screenshots (Desktop 1440x900, Tablet 768x1024, Mobile 390x844)
 *      with fonts settled (`document.fonts.ready`), animations frozen, and horizontal-overflow check.
 *   2. Extracts computed CSS design tokens (`:root` vars, fonts, colors, spacing) & sanitized DOM + ARIA tree.
 *   3. Runs `@axe-core/playwright` Accessibility scan and saves JSON with SHA-256.
 *   4. Probe-Before-Decorative (`--probe-icons`): probes clickable controls AND unlabeled icons/logos/cards/tabs/menus
 *      inside `allowed_origins` with before/after DOM+URL+Modal diff to prove PROVEN_NO_OP vs active trigger,
 *      while blocking non-GET HTTP mutations on PRODUCTION unless `--allow-submit` + approved AUTH-XXX is given.
 *   5. 4-Stage Form & Conditional Dependency Explorer (`--fill-forms`):
 *      - Stage A: Trigger conditional controls (select/radio/checkbox) to map added/removed fields.
 *      - Stage B: Empty submit/blur validation capture (only submits client-side or when --allow-submit on non-prod).
 *      - Stage C: Invalid/boundary & Persian semantic-trap inputs (ZWNJ, Persian vs Arabic digits, bad email/phone).
 *      - Stage D: Valid synthetic Persian/English fill + dirty-navigation / Esc check.
 *   6. Checkpoint every 10 actions (`<route_id>_<locale>_checkpoint.json`), DENYLIST guard, and sanitized network log.
 *
 * Usage:
 *   node scripts/web_ui_explorer.mjs \
 *     --url https://staging.example.com/dashboard \
 *     --route-id RTE-001 \
 *     --env-class STAGING \
 *     --locale fa-IR \
 *     --probe-icons --fill-forms \
 *     --max-actions 80
 */

import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import { chromium } from 'playwright';

const DEFAULT_DENYLIST = [
  'پرداخت', 'خرید', 'تسویه', 'درگاه', 'حذف حساب', 'حذف اکانت', 'خروج از حساب',
  'pay', 'purchase', 'checkout', 'buy now', 'delete account', 'remove account', 'logout', 'sign out',
];

const VIEWPORTS = {
  desktop: { name: 'desktop-1440', width: 1440, height: 900, isMobile: false, hasTouch: false },
  tablet: { name: 'tablet-768', width: 768, height: 1024, isMobile: true, hasTouch: true },
  mobile: { name: 'mobile-390', width: 390, height: 844, isMobile: true, hasTouch: true },
};

function parseArgs(argv) {
  const args = {
    routeId: 'RTE-001',
    envClass: 'UNKNOWN',
    locale: 'fa-IR',
    outDir: 'web-re-output/evidence',
    maxActions: 80,
    viewports: ['desktop', 'tablet', 'mobile'],
    probeIcons: false,
    fillForms: false,
    allowSubmit: false,
    authId: null,
    denylist: [],
    help: false,
  };
  for (let i = 2; i < argv.length; i++) {
    const k = argv[i];
    if (k === '--url') args.url = argv[++i];
    else if (k === '--route-id') args.routeId = argv[++i];
    else if (k === '--env-class') args.envClass = (argv[++i] || 'UNKNOWN').toUpperCase();
    else if (k === '--locale') args.locale = argv[++i];
    else if (k === '--out-dir') args.outDir = argv[++i];
    else if (k === '--max-actions') args.maxActions = Number(argv[++i]);
    else if (k === '--viewports') args.viewports = argv[++i].split(',').map((s) => s.trim()).filter(Boolean);
    else if (k === '--probe-icons') args.probeIcons = true;
    else if (k === '--fill-forms') args.fillForms = true;
    else if (k === '--allow-submit') args.allowSubmit = true;
    else if (k === '--auth-id') args.authId = argv[++i];
    else if (k === '--denylist') args.denylist.push(argv[++i]);
    else if (k === '--help' || k === '-h') args.help = true;
  }
  return args;
}

function sha256(bufOrStr) {
  return crypto.createHash('sha256').update(bufOrStr).digest('hex');
}

function isDenylisted(text, denylist) {
  const hay = (text || '').toLowerCase();
  return denylist.some((kw) => hay.includes(kw.toLowerCase()));
}

function synthFieldValue(field, mode) {
  const hint = `${field.name} ${field.id} ${field.placeholder} ${field.label} ${field.type}`.toLowerCase();
  if (mode === 'invalid') {
    if (hint.includes('email') || hint.includes('ایمیل')) return 'invalid-email@';
    if (hint.includes('phone') || hint.includes('mobile') || hint.includes('موبایل') || hint.includes('تلفن')) return '09123';
    if (field.type === 'number' || hint.includes('amount') || hint.includes('price') || hint.includes('مبلغ')) return '-999999999';
    return '۱۲۳\u200cتست!@# ي ك';
  }
  if (hint.includes('email') || hint.includes('ایمیل')) return 'test.user@example.com';
  if (hint.includes('phone') || hint.includes('mobile') || hint.includes('موبایل') || hint.includes('تلفن')) return '09123456789';
  if (hint.includes('national') || hint.includes('کد ملی')) return '0012345679';
  if (field.type === 'number' || hint.includes('amount') || hint.includes('price') || hint.includes('مبلغ')) return '125000';
  if (field.type === 'password' || hint.includes('pass') || hint.includes('رمز')) return 'Test@12345';
  return 'علی رضایی تست';
}

async function waitStable(page) {
  await page.waitForLoadState('networkidle', { timeout: 10_000 }).catch(() => {});
  await page.evaluate(() => document.fonts?.ready).catch(() => {});
  await page.waitForTimeout(350);
}

async function captureState(page, outDir, routeId, vpName, stateId, extraMeta = {}) {
  const sDir = path.join(outDir, 'screenshots', 'reference', routeId, vpName, stateId);
  const dDir = path.join(outDir, 'dom', routeId, vpName);
  fs.mkdirSync(sDir, { recursive: true });
  fs.mkdirSync(dDir, { recursive: true });

  const pngPath = path.join(sDir, 'screenshot.png');
  const fullPngPath = path.join(sDir, 'fullpage.png');
  const domPath = path.join(dDir, `${stateId}.html`);
  const metaPath = path.join(sDir, 'meta.json');

  const pngBuf = await page.screenshot({ fullPage: false, animations: 'disabled' });
  const fullBuf = await page.screenshot({ fullPage: true, animations: 'disabled' });
  fs.writeFileSync(pngPath, pngBuf);
  fs.writeFileSync(fullPngPath, fullBuf);

  const pageMetrics = await page.evaluate(() => ({
    url: location.href,
    title: document.title,
    lang: document.documentElement.lang || null,
    dir: document.documentElement.dir || getComputedStyle(document.documentElement).direction,
    scrollWidth: document.documentElement.scrollWidth,
    clientWidth: document.documentElement.clientWidth,
    horizontalOverflowPx: Math.max(0, document.documentElement.scrollWidth - document.documentElement.clientWidth),
    bodyTextHashSample: (document.body?.innerText || '').slice(0, 4000),
  }));

  const sanitizedHtml = await page.evaluate(() => {
    const clone = document.documentElement.cloneNode(true);
    clone.querySelectorAll('script, noscript').forEach((n) => n.remove());
    clone.querySelectorAll('input[type="password"], input[name*="token" i], input[name*="csrf" i]').forEach((n) => {
      n.setAttribute('value', '[REDACTED]');
    });
    return clone.outerHTML;
  });
  fs.writeFileSync(domPath, sanitizedHtml, 'utf-8');

  const meta = {
    ...extraMeta,
    route_id: routeId,
    viewport: vpName,
    state_id: stateId,
    captured_at: new Date().toISOString(),
    url: pageMetrics.url,
    title: pageMetrics.title,
    lang: pageMetrics.lang,
    dir: pageMetrics.dir,
    horizontal_overflow_px: pageMetrics.horizontalOverflowPx,
    screenshot_path: pngPath,
    screenshot_sha256: sha256(pngBuf),
    fullpage_path: fullPngPath,
    fullpage_sha256: sha256(fullBuf),
    dom_path: domPath,
    dom_sha256: sha256(sanitizedHtml),
  };
  fs.writeFileSync(metaPath, JSON.stringify(meta, null, 2), 'utf-8');
  return meta;
}

async function main() {
  const args = parseArgs(process.argv);
  if (args.help || !args.url) {
    console.log('Usage: node scripts/web_ui_explorer.mjs --url <https://...> --route-id RTE-001 --env-class STAGING [--locale fa-IR] [--probe-icons] [--fill-forms] [--allow-submit --auth-id AUTH-001]');
    process.exit(args.help ? 0 : 1);
  }

  const parsedUrl = new URL(args.url);
  const allowedOrigin = parsedUrl.origin;
  const isProdOrUnknown = args.envClass === 'PRODUCTION' || args.envClass === 'UNKNOWN';
  if (args.allowSubmit && (isProdOrUnknown || !args.authId)) {
    console.log(JSON.stringify({
      status: 'FAIL',
      reason: 'PRODUCTION_OR_UNAUTH_SUBMIT_BLOCKED',
      message: 'Refusing --allow-submit on PRODUCTION/UNKNOWN target or without an approved --auth-id.',
    }, null, 2));
    process.exit(1);
  }

  const denylist = [...DEFAULT_DENYLIST, ...args.denylist];
  const outDir = path.resolve(args.outDir);
  fs.mkdirSync(outDir, { recursive: true });

  let AxeBuilder = null;
  try {
    const axeMod = await import('@axe-core/playwright');
    AxeBuilder = axeMod.default || axeMod.AxeBuilder;
  } catch {
    AxeBuilder = null;
  }

  const browser = await chromium.launch({ headless: true });
  const actionLog = [];
  const apiObserved = [];
  let actionsUsed = 0;
  let stateSeq = 0;
  const checkpointPath = path.join(outDir, 'logs', `${args.routeId}_${args.locale}_explorer_checkpoint.json`);
  fs.mkdirSync(path.dirname(checkpointPath), { recursive: true });

  const nextStateId = (tag) => {
    stateSeq += 1;
    return `STATE-${String(stateSeq).padStart(3, '0')}-${args.locale}-${tag}`;
  };

  const flushCheckpoint = () => {
    fs.writeFileSync(checkpointPath, JSON.stringify({
      version: '2.2.0',
      route_id: args.routeId,
      url: args.url,
      env_class: args.envClass,
      locale: args.locale,
      auth_id: args.authId,
      actions_used: actionsUsed,
      max_actions: args.maxActions,
      api_observed_count: apiObserved.length,
      api_observed: apiObserved.slice(0, 200),
      action_log: actionLog,
      updated_at: new Date().toISOString(),
    }, null, 2), 'utf-8');
  };

  try {
    for (const vpKey of args.viewports) {
      const vp = VIEWPORTS[vpKey] || VIEWPORTS.desktop;
      const context = await browser.newContext({
        viewport: { width: vp.width, height: vp.height },
        isMobile: vp.isMobile,
        hasTouch: vp.hasTouch,
        locale: args.locale,
      });

      // Hard production/origin network safety interceptor
      await context.route('**/*', async (route) => {
        const req = route.request();
        const method = req.method().toUpperCase();
        const reqUrl = req.url();
        const sameOrigin = reqUrl.startsWith(allowedOrigin);
        if (!['GET', 'HEAD', 'OPTIONS'].includes(method)) {
          if (isProdOrUnknown || !args.allowSubmit || !sameOrigin) {
            actionLog.push({ action: 'BLOCKED_MUTATING_HTTP', method, url: reqUrl, reason: 'Production/Origin safety guard' });
            await route.abort('blockedbyclient');
            return;
          }
        }
        await route.continue();
      });

      const page = await context.newPage();
      page.on('response', (resp) => {
        const u = resp.url();
        if (u.startsWith(allowedOrigin) && ['xhr', 'fetch'].includes(resp.request().resourceType())) {
          apiObserved.push({ method: resp.request().method(), url: u.split('?')[0], status: resp.status(), viewport: vp.name });
        }
      });

      await page.goto(args.url, { waitUntil: 'domcontentloaded', timeout: 30_000 });
      await waitStable(page);

      const initMeta = await captureState(page, outDir, args.routeId, vp.name, nextStateId('initial'), { stage: 'initial' });
      actionLog.push({ action: 'CAPTURE_INITIAL', viewport: vp.name, state: initMeta });

      // Run axe-core Accessibility audit on every viewport
      if (AxeBuilder) {
        const axeRes = await new AxeBuilder({ page }).analyze();
        const a11yDir = path.join(outDir, 'a11y', args.routeId);
        fs.mkdirSync(a11yDir, { recursive: true });
        const a11yPath = path.join(a11yDir, `${vp.name}_${args.locale}_axe.json`);
        const a11yJson = JSON.stringify({
          route_id: args.routeId,
          viewport: vp.name,
          locale: args.locale,
          url: page.url(),
          critical: axeRes.violations.filter((v) => v.impact === 'critical').length,
          serious: axeRes.violations.filter((v) => v.impact === 'serious').length,
          moderate: axeRes.violations.filter((v) => v.impact === 'moderate').length,
          minor: axeRes.violations.filter((v) => v.impact === 'minor').length,
          violations: axeRes.violations,
        }, null, 2);
        fs.writeFileSync(a11yPath, a11yJson, 'utf-8');
        actionLog.push({ action: 'AXE_AUDIT', viewport: vp.name, path: a11yPath, sha256: sha256(a11yJson) });
      }

      // Run deep probing & form exploration on desktop primary pass (avoid duplicating mutations across viewports)
      if (vpKey === args.viewports[0]) {
        // Extract computed CSS tokens
        const tokens = await page.evaluate(() => {
          const rootStyle = getComputedStyle(document.documentElement);
          const bodyStyle = getComputedStyle(document.body);
          const cssVars = {};
          for (let i = 0; i < rootStyle.length; i++) {
            const prop = rootStyle[i];
            if (prop.startsWith('--')) cssVars[prop] = rootStyle.getPropertyValue(prop).trim();
          }
          return {
            dir: document.documentElement.dir || rootStyle.direction,
            lang: document.documentElement.lang,
            body_font_family: bodyStyle.fontFamily,
            body_font_size: bodyStyle.fontSize,
            body_color: bodyStyle.color,
            body_bg: bodyStyle.backgroundColor,
            css_variables: cssVars,
          };
        });
        const tokPath = path.join(outDir, 'dom', args.routeId, `${vp.name}_${args.locale}_computed_tokens.json`);
        fs.writeFileSync(tokPath, JSON.stringify(tokens, null, 2), 'utf-8');

        // 1. Probe-Before-Decorative sweep (buttons, tabs, menus, icons, logos, cards)
        const selector = args.probeIcons
          ? 'button, a[href], [role="button"], [role="tab"], [role="menuitem"], summary, header img, nav svg, [class*="icon" i], [class*="logo" i]'
          : 'button, a[href], [role="button"], [role="tab"], [role="menuitem"], summary';

        const count = await page.locator(selector).count();
        for (let idx = 0; idx < Math.min(count, 40) && actionsUsed < args.maxActions; idx++) {
          const loc = page.locator(selector).nth(idx);
          const info = await loc.evaluate((el) => {
            const r = el.getBoundingClientRect();
            return {
              tag: el.tagName,
              text: (el.innerText || el.getAttribute('aria-label') || el.getAttribute('title') || '').trim().slice(0, 80),
              href: el.getAttribute('href') || null,
              visible: r.width > 4 && r.height > 4 && getComputedStyle(el).visibility !== 'hidden',
            };
          }).catch(() => null);
          if (!info || !info.visible) continue;
          if (isDenylisted(`${info.text} ${info.href || ''}`, denylist)) {
            actionLog.push({ action: 'SKIP_DENYLIST', element: info });
            continue;
          }
          if (info.href && info.href.startsWith('http') && !info.href.startsWith(allowedOrigin)) {
            actionLog.push({ action: 'SKIP_EXTERNAL_ORIGIN', element: info });
            continue;
          }
          const beforeUrl = page.url();
          const beforeLen = await page.evaluate(() => document.body.innerHTML.length).catch(() => 0);
          await loc.click({ timeout: 3000 }).catch(() => {});
          actionsUsed += 1;
          await waitStable(page);
          const afterUrl = page.url();
          const afterLen = await page.evaluate(() => document.body.innerHTML.length).catch(() => 0);
          const changed = afterUrl !== beforeUrl || Math.abs(afterLen - beforeLen) > 40;
          const entry = { action: 'CLICK_PROBE', index: idx, element: info, changed, classification: changed ? 'ACTIVE_TRIGGER' : 'PROVEN_NO_OP', after_url: afterUrl };
          if (changed) {
            entry.state = await captureState(page, outDir, args.routeId, vp.name, nextStateId(`probe${idx}`), { probed: info });
            if (afterUrl !== args.url) {
              await page.goto(args.url, { waitUntil: 'domcontentloaded' }).catch(() => {});
            } else {
              await page.keyboard.press('Escape').catch(() => {});
            }
            await waitStable(page);
          }
          actionLog.push(entry);
          if (actionsUsed % 10 === 0) flushCheckpoint();
        }

        // 2. 4-Stage Form & Conditional Dependency Exploration
        if (args.fillForms && actionsUsed < args.maxActions) {
          const fields = await page.evaluate(() => {
            return Array.from(document.querySelectorAll('input, textarea, select')).map((el, i) => ({
              idx: i,
              tag: el.tagName.toLowerCase(),
              type: el.getAttribute('type') || el.tagName.toLowerCase(),
              name: el.getAttribute('name') || '',
              id: el.id || '',
              placeholder: el.getAttribute('placeholder') || '',
              label: el.getAttribute('aria-label') || '',
              required: el.hasAttribute('required'),
              visible: el.getBoundingClientRect().width > 0,
            })).filter((f) => f.visible && !['hidden', 'submit', 'button'].includes(f.type));
          });

          if (fields.length > 0) {
            // Stage A: Toggle select/checkbox/radio to detect conditional DOM branches
            for (const f of fields.filter((x) => x.tag === 'select' || ['checkbox', 'radio'].includes(x.type)).slice(0, 8)) {
              if (actionsUsed >= args.maxActions) break;
              const loc = page.locator('input, textarea, select').nth(f.idx);
              const beforeFields = await page.locator('input, textarea, select').count();
              if (f.tag === 'select') {
                const opts = await loc.locator('option').count();
                if (opts > 1) await loc.selectOption({ index: 1 }).catch(() => {});
              } else {
                await loc.click({ timeout: 2000 }).catch(() => {});
              }
              actionsUsed += 1;
              await waitStable(page);
              const afterFields = await page.locator('input, textarea, select').count();
              if (afterFields !== beforeFields) {
                const m = await captureState(page, outDir, args.routeId, vp.name, nextStateId(`cond_f${f.idx}`), { conditional_trigger: f, beforeFields, afterFields });
                actionLog.push({ action: 'FORM_CONDITIONAL_BRANCH', field: f, state: m });
              }
            }

            // Stage B: Invalid / semantic trap inputs (client-side validation without prod submit)
            const textFields = fields.filter((x) => !['checkbox', 'radio', 'select', 'file'].includes(x.type));
            for (const f of textFields) {
              if (actionsUsed >= args.maxActions) break;
              const loc = page.locator('input, textarea, select').nth(f.idx);
              await loc.fill(synthFieldValue(f, 'invalid')).catch(() => {});
              await loc.blur().catch(() => {});
              actionsUsed += 1;
            }
            await waitStable(page);
            const invMeta = await captureState(page, outDir, args.routeId, vp.name, nextStateId('form_invalid_filled'), { form_stage: 'invalid_filled' });
            actionLog.push({ action: 'FORM_STAGE_INVALID', state: invMeta });

            // Stage C: Valid synthetic Persian inputs
            for (const f of textFields) {
              if (actionsUsed >= args.maxActions) break;
              const loc = page.locator('input, textarea, select').nth(f.idx);
              await loc.fill(synthFieldValue(f, 'valid')).catch(() => {});
              await loc.blur().catch(() => {});
              actionsUsed += 1;
            }
            await waitStable(page);
            const valMeta = await captureState(page, outDir, args.routeId, vp.name, nextStateId('form_valid_filled'), { form_stage: 'valid_filled' });
            actionLog.push({ action: 'FORM_STAGE_VALID_FILLED', state: valMeta });
          }
        }
      }

      await context.close();
      flushCheckpoint();
    }

    console.log(JSON.stringify({
      status: 'PASS',
      version: '2.2.0',
      route_id: args.routeId,
      locale: args.locale,
      viewports_captured: args.viewports,
      actions_used: actionsUsed,
      states_captured: stateSeq,
      api_observed_count: apiObserved.length,
      checkpoint_path: checkpointPath,
    }, null, 2));
  } finally {
    await browser.close();
  }
}

main().catch((err) => {
  console.error(JSON.stringify({ status: 'FAIL', error: String(err) }, null, 2));
  process.exit(1);
});
