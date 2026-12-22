// Test the built EN/RU homepages with a real browser, including keyboard use.
// Run `npm run build` first. Optionally set HOMEPAGE_BROWSER_PATH to Chromium.
import assert from 'node:assert/strict';
import {createServer} from 'node:http';
import {readFile, stat, mkdir} from 'node:fs/promises';
import {resolve, dirname, extname, sep, join} from 'node:path';
import {fileURLToPath} from 'node:url';
import {chromium} from 'playwright-core';

const moves = JSON.parse(await readFile(new URL('../plugins/document-moves.json', import.meta.url), 'utf8'));

const root = resolve(process.env.UHM_BUILD_DIR || join(dirname(fileURLToPath(import.meta.url)), '../build'));
const types = {'.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css', '.json': 'application/json', '.svg': 'image/svg+xml', '.png': 'image/png', '.woff2': 'font/woff2', '.woff': 'font/woff', '.ttf': 'font/ttf', '.ico': 'image/x-icon'};
const screenshots = process.env.HOMEPAGE_SCREENSHOTS;
if (screenshots) await mkdir(screenshots, {recursive: true});
const server = createServer(async (req, res) => {
  try {
    const route = decodeURIComponent(new URL(req.url, 'http://localhost').pathname);
    let file = resolve(root, '.' + route);
    if (file !== root && !file.startsWith(root + sep)) {res.writeHead(403).end(); return;}
    if ((await stat(file).catch(() => null))?.isDirectory()) file = join(file, 'index.html');
    else if (!extname(file)) file += '.html';
    const body = await readFile(file);
    res.writeHead(200, {'content-type': types[extname(file)] || 'application/octet-stream'}).end(body);
  } catch {res.writeHead(404).end();}
});
await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
let browser;
try {
  browser = process.env.HOMEPAGE_BROWSER_PATH
    ? await chromium.launch({executablePath: process.env.HOMEPAGE_BROWSER_PATH})
    : await chromium.launch({channel: 'chrome'}).catch(() => chromium.launch());
  const base = `http://127.0.0.1:${server.address().port}`;
  for (const locale of ['en', 'ru']) {
    const docs = base + (locale === 'ru' ? '/ru/docs/' : '/docs/');
    const tab = await browser.newPage();
    for (const slug of ['intro', 'proofs/gap/fano-channel#two-inputs']) {
      const response = await tab.goto(docs + slug, {waitUntil: 'domcontentloaded'});
      assert.equal(response.status(), 200, docs + slug);
      const article = tab.locator('article').first();
      await article.locator('h1').first().waitFor();
      assert.doesNotMatch(await article.innerText(), /website\/research\//);
      assert.equal(await article.locator('a[href*="website/research/"]').count(), 0);
      if (slug === 'intro') {
        assert(await article.locator('a[href$="/docs/core/foundations/operational-processes"]').count());
      } else {
        assert.equal(await article.locator('#two-inputs').count(), 1);
        assert.equal(await article.locator('a[href$="/verification/operational-reconstruction/network/TripleIdentification.lean"]').count(), 1);
      }
    }
    const paths = {
      ...moves,
      '': moves['measurement-protocol'],
      'experimental-protocol#эксп-4-1': 'applied/coherence-cybernetics/measurement-protocol#stress-test',
      'gap-diagnostics#коррекция': 'applied/coherence-cybernetics/engineering-insights#коррекция',
      'reconstruction-identifiability#fiber-theorem': 'applied/coherence-cybernetics/reconstruction-identifiability#fiber-theorem',
    };
    for (const [slug, target] of Object.entries(paths)) {
      const from = new URL(docs + 'applied/research/' + slug);
      const to = new URL(docs + target);
      from.search = to.search = '?source=bookmark';
      const redirect = await tab.goto(from.href, {waitUntil: 'commit'});
      assert.equal(redirect.status(), 200, from.href);
      await tab.waitForURL(to.href, {waitUntil: 'domcontentloaded', timeout: 10000});
      await tab.locator('article h1').first().waitFor();
      if (to.hash) {
        const id = decodeURIComponent(to.hash.slice(1));
        assert(await tab.evaluate(key => !!document.getElementById(key), id), target);
      }
    }
    await tab.close();
    console.log(locale, Object.keys(paths).length, 'bookmark routes checked');
    for (const scenario of [
      {name: 'desktop-light', width: 1440, height: 1050, theme: 'light'},
      {name: 'desktop-dark', width: 1440, height: 1050, theme: 'dark'},
      {name: 'mobile-light', width: 390, height: 844, theme: 'light'},
      {name: 'narrow-dark', width: 320, height: 740, theme: 'dark'},
    ]) {
      const page = await browser.newPage({viewport: {width: scenario.width, height: scenario.height}, reducedMotion: 'reduce'});
      await page.addInitScript(theme => localStorage.setItem('theme', theme), scenario.theme);
      const errors = [];
      page.on('pageerror', error => errors.push(error.message));
      await page.goto(base + (locale === 'ru' ? '/ru/' : '/'), {waitUntil: 'networkidle'});
      const hero = page.getByTestId('ontology-explorer');
      await hero.waitFor();
      assert.match(await page.locator('main h1').innerText(), locale === 'ru' ? /От отношений/ : /From relations/);
      assert.equal(await page.locator('main h1').count(), 1);
      assert.equal(await page.locator('a[href*="/docs/applied/research/"]').count(), 0);
      const headlineSize = await page.locator('main h1').evaluate(el => parseFloat(getComputedStyle(el).fontSize));
      assert(headlineSize >= (scenario.width >= 1000 ? 48 : 32), `Global CSS collapsed the hero typography: ${headlineSize}px`);
      assert.equal(await page.locator('html').getAttribute('data-theme'), scenario.theme);
      const cards = page.getByTestId('corpus-card');
      const cardLinks = () => cards.evaluateAll(nodes => nodes.map(n => n.href));
      const initialLinks = await cardLinks();
      assert.equal(initialLinks.length, 14);
      assert.equal(new Set(initialLinks).size, initialLinks.length);
      assert.equal(await page.getByTestId('ontology-stage').getAttribute('data-animating'), 'false');
      assert.equal(await page.getByTestId('ontology-motion').isDisabled(), true);
      const metrics = async () => Promise.all(['purity', 'integration', 'reflection'].map(async key => Number((await page.getByTestId(`ontology-${key}`).innerText()).replace(',', '.'))));
      assert.deepEqual(await metrics(), [.357, 1.5, .4]);
      const layout = await page.evaluate(() => ({width: innerWidth, body: document.body.scrollWidth, root: document.documentElement.scrollWidth}));
      assert(layout.body <= layout.width + 1 && layout.root <= layout.width + 1, `Horizontal overflow: ${JSON.stringify(layout)}`);
      const links = await page.locator('main a[href]').evaluateAll(nodes => nodes.map(n => n.getAttribute('href')));
      assert(links.filter(link => link.includes('/docs/')).every(link => locale === 'ru' ? link.startsWith('/ru/docs/') : link.startsWith('/docs/')), `Wrong locale in links: ${locale}`);
      if (screenshots) {
        await page.screenshot({path: join(screenshots, `${locale}-${scenario.name}.png`), fullPage: true});
        await page.screenshot({path: join(screenshots, `${locale}-${scenario.name}-viewport.png`)});
        await hero.screenshot({style: ".navbar { visibility: hidden !important; }", path: join(screenshots, `${locale}-${scenario.name}-instrument.png`)});
      }
      // A later reader sees the same light after two flips. The latch
      // distinguishes "some flip" from "none", without counting flips.
      const late = page.getByTestId('trace-result');
      const inspect = async (on, mark) => {
        assert.equal(await late.getAttribute('data-on'), String(on));
        assert.equal(await late.getAttribute('data-mark'), String(mark));
      };
      await inspect(false, false);
      await page.getByTestId('with-mark').press('Enter');
      await inspect(false, true);
      const phases = page.getByTestId('trace').getByRole('group').last().getByRole('button');
      await phases.nth(0).click();
      await inspect(false, false);
      await phases.nth(1).press('Space');
      await inspect(true, true);
      await phases.nth(2).click();
      await inspect(false, true);
      await page.getByTestId('without-mark').click();
      await inspect(false, false);
      // Compare both orders against the integer countermodels.
      const answer = page.getByTestId('transport-result');
      for (const [rule, self, other] of [
        ['shift', [2, 2], [3, 3]], ['bend', [1, 2], [3, 4]], ['hidden', [2, 2], [3, 4]],
      ]) {
        await page.getByTestId('rule-' + rule).click();
        for (const [probe, expected] of [['self', self], ['other', other]]) {
          await page.getByTestId(probe).press('Enter');
          assert.deepEqual(await answer.evaluate(el => [+el.dataset.first, +el.dataset.second]), expected);
          assert((await page.evaluate(() => document.documentElement.scrollWidth)) <= scenario.width + 1);
        }
      }
      // Exact endpoint states via native keyboard interaction with the slider.
      const slider = page.getByTestId('ontology-slider');
      await slider.focus(); await slider.press('End');
      assert.deepEqual(await metrics(), [1, 6, .143]);
      await slider.press('Home');
      assert.deepEqual(await metrics(), [.143, 0, 1]);
      // A real and an imaginary coherence produce distinct valid readouts.
      await slider.press('End');
      await page.getByTestId('ontology-view-readout').click();
      assert.equal(await page.getByTestId('ontology-readout-plus').getAttribute('aria-live'), 'off');
      const probability = async key => Number((await page.getByTestId(`ontology-readout-${key}`).innerText()).replace(',', '.'));
      const total = (await probability('plus')) + (await probability('minus')) + (await probability('rest'));
      assert(Math.abs(total - 1) < .002, `Readout probabilities sum to ${total}`);
      const realProbability = await probability('plus');
      await page.getByTestId('ontology-readout-imaginary').click();
      assert(Math.abs((await probability('plus')) - realProbability) > .01, 'Changing the measurement setting must change this phase-sensitive readout');
      if (screenshots && scenario.name === 'desktop-light') await hero.screenshot({style: ".navbar { visibility: hidden !important; }", path: join(screenshots, `${locale}-readout.png`)});
      await slider.focus(); await slider.press('Home');
      await page.getByTestId('ontology-view-matrix').click();
      const entry = page.getByTestId('ontology-entry');
      assert.match(await entry.innerText(), /0[.,]000/);
      const matrixFocus = hero.locator('[data-cell="0-1"]');
      const cellBounds = await matrixFocus.locator('rect').first().boundingBox();
      assert(cellBounds.width >= 24 && cellBounds.height >= 24, 'Matrix cells must stay usable on narrow screens');
      await matrixFocus.focus(); await matrixFocus.press('ArrowDown');
      assert.equal(await hero.locator('[data-cell="1-1"]').getAttribute('aria-pressed'), 'true');
      const dictionary = page.getByTestId('semantic-matrix');
      assert.equal(await dictionary.locator('[data-semantic-cell="1-1"]').getAttribute('aria-pressed'), 'true');
      if (scenario.name === 'desktop-light') {
        // Every matrix cell must refer to the same ordered pair in
        // both views, including U and O. Check the displayed Fano
        // reversal law independently of the product calculation.
        const basis = 'ASDLEUO';
        const products = new Map();
        for (let i = 0; i < basis.length; ++i) {
          for (let j = 0; j < basis.length; ++j) {
            const key = i + '-' + j;
            const cell = dictionary.locator('[data-semantic-cell="' + key + '"]');
            const numeric = hero.locator('[data-cell="' + key + '"]');
            assert((await cell.getAttribute('aria-label')).startsWith('γ' + basis[i] + basis[j] + ':'));
            assert((await numeric.getAttribute('aria-label')).includes(basis[i] + ' ' + basis[j] + ':'));
            await cell.focus();
            await page.waitForFunction(k => document.querySelector('[data-cell="' + k + '"]').getAttribute('aria-pressed') === 'true', key);
            const formula = dictionary.locator('code');
            if (i === j) {
              assert.equal(await formula.count(), 0);
              continue;
            }
            const product = (await formula.textContent()).split(' = ')[1];
            assert.match(product, /^−?e[ASDLEUO]$/);
            assert(![basis[i], basis[j]].includes(product.at(-1)));
            if (i > j) {
              const reverse = products.get(j + '-' + i);
              assert.equal(product, reverse.startsWith('−') ? reverse.slice(1) : '−' + reverse);
            }
            products.set(key, product);
          }
        }
        assert.equal(products.size, 42);
      }
      const last = dictionary.locator('[data-semantic-cell="5-6"]');
      await last.click();
      assert.match(await last.getAttribute('aria-label'), /γUO/);
      assert.equal(await hero.locator('[data-cell="5-6"]').getAttribute('aria-pressed'), 'true');
      await matrixFocus.click();
      assert.equal(await dictionary.locator('[data-semantic-cell="0-1"]').getAttribute('aria-pressed'), 'true');
      await page.getByTestId('ontology-view-fano').click();
      assert.equal(await page.getByTestId('ontology-stage').getAttribute('data-view'), 'fano');
      await page.getByTestId('ontology-fano-node-O').waitFor();
      if (screenshots && scenario.name === 'desktop-light') await hero.screenshot({style: ".navbar { visibility: hidden !important; }", path: join(screenshots, `${locale}-fano.png`)});
      assert.equal(await hero.locator('[role="group"] button').count() > 7, true);
      // Interactive Stratified UHM Ontology Explorer (Strata A / B / C).
      const strata = page.getByTestId('strata-explorer');
      await strata.waitFor();
      await page.getByTestId('stratum-tab-B').click();
      assert.equal(await page.getByTestId('stratum-tab-B').getAttribute('aria-pressed'), 'true');
      assert.match(await page.getByTestId('stratum-detail').innerText(), /F-42/);
      await page.getByTestId('stratum-tab-C').click();
      assert.match(await page.getByTestId('stratum-detail').innerText(), /Regge|Редже/);
      const semantics = page.getByTestId('semantic-matrix');
      assert.equal(await semantics.locator('button[tabindex="0"]').count(), 1);
      const semanticSelected = semantics.locator('button[tabindex="0"]');
      await semanticSelected.focus(); await semanticSelected.press('ArrowDown');
      assert.equal(await semantics.locator('[data-semantic-cell="1-1"]').getAttribute('aria-pressed'), 'true');
      await page.keyboard.press('Tab');
      assert.equal(await semantics.evaluate(el => el.contains(document.activeElement)), false);
      await page.getByTestId('filter-physics').click();
      assert.equal(await page.getByTestId('corpus-card').count(), 2);
      await page.getByTestId('filter-dynamics').click();
      assert.equal(await cards.count(), 3);
      assert((await cardLinks()).includes(docs + 'core/foundations/continuation-goal#experiment'));
      await page.getByTestId('filter-methods').click();
      assert.equal(await cards.count(), 4);
      assert((await cardLinks()).includes(docs + 'core/dynamics/viability#panel'));
      await page.getByTestId('filter-all').click();
      assert.deepEqual(await cardLinks(), initialLinks);
      // A changed OS preference starts/stops motion; explicit pause survives it.
      await page.getByTestId('ontology-view-relations').click();
      await hero.scrollIntoViewIfNeeded();
      await page.emulateMedia({reducedMotion: 'no-preference'});
      await page.waitForFunction(() => document.querySelector('[data-testid="ontology-stage"]')?.dataset.animating === 'true');
      await page.getByTestId('ontology-motion').click();
      assert.equal(await page.getByTestId('ontology-stage').getAttribute('data-animating'), 'false');
      await page.emulateMedia({reducedMotion: 'reduce'});
      assert.deepEqual(errors, [], `${locale}/${scenario.name}: browser errors`);
      console.log(`PASS ${locale}/${scenario.name}: layout, locale, trace, transport, invariants, linked views, keyboard, filters, reduced motion`);
      await page.close();
    }
  }
} finally {
  if (browser) await browser.close();
  await new Promise(resolve => server.close(resolve));
}
