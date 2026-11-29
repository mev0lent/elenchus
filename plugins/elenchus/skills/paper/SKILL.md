---
name: paper
user-invocable: true
description: Set up, update or build this project's learning paper and send the PDF. Usage /elenchus:paper [what to add]
argument-hint: "[what to add]"
---
Load the `tutor` skill, section "Keep the learning paper". Then:

- No `learning-paper/` yet: copy the plugin's `templates/paper/` there, rename `main.example.typ` to `main.typ`, fill title, subject, abstract and the progress checklist.
- Otherwise add what this conversation established and is not in the paper yet ($ARGUMENTS if given): named cards with example, `was:` from the user's own words, hook and ask; progress and open work.
- Compile with `typst compile main.typ <project>-learning-paper.pdf` (install Typst with `pip install typst` if missing), check the rendered pages when the layout changed, and send the PDF.
