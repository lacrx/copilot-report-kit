"""End-to-end check of the report scripts and the installer, in a temporary HOME.

Run: python3 -m unittest discover -s tests
"""

import os
import subprocess
import tempfile
import unittest
from pathlib import Path

KIT = Path(__file__).resolve().parent.parent
SAMPLE = KIT / "examples" / "sample-report.html"


class ReportKitTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.home = Path(self.tmp.name)
        self.reports = self.home / "reports"
        self.env = {
            "HOME": str(self.home),
            "PATH": os.environ["PATH"],
            "REPORTS_DIR": str(self.reports),
            "XDG_CONFIG_HOME": str(self.home / ".config"),
        }

    def tearDown(self):
        self.tmp.cleanup()

    def run_cmd(self, *args, stdin=None):
        return subprocess.run(
            [str(a) for a in args], env=self.env, input=stdin,
            capture_output=True, text=True, check=True,
        )

    def test_publish(self):
        out = self.run_cmd(KIT / "bin" / "report-publish", SAMPLE).stdout
        page = next(self.reports.glob("*-sample-report.html"))
        html = page.read_text()

        self.assertIn(page.resolve().as_uri(), out)
        self.assertTrue((self.reports / "report.css").is_file())
        self.assertIn('href="report.css?v=', html)
        self.assertIn('<a href="index.html" target="_self">Reports</a>', html)
        self.assertIn('<details class="report-toc', html)
        self.assertIn('target="_blank" rel="noopener"', html)
        self.assertIn("Sample report", (self.reports / "index.html").read_text())

        # Republishing the same file the same day adds -2 instead of clobbering.
        self.run_cmd(KIT / "bin" / "report-publish", SAMPLE)
        self.assertEqual(len(list(self.reports.glob("*-sample-report*.html"))), 2)

    def test_publish_strips_own_css(self):
        page = "<html><head><title>T</title><style>p{color:red}</style></head><body><p>x</p></body></html>"
        self.run_cmd(KIT / "bin" / "report-publish", "-", stdin=page)
        html = next(self.reports.glob("*-t.html")).read_text()
        self.assertNotIn("<style>", html)
        self.assertIn("<main>", html)

    def test_install_is_idempotent_and_reversible(self):
        instr = self.home / ".copilot" / "copilot-instructions.md"
        instr.parent.mkdir(parents=True)
        instr.write_text("# My own rules\n")

        for _ in range(2):
            self.run_cmd("bash", KIT / "install.sh")
        text = instr.read_text()
        self.assertTrue(text.startswith("# My own rules\n"))
        self.assertEqual(text.count("copilot-report-kit:start"), 1)
        self.assertTrue((self.home / ".copilot" / "skills" / "html-report" / "SKILL.md").is_file())
        self.assertTrue((self.home / ".local" / "bin" / "report-publish").is_symlink())
        self.assertTrue((self.home / ".config" / "ste" / "config.json").is_file())

        self.run_cmd("bash", KIT / "install.sh", "--uninstall")
        self.assertEqual(instr.read_text().strip(), "# My own rules")
        self.assertFalse((self.home / ".copilot" / "skills" / "html-report").exists())


if __name__ == "__main__":
    unittest.main()
