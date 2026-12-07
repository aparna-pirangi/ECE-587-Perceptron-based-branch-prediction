#!/usr/bin/env python3

import csv,re,sys

from pathlib import Path
folder=Path(sys.argv[1]); rows=[]
for f in sorted(folder.glob('*.out')):
 s=f.read_text(errors='replace'); b,p,*tag=f.stem.split('_')
 def val(k):
  m=re.search(r'^'+re.escape(k)+r'\s+([\d.]+)',s,re.M)
  return float(m[1]) if m else None
 i,c,m,ipc,cyc=map(val,['sim_num_insn','conditional_count','conditional_misses','sim_IPC','sim_cycle'])
 if not (i and c and m is not None and ipc and cyc and 1000000<=i<=1000003 and 0<=m<=c) or re.search(r'fatal:|panic:|segmentation fault',s,re.I):
  print('Invalid or incomplete:',f,file=sys.stderr); continue
 st=re.search(r'storage_bits=(\d+)',s)
 bits=int(st[1]) if st else {'bimod':32768,'2lev':16397,'comb':28684}.get(p)
 rows.append(dict(benchmark=b,predictor=p,configuration='_'.join(tag),instructions=int(i),cycles=int(cyc),ipc=ipc,conditional_branches=int(c),misses=int(m),accuracy_pct=100*(1-m/c),miss_pct=100*m/c,mpki=1000*m/i,storage_bits=bits))
if not rows: sys.exit('No valid logs found')
with (folder/'summary.csv').open('w',newline='') as f:
 w=csv.DictWriter(f,fieldnames=rows[0]);w.writeheader();w.writerows(rows)
print(f'{len(rows)} valid runs: {folder}/summary.csv')
