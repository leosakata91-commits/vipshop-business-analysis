import sqlite3
import unittest
from pathlib import Path
from tempfile import TemporaryDirectory

import build


class AnalysisTest(unittest.TestCase):
    def setUp(self):
        self.db = sqlite3.connect(':memory:')
        self.db.row_factory = sqlite3.Row
        self.addCleanup(self.db.close)
        self.raw = build.read_csv('disclosures')
        self.sources = build.read_csv('sources')

    def run_case(self):
        build.load(self.db, self.raw, self.sources)
        return build.analyze(self.db)

    def test_primary_precision(self):
        data = self.run_case()
        self.assertEqual(len(data['kpi']),14)
        r = next(r for r in data['kpi'] if r['period']=='2025Q1')
        self.assertEqual((r['source'],r['gmv_m']),('2025Q1',52380))

    def test_no_customer_double_count(self):
        d = self.run_case()
        nine = [r for r in d['kpi'] if r['period'].endswith('9M')]
        self.assertEqual(len(nine),3)
        self.assertTrue(all(r['customers_k'] is None for r in nine))
        self.assertEqual(nine[-1]['orders_k'],506800)
        self.assertAlmostEqual(nine[-1]['operating_margin'],5327279/71722957)

    def test_missing_quarter(self):
        self.raw.pop()
        with self.assertRaisesRegex(ValueError,'Missing observations'):
            self.run_case()

    def test_repeated_input(self):
        self.raw.append(self.raw[0])
        with self.assertRaisesRegex(ValueError,'duplicate'):
            self.run_case()

    def test_financial_identity(self):
        self.raw[-1]['cost']='1'
        with self.assertRaisesRegex(ValueError,'gross gap'):
            self.run_case()

    def test_cross_report_difference(self):
        self.raw[-2]['gmv_bn']='50'
        with self.assertRaisesRegex(ValueError,'repeat_gmv_m'):
            self.run_case()

    def test_rounding_control(self):
        checks = self.run_case()['audit']
        self.assertEqual(len(checks),170)
        self.assertEqual(sum(r['result']=='within_tolerance' for r in checks),20)
        self.assertEqual([r['difference'] for r in checks if r['rule']=='annual_orders_k'],[200,200])

    def test_signed_and_declining_quarters(self):
        a = self.run_case()['attribution'][-3:]
        self.assertEqual([r['orders_delta_k'] for r in a],[5400,-10600,-14600])
        self.assertAlmostEqual(sum(r['net_share'] for r in a),1)
        self.assertAlmostEqual(a[2]['net_share'],1460/1980)
        self.assertAlmostEqual(a[2]['decline_share'],1460/2520)
        self.assertEqual(a[0]['decline_share'],0)

    def test_adjustment(self):
        d = self.run_case()
        a = next(x for x in d['reconciliation'] if x['period']=='20269M')
        self.assertEqual(a['adjusted'],6270843)
        self.assertAlmostEqual(a['adjusted_yoy'],6270843/6631908-1)
        y = next(x for x in d['yoy'] if x['period']=='20269M')
        self.assertEqual(y['operating_delta'],90177)
        self.assertEqual(y['revenue_delta'],-1722811)

    def test_wrong_sbc(self):
        build.load(self.db,self.raw,self.sources)
        self.db.execute("UPDATE adjustments SET sbc=sbc+1 WHERE period='2026Q2'")
        with self.assertRaisesRegex(ValueError,'non_gaap'):
            build.audit(self.db)

    def test_export_matches_published_files(self):
        with TemporaryDirectory(dir=build.ROOT) as tmp:
            build.export(Path(tmp),self.run_case(),self.sources)
            for f in Path(tmp).iterdir():
                self.assertEqual(f.read_bytes(),(build.ROOT/'reports'/f.name).read_bytes(),f.name)


if __name__=='__main__':
    unittest.main()
