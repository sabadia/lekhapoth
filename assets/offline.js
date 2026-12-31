// The "save for offline" button on a chapter. Only the chapter itself is kept,
// copied out of the page: never the page as the server sent it, so nothing
// about who is signed in can end up on the device.
(() => {
  const button = document.getElementById("save-offline");
  if (!button || !("serviceWorker" in navigator) || !window.caches) return;
  const SAVED = "lp-saved-v1";
  const MOST = 5;
  const key = location.pathname;

  navigator.serviceWorker.register("/sw.js").catch(() => {});

  const copy = () => {
    const article = document.querySelector("article").cloneNode(true);
    article.querySelectorAll("form, button, input, textarea, select, script").forEach((n) => n.remove());
    const title = (article.querySelector("h1") || {}).textContent || document.title;
    const doc = document.implementation.createHTMLDocument(title);
    doc.documentElement.lang = document.documentElement.lang;
    const add = (tag, attributes) => {
      const node = doc.createElement(tag);
      for (const [name, value] of Object.entries(attributes)) node.setAttribute(name, value);
      doc.head.append(node);
    };
    add("meta", { charset: "utf-8" });
    add("meta", { name: "viewport", content: "width=device-width, initial-scale=1" });
    add("link", { rel: "stylesheet", href: "/assets/style.css" });
    const main = doc.createElement("main");
    main.append(doc.importNode(article, true));
    doc.body.append(main);
    return new Response("<!doctype html>" + doc.documentElement.outerHTML, {
      headers: {
        "content-type": "text/html; charset=utf-8",
        "content-security-policy": "default-src 'self'; frame-ancestors 'none'",
        "x-title": encodeURIComponent(title),
        "x-saved-at": String(Date.now()),
      },
    });
  };

  // Makes room by dropping the chapters saved longest ago.
  const trim = async (cache) => {
    const entries = [];
    for (const request of await cache.keys()) {
      const response = await cache.match(request);
      entries.push([Number(response.headers.get("x-saved-at")), request]);
    }
    entries.sort((a, b) => b[0] - a[0]);
    for (const [, request] of entries.slice(MOST)) await cache.delete(request);
  };

  const show = async () => {
    const cache = await caches.open(SAVED);
    button.textContent = (await cache.match(key)) ? button.dataset.remove : button.dataset.save;
    button.hidden = false;
  };

  button.addEventListener("click", async () => {
    button.disabled = true;
    try {
      const cache = await caches.open(SAVED);
      if (!(await cache.delete(key))) {
        await cache.put(key, copy());
        await trim(cache);
      }
    } finally {
      button.disabled = false;
      await show();
    }
  });

  show();
})();
