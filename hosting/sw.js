// Self-destructing migration Service Worker (v10):
// Purges all legacy HTML v1-v8 caches, unregisters itself, and refreshes clients onto the real Flutter Web App (/app/).
self.addEventListener('install', () => {
  self.skipWaiting();
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    (async () => {
      const keys = await caches.keys();
      await Promise.all(keys.map((k) => caches.delete(k)));
      await self.clients.claim();
      const clients = await self.clients.matchAll({ type: 'window', includeUncontrolled: true });
      await self.registration.unregister();
      for (const client of clients) {
        try {
          if (client.url && !client.url.includes('/app/')) {
            await client.navigate(client.url);
          }
        } catch (_) {}
      }
    })()
  );
});
