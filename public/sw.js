/* RizKharj — Progressive Web App Service Worker (v2.2.0)
 * Local-First offline app shell & static asset cache-first with network fallback
 */
const VERSION = '2.2.0-pwa';
const CACHE_NAME = 'rizkharj-app-' + VERSION;
const FONTS_CACHE = 'rizkharj-fonts-' + VERSION;

const PRECACHE_URLS = [
  '/',
  '/index.html',
  '/manifest.json',
  '/favicon.svg',
  '/icon-180.png',
  '/icon-192.png',
  '/icon-512.png',
  '/icon-512-maskable.png'
];

self.addEventListener('install', event => {
  event.waitUntil(
    caches.open(CACHE_NAME).then(cache => {
      return cache.addAll(PRECACHE_URLS);
    }).then(() => self.skipWaiting())
  );
});

self.addEventListener('activate', event => {
  event.waitUntil(
    caches.keys().then(keys => {
      return Promise.all(
        keys
          .filter(key => key !== CACHE_NAME && key !== FONTS_CACHE)
          .map(key => caches.delete(key))
      );
    }).then(() => self.clients.claim())
  );
});

self.addEventListener('fetch', event => {
  const req = event.request;
  if (req.method !== 'GET') return;

  const url = new URL(req.url);

  // 1. Navigation requests (HTML App Shell)
  if (req.mode === 'navigate') {
    event.respondWith(
      fetch(req)
        .then(res => {
          if (res && res.ok) {
            const copy = res.clone();
            caches.open(CACHE_NAME).then(cache => cache.put('/', copy));
          }
          return res;
        })
        .catch(() => {
          return caches.match('/')
            .then(cached => cached || caches.match('/index.html'));
        })
    );
    return;
  }

  // 2. Same-origin assets (JS bundles, CSS, local fonts, icons)
  if (url.origin === self.location.origin) {
    const isFont = url.pathname.includes('/fonts/');
    const targetCache = isFont ? FONTS_CACHE : CACHE_NAME;

    event.respondWith(
      caches.match(req).then(cached => {
        if (cached) return cached;
        return fetch(req).then(res => {
          if (res && res.ok) {
            const copy = res.clone();
            caches.open(targetCache).then(cache => cache.put(req, copy));
          }
          return res;
        });
      })
    );
    return;
  }

  // 3. Third-party Google Fonts (if requested)
  if (url.hostname === 'fonts.googleapis.com' || url.hostname === 'fonts.gstatic.com') {
    event.respondWith(
      caches.open(FONTS_CACHE).then(cache => {
        return cache.match(req).then(cached => {
          const fetchPromise = fetch(req).then(res => {
            if (res && (res.ok || res.type === 'opaque')) {
              cache.put(req, res.clone());
            }
            return res;
          }).catch(() => null);
          return cached || fetchPromise;
        });
      })
    );
  }
});

self.addEventListener('message', event => {
  if (event.data && event.data.type === 'SKIP_WAITING') {
    self.skipWaiting();
  }
});
