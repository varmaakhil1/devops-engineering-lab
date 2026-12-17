import os,subprocess,sys,time,http.client,unittest
class Test(unittest.TestCase):
    def test_recovery(self):
        for fault,ready,status in [("normal",200,200),("unready",503,200),("dependency",200,502),("slow",200,503),("crash",0,0),("normal",200,200)]:
            p=subprocess.Popen([sys.executable,"app.py"],env=dict(os.environ,FAULT=fault,BIND="127.0.0.1"))
            try:
                if fault=="crash":
                    self.assertEqual(p.wait(timeout=5),1)
                    continue
                def get(path):
                    c=http.client.HTTPConnection("127.0.0.1",8080,timeout=2)
                    c.request("GET",path)
                    r=c.getresponse()
                    return r.status,r.read().decode()
                for _ in range(60):
                    try:
                        self.assertEqual(get("/live")[0],200)
                        break
                    except OSError:
                        time.sleep(.05)
                self.assertIsNone(p.poll())
                self.assertEqual(get("/ready")[0],ready)
                start=time.monotonic()
                self.assertEqual(get("/")[0],status)
                if fault=="slow":
                    self.assertGreater(time.monotonic()-start,.3)
                self.assertIn("lab_errors_total "+str(int(status>=500)),get("/metrics")[1])
            finally:
                if p.poll() is None:p.terminate()
                p.wait(timeout=5)
