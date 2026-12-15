import unittest, tempfile, sys, json, subprocess, hashlib
from pathlib import Path
from unittest.mock import patch
import xml.etree.ElementTree as ET
import main

class Repository(unittest.TestCase):
    def test_shell_syntax(self):
        for p in main.ROOT.rglob("*.sh"):
            with self.subTest(path=p):
                subprocess.run(["bash","-n",str(p)],check=True)
    def test_assets(self):
        for p in main.ROOT.rglob("*.svg"):
            with self.subTest(path=p):
                ET.parse(p)
        for p in (main.ROOT/"design").glob("*.json"):
            json.loads(p.read_text())
    def test_migration_ids(self):
        import re
        names=sorted(p.name for p in (main.ROOT/"migrations").glob("*.sh"))
        self.assertTrue(names)
        self.assertTrue(all(re.fullmatch(r"[0-9]{3}_[a-z0-9_]+\.sh",n) for n in names))
        self.assertEqual(len(names),len(set(n[:3] for n in names)))

class Journal(unittest.TestCase):
    def setUp(self):
        self.tmp=tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root=Path(self.tmp.name)
        self.state=self.root/"state"
        self.migrations=self.root/"migrations"
        self.migrations.mkdir()
        self.addCleanup(patch.stopall)
        patch.object(main,"ROOT",self.root).start()
        patch.object(main,"STATE",self.state).start()
        patch.object(main.os,"geteuid",return_value=1000).start()
        original=Path.read_text
        def read(p,*a,**kw):
            if str(p)=="/etc/os-release": return 'ID=debian\nVERSION_ID="13"\n'
            return original(p,*a,**kw)
        patch.object(Path,"read_text",read).start()
    def migration(self,name,body):
        p=self.migrations/name
        p.write_text(body+"\n")
        return p
    def run_main(self,*args):
        with patch.object(sys,"argv",["main.py",*args]):
            main.main()
    def journal(self):
        return json.loads((self.state/"journal.json").read_text())
    def test_order_and_repeat(self):
        self.migration("002_b.sh","echo b >> order")
        self.migration("001_a.sh","echo a >> order")
        self.run_main()
        self.run_main()
        self.assertEqual((self.root/"order").read_text(),"a\nb\n")
        self.assertEqual(len(self.journal()),2)
    def test_dry_run(self):
        self.migration("001_a.sh","touch executed")
        self.run_main("--dry-run")
        self.assertFalse((self.root/"executed").exists())
        self.assertFalse((self.state/"journal.json").exists())
    def test_failure_retry(self):
        self.migration("001_a.sh","echo a >> order")
        self.migration("002_b.sh","test -f ready")
        self.migration("003_c.sh","echo c >> order")
        with self.assertRaises(subprocess.CalledProcessError): self.run_main()
        self.assertEqual(list(self.journal()),["001_a.sh"])
        (self.root/"ready").touch()
        self.run_main()
        self.assertEqual((self.root/"order").read_text(),"a\nc\n")
    def test_checksum(self):
        p=self.migration("001_a.sh","true")
        self.run_main()
        self.assertEqual(self.journal()[p.name],hashlib.sha256(p.read_bytes()).hexdigest())
        p.write_text("false")
        with self.assertRaises(SystemExit): self.run_main()
    def test_duplicate_ids(self):
        self.migration("001_a.sh","true")
        self.migration("001_b.sh","true")
        with self.assertRaises(SystemExit): self.run_main()
    def test_syntax_preflight(self):
        self.migration("001_a.sh","touch executed")
        self.migration("002_b.sh","if")
        with self.assertRaises(subprocess.CalledProcessError): self.run_main()
        self.assertFalse((self.root/"executed").exists())
