# Elenchus learning paper template

A PDF per project that I can come back to weeks later and *re-learn from in minutes*:
what I learned, what I got wrong first, and questions to test myself.

Design guide: the TH Mannheim term-paper template
(https://github.com/informatik-mannheim/term-paper-template, IEEEtran conference style):
Times-like serif, two columns, inline bold abstract, contents, captions. Calm, few colours.

New project:

```bash
cp -r <elenchus plugin>/templates/paper <project>/learning-paper
cd <project>/learning-paper && mv main.example.typ main.typ
typst compile main.typ learning-paper.pdf
```

## Writing rules (for the teacher, Claude)

1. **Name, never number.** Every card's title is a short, memorable *claim* I can recall on its own:
   "S3 has no folders, only keys", "Retain is the default", "Synth runs, tsc checks".
   Not a topic ("Removal policy") and never "Learning 28".
2. **Show, don't tabulate.** No big tables. Each card gets a concrete `example:` (code, a command,
   or input → output with `pairs(...)`). Use a diagram (`flow`, `vflow`, `area`, `big-picture`)
   whenever something *moves* (requests, values between stacks, DNS lookups, deploy order).
3. **Misconception lives in its card.** My first wrong idea goes into `was:` of the card that corrects it,
   in my own words. Not into a separate table.
4. **A hook to remember.** `hook:` is one line: an image or rule of thumb ("CloudFront's head office is in Virginia").
5. **A question to retrieve.** `ask:` is one self-test question that copying cannot answer;
   `recall()` collects them into a self-test appendix.
6. **Short body.** Two sentences of *why*. The example carries the detail.
7. **Status honestly.** `understood` (filled dot) only after I showed it in my own words or working code,
   else `explained` (hollow dot).
8. **Progress as checklists** with a bar per group (`progress(group: ..., ([task], "done", [note]))`), not a table.

Blocks (see `learning-paper.typ`): `learned(name, status, example, was, hook, ask, where)`, `pairs`,
`flow`, `vflow`, `area`, `node`, `diagram`, `big-picture`, `progress`, `rules` (items or `(name, text)`),
`terms`, `next`, `recall()`, `method(reset:)`.

## Teaching (for the teacher, Claude)

**Focused task briefs.** One location (`file:line`), a skeleton with blanks to fill, one check command,
one check question. Keep the concept short and apart from the instructions.

**Always ship a test.** Whenever the learner writes logic, give a ready-to-run test file:
one command at the top, every case from the task sheet plus edge cases, expected value and *why* per case,
one ✓/✗ line per case, exit code 1 on failure. The learner runs it. Failing cases are teaching material.
Tell them which checker catches what: type checker = types, test = logic, build/synth = wiring, deploy = the service's rules.

## Updating the paper

Add to the paper as understanding lands, not before. Recompile after each edit and send the PDF.
