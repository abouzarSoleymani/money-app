import { chromium } from 'playwright-core';

async function verifyBrowser() {
  console.log('Testing browser launch with proxy...');
  const proxyServer = process.env.HTTP_PROXY || process.env.http_proxy || 'http://127.0.0.1:12334';
  console.log('Using proxy server:', proxyServer);

  const browser = await chromium.launch({
    executablePath: '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
    headless: true,
    proxy: {
      server: proxyServer
    },
    args: [
      '--no-sandbox',
      '--disable-setuid-sandbox',
      '--disable-dev-shm-usage',
      `--proxy-server=${proxyServer}`
    ]
  });

  try {
    const context = await browser.newContext({
      viewport: { width: 1440, height: 900 }
    });
    const page = await context.newPage();
    console.log('Navigating to https://rizkharj.com/app/?lang=fa ...');
    const response = await page.goto('https://rizkharj.com/app/?lang=fa', {
      waitUntil: 'networkidle',
      timeout: 30000
    });

    console.log('Status code:', response?.status());
    const title = await page.title();
    console.log('Page title:', title);
    const url = page.url();
    console.log('Current URL:', url);

    // Capture initial screenshot
    await page.screenshot({ path: 'artifacts/screenshots/verification-page.png' });
    console.log('Screenshot saved to artifacts/screenshots/verification-page.png');

    await browser.close();
    console.log('VERIFICATION SUCCESSFUL');
  } catch (err) {
    console.error('Error during verification:', err);
    await browser.close();
    process.exit(1);
  }
}

verifyBrowser();
