"""Offline checks for the same override writer used by the HAP build."""

from contextlib import redirect_stderr, redirect_stdout
import importlib.util
import io
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

script = Path(__file__).resolve().parents[2] / ".github/ohos/prepare_dependencies.py"
spec = importlib.util.spec_from_file_location("prepare_dependencies", script)
ohos = importlib.util.module_from_spec(spec)
spec.loader.exec_module(ohos)


class OverrideTest(unittest.TestCase):
    def setUp(self):
        directory = TemporaryDirectory()
        self.addCleanup(directory.cleanup)
        self.app = Path(directory.name)
        (self.app / "pubspec.yaml").write_text("name: sample\n")
        self.output = self.app / "pubspec_overrides.yaml"
        self.backup = self.app / "backup.yaml"
        self.template = "dependency_overrides:\n    local_plugin:\n      path: ../local\n"
        self.backup.write_text(self.template)

    def prepare(self, template=None, side_effect=None):
        args = [str(script), str(self.app)]
        if template:
            args.extend(["--template", str(template)])
        with patch.object(sys, "argv", args), patch.object(ohos, "prepare_package", side_effect=side_effect):
            with redirect_stdout(io.StringIO()), redirect_stderr(io.StringIO()):
                ohos.main()

    def test_preserves_backup_indentation_and_is_repeatable(self):
        self.output.write_text(self.template)
        self.prepare(self.backup)
        first = self.output.read_text()
        for name in ("material_ui", "cupertino_ui", "local_plugin"):
            self.assertEqual(first.count(f"\n    {name}:\n"), 1)
        self.prepare(self.backup)
        self.assertEqual(self.output.read_text(), first)
        self.assertEqual(self.backup.read_text(), self.template)
        with self.assertRaises(SystemExit):
            self.prepare()
        self.assertEqual(self.output.read_text(), first)

    def test_rejects_conflicting_template_and_edits_to_generated_file(self):
        self.prepare()
        self.prepare()
        original = self.output.read_text() + "resolution: workspace\n"
        self.output.write_text(original)
        for template in (None, self.backup, self.output):
            with self.assertRaises(SystemExit):
                self.prepare(template)
            self.assertEqual(self.output.read_text(), original)

    def test_example_template_cannot_overwrite_private_overrides(self):
        original = "dependency_overrides:\n  private_plugin: any\n"
        self.output.write_text(original)
        with self.assertRaises(SystemExit):
            self.prepare(script.with_name("pubspec_overrides.yaml"))
        self.assertEqual(self.output.read_text(), original)

    def test_rejects_unsupported_or_duplicate_overrides(self):
        for text in ("other: true\n", "dependency_overrides: {}\n",
                     "dependency_overrides:\n  'material_ui': any\n"):
            self.backup.write_text(text)
            with self.assertRaises(SystemExit):
                self.prepare(self.backup)
            self.assertFalse(self.output.exists())

    def test_keeps_user_edits_made_during_preparation(self):
        self.output.write_text(self.template)
        edited = self.template + "    another_plugin: any\n"

        def edit_overrides(*args):
            self.output.write_text(edited)

        with self.assertRaises(SystemExit):
            self.prepare(self.backup, side_effect=edit_overrides)
        self.assertEqual(self.output.read_text(), edited)

    def test_package_failure_preserves_existing_file(self):
        self.output.write_text(self.template)
        with self.assertRaises(OSError):
            self.prepare(self.backup, side_effect=OSError("patch failed"))
        self.assertEqual(self.output.read_text(), self.template)


if __name__ == "__main__":
    unittest.main()
