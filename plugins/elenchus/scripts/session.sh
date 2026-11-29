#!/bin/sh
# SessionStart: if this project is being taught with Elenchus, tell the agent where to resume.
# Prints nothing (and costs nothing) in every other project. No Python needed.
DIR="${CLAUDE_PROJECT_DIR:-$(pwd)}"
HAS_HANDOVER=""; HAS_PAPER=""
[ -f "$DIR/HANDOVER.md" ] && grep -qi "elenchus\|hands-on teaching" "$DIR/HANDOVER.md" && HAS_HANDOVER=1
[ -f "$DIR/learning-paper/main.typ" ] && HAS_PAPER=1
[ -z "$HAS_HANDOVER$HAS_PAPER" ] && exit 0
echo "ELENCHUS: this project is taught hands-on. Use the elenchus:tutor skill."
[ -n "$HAS_HANDOVER" ] && echo "Before continuing project work, read HANDOVER.md completely; it holds the task and teaching state."
[ -n "$HAS_PAPER" ] && echo "The learning paper is learning-paper/main.typ; update it as understanding lands."
exit 0
