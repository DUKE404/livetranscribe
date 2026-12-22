#!/usr/bin/env python3
"""tool/strings.tsv -> lib/l10n/app_*.arb. Edit the TSV, never the ARB files."""
import json, pathlib, re, sys
root = pathlib.Path(__file__).resolve().parent.parent
rows = [l.split('\t') for l in (root/'tool/strings.tsv').read_text().splitlines() if l]
head, rows = rows[0], rows[1:]
bad = [r[0] for r in rows if len(r) != len(head)]
if bad: sys.exit(f'wrong number of columns: {bad}')
types = {'n': 'int', 's': 'String'}
for i, lang in enumerate(head[1:], 1):
    out = {'@@locale': lang}
    for r in rows:
        ph = re.findall(r'\{(\w+)\}', r[1])
        if sorted(re.findall(r'\{(\w+)\}', r[i])) != sorted(ph): sys.exit(f'{lang}/{r[0]}: placeholders differ')
        out[r[0]] = r[i]
        if ph and lang == 'en':
            out['@'+r[0]] = {'placeholders': {p: {'type': types[p]} for p in ph}}
    (root/f'lib/l10n/app_{lang}.arb').write_text(json.dumps(out, ensure_ascii=False, indent=1)+'\n')
print(len(rows), 'strings x', len(head)-1)
