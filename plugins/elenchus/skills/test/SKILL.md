---
name: test
user-invocable: true
description: Write a ready-to-run test for the logic the user is working on (sheet cases, edge cases, expected value and why, ✓/✗ lines). Usage /elenchus:test [file or rule]
argument-hint: "[file or rule]"
---
Load the `tutor` skill, section "Always ship a test for logic", for: $ARGUMENTS

Use the project's language and existing test style; without one, follow the plugin's `templates/test-example.mjs`. Put the file next to the code. Include every case from the task sheet plus the edge cases that break naive solutions, each with expected value and why. Run it yourself, make one case fail on purpose once to prove it can fail, then give the user the one command to run it. Do not fix their code: the failing ✗ lines are the teaching material.
