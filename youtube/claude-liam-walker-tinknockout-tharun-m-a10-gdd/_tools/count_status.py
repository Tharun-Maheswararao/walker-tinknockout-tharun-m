#!/usr/bin/env python3
"""Count the status column of GDD.md's 'Status at A10' table (lines 44-82) at e29ac3c. Writes to stdout."""
import subprocess, re, collections
g = subprocess.run(['git', 'show', 'e29ac3c:GDD.md'], capture_output=True, text=True, check=True).stdout.splitlines()
rows = [(i + 1, l) for i, l in enumerate(g) if re.match(r'\| F\d', l) and 44 <= i + 1 <= 82]
c = collections.defaultdict(list)
for n, l in rows:
    cols = [x.strip() for x in l.strip('|').split('|')]; fid, st = cols[0], cols[2]
    if st.startswith('**Tested**'): k = 'Tested' + (' (qualified)' if st != '**Tested**' else '')
    elif st == '**Implemented**': k = 'Implemented'
    elif st == '**Human decision pending**': k = 'Human decision pending'
    elif st == '*Proposed*': k = 'Proposed'
    else: k = 'OTHER: ' + st
    c[k].append(fid)
print('# Status column of GDD.md (e29ac3c), table rows F01-F34 and F19b; _tools/count_status.py')
print('rows', len(rows))
for k, v in c.items(): print(f'{k}: {len(v)}  {" ".join(v)}')
print('Tested total:', len(c['Tested']) + len(c['Tested (qualified)']))
