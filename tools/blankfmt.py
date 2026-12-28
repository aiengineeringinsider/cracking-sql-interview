import re,sys
p=sys.argv[1]; apply=len(sys.argv)>2
s=open(p).read()
out=[];last=0;report=[]
for m in re.finditer(r"(\\begin\{lstlisting\}\[style=text\]\n)(.*?)(\\end\{lstlisting\})", s, re.S):
    lines=m.group(2).split('\n')
    sis=[i for i,l in enumerate(lines) if '+' in l and re.fullmatch(r'-+(\+-+)+', l.strip())]
    if not sis: continue
    si=sis[0]; sep=lines[si]; widths=[len(x) for x in sep.split('+')]; ncol=len(widths)
    rows=[]; j=si+1
    while j<len(lines) and lines[j].strip() and not re.match(r'^\(\d+ rows?\)',lines[j].strip()) and lines[j].strip()!='...':
        rows.append(j); j+=1
    def cells(l):
        parts=l.split('|')
        while len(parts)<ncol: parts.append(' '*widths[len(parts)])
        return parts
    blank_any=any(any(not c.strip() for c in cells(lines[r])[:ncol]) for r in rows)
    if not blank_any: continue
    # alignment: right if a nonblank cell has leading pad > 1
    align=[]
    for c in range(ncol):
        kind=None
        for r in rows:
            v=cells(lines[r])[c]
            if v.strip():
                lead=len(v)-len(v.lstrip())
                kind = 'R' if lead>1 or (re.fullmatch(r'-?[\d.,:]+', v.strip()) and lead>=1 and len(v)-len(v.rstrip())<=1) else 'L'
                if re.fullmatch(r'-?[\d.,]+', v.strip()): kind='R'
                break
        align.append(kind)
    hdr=lines[si-1].split('|'); hnames=[h.strip() for h in hdr]
    vals=[[cells(lines[r])[c] for c in range(ncol)] for r in rows]
    conv=[]; skipped=[]
    for ri,row in enumerate(vals):
        for c in range(ncol):
            if not row[c].strip():
                if align[c]=='R': conv.append((ri,c))
                else: skipped.append((lines[rows[ri]],c,align[c]))
    if not conv:
        report.append(('SKIP-TEXT', skipped[:2])); continue
    neww=[max(widths[c]-2, len(hnames[c]) if c<len(hnames) else 0, max((len(vals[ri][c].strip()) for ri in range(len(vals))), default=0), 6 if any(cc==c for _,cc in conv) else 0) for c in range(ncol)]
    if any(neww[c]!=widths[c]-2 for c in range(ncol)):
        # header recenter
        parts=[]
        for c in range(ncol):
            t=hnames[c]; w=neww[c]; tot=w-len(t); l=tot//2
            parts.append(' '+' '*l+t+' '*(tot-l)+' ')
        lines[si-1]='|'.join(parts); lines[si]='+'.join('-'*(w+2) for w in neww)
    for ri,r in enumerate(rows):
        parts=[]
        for c in range(ncol):
            v=vals[ri][c].strip()
            if (ri,c) in conv: v='[null]'
            w=neww[c]
            parts.append(' '+(v.rjust(w) if align[c]=='R' else v.ljust(w))+' ')
        lines[r]='|'.join(parts).rstrip() if False else '|'.join(parts)
    report.append(('CONV',len(conv),skipped[:2]))
    out.append(s[last:m.start(2)]); out.append('\n'.join(lines)); last=m.end(2)
out.append(s[last:])
if apply: open(p,'w').write(''.join(out))
for r in report: print(r)
