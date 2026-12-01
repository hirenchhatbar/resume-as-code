// One-column, ATS-safe resume. Data: /data/*.yaml. Choices: /resume/variants/<variant>.yaml.
// Build: make resume V=<variant>
#let p = yaml("/data/profile.yaml")
#let variant = yaml("/resume/variants/" + sys.inputs.at("variant") + ".yaml")

#set document(title: p.name + " – " + variant.headline, author: p.name)
#set page(paper: "a4", margin: (x: 1.8cm, y: 1.6cm))
#set text(font: "Libertinus Serif", size: 10.5pt, lang: "en")
#set par(justify: false, leading: 0.55em)

#show heading.where(level: 2): it => block(above: 1.2em, below: 0.6em)[
  #upper(it.body)
  #v(-0.6em)
  #line(length: 100%, stroke: 0.5pt)
]

// From .env via the Makefile (--input phone=...). Never stored in data/.
#let phone = sys.inputs.at("phone", default: none)

#let strip(url) = url.replace(regex("^https://(www\.)?"), "")

// Header
#text(size: 20pt, weight: "bold")[#p.name] \
#text(size: 12pt)[#variant.headline] \
#p.location · #p.work_mode · #p.timezone \
#link("mailto:" + p.contact.email)[#p.contact.email]#if phone != none [ · #phone] \
#p.links.map(l => link(l.url)[#strip(l.url)]).join(" · ")

== Languages
#p.languages.map(l => l.name + " (" + l.level + ")").join(" · ")
