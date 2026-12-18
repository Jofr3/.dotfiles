// Contrast audit of a rendered page. Run inside the page, for example with
// `look.sh audit <url>` or `agent-browser eval "$(cat contrast-audit.js)"`.
// For every visible text element it composites the text colour over the
// effective background (walking up ancestors) and reports WCAG 2.2 ratios.
// Colours are normalised through a canvas, so oklch()/color() work too.
// Elements over background images or gradients are flagged "unknown bg".
(() => {
  const cv = document.createElement("canvas");
  cv.width = cv.height = 1;
  const cx = cv.getContext("2d", { willReadFrequently: true });
  const rgba = (c) => {
    cx.clearRect(0, 0, 1, 1);
    cx.fillStyle = "#000";
    cx.fillStyle = c;
    cx.fillRect(0, 0, 1, 1);
    const [r, g, b, a] = cx.getImageData(0, 0, 1, 1).data;
    return [r / 255, g / 255, b / 255, a / 255];
  };
  const over = (t, u) => [0, 1, 2].map((i) => t[3] * t[i] + (1 - t[3]) * u[i]).concat(1);
  const lum = (c) => {
    const f = (v) => (v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4);
    return 0.2126 * f(c[0]) + 0.7152 * f(c[1]) + 0.0722 * f(c[2]);
  };
  const hex = (c) => "#" + c.slice(0, 3).map((v) => Math.round(v * 255).toString(16).padStart(2, "0")).join("");

  const bgOf = (el) => {
    const layers = [];
    for (let n = el; n && n.nodeType === 1; n = n.parentElement) {
      const s = getComputedStyle(n);
      if (s.backgroundImage && s.backgroundImage !== "none") return null;
      const c = rgba(s.backgroundColor);
      if (c[3] > 0) layers.push(c);
      if (c[3] >= 1) break;
    }
    let bg = [1, 1, 1, 1];
    for (const l of layers.reverse()) bg = over(l, bg);
    return bg;
  };

  const seen = new Map();
  const walker = document.createTreeWalker(document.body, NodeFilter.SHOW_TEXT);
  while (walker.nextNode()) {
    const t = walker.currentNode;
    const text = t.textContent.trim();
    if (!text) continue;
    const el = t.parentElement;
    const s = getComputedStyle(el);
    const r = el.getBoundingClientRect();
    if (s.visibility === "hidden" || s.display === "none" || +s.opacity === 0 || r.width === 0 || r.height === 0) continue;
    const bg = bgOf(el);
    const px = parseFloat(s.fontSize);
    const bold = parseInt(s.fontWeight, 10) >= 700;
    const large = px >= 24 || (bold && px >= 18.66);
    const need = large ? 3 : 4.5;
    const disabled = el.closest("[disabled],[aria-disabled=true]") !== null;
    let fg = rgba(s.color);
    fg[3] *= +s.opacity;
    let ratio = null;
    if (bg) {
      fg = over(fg, bg);
      const [a, b] = [lum(fg), lum(bg)].sort((x, y) => y - x);
      ratio = (a + 0.05) / (b + 0.05);
    }
    const key = `${hex(fg)}|${bg ? hex(bg) : "?"}|${large}`;
    const row = seen.get(key) || {
      fg: hex(fg), bg: bg ? hex(bg) : "unknown bg", ratio: ratio && +ratio.toFixed(2),
      size: `${px}px${bold ? " bold" : ""}`, need, count: 0, sample: text.slice(0, 40), disabled,
    };
    row.count++;
    seen.set(key, row);
  }
  // Placeholder text is not a text node: check it on every visible field.
  // WCAG 1.4.3 applies to placeholders, which often fail (light grey hints).
  for (const el of document.querySelectorAll("input[placeholder], textarea[placeholder]")) {
    const text = el.getAttribute("placeholder").trim();
    const r = el.getBoundingClientRect();
    const s = getComputedStyle(el);
    if (!text || r.width === 0 || r.height === 0 || s.visibility === "hidden" || s.display === "none") continue;
    const ps = getComputedStyle(el, "::placeholder");
    const bg = bgOf(el);
    const px = parseFloat(ps.fontSize || s.fontSize);
    const bold = parseInt(ps.fontWeight || s.fontWeight, 10) >= 700;
    const large = px >= 24 || (bold && px >= 18.66);
    const need = large ? 3 : 4.5;
    let fg = rgba(ps.color);
    fg[3] *= +(ps.opacity || 1) * +s.opacity;
    let ratio = null;
    if (bg) {
      fg = over(fg, bg);
      const [a, b] = [lum(fg), lum(bg)].sort((x, y) => y - x);
      ratio = (a + 0.05) / (b + 0.05);
    }
    const key = `ph|${hex(fg)}|${bg ? hex(bg) : "?"}|${large}`;
    const row = seen.get(key) || {
      fg: hex(fg), bg: bg ? hex(bg) : "unknown bg", ratio: ratio && +ratio.toFixed(2),
      size: `${px}px${bold ? " bold" : ""}`, need, count: 0, sample: `[placeholder] ${text.slice(0, 30)}`,
      disabled: el.disabled,
    };
    row.count++;
    seen.set(key, row);
  }

  const rows = [...seen.values()].sort((a, b) => (a.ratio ?? 0) - (b.ratio ?? 0));
  const fails = rows.filter((r) => r.ratio !== null && r.ratio < r.need && !r.disabled);
  return JSON.stringify({ fails: fails.length, unknown: rows.filter((r) => r.ratio === null).length, rows }, null, 1);
})();
