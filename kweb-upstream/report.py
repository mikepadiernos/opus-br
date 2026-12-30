#!/usr/bin/env python3
"""Reports what Kite has done to kweb since the commit kweb was last brought up to.

kweb is Kite's web engine. kweb-upstream/kite-commit names the Kite commit that
opus-wb's kweb matches; this compares it with Kite's history as Git has it, under
a reference such as upstream/master, and writes a Markdown report: the commits
that touch kweb, Servo's version, and what kweb supports, at both ends.

    git fetch --tags upstream master
    kweb-upstream/report.py [--head upstream/master] [--out report.md]

Commit messages are Kite's text: they are escaped so that they show as written,
and are never run.
"""
import argparse
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPOSITORY = "https://github.com/n4n0GH/Kite"
# Where kweb is in Kite's tree.
KWEB_PATHS = [":(glob)crates/kweb/**", ":(glob)crates/kweb-*/**", "docs/kweb.md", "docs/kweb-status.md", "docs/kweb-status"]
STATUS = "docs/kweb-status.md"
SERVO = "crates/kweb/servo-patches/crates.txt"


def git(*args, cwd=None):
    """Runs Git and returns its output.

    Args:
        *args: Git's arguments.
        cwd: the repository; the current folder if None.
    Returns:
        The standard output, without the last line break.
    Raises:
        subprocess.CalledProcessError: if Git fails.
    """
    out = subprocess.run(["git", *args], cwd=cwd, check=True, capture_output=True, text=True).stdout
    return out.rstrip("\n")


def synced_commit(path=os.path.join(HERE, "kite-commit")):
    """Reads the Kite commit kweb was last brought up to.

    Args:
        path: the file that names it.
    Returns:
        The commit's full hash.
    Raises:
        ValueError: if the file names no commit.
    """
    with open(path, encoding="utf-8") as file:
        lines = file.read().split("\n")
    for line in lines:
        line = line.strip()
        if line and not line.startswith("#"):
            if not re.fullmatch(r"[0-9a-f]{40}", line):
                raise ValueError(f"{path}: not a full commit hash: {line}")
            return line
    raise ValueError(f"{path} names no commit")


def escape(text):
    """Makes Kite's text show as written in a Markdown table, without links, mentions or markup.

    Args:
        text: a commit's subject.
    Returns:
        The text, shortened to 120 characters.
    """
    text = text if len(text) <= 120 else text[:119] + "…"
    for raw, safe in [("&", "&amp;"), ("<", "&lt;"), (">", "&gt;"), ("@", "&#64;"), ("|", "&#124;"),
                      ("`", "&#96;"), ("[", "&#91;"), ("]", "&#93;"), ("*", "&#42;"), ("_", "&#95;"), ("#", "&#35;")]:
        text = text.replace(raw, safe)
    return text


def file_at(commit, path, cwd=None):
    """A file's text at a commit, or None where it is missing."""
    try:
        return git("show", f"{commit}:{path}", cwd=cwd)
    except subprocess.CalledProcessError:
        return None


def servo_version(commit, cwd=None):
    """The Servo version kweb is built on at a commit, from the patches' list of crates."""
    text = file_at(commit, SERVO, cwd) or ""
    match = re.search(r"^servo (\S+)", text, re.M)
    return match[1] if match else None


def support(commit, cwd=None):
    """What kweb supports at a commit, from Kite's docs/kweb-status.md.

    Returns:
        (CSS properties, checks of the kinds of input), each a phrase or None.
    """
    text = file_at(commit, STATUS, cwd) or ""
    css = re.search(r"^\d+ properties: ([^\n]+?)\.?$", text, re.M)
    inputs = re.search(r"in (\d+ of \d+) checks", text)
    return (css[1] if css else None, inputs[1] if inputs else None)


def parts(files):
    """The parts of Kite a commit's files are in: kweb's crates and Servo's patches, and the rest.

    Args:
        files: paths in Kite's tree.
    Returns:
        (kweb's parts, sorted; how many files are outside kweb).
    """
    found, outside = set(), 0
    for path in files:
        match = re.match(r"crates/(kweb[^/]*)/", path)
        if path.startswith("crates/kweb/servo-patches/"):
            found.add("servo-patches")
        elif match:
            found.add(match[1])
        elif path.startswith(("docs/kweb.md", "docs/kweb-status")):
            found.add("docs")
        else:
            outside += 1
    return sorted(found), outside


def kweb_commits(synced, head, cwd=None):
    """Kite's commits after the synced one, up to head, that touch kweb, oldest first.

    Returns:
        A list of dicts: hash, date, subject, parts, outside.
    """
    log = git("log", "--reverse", "--format=%H%x1f%ad%x1f%s", "--date=short", f"{synced}..{head}",
              "--", *KWEB_PATHS, cwd=cwd)
    commits = []
    for line in filter(None, log.split("\n")):
        commit, date, subject = line.split("\x1f", 2)
        files = git("show", "--format=", "--name-only", commit, cwd=cwd).split("\n")
        found, outside = parts([f for f in files if f])
        commits.append({"hash": commit, "date": date, "subject": subject, "parts": found, "outside": outside})
    return commits


def describe(commit, cwd=None):
    """The release a commit is, or the one it follows: "v1.1.16", "a commit after v1.1.16"."""
    try:
        tag = git("describe", "--tags", "--abbrev=0", commit, cwd=cwd)
    except subprocess.CalledProcessError:
        return "a commit"
    exact = git("rev-list", "-n", "1", tag, cwd=cwd) == git("rev-parse", commit, cwd=cwd)
    return tag if exact else f"a commit after {tag}"


def report(synced, head, cwd=None):
    """The Markdown report, and a one-line summary that changes when the report's substance does.

    Args:
        synced: the Kite commit kweb was last brought up to.
        head: Kite's newest commit, such as upstream/master.
        cwd: the repository that has Kite's history.
    Returns:
        (report, summary).
    """
    head = git("rev-parse", head, cwd=cwd)
    commits = kweb_commits(synced, head, cwd)
    link = lambda commit: f"[{commit[:7]}]({REPOSITORY}/commit/{commit})"
    lines = [
        "# kweb in Kite since the last sync",
        "",
        "kweb is Kite's web engine. `opus-wb` has it as of Kite "
        f"{describe(synced, cwd)}, {link(synced)}; Kite's `master` is at {describe(head, cwd)}, {link(head)}.",
        "",
        f"## Commits that touch kweb: {len(commits)}",
        "",
    ]
    if commits:
        lines += ["| Date | Commit | Subject | kweb's parts | Other files |", "| --- | --- | --- | --- | --- |"]
        for c in commits:
            lines.append(f"| {c['date']} | {link(c['hash'])} | {escape(c['subject'])} | "
                         f"{', '.join(c['parts'])} | {c['outside']} |")
    else:
        lines.append("None: kweb is as Kite has it.")
    (css_then, inputs_then), (css_now, inputs_now) = support(synced, cwd), support(head, cwd)
    unknown = lambda value: value or "not found"
    lines += [
        "",
        "## Servo and what kweb supports",
        "",
        "| | `opus-wb`'s kweb | Kite's kweb |",
        "| --- | --- | --- |",
        f"| Servo | {unknown(servo_version(synced, cwd))} | {unknown(servo_version(head, cwd))} |",
        f"| CSS properties | {unknown(css_then)} | {unknown(css_now)} |",
        f"| Kinds of `<input>`, checks passed | {unknown(inputs_then)} | {unknown(inputs_now)} |",
        "",
        "Taking these in is described in `docs/kweb-engine/upstream.md`. Written by "
        "`kweb-upstream/report.py`; edits here are replaced at the next run.",
    ]
    summary = f"kweb-upstream synced={synced} head={head} commits={','.join(c['hash'][:12] for c in commits)}"
    return "\n".join(lines) + "\n", summary


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--head", default="upstream/master", help="Kite's newest commit (default: upstream/master)")
    parser.add_argument("--out", help="where to write the report (default: standard output)")
    parser.add_argument("--summary", help="where to write the one-line summary")
    args = parser.parse_args()
    text, summary = report(synced_commit(), args.head)
    if args.out:
        with open(args.out, "w", encoding="utf-8") as file:
            file.write(text)
    else:
        sys.stdout.write(text)
    if args.summary:
        with open(args.summary, "w", encoding="utf-8") as file:
            file.write(summary + "\n")


if __name__ == "__main__":
    main()
