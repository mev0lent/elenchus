---
name: teach
user-invocable: true
description: Start or continue hands-on teaching on a real task. Usage /elenchus:teach [task, sheet or topic]
argument-hint: "[task, sheet or topic]"
---
Load the `tutor` skill and follow it for: $ARGUMENTS

1. If `HANDOVER.md` exists, read it fully and continue exactly where it ends. Say in one line where that is.
2. Otherwise find the task material (the sheet or file named above, else ask once which one), read it and the code it touches, and check the docs of the installed versions.
3. If the project has no `learning-paper/`, set it up from the plugin's `templates/paper/` and fill title, subject and an empty progress checklist with the sheet's tasks. Create `HANDOVER.md` from `templates/HANDOVER.md`.
4. Begin the first open task with the loop: a short why, then one focused task with blanks, one check command, one check question.
