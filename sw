const CACHE = 'bolita-florida-2026-12-30-v3';
const ASSETS = [
  './',
  './index.html',
  './manifest.json',
  './datos.json',
  './icon-192.png',
  './icon-512.png'
];

self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(CACHE).then((cache) => cache.addAll(ASSETS))
  );
  self.skipWaiting();
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys().then((keys) =>
      Promise.all(
        keys
          .filter((key) => key !== CACHE)
          .map((key) => caches.delete(key))
      )
    )
  );
  self.clients.claim();
});

self.addEventListener('fetch', (event) => {
  if (event.request.method !== 'GET') return;

  const url = new URL(event.request.url);
  const esDatosJson = url.pathname.endsWith('/datos.json') || url.pathname === 'datos.json';

  if (esDatosJson) {
    // Red primero para datos.json; si falla la red, usa caché
    event.respondWith(
      fetch(event.request)
        .then((response) => {
          if (response && response.ok) {
            const copy = response.clone();
            caches.open(CACHE).then((cache) => cache.put(event.request, copy));
          }
          return response;
        })
        .catch(() => caches.match(event.request))
    );
    return;
  }

  // Caché primero con respaldo en red para el resto de la app
  event.respondWith(
    caches.match(event.request).then((cached) => cached || fetch(event.request))
  );
});
