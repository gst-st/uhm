// GitHub Pages has no server-side redirect rules. Emit aliases after SSG,
// outside the document graph, navigation, search index and sitemap.
const {mkdir, readFile, writeFile} = require('node:fs/promises');
const {join} = require('node:path');
const moves = require('./document-moves.json');

const protocol = {
  'exp-2-1': 'replication-ready-tms-eeg', 'эксп-2-1': 'replication-ready-tms-eeg',
  'exp-4-1': 'stress-test', 'эксп-4-1': 'stress-test',
  'falsification': 'граница-валидации', 'фальсификация': 'граница-валидации',
};

module.exports = function documentMoves() {
  return {
    name: 'document-moves',
    async postBuild({outDir, baseUrl, i18n}) {
      const folder = join(outDir, 'docs/applied/research');
      await mkdir(folder, {recursive: true});
      const label = i18n.currentLocale === 'ru' ? 'Открыть главу' : 'Read the chapter';
      for (const [slug, target] of Object.entries({...moves, index: moves['measurement-protocol']})) {
        const [path, section = ''] = target.split('#');
        const html = await readFile(join(outDir, 'docs', path + '.html'), 'utf8');
        const fragments = slug === 'experimental-protocol' ? protocol : {};
        const ids = Array.from(html.matchAll(/\sid=(?:"([^"]+)"|'([^']+)'|([^\s>]+))/g),
          m => m[1] || m[2] || m[3]);
        for (const id of [section, ...Object.values(fragments)]) {
          if (id && !ids.includes(id)) throw new Error(`Missing destination ${path}#${id}`);
        }
        const url = baseUrl + 'docs/' + target;
        const page = `<!doctype html><html lang="${i18n.currentLocale}"><meta charset="utf-8">
<meta name="robots" content="noindex"><link rel="canonical" href="${url}">
<title>${label}</title>
<script>
const next = new URL(${JSON.stringify(url)}, location.origin);
next.search = location.search;
try {
  const key = decodeURIComponent(location.hash.slice(1));
  const aliases = ${JSON.stringify(fragments)};
  const id = Object.hasOwn(aliases, key) ? aliases[key] : key;
  if (${JSON.stringify(ids)}.includes(id)) next.hash = id;
} catch {}
location.replace(next.href);
</script>
<noscript><meta http-equiv="refresh" content="0; url=${url}"></noscript>
<a href="${url}">${label}</a></html>`;
        await writeFile(join(folder, slug + '.html'), page, {flag: 'wx'});
      }
    },
  };
};
