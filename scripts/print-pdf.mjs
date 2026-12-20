import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { pathToFileURL } from 'node:url';
import puppeteer from 'puppeteer-core';

const htmlPath = path.resolve(process.argv[2]);
const pdfPath = path.resolve(process.argv[3]);
const chrome = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome';

if (!fs.existsSync(htmlPath)) {
  console.error(`No se encontró el HTML: ${htmlPath}`);
  process.exit(1);
}
if (!fs.existsSync(chrome)) {
  console.error(`No se encontró Google Chrome en ${chrome}`);
  process.exit(1);
}

function leerPaginasDelIndice(pdf) {
  let texto = '';
  try {
    texto = execFileSync('pdftotext', ['-layout', '-enc', 'UTF-8', pdf, '-'], { encoding: 'utf8' });
  } catch (error) {
    console.error('No se pudieron leer los números del índice. Se imprime sin ellos.');
    console.error(error instanceof Error ? error.message : error);
    return {};
  }
  const paginas = {};
  texto.split('\f').forEach((cuerpo, indice) => {
    for (const hallazgo of cuerpo.matchAll(/【(\d+)】/g)) {
      const clave = hallazgo[1];
      if (paginas[clave] === undefined) paginas[clave] = indice + 1;
    }
  });
  return paginas;
}

const browser = await puppeteer.launch({
  executablePath: chrome,
  headless: true,
  args: ['--no-sandbox', '--disable-gpu']
});

try {
  const page = await browser.newPage();
  await page.goto(pathToFileURL(htmlPath).href, { waitUntil: 'load', timeout: 120000 });
  await page.evaluate(() => {
    const cover = document.querySelector('.portada');
    const toc = document.getElementById('TOC');
    const anchor = toc || document.body.firstElementChild;
    if (cover && anchor && anchor !== cover) {
      anchor.parentNode.insertBefore(cover, anchor);
    }
    document.querySelectorAll('#TOC a').forEach((link, index) => {
      const href = link.getAttribute('href') || '';
      if (!href.startsWith('#')) return;
      const id = decodeURIComponent(href.slice(1));
      const heading = document.getElementById(id);
      if (!heading) return;
      const mark = document.createElement('span');
      mark.className = 'toc-ancla';
      mark.textContent = `【${index}】`;
      heading.prepend(mark);
      link.dataset.tocIndex = String(index);
    });
  });

  const pdfOptions = {
    preferCSSPageSize: true,
    printBackground: true
  };
  const borrador = path.join(os.tmpdir(), `indice-${process.pid}.pdf`);
  await page.pdf({ ...pdfOptions, path: borrador });
  const paginas = leerPaginasDelIndice(borrador);
  fs.rmSync(borrador, { force: true });

  await page.evaluate((paginasPorIndice) => {
    document.querySelectorAll('.toc-ancla').forEach((mark) => mark.remove());
    document.querySelectorAll('#TOC a[data-toc-index]').forEach((link) => {
      const numero = paginasPorIndice[link.dataset.tocIndex];
      if (!numero) return;
      const pagina = document.createElement('span');
      pagina.className = 'toc-pagina';
      pagina.textContent = String(numero);
      link.append(pagina);
    });
  }, paginas);

  await page.pdf({ ...pdfOptions, path: pdfPath });
} finally {
  await browser.close();
}
