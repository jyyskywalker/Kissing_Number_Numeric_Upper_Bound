"""Small integrity/overwrite controls; no mathematical certificate verification."""
import gzip, hashlib, json, pathlib, shutil, subprocess, sys, tempfile, unittest
ROOT=pathlib.Path(__file__).resolve().parent
class TransportTests(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory();self.root=pathlib.Path(self.tmp.name)
        shutil.copyfile(ROOT/'prepare_witness.py',self.root/'prepare_witness.py')
        self.raw=b'exact rational witness fixture\n1/2\n'
        self.asset=self.root/'fixture.gz';self.asset.write_bytes(gzip.compress(self.raw,mtime=0))
        self.meta={'witness':{'bytes':len(self.raw),'sha256':hashlib.sha256(self.raw).hexdigest()},'release_asset':{'bytes':self.asset.stat().st_size,'sha256':hashlib.sha256(self.asset.read_bytes()).hexdigest()}}
        self.save()
    def tearDown(self): self.tmp.cleanup()
    def save(self): (self.root/'artifact.json').write_text(json.dumps(self.meta))
    def run_prepare(self):
        return subprocess.run([sys.executable,str(self.root/'prepare_witness.py'),str(self.asset)],text=True,capture_output=True)
    def test_roundtrip_and_idempotent(self):
        a=self.run_prepare();self.assertEqual(a.returncode,0,a.stderr)
        self.assertEqual((self.root/'data/certificate.txt').read_bytes(),self.raw)
        self.assertIn('WITNESS_ALREADY_PRESENT_SHA256_OK',self.run_prepare().stdout)
    def test_wrong_asset_rejected(self):
        self.asset.write_bytes(b'corrupted');self.assertNotEqual(self.run_prepare().returncode,0)
        self.assertFalse((self.root/'data/certificate.txt').exists())
    def test_existing_output_preserved(self):
        p=self.root/'data/certificate.txt';p.parent.mkdir();p.write_bytes(b'private existing data')
        self.assertNotEqual(self.run_prepare().returncode,0);self.assertEqual(p.read_bytes(),b'private existing data')
    def test_bad_decompressed_digest_rejected(self):
        self.meta['witness']['sha256']='0'*64;self.save()
        self.assertNotEqual(self.run_prepare().returncode,0);self.assertFalse((self.root/'data/certificate.txt').exists())
    def test_bad_crc_rejected_even_with_matching_asset_sha(self):
        buf=bytearray(self.asset.read_bytes());buf[-8]^=1;self.asset.write_bytes(buf)
        self.meta['release_asset']['sha256']=hashlib.sha256(buf).hexdigest();self.save()
        self.assertNotEqual(self.run_prepare().returncode,0);self.assertFalse((self.root/'data/certificate.txt').exists())
if __name__=='__main__':unittest.main()
