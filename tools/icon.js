// Draws the icon of the app: node tools/icon.js [folder]   (needs Playwright). The result is kept in app/assets, and with a folder the signs for a web site are written there.
const fs = require("fs"), path = require("path"), { chromium } = require("playwright");

const half = (end, turn, tip) => `M${end} 292H${turn}Q296 292 296 362V442Q296 512 ${tip} 512Q296 512 296 582V662Q296 732 ${turn} 732H${end}`;
// Braces around a red blood cell. At 32 pixels and less they are thicker, and the cell is flat.
const mark = small => {
  const d = small ? half(372, 356, 222) : half(384, 366, 232);
  return `<g transform="translate(512 512) scale(${small ? 1 : 0.88}) translate(-512 -512)"><g fill="none" stroke="#d3d6dc" stroke-width="${small ? 78 : 50}" stroke-linecap="round" stroke-linejoin="round"><path d="${d}"/><path transform="translate(1024 0) scale(-1 1)" d="${d}"/></g><circle cx="512" cy="512" r="${small ? 120 : 112}" fill="${small ? "#d63a50" : "url(#c)"}"/></g>`;
};
const defs = `<linearGradient id="g" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#26282d"/><stop offset="1" stop-color="#0c0d0f"/></linearGradient>
  <radialGradient id="c"><stop offset="0" stop-color="#8f1429"/><stop offset=".3" stop-color="#a81d35"/><stop offset=".68" stop-color="#e2485b"/><stop offset="1" stop-color="#b9243c"/></radialGradient>
  <filter id="s" x="-20%" y="-20%" width="140%" height="140%"><feDropShadow dx="0" dy="12" stdDeviation="14" flood-opacity=".35"/></filter>`;
const svg = (box, body) => `<svg xmlns="http://www.w3.org/2000/svg" viewBox="${box}"><defs>${defs}</defs>${body}</svg>`;
// A square as macOS has them: 824 of 1024, with room for its shadow.
const app = small => svg("0 0 1024 1024", `<rect x="100" y="100" width="824" height="824" rx="186" fill="url(#g)" filter="url(#s)"/><rect x="101.5" y="101.5" width="821" height="821" rx="184.5" fill="none" stroke="#fff" stroke-opacity=".1" stroke-width="3"/>${mark(small)}`);
// On the web it fills its square. A phone rounds the corners itself.
const web = (small, round = 186) => svg("100 100 824 824", `<rect x="100" y="100" width="824" height="824" rx="${round}" fill="url(#g)"/>${mark(small)}`);

(async () => {
  const browser = await chromium.launch(), page = await browser.newPage();
  const draw = async (image, n, file) => {
    await page.setViewportSize({ width: n, height: n });
    await page.setContent(`<body style="margin:0;background:transparent"><img style="display:block" width="${n}" height="${n}" src="data:image/svg+xml;base64,${Buffer.from(image).toString("base64")}"></body>`);
    await page.screenshot({ path: file, omitBackground: true });
  };
  const assets = path.join(__dirname, "../app/assets"), set = path.join(assets, "icon.iconset"), site = process.argv[2];
  fs.mkdirSync(set, { recursive: true });
  await draw(app(false), 1024, path.join(assets, "icon.png"));
  for (const n of [16, 32, 128, 256, 512]) for (const k of [1, 2]) await draw(app(n * k <= 32), n * k, path.join(set, `icon_${n}x${n}${k == 2 ? "@2x" : ""}.png`));
  if (site) {
    fs.mkdirSync(site, { recursive: true });
    fs.writeFileSync(path.join(site, "favicon.svg"), web(true));
    fs.writeFileSync(path.join(site, "icon.svg"), web(false));
    await draw(web(true), 32, path.join(site, "favicon-32.png"));
    await draw(web(false, 0), 180, path.join(site, "apple-touch-icon.png"));
    await draw(web(false), 512, path.join(site, "icon-512.png"));
  }
  await browser.close();
})();
