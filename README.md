# Elenchus

Learn by doing, with a tutor beside you. You edit the real files of a real task; the agent reads the material first, explains briefly why things exist, sets one small task at a time, asks one question that copying cannot answer, checks your work with the real tools, gives you ready-to-run tests, and writes down what you learned in a paper you can come back to.

It never takes the learning away by solving your task, and it never slows you down with ceremony: there are no gates and no blocked tools.

## How a step feels

> **Why:** CloudFront only accepts certificates from `us-east-1`, so the certificate gets its own stack there. *(2–4 sentences, tied to `app.ts:30` and the installed README)*
>
> **Edit `cdk/lib/certificate-stack.ts:18`:**
> ```ts
> const zone = HostedZone.______(this, "HostedZone", props.______);
> this.certificate = new Certificate(this, "Certificate", { domainName: ______, validation: CertificateValidation.fromDns(______) });
> ```
> Which `from…` method? See `aws-route53/lib/hosted-zone.d.ts`, lines 99–118.
>
> **Check:** `npx tsc --noEmit` prints nothing; synth stops at the next task.
>
> **Question:** Why would `new HostedZone(...)` make the deploy hang?

Then it runs the checks itself, tells you what is right first, each gap with its reason and the tool output that shows it, and you fix it. Your first wrong idea goes into the paper next to its correction.

## Commands

| Command | For |
| --- | --- |
| `/elenchus:teach [task or sheet]` | Start or continue. Reads `HANDOVER.md` if there is one, else the task sheet, sets up the paper, begins the first open task. |
| `/elenchus:test [file or rule]` | A ready-to-run test for the logic you are writing: sheet cases and edge cases, expected value and why, ✓/✗ per line, exit 1 on failure. |
| `/elenchus:paper [what to add]` | Set up, update or build the learning paper and get the PDF. |
| `/elenchus:recall [words]` | Self-test: the paper's questions, one at a time, answered from memory. |
| `/elenchus:handover` | Write `HANDOVER.md`, so the next session continues exactly here. |

You do not need the commands once a project is taught: the `tutor` skill loads when you ask to learn by doing, and the session hook points the agent at `HANDOVER.md` and the paper of a taught project.

## The learning paper

One Typst paper per project, in `learning-paper/`, two columns in the calm style of an IEEE conference paper. It is built for coming back to:

- **Named cards.** Each learning is a short claim you can recall on its own: *S3 has no folders, only keys*, *Retain is the default*, *Synth runs, tsc checks*. A filled dot means you showed it in your own words or code; a hollow dot means you only heard it.
- **Examples and diagrams, not tables.** A shaded example per card (code, a command, input → output) and small flow diagrams wherever something moves.
- **Your first thought** sits in the card that corrects it.
- **A hook** to remember it, and **a question** per card, collected into a self-test appendix.
- **Progress** as a checklist with a bar per part.

```typst
#learned("S3 has no folders, only keys", status: "understood", where: "sheet 1, From URL to key",
  example: pairs(([`/services`], [key `services` ✗ does not exist]), ([`/services/index.html`], [key `services/index.html` ✓])),
  was: "the bucket finds the index file in a folder",
  hook: "The slash is just a character.",
  ask: "Why does /services fail on S3 without a rewrite?")[
  A bucket maps exact strings to objects. The console only draws folders.]
```

Template and writing rules: [plugins/elenchus/templates/paper](plugins/elenchus/templates/paper/README.md).

## Tests

Whenever you write logic, the tutor hands you a test file in this shape ([template](plugins/elenchus/templates/test-example.mjs)) and runs it once to prove it can fail:

```text
✓ /services                   -> /services/index.html         (sheet: page without slash)
✗ /blog.new                   -> /blog.new                    expected /blog.new/index.html  (sheet: a dot does not make a file)

1 of 7 failed
```

The ✗ lines are the teaching material. For infrastructure the same idea becomes a template test against the spec and, after a deploy, a live smoke test.

## Safety while learning

Commands the tutor gives you are safe to paste: a destructive one (`git reset --hard`, `rm -rf`, force push) always says who should run it and what it deletes. Credentials stay in your terminal. It commits and pushes only when you ask, runs every check first, and adds no AI co-author lines unless you want them.

## Install

You need Typst for the paper (`pip install typst` or the Typst CLI) and Node for JavaScript tests.

**Claude Code CLI and desktop app**

```sh
claude plugin marketplace add ~/Documents/elenchus
claude plugin install elenchus@elenchus
```

In the desktop app: Customize > Plugins > Add marketplace > `mev0lent/elenchus`, then install `elenchus`.

**Codex** (`codex plugin marketplace add ~/Documents/elenchus`) and **Mistral Vibe** (link `plugins/elenchus` into `~/.vibe/plugins/`) load the same skills; the session hook is Claude-only.

Try `/elenchus:teach` in a project with a task sheet.

## From 0.x

1.0 replaces the gate engine. Gates, `own`, owner's papers, Anki cards, the knowledge graph CLI, always-on mode and the `elenchus-ui` plugin are gone; your existing notes in `~/.config/elenchus/graph` and old `.elenchus/` folders stay on disk untouched. See [CHANGELOG](CHANGELOG.md).

How it fits together: [docs/internals.md](docs/internals.md). Releases: [docs/releases.md](docs/releases.md).
