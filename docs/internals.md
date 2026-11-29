# Elenchus internals

How the pieces fit. For daily use, see the [README](../README.md).

## Layout

```
elenchus/
├── .claude-plugin/marketplace.json     marketplace for Claude Code and the Claude desktop app
├── .agents/plugins/marketplace.json    marketplace for Codex
└── plugins/elenchus/
    ├── skills/tutor/SKILL.md           the method: the whole teaching loop, tests, paper, handover, safety
    ├── skills/{teach,test,paper,recall,handover}/SKILL.md   commands; each loads the tutor skill
    ├── templates/paper/                Typst learning-paper template and its writing rules
    ├── templates/HANDOVER.md           session handover format
    ├── templates/test-example.mjs      test format (runs on its own)
    ├── hooks/hooks.json                SessionStart only
    ├── scripts/session.sh              silent unless the project has HANDOVER.md or learning-paper/
    └── tests/test_plugin.py            manifests, skills, hook, templates
```

## Design

The method lives in one skill, `tutor`, written as instructions for the agent. Commands are thin entry points into it. There is no state machine: the state of a project lives where a person can read it, in `HANDOVER.md` (tasks, what is understood, open questions, next steps) and in the learning paper (what was learned, with status per card).

The SessionStart hook is a few lines of `sh` without Python. In a project that has an Elenchus `HANDOVER.md` or `learning-paper/main.typ`, it tells the agent to use the tutor skill and to read the handover first. Everywhere else it prints nothing. No hook ever blocks a tool call or a reply.

## Hosts

| Host | Skills and commands | Session hook |
| --- | --- | --- |
| Claude Code CLI, Claude desktop app (Code, Cowork) | yes | yes |
| Codex | yes | no |
| Mistral Vibe | yes, where Vibe loads plugin skills | no |

## Checks

```sh
python3 plugins/elenchus/tests/test_plugin.py
claude plugin validate .
claude plugin validate plugins/elenchus
```

`test_plugin.py` checks one version across the three manifests, that only the core plugin is listed, that the only hook is SessionStart, every skill's frontmatter, the hook's output in an ordinary, a taught and an unrelated project, that the test template passes and fails correctly, and that the paper template compiles with named cards and a self-test (when Node, Typst and `pdftotext` are installed).
