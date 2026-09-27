"""Local regression tests. Run with Python 3 and Bash 4+; no network calls."""
import os
from pathlib import Path
import re
import shutil
import subprocess
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]
BASH = os.environ.get("SUPERPM_TEST_BASH") or shutil.which("bash")


@unittest.skipUnless(BASH, "Bash 4+ is required")
class ScriptTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix="superpm-test-")
        self.addCleanup(self.temp.cleanup)
        self.project = Path(self.temp.name)
        self.epic = self.project / ".claude/epics/demo"
        self.epic.mkdir(parents=True)
        (self.project / ".claude/prds").mkdir()
        (self.project / ".claude/sprints").mkdir()
        self.write(self.epic / "epic.md", "---\nname: demo\nstatus: in-progress\npriority: P1\n---\n")
        self.write(self.epic / "1.md", "---\nname: Build thing\nstatus: open\npriority: P1\nrisk: high\nseverity: S\nestimated_hours: 2\nactual_hours: 0\ndepends_on: []\n---\n## Acceptance Criteria\n- [ ] Works\n")
        self.write(self.epic / "1-impact.md", "# Impact\nNo downstream changes.\n")
        self.write(self.epic / "1-analysis.md", "# Analysis\nOne work stream.\n")

    @staticmethod
    def write(path, text):
        with path.open("w", encoding="utf-8", newline="\n") as handle:
            handle.write(text)
        path.chmod(0o755)

    def run_script(self, name, *args, env=None):
        command = [BASH, str(ROOT / "references/scripts" / name), *args]
        if env is not None:
            # Git Bash prepends its own tools to Windows PATH on startup.
            command = [BASH, "-c", 'export PATH="$SUPERPM_MOCK_BIN:$PATH"; exec bash "$@"',
                       "superpm-test", *command[1:]]
        return subprocess.run(
            command,
            cwd=self.project, env=env, capture_output=True, text=True,
            encoding="utf-8", timeout=120,
        )

    def test_companion_files_are_not_tasks(self):
        result = self.run_script("status.sh")
        self.assertEqual(result.returncode, 0, result.stderr)
        totals = re.findall(r"Total:\s+(\d+)", result.stdout)
        self.assertEqual(totals[:2], ["1", "1"], result.stdout)
        validation = self.run_script("validate.sh")
        self.assertEqual(validation.returncode, 0, validation.stdout)
        self.assertIn("Errors:   0", validation.stdout)
        self.assertIn("Warnings: 0", validation.stdout)

    def test_validation_fails_for_missing_dependency(self):
        path = self.epic / "1.md"
        self.write(path, path.read_text().replace("depends_on: []", "depends_on: [99]"))
        result = self.run_script("validate.sh")
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("depends on #99 which does not exist", result.stdout)

    def test_canonical_and_legacy_impact_paths(self):
        result = self.run_script("risk-dashboard.sh")
        self.assertIn("Impact Analysis: Yes", result.stdout)
        legacy = self.epic / "updates/1/impact-analysis.md"
        legacy.parent.mkdir(parents=True)
        (self.epic / "1-impact.md").rename(legacy)
        result = self.run_script("risk-dashboard.sh")
        self.assertIn("Impact Analysis: Yes", result.stdout)

    def cli_environment(self, remote="https://github.com/example/project.git", fail_create=False):
        mock = self.project / "mock-bin"
        mock.mkdir()
        log = self.project / "cli.log"
        self.write(mock / "git", '#!/bin/bash\nprintf "%s\\n" "$MOCK_REMOTE"\n')
        self.write(mock / "gh", '#!/bin/bash\nprintf "%s\\n" "$*" >> "$MOCK_LOG"\nif [ "$1 $2" = "label list" ]; then\n  echo P0\nelif [ "$MOCK_FAIL" = 1 ]; then\n  echo "mock permission failure" >&2\n  exit 1\nfi\n')
        mock_path = mock.as_posix()
        if os.name == "nt":
            mock_path = "/" + mock_path[0].lower() + mock_path[2:]
        return {**os.environ, "SUPERPM_MOCK_BIN": mock_path,
                "MOCK_LOG": str(log), "MOCK_REMOTE": remote,
                "MOCK_FAIL": "1" if fail_create else "0"}, log

    def test_init_is_local_by_default(self):
        env, log = self.cli_environment()
        result = self.run_script("init.sh", env=env)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertFalse(log.exists(), "Default init invoked a remote CLI")
        self.assertTrue((self.project / ".claude/templates").is_dir())

    def test_explicit_labels_preserve_names_and_existing_labels(self):
        env, log = self.cli_environment()
        result = self.run_script("init.sh", "--labels", env=env)
        self.assertEqual(result.returncode, 0, result.stderr)
        calls = log.read_text()
        self.assertIn("label create risk:high ", calls)
        self.assertIn("label create size:XS ", calls)
        self.assertNotIn("label create P0 ", calls)
        self.assertIn("--repo https://github.com/example/project.git", calls)

    def test_label_failures_are_not_reported_as_existing(self):
        env, _ = self.cli_environment(fail_create=True)
        result = self.run_script("init.sh", "--labels", env=env)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("mock permission failure", result.stderr)

    def test_gitlab_remote_is_not_sent_to_github(self):
        env, log = self.cli_environment(remote="https://gitlab.com/example/project.git")
        result = self.run_script("init.sh", "--labels", env=env)
        self.assertNotEqual(result.returncode, 0)
        self.assertFalse(log.exists())


if __name__ == "__main__":
    unittest.main()
