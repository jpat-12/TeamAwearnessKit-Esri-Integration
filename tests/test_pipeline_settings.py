"""Run with: python3 -m unittest discover -s tests"""
import json
import os
import pathlib
import re
import subprocess
import sys
import tempfile
import unittest
from unittest import mock

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.dont_write_bytecode = True
sys.path.insert(0, str(ROOT / "python-files"))
import tak_esri_env  # noqa: E402

SURVEY = (
    "objectid,geometry,select_a_waypoint_of_what_you_a,CreationDate,mission_number,sortie_number,"
    "team_leader_name,team_leader_capid,team_callsign\n"
    "1,POINT (-150.0 10.0),Staging,1704067200000,TEST,1,Test Leader,000000,TEST-CALLSIGN\n"
)
COT = (
    '<event uid="TEST-1" type="a-f-G" how="m-g" time="t" start="t" stale="t">'
    '<point lat="10.0" lon="-150.0" hae="0" ce="1" le="1"/>'
    '<detail><contact callsign="TEST-CALLSIGN"/></detail></event>\n'
)


class FakeItem:
    def __init__(self):
        self.calls = []

    def share(self, **kwargs):
        self.calls.append(kwargs)


class SettingsTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.settings = pathlib.Path(self.tmp.name, "tak-esri.env")
        for patch in (mock.patch.object(tak_esri_env, "SETTINGS_FILE", str(self.settings)),
                      mock.patch.dict(os.environ)):
            patch.start()
            self.addCleanup(patch.stop)
        os.environ.pop("TAK_ESRI_DATA_DIR", None)
        os.environ.pop("TAK_ESRI_SHARE_LAYER", None)

    def test_data_dir_default_file_and_environment(self):
        self.assertEqual(tak_esri_env.data_path("a"), "/var/lib/tak-esri/a")
        self.settings.write_text("# note\nTAK_ESRI_DATA_DIR=/srv/x\n")
        self.assertEqual(tak_esri_env.data_path("a"), "/srv/x/a")
        os.environ["TAK_ESRI_DATA_DIR"] = "/srv/y"
        self.assertEqual(tak_esri_env.data_path("a"), "/srv/y/a")

    def test_layers_are_private_unless_opted_in(self):
        for value, expected in ((None, []), ("private", []), ("org", [{"org": True}]),
                                ("everyone", [{"everyone": True}])):
            self.settings.write_text(f"TAK_ESRI_SHARE_LAYER={value}\n" if value else "")
            item = FakeItem()
            tak_esri_env.share_new_layer(item)
            self.assertEqual(item.calls, expected)
        self.settings.write_text("TAK_ESRI_SHARE_LAYER=yes\n")
        with self.assertRaises(ValueError):
            tak_esri_env.share_new_layer(FakeItem())


class PipelineTest(unittest.TestCase):
    def test_scripts_read_and_write_the_data_dir(self):
        with tempfile.TemporaryDirectory() as tmp, tempfile.TemporaryDirectory() as cwd:
            data = pathlib.Path(tmp)
            (data / "survey.csv").write_text(SURVEY)
            (data / "cot-logged.txt").write_text(COT)
            env = {**os.environ, "TAK_ESRI_DATA_DIR": tmp, "PYTHONDONTWRITEBYTECODE": "1"}
            for script, output in (("csv-cot.py", "survey-cot.txt"), ("csv-cot2.py", "survey-cot.txt"),
                                   ("csv-kml.py", "survey123.kml"), ("cot-csv.py", "cot-logged.csv"),
                                   ("copy-cot-intake.py", "cot-messages-logged")):
                (data / output).unlink(missing_ok=True)
                subprocess.run([sys.executable, ROOT / "python-files" / script], cwd=cwd, env=env,
                               check=True, capture_output=True)
                self.assertTrue((data / output).exists(), script)
            self.assertIn("TEST-CALLSIGN", (data / "cot-logged.csv").read_text())
            self.assertEqual(os.listdir(cwd), [])


class RepositoryTest(unittest.TestCase):
    def test_flows_use_the_data_dir(self):
        for path in (ROOT / "json-flows").glob("*.json"):
            for node in json.loads(path.read_text()):
                if node["type"] in ("file", "file in"):
                    self.assertEqual(node["filenameType"], "env", path.name)
                    self.assertRegex(node["filename"], r"^\$\{TAK_ESRI_DATA_DIR\}/(cot-logged|survey-cot)\.txt$")

    def test_nothing_else_uses_the_web_root_or_shares_directly(self):
        allowed = {"scripts/data-dir.sh", "python-files/tak_esri_env.py"}
        for folder in ("feature-layer", "json-flows", "node-red", "python-files", "scripts", "service-files"):
            for path in (ROOT / folder).rglob("*"):
                name = path.relative_to(ROOT).as_posix()
                if path.is_file() and path.suffix != ".pyc" and name not in allowed:
                    self.assertIsNone(re.search(r"/var/www|\.share\(", path.read_text(encoding="utf-8")), name)


if __name__ == "__main__":
    unittest.main()
