#import "learning-paper.typ": *
#show: paper.with(
  title: "Project title",
  subject: "Learning paper · course or context",
  updated: "YYYY-MM-DD",
  abstract: [Two or three sentences: what this project teaches and how the paper is organised.],
)

#big-picture(caption: [The picture that holds the project together.])[
  #flow(label: [What moves, and in which order], [input], [step], [output])
]

= Progress
#progress(group: [Part 1], ([First task], "done", [short note]), ([Second task], "open"))

= First topic
#learned("A short claim worth remembering", status: "explained", where: "path/to/file:1",
  example: pairs(([input], [what happens]), ([edge case], [what happens instead])),
  was: "what I thought first, in my own words",
  hook: "an image or rule of thumb",
  ask: "A why-question that copying cannot answer?")[
  Two sentences of why.]

= Rules of Thumb
#rules(([A name], [A habit worth keeping.]))

= Glossary
#terms(("Term", [Meaning.]))

= Open Work
#next([What comes next.])

#counter(heading).update(0)
#set heading(numbering: "A.")
= Self-Test
Answer aloud, then look the card up by its name.
#recall()

#method(reset: false)
