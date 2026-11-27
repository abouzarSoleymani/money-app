/**
 * Service Worker Registration for RizKharj PWA
 * Registers /sw.js in production environments to enable offline local-first usage.
 */
export function registerServiceWorker(): void {
  if (typeof window === 'undefined') return;

  if ('serviceWorker' in navigator) {
    window.addEventListener('load', () => {
      // Avoid service worker caching during development live-reload
      if (import.meta.env.DEV) {
        return;
      }

      navigator.serviceWorker
        .register('/sw.js')
        .then(registration => {
          registration.onupdatefound = () => {
            const installingWorker = registration.installing;
            if (installingWorker == null) return;

            installingWorker.onstatechange = () => {
              if (installingWorker.state === 'installed') {
                if (navigator.serviceWorker.controller) {
                  // New version available
                  window.dispatchEvent(new CustomEvent('pwa-update-available'));
                }
              }
            };
          };
        })
        .catch(error => {
          console.warn('[PWA] ServiceWorker registration failed:', error);
        });
    });
  }
}

export function unregisterServiceWorker(): void {
  if (typeof window === 'undefined') return;

  if ('serviceWorker' in navigator) {
    navigator.serviceWorker.ready
      .then(registration => {
        registration.unregister();
      })
      .catch(error => {
        console.warn('[PWA] ServiceWorker unregister failed:', error);
      });
  }
}

