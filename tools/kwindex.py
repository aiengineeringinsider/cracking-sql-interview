import re,glob,collections
KW = """SELECT;DISTINCT;DISTINCT ON;WHERE;BETWEEN;LIKE;ILIKE;NOT IN;IS NULL;IS DISTINCT FROM;ORDER BY;LIMIT;OFFSET;FETCH FIRST;WITH TIES;CASE;COALESCE;NULLIF;CAST;
COUNT;SUM;AVG;MIN;MAX;GROUP BY;HAVING;GROUPING SETS;ROLLUP;CUBE;GROUPING;STRING_AGG;ARRAY_AGG;FILTER;PERCENTILE_CONT;PERCENTILE_DISC;STDDEV;VARIANCE;CORR;
INNER JOIN;LEFT JOIN;RIGHT JOIN;FULL OUTER JOIN;CROSS JOIN;USING;NATURAL JOIN;LATERAL;UNION;UNION ALL;INTERSECT;EXCEPT;EXISTS;NOT EXISTS;ANY;
WITH RECURSIVE;OVER;PARTITION BY;ROW_NUMBER;RANK;DENSE_RANK;NTILE;LAG;LEAD;FIRST_VALUE;LAST_VALUE;NTH_VALUE;ROWS BETWEEN;RANGE BETWEEN;UNBOUNDED PRECEDING;PERCENT_RANK;CUME_DIST;QUALIFY;
UPPER;LOWER;TRIM;CONCAT;CONCAT_WS;SUBSTRING;REPLACE;LENGTH;POSITION;SPLIT_PART;REGEXP_REPLACE;DATE_TRUNC;EXTRACT;AGE;INTERVAL;CURRENT_DATE;CURRENT_TIMESTAMP;TO_CHAR;ROUND;CEIL;FLOOR;ABS;MOD;
CREATE TABLE;ALTER TABLE;DROP TABLE;TRUNCATE;PRIMARY KEY;FOREIGN KEY;UNIQUE;NOT NULL;DEFAULT;CHECK;INSERT;UPDATE;DELETE;MERGE;RETURNING;ON CONFLICT;BEGIN;COMMIT;ROLLBACK;SAVEPOINT;CREATE TABLE AS;CREATE VIEW;MATERIALIZED VIEW;
EXPLAIN;EXPLAIN ANALYZE;CREATE INDEX;INCLUDE;GENERATE_SERIES;UNNEST;JSONB;FOR UPDATE;SKIP LOCKED;CREATE FUNCTION;CREATE PROCEDURE;GRANT;REVOKE;CREATE POLICY;CREATE STATISTICS;VACUUM;VACUUM FULL;EXCLUDE;GENERATED ALWAYS AS IDENTITY;pg_stat_statements;pg_stat_activity;pg_blocking_pids;daterange"""
kws=[k.strip() for k in KW.replace('\n','').split(';') if k.strip()]
def norm(t):
    t=t.replace(r'\_','_').replace(r'\textbackslash','\\').replace(r'\&','&').replace(r'\%','%').replace('\\{','{').replace('\\}','}')
    return t
def pattern(k):
    # word-boundary, multi-space tolerant
    body=r'\s+'.join(re.escape(w) for w in k.split())
    if re.fullmatch(r'[A-Z ]+', k) and len(k)<=5:   # short upper keywords: exact upper case
        return re.compile(r'(?<![A-Za-z_])'+body+r'(?![A-Za-z_])')
    flags=0 if k.isupper() and '_' not in k else re.I
    return re.compile(r'(?<![A-Za-z_])'+body+r'(?![A-Za-z_])', flags)
pats={k:pattern(k) for k in kws}
def esc(k): return k.replace('_',r'\_')
def strip_listings(t): return re.sub(r'\\begin\{lstlisting\}.*?\\end\{lstlisting\}', '', t, flags=re.S)
files=sorted(glob.glob('chapters/chapter_*.tex'))
secs=[]  # (file, start, end, title, codes)
for f in files:
    s=open(f).read()
    starts=[m.start() for m in re.finditer(r'^\\section\{', s, re.M)]
    for i,st in enumerate(starts):
        en=starts[i+1] if i+1<len(starts) else len(s)
        txt=s[st:en]; title=re.match(r'\\section\{(.*)\}', txt).group(1)
        prose=strip_listings(txt)
        codes=[norm(c) for c in re.findall(r'\\code\{((?:[^{}]|\{[^{}]*\})*)\}', prose)]
        secs.append((f,st,title,codes))
hits=collections.defaultdict(list)
for idx,(f,st,title,codes) in enumerate(secs):
    tnorm=norm(title)
    for k,p in pats.items():
        in_title=bool(p.search(tnorm))
        in_code=any(p.search(c) for c in codes)
        if in_title or in_code: hits[k].append((idx,in_title))
plan=collections.defaultdict(list)
for k,lst in hits.items():
    titled=[i for i,t in lst if t]
    if len(lst)>=22:
        chosen=[(i,True) for i in titled] or [(i,False) for i,_ in lst[:3]]
    else:
        chosen=lst
    for i,t in chosen:
        plan[i].append(r'\index{%s%s}'%(esc(k), '|textbf' if t else ''))
# apply per file from end to start
byfile=collections.defaultdict(list)
for i,entries in plan.items():
    f,st,_,_=secs[i]; byfile[f].append((st,entries))
total=0
for f,items in byfile.items():
    s=open(f).read()
    for st,entries in sorted(items, reverse=True):
        # insert after section line and following \label line if present
        m=re.match(r'\\section\{.*\}\n(\\label\{[^}]*\}\n)?', s[st:])
        pos=st+m.end()
        s=s[:pos]+''.join(entries)+'\n'+s[pos:]
        total+=len(entries)
    open(f,'w').write(s)
print('entries',total,'keywords',len(hits), 'missing', [k for k in kws if k not in hits])
