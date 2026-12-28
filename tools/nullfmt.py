import re,sys
p=sys.argv[1]; old_tok=sys.argv[2]; new_tok=sys.argv[3]
s=open(p).read()
blocks=list(re.finditer(r"(\\begin\{lstlisting\}\[style=text\]\n)(.*?)(\\end\{lstlisting\})", s, re.S))
changed=0
out=[];last=0
for m in blocks:
    body=m.group(2); lines=body.split('\n')
    # find table: header line, separator line of -+-
    try:
        si=next(i for i,l in enumerate(lines) if re.match(r'^-+(\+-+)*-*\s*$', l.strip()) and '+' in l or re.match(r'^-{3,}\s*$',l.strip()))
    except StopIteration:
        continue
    hdr=lines[si-1]; sep=lines[si]
    rows=[]; j=si+1
    while j<len(lines) and lines[j].strip() and not re.match(r'^\(\d+ rows?\)',lines[j].strip()) and lines[j].strip()!='...':
        rows.append(j); j+=1
    if not any(re.search(r'(^|\|)\s*'+re.escape(old_tok)+r'\s*(\||$)', lines[r]) for r in rows):
        continue
    widths=[len(x) for x in sep.split('+')]
    def cells(l):
        parts=l.split('|'); return parts
    hcells=cells(hdr); ncol=len(widths)
    # alignment per column from non-null cells
    align=[]
    for c in range(ncol):
        right=False
        for r in rows:
            pc=cells(lines[r])
            if c>=len(pc): continue
            v=pc[c]
            if v.strip() and v.strip()!=old_tok:
                lead=len(v)-len(v.lstrip()); trail=len(v)-len(v.rstrip())
                right = lead>trail+0 and lead>1
                break
        align.append(right)
    vals=[[ (cells(lines[r])[c].strip() if c<len(cells(lines[r])) else '') for c in range(ncol)] for r in rows]
    vals=[[ (new_tok if v==old_tok else v) for v in row] for row in vals]
    hnames=[h.strip() for h in hcells]
    neww=[max([widths[c]-2, len(hnames[c])]+[len(row[c]) for row in vals]) for c in range(ncol)]
    def fmt_hdr():
        parts=[]
        for c in range(ncol):
            w=neww[c]; t=hnames[c]; total=w-len(t); left=total//2; right=total-left
            parts.append(' '+' '*left+t+' '*right+' ')
        return '|'.join(parts)
    def fmt_row(row):
        parts=[]
        for c in range(ncol):
            w=neww[c]; v=row[c]
            parts.append(' '+(v.rjust(w) if align[c] else v.ljust(w))+' ')
        return '|'.join(parts)
    lines[si-1]=fmt_hdr(); lines[si]='+'.join('-'*(w+2) for w in neww)
    for k,r in enumerate(rows): lines[r]=fmt_row(vals[k])
    newbody='\n'.join(lines)
    out.append(s[last:m.start(2)]); out.append(newbody); last=m.end(2); changed+=1
out.append(s[last:])
open(p,'w').write(''.join(out)); print('blocks changed',changed)
