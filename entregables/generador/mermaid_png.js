// Convierte a PNG los diagramas Mermaid del informe que no tienen imagen (fuera de <details>)
// Uso: node mermaid_png.js <raiz del repo>
const fs = require("fs");
const path = require("path");
const puppeteer = require("puppeteer-core");

const RAIZ = process.argv[2];
const SALIDA = path.join(__dirname, "mermaid");
fs.mkdirSync(SALIDA, { recursive: true });

const readme = fs.readFileSync(path.join(RAIZ, "README.md"), "utf8");
const archivos = [...new Set([...readme.matchAll(/\]\(\.\/([^)#]+)/g)].map(m => m[1]))];

const diagramas = [];
for (const f of archivos) {
  const lineas = fs.readFileSync(path.join(RAIZ, f), "utf8").replace(/\r/g, "").split("\n");
  let enDetalle = 0;
  for (let i = 0; i < lineas.length; i++) {
    if (/<details/.test(lineas[i])) enDetalle++;
    if (/<\/details/.test(lineas[i])) enDetalle--;
    if (/^```mermaid/.test(lineas[i]) && !enDetalle) {
      const fin = lineas.indexOf("```", i + 1);
      const fig = lineas.slice(fin).find(x => /Figura \d+\./.test(x)).match(/Figura (\d+)\./)[1];
      diagramas.push({ archivo: f, fig: +fig, codigo: lineas.slice(i + 1, fin).join("\n") });
    }
  }
}

(async () => {
  const nav = await puppeteer.launch({
    executablePath: "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe",
    headless: true
  });
  const pag = await nav.newPage();
  await pag.setViewport({ width: 1600, height: 1200, deviceScaleFactor: 2 });
  await pag.setContent(`<html><body style="margin:0;background:#fff"><div id="d"></div></body></html>`);
  await pag.addScriptTag({ path: require.resolve("mermaid/dist/mermaid.min.js") });
  await pag.evaluate(() => mermaid.initialize({
    startOnLoad: false, theme: "default", securityLevel: "strict",
    fontFamily: "Arial", er: { useMaxWidth: false }, flowchart: { useMaxWidth: false }
  }));
  for (const d of diagramas) {
    await pag.evaluate(async (codigo, id) => {
      const { svg } = await mermaid.render(id, codigo);
      document.getElementById("d").innerHTML = svg;
    }, d.codigo, "g" + d.fig);
    const el = await pag.$("#d svg");
    const archivo = path.join(SALIDA, `figura-${String(d.fig).padStart(2, "0")}.png`);
    await el.screenshot({ path: archivo, omitBackground: false });
    const caja = await el.boundingBox();
    console.log(`Figura ${d.fig} (${d.archivo}) -> ${path.basename(archivo)} ${Math.round(caja.width)}x${Math.round(caja.height)}`);
  }
  await nav.close();
})().catch(e => { console.error(e); process.exit(1); });
