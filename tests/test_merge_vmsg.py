import importlib.util
import json
import pathlib
import tempfile
import unittest

ROOT = pathlib.Path(__file__).resolve().parent.parent
SPEC = importlib.util.spec_from_file_location("merge_vmsg", ROOT / "scripts" / "merge-vmsg.py")
merge_vmsg = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(merge_vmsg)


class MergeVmsgTest(unittest.TestCase):
    def write(self, directory, name, text):
        path = pathlib.Path(directory) / name
        path.write_text(text, encoding="utf-8")
        return path

    def test_merge_fills_keys_and_normalizes_placeholder_types(self):
        with tempfile.TemporaryDirectory() as directory:
            ja = self.write(directory, "ja.vmsg", 'a = "%1$u"\nb = "new"\n')
            es = self.write(directory, "es.vmsg", 'a = "%1$u"\nb = "nuevo"\n')
            base = self.write(directory, "base.vmsg", 'a = "%1$s 个"\n')
            supplement = self.write(directory, "supp.vmsg", 'b = "新"\n')
            manual = self.write(directory, "manual.json", "{}")
            output, report = merge_vmsg.merge(ja, es, base, supplement, manual)
            self.assertIn('a = "%1$u 个"'.encode(), output)
            self.assertIn('b = "新"'.encode(), output)
            self.assertEqual(report["coveragePercent"], 100.0)
            self.assertEqual(report["addedFromSupplement"], 1)

    def test_manual_entry_overrides_untranslated_base_text(self):
        with tempfile.TemporaryDirectory() as directory:
            ja = self.write(directory, "ja.vmsg", 'a = "Generation"\n')
            es = self.write(directory, "es.vmsg", 'a = "Generation"\n')
            base = self.write(directory, "base.vmsg", 'a = "Generation"\n')
            manual = self.write(directory, "manual.json", '{"a": "代"}')
            output, report = merge_vmsg.merge(ja, es, base, None, manual)
            self.assertIn('a = "代"'.encode(), output)
            self.assertEqual(report["overriddenFromManual"], 1)

    def test_missing_translation_fails(self):
        with tempfile.TemporaryDirectory() as directory:
            ja = self.write(directory, "ja.vmsg", 'a = "x"\n')
            es = self.write(directory, "es.vmsg", 'a = "x"\n')
            base = self.write(directory, "base.vmsg", "")
            manual = self.write(directory, "manual.json", "{}")
            with self.assertRaises(ValueError):
                merge_vmsg.merge(ja, es, base, None, manual)

    def test_double_escape_fails(self):
        with tempfile.TemporaryDirectory() as directory:
            ja = self.write(directory, "ja.vmsg", 'a = "x|0A"\n')
            es = self.write(directory, "es.vmsg", 'a = "x|0A"\n')
            base = self.write(directory, "base.vmsg", 'a = "x||0A"\n')
            manual = self.write(directory, "manual.json", "{}")
            with self.assertRaises(ValueError):
                merge_vmsg.merge(ja, es, base, None, manual)

    def test_manual_file_is_valid_json(self):
        data = json.loads((ROOT / "localization" / "vmsg-manual.json").read_text(encoding="utf-8"))
        self.assertTrue(data)


if __name__ == "__main__":
    unittest.main()
