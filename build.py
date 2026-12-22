"""Build the offline Vipshop case from the checked-in IR disclosure snapshot."""
import csv
import json
import sqlite3
from decimal import Decimal
from pathlib import Path
from tempfile import TemporaryDirectory

ROOT = Path(__file__).resolve().parent
MONEY = ('product other_revenue revenue cost gross fulfillment marketing '
         'technology admin opex other_operating operating attributable').split()
FIELDS = ['orders_k', 'customers_k', 'gmv_m', *MONEY]
PERIODS = [f'{2024+i//4}Q{i%4+1}' for i in range(11)]


def read_csv(name):
    with (ROOT / 'data' / (name + '.csv')).open(encoding='utf-8-sig', newline='') as f:
        return list(csv.DictReader(f))


def require(condition, message):
    if not condition:
        raise ValueError(message)


def query(db, sql):
    return [dict(row) for row in db.execute(sql)]


def scale(value):
    scaled = Decimal(value) * 1000
    require(scaled == int(scaled), 'Loss of input precision')
    return int(scaled)


def load(db, records, sources, adjustments=None):
    expected = set(PERIODS[4:])
    require(len(sources) == len(expected) and {s['source'] for s in sources} == expected,
            'Unexpected set of disclosures')
    allowed = {(s, str(int(s[:4])-lag)+s[4:]) for s in expected for lag in (0, 1)}
    allowed.update({('2025Q4','2024FY'),('2025Q4','2025FY')})
    db.executescript("""
        PRAGMA foreign_keys=ON;
        CREATE TABLE sources(source TEXT PRIMARY KEY,published TEXT,url TEXT);
        CREATE TABLE raw(source TEXT REFERENCES sources(source), period TEXT,
        """ + ','.join(f'{k} INTEGER NOT NULL' for k in FIELDS) +
        ', PRIMARY KEY(source,period));')
    for s in sources:
        require(s['url'].startswith('https://ir.vip.com/'), 'Unknown source domain')
        db.execute('INSERT INTO sources VALUES (:source,:published,:url)', s)
    for r in records:
        key = r['source'], r['period']
        require(key in allowed, f'Unexpected or duplicate observation {key}')
        allowed.remove(key)
        values = [scale(r[k]) for k in ['orders_m','customers_m','gmv_bn']]
        values += [int(r[k]) for k in MONEY]
        require(min(values)>0, f'Unexpected nonpositive value for this snapshot: {key}')
        db.execute('INSERT INTO raw VALUES (' + ','.join('?' for _ in range(2+len(FIELDS))) +
                   ')', [*key, *values])
    require(not allowed, f'Missing observations: {allowed}')
    db.execute('''CREATE TABLE adjustments(source TEXT, period TEXT PRIMARY KEY,
               sbc INTEGER NOT NULL, adjusted INTEGER NOT NULL,
               FOREIGN KEY(source, period) REFERENCES raw(source, period))''')
    if adjustments is None:
        adjustments = read_csv('reconciliation')
    expected_pairs = {('2026Q'+str(i),str(year)+'Q'+str(i))
                      for i in (1,2,3) for year in (2025,2026)}
    require({(r['source'],r['period']) for r in adjustments} == expected_pairs,
            'Missing or unexpected adjustment')
    db.executemany('INSERT INTO adjustments VALUES (:source,:period,:sbc,:adjusted)', adjustments)
    db.executescript((ROOT/'sql/analysis.sql').read_text(encoding='utf-8'))


def audit(db):
    checks = []

    def check(period, rule, actual, benchmark, tolerance=0):
        diff = actual - benchmark
        checks.append(dict(period=period, rule=rule, actual=actual, benchmark=benchmark,
                           difference=diff, tolerance=tolerance,
                           result='exact' if diff == 0 else 'within_tolerance'))
        require(abs(diff) <= tolerance, f'{period}: {rule} gap {diff} > {tolerance}')

    for r in query(db, 'SELECT * FROM raw ORDER BY source,period'):
        key = r['source'] + '/' + r['period']
        check(key,'revenue',r['product']+r['other_revenue'],r['revenue'])
        check(key,'gross',r['revenue']-r['cost'],r['gross'])
        check(key,'opex',sum(r[k] for k in ['fulfillment','marketing','technology','admin']),r['opex'])
        check(key,'operating',r['gross']-r['opex']+r['other_operating'],r['operating'])

    q = {r['period']:r for r in query(db, 'SELECT * FROM quarters ORDER BY period')}
    require(list(q) == PERIODS, 'Calendar gap')
    for r in query(db, "SELECT * FROM raw WHERE period LIKE '2025Q%' AND source LIKE '2026%' ORDER BY period"):
        for field in FIELDS:
            check(r['period'], 'repeat_'+field, q[r['period']][field],r[field],
                  50 if field == 'gmv_m' else 0)
    for fy in query(db, "SELECT * FROM raw WHERE period LIKE '%FY' ORDER BY period"):
        year = fy['period'][:4]
        for field in FIELDS:
            if field == 'customers_k':
                continue
            total = sum(r[field] for p,r in q.items() if p.startswith(year))
            # Four quarterly figures plus one annual figure, each rounded independently.
            limit = 250 if field in ('orders_k','gmv_m') else 2
            check(fy['period'], 'annual_'+field, total, fy[field], limit)

    for y in query(db, 'SELECT * FROM yoy ORDER BY period'):
        check(y['period'],'revenue_bridge',y['product_delta']+y['other_revenue_delta'],y['revenue_delta'])
        check(y['period'],'operating_bridge',y['gross_delta']+y['other_operating_delta']+
              sum(v for k,v in y.items() if k.endswith('_effect')),y['operating_delta'])
    for r in query(db, 'SELECT * FROM reconciliation ORDER BY period'):
        check(r['period'],'non_gaap',r['operating']+r['sbc'],r['adjusted'])
    for year in ('2025','2026'):
        total = db.execute('SELECT orders_delta_k FROM yoy WHERE period=?',(year+'9M',)).fetchone()[0]
        diff = db.execute('SELECT SUM(orders_delta_k) FROM attribution WHERE period LIKE ?',
                          (year+'%',)).fetchone()[0]
        check(year+'9M','order_bridge',diff,total)
    return checks


def analyze(db):
    checks = audit(db)
    tables = {name:query(db, f'SELECT * FROM {name} ORDER BY period')
              for name in ['kpi','yoy','attribution','reconciliation']}
    tables['audit'] = checks
    return tables


def export(folder, tables, sources):
    for name,rows in tables.items():
        with (folder/(name+'.csv')).open('w',encoding='utf-8-sig',newline='') as f:
            writer = csv.DictWriter(f, fieldnames=list(rows[0]), lineterminator='\n')
            writer.writeheader()
            writer.writerows(rows)
    data = dict(sources=sources, **{k:v for k,v in tables.items() if k!='audit'})
    content = (ROOT/'dashboard.tpl').read_text(encoding='utf-8')
    payload = json.dumps(data,ensure_ascii=False,separators=(',',':')).replace('<',r'\u003c')
    (folder/'index.html').write_text(content.replace('__DATA__',payload),encoding='utf-8',newline='\n')


def main():
    sources = read_csv('sources')
    reports = ROOT/'reports'
    reports.mkdir(exist_ok=True)
    with TemporaryDirectory(dir=ROOT) as work:
        folder = Path(work)
        db = sqlite3.connect(folder/'vipshop.db')
        db.row_factory = sqlite3.Row
        try:
            load(db, read_csv('disclosures'), sources)
            tables = analyze(db)
            export(folder, tables, sources)
        finally:
            db.close()
        for path in folder.iterdir():
            path.replace((ROOT if path.suffix=='.db' else reports)/path.name)
    print(f"{len(PERIODS)} quarters, {len(tables['audit'])} checks passed.")
    for r in tables['yoy']:
        if r['period'].startswith('2026'):
            print(f"{r['period']}  Orders {r['orders_yoy']:+.2%}  Revenue {r['revenue_yoy']:+.2%}  "
                  f"Operating income {r['operating_yoy']:+.2%}  Attributable {r['attributable_yoy']:+.2%}")


if __name__ == '__main__':
    main()
