// Learning paper template, v2: built for revisiting.
// Design guided by the TH Mannheim term-paper template (IEEEtran conference style): Times-like serif,
// two columns, inline bold abstract, contents, captions. On top of that, three rules for retention:
//   1. Every learning has a NAME you can remember (a short claim), never a number.
//   2. Show, don't tabulate: examples, small diagrams, first thought → correction inside the card.
//   3. Retrieval: each card may carry a self-test question; `recall()` collects them at the end.
// Copy this folder into a project, then fill main.typ. See README.md for the writing rules.

#let muted = luma(95)
#let soft = luma(244)
#let accent = rgb("#2f4b7c") // one calm colour, used sparingly

#let paper(title: "", subject: "", affiliation: none, updated: "", abstract: none, body) = {
  set document(title: title)
  set page(paper: "a4", margin: (x: 1.7cm, top: 1.9cm, bottom: 2.2cm), columns: 2, numbering: "1",
    footer: context align(center, text(size: 8pt, counter(page).display())))
  set columns(gutter: 0.6cm)
  set text(font: ("Nimbus Roman", "TeX Gyre Termes", "Libertinus Serif"), size: 10pt, lang: "en")
  set par(justify: true, leading: 0.55em, spacing: 0.75em, first-line-indent: (amount: 1em, all: false))
  set heading(numbering: "1.")
  show heading: set text(size: 10pt)
  show heading.where(level: 1): set text(size: 11.5pt)
  show heading.where(level: 1): set block(above: 1.6em, below: 0.9em)
  show raw: set text(font: ("Nimbus Mono PS", "DejaVu Sans Mono"), size: 8.5pt)
  set list(indent: 0.6em, spacing: 0.6em)
  show figure.caption: it => text(size: 8.5pt)[#it.supplement #context it.counter.display(it.numbering). #h(0.2em)#it.body]
  show figure: set block(above: 1.3em, below: 1.3em)
  set table(stroke: none)

  place(top + center, float: true, scope: "parent", clearance: 1.6em)[
    #text(size: 20pt, title) \
    #v(0.5em)
    #text(size: 10.5pt, subject) \
    #if affiliation != none [#text(size: 9.5pt, style: "italic", affiliation) \ ]
    #text(size: 9pt, style: "italic")[Last updated #updated]
  ]
  if abstract != none {
    par(first-line-indent: 0pt, text(size: 9pt, weight: "bold")[#emph[Abstract]—#abstract])
    v(0.4em)
  }
  {
    set text(size: 9pt)
    show outline.entry.where(level: 1): set text(weight: "bold")
    outline(title: [Contents], depth: 2, indent: 1em)
  }
  body
}

// ---------- diagrams ----------

// One box of a diagram.
#let node(body, fill: white, dashed: false) = box(
  stroke: (paint: black, thickness: 0.6pt, dash: if dashed { "dashed" } else { "solid" }),
  fill: fill, inset: (x: 5pt, y: 4pt), radius: 2pt, align(center, text(size: 8.5pt, body)))

// Horizontal flow: boxes joined by arrows.
#let flow(..steps, label: none) = {
  let s = steps.pos()
  let cells = ()
  for (i, step) in s.enumerate() {
    cells.push(node(step))
    if i < s.len() - 1 { cells.push(align(center + horizon, sym.arrow.r)) }
  }
  block(width: 100%)[
    #if label != none [#text(size: 8.5pt, weight: "bold", label) \ ]
    #grid(columns: s.len() * 2 - 1, column-gutter: 3pt, align: horizon, ..cells)
  ]
}

// Vertical flow for one column: each step is a box, or (box, note on the arrow below it).
#let vflow(..steps) = {
  let s = steps.pos()
  set align(center)
  for (i, st) in s.enumerate() {
    let (b, note) = if type(st) == array { (st.at(0), st.at(1)) } else { (st, none) }
    node(b)
    if i < s.len() - 1 {
      block(above: 2pt, below: 2pt, grid(columns: 2, column-gutter: 4pt, align: horizon,
        text(size: 10pt, sym.arrow.b), if note != none { text(size: 7.5pt, fill: muted, style: "italic", note) }))
    }
  }
}

// A labelled, dashed area (an AWS region, "my laptop", ...) that holds other nodes.
#let area(label, body) = box(stroke: (paint: accent, thickness: 0.6pt, dash: "dashed"), radius: 3pt,
  inset: 5pt, width: 100%)[
  #text(size: 7.5pt, fill: accent, weight: "bold", label) \
  #v(2pt) #align(center, body)
]

#let diagram(caption: none, wide: false, body) = {
  let f = figure(caption: caption, kind: image, supplement: "Figure", block(width: 100%, inset: (y: 4pt), body))
  if wide { place(top, float: true, scope: "parent", clearance: 1.2em, f) } else { f }
}
#let big-picture(caption: none, body) = diagram(caption: caption, wide: true, body)

// Input → output pairs, the readable replacement for a two-column table: pairs(([/a], [b]), ...).
#let pairs(..rows) = {
  set par(justify: false, first-line-indent: 0pt)
  grid(columns: (auto, auto, 1fr), column-gutter: 4pt, row-gutter: 4pt, align: (left, center, left),
    ..rows.pos().map(r => (text(size: 8.5pt, r.at(0)), text(size: 8.5pt, sym.arrow.r), text(size: 8.5pt, r.at(1)))).flatten())
}

// ---------- learnings ----------

// A learning card. The NAME is what to remember: a short claim ("S3 has no folders, only keys"), never a number.
//   status:  "understood" (shown in own words or working code, filled dot) or "explained" (hollow dot)
//   example: content in a shaded box (code, command, input → output with pairs())
//   was:     what I thought first (string or array); the misconception lives next to its correction
//   hook:    one-line memory cue (an image, a rule of thumb)
//   ask:     a self-test question; recall() collects them all at the end
#let learned(name, status: "explained", where: none, hook: none, example: none, was: none, ask: none, body) = {
  let ok = status == "understood"
  block(width: 100%, above: 1.15em, below: 1.15em, breakable: true)[
    #set par(first-line-indent: 0pt)
    #text(fill: if ok { black } else { muted }, size: 9pt, if ok { sym.circle.filled } else { sym.circle.stroked })#h(3pt)#text(weight: "bold", name)#if ask != none { metadata((name: name, ask: ask, ok: ok)) } \
    #body
    #if example != none { block(width: 100%, fill: soft, inset: (x: 6pt, y: 5pt), radius: 2pt, above: 0.5em, below: 0.4em,
      { set par(justify: false); set text(size: 8.5pt); example }) }
    #let notes = ()
    #if was != none {
      let ws = if type(was) == array { was } else { (was,) }
      for w in ws { notes.push(text(size: 8.5pt, fill: muted)[#sym.times#h(3pt)First thought: #emph(w)]) }
    }
    #if hook != none { notes.push(text(size: 8.5pt, fill: accent)[*Remember:* #emph(hook)]) }
    #if where != none { notes.push(text(size: 7.5pt, fill: muted)[See #raw(where)]) }
    #if notes.len() > 0 { block(above: 0.45em, notes.join(linebreak())) }
  ]
}

// Legacy: (I thought, actually) pairs as a quiet list. Prefer `was:` inside the card it belongs to.
#let shifts(caption: [Corrected along the way], ..rows) = block(width: 100%, above: 1em)[
  #text(size: 8.5pt, weight: "bold", caption)
  #for r in rows.pos() [
    #block(above: 0.5em, below: 0.3em, inset: (left: 6pt), stroke: (left: 1.2pt + luma(200)))[
      #set par(first-line-indent: 0pt, justify: false)
      #text(size: 8.5pt, fill: muted)[#sym.times #emph(r.at(0))] \
      #text(size: 8.5pt)[#sym.checkmark #r.at(1)]
    ]
  ]
]

// ---------- project state ----------

// Progress as a checklist with a bar: progress(group: [Assignment 1], ([1 Stack], "done", [note]), ...)
#let progress(group: none, ..rows) = {
  let rs = rows.pos()
  let done = rs.filter(r => r.at(1) == "done").len()
  block(width: 100%, above: 0.8em, below: 0.8em)[
    #set par(first-line-indent: 0pt, justify: false)
    #if group != none [
      #text(weight: "bold", group) #h(1fr)
      #box(width: 2.6cm, height: 5pt, stroke: 0.5pt, radius: 1pt,
        box(width: 100% * done / calc.max(rs.len(), 1), height: 100%, fill: accent, radius: 1pt))
      #h(3pt)#text(size: 8pt)[#done/#rs.len()] \
    ]
    #for r in rs [
      #text(size: 9pt, if r.at(1) == "done" { sym.checkmark } else { text(fill: muted, sym.circle.stroked) })#h(3pt)#text(size: 9pt, weight: "bold", r.at(0))#if r.len() > 2 [#h(4pt)#text(size: 8pt, fill: muted, r.at(2))] \
    ]
  ]
}

// Rules of thumb: items are content, or (name, content) to give the rule a memorable name.
#let rules(..items) = for it in items.pos() {
  block(above: 0.7em, below: 0.7em, par(first-line-indent: 0pt, if type(it) == array [
    #text(weight: "bold", it.at(0)). #it.at(1)
  ] else [#sym.triangle.filled.small.r #it]))
}

#let terms(..pairs) = {
  set par(first-line-indent: 0pt, justify: false)
  grid(columns: (auto, 1fr), column-gutter: 0.8em, row-gutter: 0.55em,
    ..pairs.pos().map(p => (text(weight: "bold", p.at(0)), p.at(1))).flatten())
}

#let next(..items) = list(marker: [☐], ..items.pos())

// Self-test: every card's `ask`, in order. Answer aloud first, then look the card up by its name.
#let recall() = context {
  let items = query(metadata).filter(m => type(m.value) == dictionary and "ask" in m.value)
  set par(first-line-indent: 0pt, justify: false)
  for m in items [
    #block(above: 0.55em, below: 0.55em)[
      #text(size: 9pt)[☐ #m.value.ask] \
      #text(size: 7.5pt, fill: muted)[#sym.arrow.r #m.value.name]
    ]
  ]
}

// ---------- method ----------
// reset: false when an appendix (e.g. the self-test) comes before it.
#let method(reset: true) = [
  #if reset { counter(heading).update(0) }
  #set heading(numbering: "A.")
  = How I learn: the hands-on loop
  One small task at a time. Each loop ends with the tool confirming the result and with me restating it in my own words.

  + *Ground.* The teacher reads the real sheet, code and docs of the _installed_ version; version traps are flagged early.
  + *Model.* The concept and _why_ it exists, tied to an exact `file:line`. Short, kept apart from the instructions.
  + *Task.* One location, a skeleton with blanks to fill, one check command.
  + *My edit.* I change the real file myself.
  + *Check.* One _why_ question that copying cannot answer.
  + *Review.* What is right first, then each gap with its reason. I fix it.
  + *Test.* Every piece of logic comes with a ready-to-run test: one command, expected value and reason per case, ✓/✗ lines.
  + *Confirm.* The real tools run: type check, test, synth or build, deploy.
  + *Sharpen.* I restate it; my drift becomes the card's _first thought_.
  + *Record.* A named card with example, hook and self-test question lands in this paper.
]
