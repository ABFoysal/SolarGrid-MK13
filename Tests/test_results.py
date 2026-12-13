"""Validate exported results without MATLAB. Does not simulate the plant."""
import csv,math,statistics,unittest,zipfile
from pathlib import Path
ROOT = Path(__file__).resolve().parents[1]

def read(name):
    with open(ROOT / 'Results' / name) as f:return [{k:float(v) for k,v in row.items()} for row in csv.DictReader(f)]

class Study(unittest.TestCase):
    def test_sweep(self):
        rows=read('sweep.csv')
        self.assertEqual(len(rows),6)
        self.assertEqual({(r['switching'],r['sun_pu']) for r in rows},
                         {(s,g) for s in (0,1) for g in (.6,.8,1)})
        for r in rows:
            # Locate peak independently by scanning the I-V curve at 10 mV resolution.
            peak=max(v*max(0,10.5*(r['sun_pu']-(v/120)**18)) for v in (k/100 for k in range(12001)))
            self.assertAlmostEqual(r['ideal_mpp_W'],peak,delta=.001)
            self.assertAlmostEqual(r['tracking'],r['pv_W']/peak,places=6)
            self.assertAlmostEqual(r['efficiency'],r['output_W']/r['pv_W'])
            self.assertTrue(.97<r['tracking']<=1 and .90<r['efficiency']<1 and 0<r['peak_A']<25)
    def test_average(self):
        sweep=read('sweep.csv')
        for m in (0,1):
            rows=read(f'averages{m}.csv')
            self.assertEqual([r['start_ms'] for r in rows],list(range(600)))
            self.assertTrue(all(math.isfinite(x) for r in rows for x in r.values()))
            for start,g in ((220,1),(520,.6)):
                group=rows[start:start+80]
                reference=next(r for r in sweep if r['switching']==m and r['sun_pu']==g)
                for key in ('pv_W','output_W'):
                    self.assertAlmostEqual(statistics.mean(r[key] for r in group),reference[key],delta=2)
    def test_archive(self):
        with zipfile.ZipFile(ROOT / 'MATLAB' / 'SolarGrid.slx') as z:self.assertIsNone(z.testzip())
