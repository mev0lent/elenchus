---
name: recall
user-invocable: true
description: Self-test from the learning paper: ask the paper's questions one at a time, the user answers from memory, then compare with the card. Usage /elenchus:recall [words]
argument-hint: "[words]"
---
Read `learning-paper/main.typ`. Collect the cards with an `ask:`; if words are given ($ARGUMENTS), keep the cards whose name or body match, else prefer `explained` cards and the oldest ones.

Ask one question at a time, without showing the card. After the user answers from memory: what held, what faded or drifted (quote the card's example), and one follow-up if the gap is real. When an `explained` card is now shown in their own words, mark it `understood` and recompile the paper. At the end, one line: how many held, which card to look at again.
