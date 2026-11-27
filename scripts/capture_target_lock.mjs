import http from 'http';
import fs from 'fs';
import path from 'path';
import { chromium } from 'playwright';

const distDir = path.resolve('dist');

const mimeTypes = {
  '.html': 'text/html',
  '.js': 'text/javascript',
  '.css': 'text/css',
  '.json': 'application/json',
  '.png': 'image/png',
  '.svg': 'image/svg+xml',
  '.woff2': 'font/woff2'
};

const server = http.createServer((req, res) => {
  let reqPath = req.url.split('?')[0];
  if (reqPath === '/') reqPath = '/index.html';
  const filePath = path.join(distDir, reqPath);

  if (fs.existsSync(filePath) && fs.statSync(filePath).isFile()) {
    const ext = path.extname(filePath);
    res.writeHead(200, { 'Content-Type': mimeTypes[ext] || 'application/octet-stream' });
    fs.createReadStream(filePath).pipe(res);
  } else {
    const indexHtml = path.join(distDir, 'index.html');
    res.writeHead(200, { 'Content-Type': 'text/html' });
    fs.createReadStream(indexHtml).pipe(res);
  }
});

server.listen(5198, '127.0.0.1', async () => {
  console.log('Static preview server running at http://127.0.0.1:5198');
  const targetDir = path.resolve('web-re-output/evidence/screenshots/target/RTE-006');
  fs.mkdirSync(targetDir, { recursive: true });

  const browser = await chromium.launch({ headless: true });

  // 1. Desktop 1440
  {
    const context = await browser.newContext({
      viewport: { width: 1440, height: 900 },
      deviceScaleFactor: 1.0,
      locale: 'fa-IR',
      colorScheme: 'dark'
    });
    const page = await context.newPage();
    await page.goto('http://127.0.0.1:5198');
    await page.evaluate(() => {
      localStorage.setItem('dakhlokharj.v1', JSON.stringify({
        meta: {
          v: 7,
          firstUse: Date.now(),
          updatedAt: Date.now(),
          onboardingDone: true,
          sampleSeeded: true,
          settings: { lang: 'fa', currency: 'IRT', calendar: 'jalali', pin: '1234' }
        },
        tx: {}
      }));
    });
    await page.reload();
    await page.waitForSelector('#lock', { timeout: 5000 });
    const out = path.join(targetDir, 'desktop-1440.png');
    await page.screenshot({ path: out });
    console.log('Saved target RTE-006 desktop:', out);
    await context.close();
  }

  // 2. Tablet 768
  {
    const context = await browser.newContext({
      viewport: { width: 768, height: 1024 },
      deviceScaleFactor: 2.0,
      locale: 'fa-IR',
      colorScheme: 'dark'
    });
    const page = await context.newPage();
    await page.goto('http://127.0.0.1:5198');
    await page.evaluate(() => {
      localStorage.setItem('dakhlokharj.v1', JSON.stringify({
        meta: {
          v: 7,
          firstUse: Date.now(),
          updatedAt: Date.now(),
          onboardingDone: true,
          sampleSeeded: true,
          settings: { lang: 'fa', currency: 'IRT', calendar: 'jalali', pin: '1234' }
        },
        tx: {}
      }));
    });
    await page.reload();
    await page.waitForSelector('#lock', { timeout: 5000 });
    const out = path.join(targetDir, 'tablet-768.png');
    await page.screenshot({ path: out });
    console.log('Saved target RTE-006 tablet:', out);
    await context.close();
  }

  // 3. Mobile 390
  {
    const context = await browser.newContext({
      viewport: { width: 390, height: 844 },
      deviceScaleFactor: 3.0,
      locale: 'fa-IR',
      colorScheme: 'dark'
    });
    const page = await context.newPage();
    await page.goto('http://127.0.0.1:5198');
    await page.evaluate(() => {
      localStorage.setItem('dakhlokharj.v1', JSON.stringify({
        meta: {
          v: 7,
          firstUse: Date.now(),
          updatedAt: Date.now(),
          onboardingDone: true,
          sampleSeeded: true,
          settings: { lang: 'fa', currency: 'IRT', calendar: 'jalali', pin: '1234' }
        },
        tx: {}
      }));
    });
    await page.reload();
    await page.waitForSelector('#lock', { timeout: 5000 });
    const out = path.join(targetDir, 'mobile-390.png');
    await page.screenshot({ path: out });
    console.log('Saved target RTE-006 mobile:', out);
    await context.close();
  }

  await browser.close();
  server.close();
  console.log('All target RTE-006 screenshots captured successfully.');
});

