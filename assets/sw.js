// Offline reading. It stores two things: the stylesheet and fonts, and the
// chapters the reader saved with the button (written by offline.js). No page
// the server sends is ever stored here.
const SHELL = "lp-shell-v1";
const SAVED = "lp-saved-v1";
const FILES = ["/assets/style.css", "/assets/latin.woff2", "/assets/bangla.woff2"];

self.addEventListener("install", (event) => {
  event.waitUntil(caches.open(SHELL).then((cache) => cache.addAll(FILES)).then(() => self.skipWaiting()));
});

self.addEventListener("activate", (event) => {
  event.waitUntil(self.clients.claim());
});

const escaped = (text) =>
  text.replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c]);

// Shown for any other page when there is no network.
async function savedList(path) {
  const en = path === "/en" || path.startsWith("/en/");
  const cache = await caches.open(SAVED);
  let items = "";
  for (const request of await cache.keys()) {
    const title = decodeURIComponent((await cache.match(request)).headers.get("x-title") || "");
    items += `<li><a href="${escaped(new URL(request.url).pathname)}">${escaped(title)}</a></li>`;
  }
  const heading = en ? "You are offline" : "ইন্টারনেট সংযোগ নেই";
  const note = items
    ? (en ? "Chapters saved on this device:" : "এই ডিভাইসে রাখা পর্বগুলো:")
    : (en ? "No chapter is saved on this device." : "এই ডিভাইসে কোনো পর্ব রাখা নেই।");
  return new Response(
    `<!doctype html><html lang="${en ? "en" : "bn"}"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>${heading}</title><link rel="stylesheet" href="/assets/style.css"></head><body><main><h1>${heading}</h1><p>${note}</p><ul>${items}</ul></main></body></html>`,
    { status: 503, headers: { "content-type": "text/html; charset=utf-8", "content-security-policy": "default-src 'self'; frame-ancestors 'none'" } },
  );
}

async function page(request, path) {
  const saved = await caches.open(SAVED);
  try {
    const response = await fetch(request);
    // Taken down since it was saved: the copy goes too.
    if (response.status === 404 || response.status === 410) await saved.delete(path);
    return response;
  } catch {
    return (await saved.match(path)) || savedList(path);
  }
}

async function file(request, path) {
  const shell = await caches.open(SHELL);
  try {
    const response = await fetch(request);
    if (response.ok) await shell.put(path, response.clone());
    return response;
  } catch (error) {
    const kept = await shell.match(path);
    if (kept) return kept;
    throw error;
  }
}

self.addEventListener("fetch", (event) => {
  const { request } = event;
  const url = new URL(request.url);
  if (request.method !== "GET" || url.origin !== self.location.origin) return;
  if (FILES.includes(url.pathname)) event.respondWith(file(request, url.pathname));
  else if (request.mode === "navigate") event.respondWith(page(request, url.pathname));
});
