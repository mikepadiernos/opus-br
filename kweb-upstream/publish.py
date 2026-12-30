#!/usr/bin/env python3
"""Keeps one open issue up to date with the report of kweb-upstream/report.py.

    kweb-upstream/publish.py report.md summary.txt

The issue is found by its title and the `tracking` label, and made if there is
none. Its text is replaced when the report's substance changes, and a comment
names the commits that are new since the last report, so that watchers hear of
them. Uses the GitHub CLI, `gh`, with the token in GH_TOKEN.
"""
import json
import re
import subprocess
import sys
import tempfile

TITLE = "kweb in Kite since the last sync"
LABEL = "tracking"


def marker(summary):
    """The hidden line that records a report's summary in the issue's text."""
    return f"<!-- {summary} -->"


def recorded(body):
    """The summary recorded in an issue's text, or None."""
    match = re.search(r"<!-- (kweb-upstream [^\n]*?) -->", body or "")
    return match[1] if match else None


def commits_of(summary):
    """The commits a summary lists, as short hashes."""
    match = re.search(r"commits=(\S*)", summary or "")
    return [c for c in (match[1] if match else "").split(",") if c]


def plan(body, summary):
    """What to do with the issue.

    Args:
        body: the open issue's text, or None if there is no such issue.
        summary: the new report's summary.
    Returns:
        (action, new commits): action is "create", "update" or "none"; new commits are those
        the summary lists that the recorded one did not, to name in a comment.
    """
    if body is None:
        return "create", commits_of(summary)
    before = recorded(body)
    if before == summary:
        return "none", []
    return "update", [c for c in commits_of(summary) if c not in commits_of(before)]


def gh(*args):
    """Runs the GitHub CLI and returns its output."""
    return subprocess.run(["gh", *args], check=True, capture_output=True, text=True).stdout


def main():
    with open(sys.argv[1], encoding="utf-8") as file:
        report = file.read()
    with open(sys.argv[2], encoding="utf-8") as file:
        summary = file.read().strip()
    found = json.loads(gh("issue", "list", "--state", "open", "--label", LABEL, "--search", f"{TITLE} in:title",
                          "--json", "number,title,body", "--limit", "50"))
    issue = next((i for i in found if i["title"] == TITLE), None)
    action, new = plan(issue["body"] if issue else None, summary)
    with tempfile.NamedTemporaryFile("w", suffix=".md", encoding="utf-8") as body:
        body.write(report + "\n" + marker(summary) + "\n")
        body.flush()
        if action == "create":
            print(gh("issue", "create", "--title", TITLE, "--label", LABEL, "--body-file", body.name).strip())
        elif action == "update":
            gh("issue", "edit", str(issue["number"]), "--body-file", body.name)
            print(f"updated #{issue['number']}")
        else:
            print(f"#{issue['number']} is up to date")
    if action == "update" and new:
        text = f"{len(new)} more Kite commits touch kweb: " + ", ".join(new) + ". The report above lists them."
        gh("issue", "comment", str(issue["number"]), "--body", text)


if __name__ == "__main__":
    main()
