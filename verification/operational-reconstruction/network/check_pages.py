"""Compare new EN/RU proof links, equation tokens and anchors against both published HTML trees."""
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import unquote, urljoin, urlsplit
import os
import re

SITE=Path(__file__).resolve().parents[3]/'website'
PAGES=('core/foundations/bond-genesis', 'core/foundations/law-selection', 'core/foundations/from-action-to-physics', 'reference/premises',
       'core/foundations/first-event', 'core/foundations/continuation-goal', 'core/foundations/axiom-septicity',
       'core/dynamics/viability', *('core/structure/dimension-' + axis for axis in 'asdleou'),
       'proofs/gap/fano-channel', 'proofs/gap/triple-stability', 'core/foundations/selective-symmetry', 'consciousness/overview',
       'applied/coherence-cybernetics/axiomatics', 'applied/coherence-cybernetics/introduction', 'applied/coherence-cybernetics/sensorimotor',
       'applied/coherence-cybernetics/model-theory', 'consciousness/foundations/phenomenal-distinction','networks/reference-comparison','proofs/physics/physics-correspondence','core/foundations/operational-processes','physics/overview','networks/three-node-transport','geometry/response-metric','reference/network-results',
       'consciousness/empirical/practice-and-report','networks/cycle-observations','geometry/network-scales','geometry/common-limit',
       'consciousness/empirical/breath-observers','consciousness/empirical/practice-models')

class Page(HTMLParser):
    def __init__(self):
        super().__init__()
        self.ids=set()
        self.headings=[]
        self.active=None
    def handle_starttag(self,tag,attrs):
        attrs=dict(attrs)
        if attrs.get('id'):
            self.ids.add(attrs['id'])
        if tag in ('h1','h2'):
            self.active=[]
    def handle_endtag(self,tag):
        if self.active is not None and tag in ('h1','h2'):
            self.headings.append(''.join(self.active))
            self.active=None
    def handle_data(self,text):
        if self.active is not None:
            self.active.append(text)

def scope(text):
    # Compare all math and status labels. Only translate complete prose
    # labels in TeX and the corpus's paired status codes inside backticks.
    for ru,en in [('для каждого ', 'for every '), ('репер', 'frame'),
                  ('часовое расширение', 'clock extension'), ('закон наблюдения', 'observation law')]:
        text=text.replace(r'\text{'+ru+'}',r'\text{'+en+'}')
    def code(match):
        value=match[1]
        for ru,en in [('О','D'), ('Т','T'), ('П','P'), ('И','I'), ('Г','H')]:
            value=value.replace('['+ru+']','['+en+']')
        return value
    return (re.findall(r'\{#([^}]+)\}',text),
            re.findall(r'\]\(([^)]+)\)',text),
            re.findall(r'\$\$(.+?)\$\$|(?<!\$)\$([^\n$]+)\$(?!\$)',text,re.S),
            [code(m) for m in re.finditer(r'`([^\n`]+)`',text)])

class Article(HTMLParser):
    """Resolve links from the rendered article, excluding the navigation menus."""
    def __init__(self, route):
        super().__init__()
        self.route = route
        self.ids = set()
        self.links = []
        self.articles = 0
        self.depth = 0

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        anchor = attrs.get('id')
        if anchor:
            if anchor in self.ids:
                raise ValueError(f'{self.route}: duplicate id {anchor}')
            self.ids.add(anchor)
        if tag == 'article':
            self.depth += 1
            self.articles += 1
        if self.depth and tag == 'a' and attrs.get('href'):
            target = urlsplit(urljoin(self.route, attrs['href']))
            if not target.netloc and re.match(r'^/(?:ru/)?docs/', target.path):
                self.links.append((unquote(target.path).rstrip('/'), unquote(target.fragment)))

    def handle_endtag(self, tag):
        if tag == 'article':
            self.depth -= 1


def check_document_links(build):
    # Skip the many thousands of KaTeX layout tags without IDs.
    tags = re.compile(r'</?article\b[^>]*>|<a\b[^>]*>|<[a-zA-Z][^>]*\sid=[^>]*>')
    routes = {}
    for locale, docs in [('', 'docs'), ('ru', 'i18n/ru/docusaurus-plugin-content-docs/current')]:
        count = 0
        for path in (build/locale/'docs').rglob('*.html'):
            route = '/' + path.relative_to(build).with_suffix('').as_posix().removesuffix('/index')
            view = Article(route)
            view.feed(''.join(tags.findall(path.read_text())))
            view.close()
            if view.articles:
                if view.depth or route in routes:
                    raise ValueError(f'{route}: unclosed article or duplicate route')
                routes[route] = view
                count += 1
        expected = sum(f.suffix in ('.md', '.mdx') for f in (SITE/docs).rglob('*'))
        if not expected or count != expected:
            raise ValueError(f'{docs}: {expected} sources, {count} rendered articles')
    total = 0
    for source, view in routes.items():
        for target, anchor in view.links:
            if target not in routes or (anchor and anchor not in routes[target].ids):
                raise ValueError(f'{source}: unresolved {target}#{anchor}')
            total += 1
    print(len(routes), 'articles,', total, 'internal links verified')


def main():
    check_document_links(Path(os.environ.get('UHM_BUILD_DIR', SITE/'build')))
    for name in PAGES:
        pair=[]
        for locale,docs in [('',SITE/'docs'),('ru',SITE/'i18n/ru/docusaurus-plugin-content-docs/current')]:
            src=(docs/(name+'.md')).read_text()
            if name == 'proofs/gap/fano-channel':
                # The paired theorem has a stable anchor inside two longer chapters.
                marker = '{#two-inputs}'
                if src.count(marker) != 1:
                    raise ValueError(f'{locale}/{name}: missing or duplicate theorem')
                src = marker + src.split(marker)[1].split('\n## ')[0]
            spec=scope(src)
            pair.append(spec)
            build=Path(os.environ.get('UHM_BUILD_DIR', SITE/'build'))/locale/'docs'
            html=build/(name+'.html')
            if not html.is_file():
                html=build/name/'index.html'
            view=Page()
            view.feed(html.read_text())
            if not view.headings or not set(spec[0])<=view.ids:
                raise ValueError((html,spec[0],view.headings))
        if pair[0]!=pair[1]:
            raise ValueError('localization differs in mathematics, anchors, links or declaration names: '+name)
        print(name,'EN/RU verified')
    print(len(PAGES),'verified source/rendered locale pairs')
if __name__=='__main__':
    main()
