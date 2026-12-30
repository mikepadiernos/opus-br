"""Tests kweb-upstream's report and publishing plan, on a made-up Kite repository, without the network.

    python3 -m unittest discover -s kweb-upstream
"""
import os
import subprocess
import sys
import tempfile
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import publish  # noqa: E402
import report  # noqa: E402

STATUS = "By script, the kinds of input do what the HTML Standard says in {} checks\n\n{} properties: {}.\n"


class MadeUpKite:
    """A Git repository shaped as Kite is, with commits made on request."""

    def __init__(self, folder):
        self.folder = folder
        self.git("init", "-q", "-b", "master")

    def git(self, *args):
        env = dict(os.environ, GIT_AUTHOR_NAME="Kite", GIT_AUTHOR_EMAIL="kite@example.org",
                   GIT_COMMITTER_NAME="Kite", GIT_COMMITTER_EMAIL="kite@example.org",
                   GIT_AUTHOR_DATE="2026-12-30T12:00:00Z", GIT_COMMITTER_DATE="2026-12-30T12:00:00Z",
                   GIT_CONFIG_GLOBAL=os.devnull, GIT_CONFIG_NOSYSTEM="1")
        return subprocess.run(["git", *args], cwd=self.folder, env=env, check=True,
                              capture_output=True, text=True).stdout.strip()

    def commit(self, subject, files, tag=None):
        """Writes the files, commits them, and returns the commit's hash."""
        for path, text in files.items():
            full = os.path.join(self.folder, path)
            os.makedirs(os.path.dirname(full), exist_ok=True)
            with open(full, "w", encoding="utf-8") as file:
                file.write(text)
        self.git("add", "-A")
        self.git("commit", "-q", "-m", subject)
        if tag:
            self.git("tag", tag)
        return self.git("rev-parse", "HEAD")


class ReportTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.kite = MadeUpKite(self.tmp.name)
        self.synced = self.kite.commit("Version 1.1.15", {
            "crates/kweb/src/lib.rs": "1",
            "crates/kweb/servo-patches/crates.txt": "# crates\nservo 0.9.0 abc\n",
            "docs/kweb-status.md": STATUS.format("359 of 363", 503, "471 supported, 8 partial, 24 not supported"),
            "crates/kite/src/main.rs": "1",
        }, tag="v1.1.15")

    def tearDown(self):
        self.tmp.cleanup()

    def write(self):
        return report.report(self.synced, "master", cwd=self.tmp.name)

    def test_nothing_new(self):
        text, summary = self.write()
        self.assertIn("## Commits that touch kweb: 0", text)
        self.assertIn("None: kweb is as Kite has it.", text)
        self.assertIn("Kite v1.1.15", text)
        self.assertTrue(summary.endswith("commits="))

    def test_commits_that_touch_kweb(self):
        self.kite.commit("Only the browser", {"crates/kite/src/main.rs": "2"})
        mse = self.kite.commit("Video | @someone `x` <b>[link](http://example.org)</b> *a* _b_ #1", {
            "crates/kweb-mse/src/lib.rs": "2", "crates/kite-core/src/x.rs": "2"})
        servo = self.kite.commit("Servo 0.10.0", {
            "crates/kweb/servo-patches/crates.txt": "# crates\nservo 0.10.0 def\n",
            "docs/kweb-status.md": STATUS.format("360 of 363", 504, "480 supported, 4 partial, 20 not supported"),
        }, tag="v1.1.16")
        text, summary = self.write()
        self.assertIn("## Commits that touch kweb: 2", text)
        self.assertNotIn("Only the browser", text)
        rows = [line for line in text.split("\n") if line.startswith("| 2026-12-30 |")]
        self.assertEqual(len(rows), 2)
        self.assertIn(mse[:7], rows[0])
        self.assertIn("| kweb-mse | 1 |", rows[0])
        self.assertIn("| docs, servo-patches | 0 |", rows[1])
        # Kite's text shows as written: no column breaks, mentions, links or markup.
        for raw in ["@someone", "`x`", "<b>", "[link]", "*a*", "_b_", "#1", "| @"]:
            self.assertNotIn(raw, rows[0])
        self.assertEqual(rows[0].count(" | "), 4)
        self.assertIn("| Servo | 0.9.0 | 0.10.0 |", text)
        self.assertIn("| CSS properties | 471 supported, 8 partial, 24 not supported | "
                      "480 supported, 4 partial, 20 not supported |", text)
        self.assertIn("| 359 of 363 | 360 of 363 |", text)
        self.assertIn("Kite's `master` is at v1.1.16", text)
        self.assertTrue(summary.endswith(f"commits={mse[:12]},{servo[:12]}"))

    def test_a_missing_page_is_said_so(self):
        self.kite.commit("No status page", {"docs/kweb-status.md": "gone"})
        text, _ = self.write()
        self.assertIn("| CSS properties | 471 supported, 8 partial, 24 not supported | not found |", text)

    def test_long_subjects_are_shortened(self):
        self.assertEqual(len(report.escape("a" * 300)), 120)

    def test_the_synced_commit_is_read(self):
        with tempfile.NamedTemporaryFile("w", delete=False) as f:
            f.write("# comment\n" + "a" * 40 + "\n")
        try:
            self.assertEqual(report.synced_commit(f.name), "a" * 40)
            with open(f.name, "w") as file:
                file.write("# comment\nv1.1.15\n")
            with self.assertRaises(ValueError):
                report.synced_commit(f.name)
        finally:
            os.unlink(f.name)

    def test_the_repository_names_a_full_commit(self):
        self.assertRegex(report.synced_commit(), r"^[0-9a-f]{40}$")


class PlanTest(unittest.TestCase):
    def test_plan(self):
        old = "kweb-upstream synced=a head=b commits=111,222"
        new = "kweb-upstream synced=a head=c commits=111,222,333"
        body = "report\n" + publish.marker(old) + "\n"
        self.assertEqual(publish.plan(None, new), ("create", ["111", "222", "333"]))
        self.assertEqual(publish.plan(body, old), ("none", []))
        self.assertEqual(publish.plan(body, new), ("update", ["333"]))
        # Kite moved on without touching kweb: the text is updated, nobody is told.
        self.assertEqual(publish.plan(body, "kweb-upstream synced=a head=d commits=111,222"), ("update", []))
        # After a sync the list starts again: nothing is new.
        self.assertEqual(publish.plan(body, "kweb-upstream synced=c head=c commits="), ("update", []))
        self.assertEqual(publish.plan("someone's text", old), ("update", ["111", "222"]))


if __name__ == "__main__":
    unittest.main()
