"""Checks the Elenchus plugin: manifests, skills, the SessionStart hook and the templates.
Run: python3 plugins/elenchus/tests/test_plugin.py   (Typst and Node are used when installed)
"""
import json, os, re, shutil, subprocess, sys, tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REPO = os.path.dirname(os.path.dirname(ROOT))
failed = 0


def check(name, ok, why=""):
    global failed
    failed += not ok
    print(f"{'✓' if ok else '✗'} {name}" + ("" if ok else f"   ({why})"))


def load(rel, base=ROOT):
    with open(os.path.join(base, rel), encoding="utf-8") as f:
        return json.load(f)


# Manifests: one version across hosts, only the core plugin in the marketplace.
versions = {p: load(p)["version"] for p in (".claude-plugin/plugin.json", ".codex-plugin/plugin.json", "plugin.json")}
check("one version across Claude, Codex and Vibe manifests", len(set(versions.values())) == 1, versions)
check("version is SemVer", all(re.fullmatch(r"\d+\.\d+\.\d+", v) for v in versions.values()), versions)
market = load(".claude-plugin/marketplace.json", REPO)
check("marketplace lists exactly the elenchus plugin", [p["name"] for p in market["plugins"]] == ["elenchus"])

# Hooks: only SessionStart, so nothing ever blocks a tool call or a reply.
hooks = load("hooks/hooks.json")["hooks"]
check("hooks: only SessionStart (no gates, nothing blocks)", list(hooks) == ["SessionStart"], list(hooks))

# Skills: frontmatter name matches the folder, every skill has a description.
skills_dir = os.path.join(ROOT, "skills")
for name in sorted(os.listdir(skills_dir)):
    text = open(os.path.join(skills_dir, name, "SKILL.md"), encoding="utf-8").read()
    fm = re.match(r"---\n(.*?)\n---\n", text, re.S)
    ok = bool(fm) and re.search(rf"^name: {name}$", fm.group(1), re.M) and re.search(r"^description: .{20,}", fm.group(1), re.M)
    check(f"skill {name}: frontmatter name and description", bool(ok))
check("all command skills exist", {"tutor", "teach", "paper", "test", "recall", "handover"} <= set(os.listdir(skills_dir)))


# SessionStart hook: silent elsewhere, points to the handover and paper in a taught project.
def session(files):
    with tempfile.TemporaryDirectory() as d:
        for rel, content in files.items():
            os.makedirs(os.path.dirname(os.path.join(d, rel)) or d, exist_ok=True)
            open(os.path.join(d, rel), "w").write(content)
        env = dict(os.environ, CLAUDE_PROJECT_DIR=d)
        r = subprocess.run(["sh", os.path.join(ROOT, "scripts/session.sh")], env=env, capture_output=True, text=True, input="{}")
        return r.returncode, r.stdout

rc, out = session({})
check("hook: silent in an ordinary project", rc == 0 and out == "", repr(out))
rc, out = session({"HANDOVER.md": "# Handover: x, hands-on teaching\n"})
check("hook: points to HANDOVER.md when present", rc == 0 and "read HANDOVER.md" in out, repr(out))
rc, out = session({"HANDOVER.md": "# Release handover for ops\n"})
check("hook: ignores an unrelated HANDOVER.md", rc == 0 and out == "", repr(out))
rc, out = session({"learning-paper/main.typ": "x"})
check("hook: points to the learning paper when present", "learning-paper/main.typ" in out, repr(out))

# Test template: runs, passes, and fails when a case is wrong.
node = shutil.which("node")
if node:
    t = os.path.join(ROOT, "templates/test-example.mjs")
    r = subprocess.run([node, t], capture_output=True, text=True)
    check("test template runs and passes", r.returncode == 0 and "✓" in r.stdout, r.stdout[-200:])
    with tempfile.TemporaryDirectory() as d:
        bad = os.path.join(d, "t.mjs")
        open(bad, "w").write(open(t).read().replace('"/blog.new/index.html", "sheet', '"/blog.new", "sheet'))
        r = subprocess.run([node, bad], capture_output=True, text=True)
        check("test template fails (exit 1, ✗ line) on a wrong case", r.returncode == 1 and "✗" in r.stdout)
else:
    print("- node not installed: test template not run")

# Paper template: compiles, has no numbered learnings, collects self-test questions.
typst = shutil.which("typst")
if typst:
    with tempfile.TemporaryDirectory() as d:
        shutil.copytree(os.path.join(ROOT, "templates/paper"), os.path.join(d, "p"))
        r = subprocess.run([typst, "compile", "main.example.typ", "out.pdf"], cwd=os.path.join(d, "p"), capture_output=True, text=True)
        check("paper template compiles", r.returncode == 0, r.stderr[-300:])
        if r.returncode == 0 and shutil.which("pdftotext"):
            txt = subprocess.run(["pdftotext", os.path.join(d, "p", "out.pdf"), "-"], capture_output=True, text=True).stdout
            check("paper: cards are named, never 'Learning <n>'", not re.search(r"Learning \d", txt))
            check("paper: self-test collects the card's question", "A why-question that copying cannot answer?" in txt)
else:
    print("- typst not installed: paper template not compiled")

print(f"\n{'all checks passed' if not failed else f'{failed} check(s) failed'}")
sys.exit(1 if failed else 0)
