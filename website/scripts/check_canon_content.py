"""Check both corpora for edition logs, ambiguous anchors and broken proof links.

Domain history, counterexamples and negative results are scientific material.
Only unambiguous edition-log constructs are rejected here; a status tag is
not itself an archive. Semantic claims are checked by the status kernel and proofs.
"""
from pathlib import Path
import re
import sys

SITE = Path(__file__).resolve().parents[1]
ROOTS = (SITE/'docs', SITE/'i18n/ru/docusaurus-plugin-content-docs/current')
HEADING_ID = re.compile(r'^ {0,3}#{1,6}[ \t]+.*\{#([^\s{}]+)\}[ \t]*$')
RETIRED = re.compile(r'website/research(?:/|\b)|/docs/(?:applied/)?research(?:[/#?)\s]|$)')
PROOF = re.compile(
    r'https://github\.com/gst-st/uhm/(blob|tree)/main/'
    r'(verification/operational-reconstruction(?:/[^\s)#?]*)?)')
EDITION = re.compile(
    r'<summary>\s*(?:historical (?:calculations|model)|archived (?:model|calculation)|'
    r'исторические (?:расч[её]ты|выкладки)|архивн(?:ая модель|ые расч[её]ты))'
    r'|^#{1,6}\s+(?:Historical links|Исторические ссылки)\s*$'
    r'|^\*{1,2}(?:Status history|История статуса):\*'
    r'|\b(?:an earlier version of this|в ранних версиях корпуса)\b', re.I)
errors = []
pages = 0
proofs = set()
def document_names(root):
    return {p.relative_to(root) for p in root.rglob('*') if p.suffix in ('.md', '.mdx')}


for missing in sorted(document_names(ROOTS[0]) ^ document_names(ROOTS[1])):
    errors.append(f'missing translation for {missing}')

for root in ROOTS:
    for path in sorted(root.rglob('*')):
        if path.suffix not in ('.md', '.mdx'):
            continue
        pages += 1
        fence = None
        anchors = {}
        for n, line in enumerate(path.read_text().splitlines(), 1):
            marker = re.match(r'^ {0,3}(`{3,}|~{3,})', line)
            if fence:
                if line.strip().rstrip(fence[0]) == '' and len(line.strip()) >= len(fence):
                    fence = None
            elif marker:
                fence = marker[1]
            elif heading := HEADING_ID.match(line):
                anchor = heading[1]
                first = anchors.setdefault(anchor, n)
                if first != n:
                    errors.append(f'{path.relative_to(SITE)}:{n}: duplicate #{anchor} (first at {first})')
            elif line.strip() == '$':
                errors.append(f'{path.relative_to(SITE)}:{n}: use $$ for display math')
            if EDITION.search(line):
                errors.append(f'{path.relative_to(SITE)}:{n}: edition history belongs in Git')
            if RETIRED.search(line):
                errors.append(f'{path.relative_to(SITE)}:{n}: retired research path')
            for kind, relative in PROOF.findall(line):
                target = SITE.parent / relative
                if not (target.is_file() if kind == 'blob' else target.is_dir()):
                    errors.append(f'{path.relative_to(SITE)}:{n}: missing {kind} {relative}')
                proofs.add(relative)
if errors:
    sys.exit('\n'.join(errors))
print(f'{pages} canon pages: no edition logs or retired paths, {len(proofs)} proof targets checked')
