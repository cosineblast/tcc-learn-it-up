
// TODO: figure out the right ABNT spacing 
// TODO: figure out line numbering
// TODO: figure out how to put chapter name in page corner
// TODO: figure out how to put numbers in headings
// TODO: add url link styling

/// General page settings
#let template(doc) = [
  
  #set text(lang: "en", region: "us")
  #set quote(block: true)

  #show heading.where(
    level: 1
  ): it => [
    #text(25pt)[ #it.body ]
  ]

  #show heading.where(
    level: 2
  ): it => [
    #text(16pt)[ #it.body ]
  ]

  #set table(stroke: (x: none))

  #doc
]


#let critical(body, fill: red) = {
  set text(white)
  set align(center)
  rect(
    fill: fill,
    inset: 8pt,
    radius: 4pt,
    [*Critical TODO:\ #body*],
  )
}

#let todo(body, border: gray) = {
  [*TODO: #body*]
}

#let discuss(body, border: gray) = {
  [*DISCUSS: #body*]
}
