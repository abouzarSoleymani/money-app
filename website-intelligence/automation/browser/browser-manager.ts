import { chromium, Browser, BrowserContext, Page } from 'playwright-core';
import { EvidenceDatabase } from '../storage/database';

export interface BrowserManagerOptions {
  viewport?: { width: number; height: number };
  userAgent?: string;
}

export class BrowserManager {
  private browser: Browser | null = null;
  private context: BrowserContext | null = null;
  private page: Page | null = null;
  private db: EvidenceDatabase;

  constructor(db: EvidenceDatabase) {
    this.db = db;
  }

  public async init(options?: BrowserManagerOptions): Promise<Page> {
    const proxyServer = process.env.HTTP_PROXY || process.env.http_proxy;
    
    const launchOptions: any = {
      executablePath: '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome',
      headless: true,
      args: [
        '--no-sandbox',
        '--disable-setuid-sandbox',
        '--disable-dev-shm-usage',
      ]
    };

    if (proxyServer) {
      launchOptions.proxy = { server: proxyServer };
      launchOptions.args.push(`--proxy-server=${proxyServer}`);
    }

    this.browser = await chromium.launch(launchOptions);

    this.context = await this.browser.newContext({
      viewport: options?.viewport || { width: 1440, height: 900 },
      userAgent: options?.userAgent || 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36'
    });

    this.page = await this.context.newPage();

    // Attach listeners for console and network
    this.page.on('console', (msg) => {
      // console.log(`[Browser Console] ${msg.type()}: ${msg.text()}`);
    });

    this.page.on('pageerror', (err) => {
      console.error(`[Browser PageError]: ${err.message}`);
    });

    this.page.on('request', (req) => {
      const reqId = `req_${Date.now()}_${Math.random().toString(36).substring(2, 7)}`;
      try {
        this.db.insertApiRequest({
          id: reqId,
          url: req.url(),
          method: req.method(),
          headers: JSON.stringify(req.headers()),
          body: req.postData() || undefined,
          initiator: req.resourceType()
        });
      } catch (e) {
        // ignore storage errors for background requests
      }
    });

    this.page.on('response', async (res) => {
      const resId = `res_${Date.now()}_${Math.random().toString(36).substring(2, 7)}`;
      try {
        let bodySnippet: string | undefined;
        const contentType = res.headers()['content-type'] || '';
        if (contentType.includes('json') || contentType.includes('text') || contentType.includes('javascript')) {
          try {
            const text = await res.text();
            bodySnippet = text.length > 5000 ? text.substring(0, 5000) + '...[truncated]' : text;
          } catch {}
        }

        this.db.insertApiResponse({
          id: resId,
          request_id: 'unknown',
          status_code: res.status(),
          headers: JSON.stringify(res.headers()),
          body: bodySnippet,
          content_type: contentType
        });
      } catch (e) {}
    });

    return this.page;
  }

  public getPage(): Page {
    if (!this.page) throw new Error('Browser page not initialized');
    return this.page;
  }

  public async setViewport(width: number, height: number) {
    if (this.page) {
      await this.page.setViewportSize({ width, height });
    }
  }

  public async close() {
    if (this.context) await this.context.close();
    if (this.browser) await this.browser.close();
  }
}

