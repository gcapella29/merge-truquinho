// Troque o número da versão sempre que mudar fotos ou arquivos estáticos
const CACHE = 'fm-amigos-v44';
const SHELL = ['./', 'index.html', 'matter.min.js', 'supabase.min.js', 'manifest.webmanifest', 'icon-192.png', 'icon-512.png', 'icon-180.png', 'fotos/amigo-01.jpg', 'fotos/amigo-02.jpg', 'fotos/amigo-03.jpg', 'fotos/amigo-04.jpg', 'fotos/amigo-05.jpg', 'fotos/amigo-06.jpg', 'fotos/amigo-07.jpg', 'fotos/amigo-08.jpg', 'fotos/amigo-09.jpg', 'fotos/amigo-10.jpg', 'fotos/amigo-11.jpg', 'fotos/amigo-12.jpg', 'fotos/amigo-13.jpg', 'fotos/amigo-14.jpg', 'fotos/amigo-15.jpg', 'fotos/amigo-16.jpg', 'fotos/amigo-17.jpg'];

self.addEventListener('install', e => {
  e.waitUntil(caches.open(CACHE).then(c => c.addAll(SHELL)).then(() => self.skipWaiting()));
});

self.addEventListener('activate', e => {
  e.waitUntil(
    caches.keys()
      .then(keys => Promise.all(keys.filter(k => k !== CACHE).map(k => caches.delete(k))))
      .then(() => self.clients.claim())
  );
});

self.addEventListener('fetch', e => {
  const req = e.request;
  if (req.method !== 'GET') return;
  const url = new URL(req.url);
  // Supabase e qualquer outro domínio vão direto para a rede
  if (url.origin !== location.origin) return;

  // Página: rede primeiro (pega atualizações), cache quando estiver offline
  if (req.mode === 'navigate' || url.pathname.endsWith('/index.html')) {
    e.respondWith(
      fetch(req)
        .then(r => {
          const copy = r.clone();
          caches.open(CACHE).then(c => c.put('index.html', copy));
          return r;
        })
        .catch(() => caches.match('index.html').then(r => r || caches.match('./')))
    );
    return;
  }

  // Demais arquivos (script, ícones, fotos): cache primeiro
  e.respondWith(
    caches.match(req).then(hit => hit || fetch(req).then(r => {
      if (r.ok) {
        const copy = r.clone();
        caches.open(CACHE).then(c => c.put(req, copy));
      }
      return r;
    }))
  );
});
