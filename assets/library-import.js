// The old site kept favourites and reading progress in this browser. Once the
// reader is signed in they are sent to the account and removed from here.
(function () {
  var script = document.currentScript;
  var read = function (name) {
    try {
      return JSON.parse(localStorage.getItem("lekha-poth:" + name));
    } catch (e) {
      return null;
    }
  };
  var favorites = read("favorites") || [];
  var progress = read("progress") || {};
  var ratios = {};
  (read("history") || []).forEach(function (entry) {
    ratios[entry.slug] = 0;
  });
  Object.keys(progress).forEach(function (slug) {
    ratios[slug] = Math.min(1, Math.max(0, Number(progress[slug].scrollRatio) || 0));
  });
  var history = Object.keys(ratios).map(function (slug) {
    return slug + ":" + ratios[slug];
  });
  var follows = (read("followed-series") || []).map(function (entry) {
    return entry.slug;
  });
  if (!Array.isArray(favorites) || favorites.length + history.length + follows.length === 0) return;
  fetch(script.getAttribute("data-action"), {
    method: "POST",
    body: new URLSearchParams({ favorites: favorites.join(","), history: history.join(","), follows: follows.join(",") }),
    redirect: "manual",
  }).then(function (response) {
    // A redirect is how the server says the form was taken.
    if (response.type !== "opaqueredirect") return;
    localStorage.removeItem("lekha-poth:favorites");
    localStorage.removeItem("lekha-poth:progress");
    localStorage.removeItem("lekha-poth:history");
    localStorage.removeItem("lekha-poth:followed-series");
    location.reload();
  });
})();
