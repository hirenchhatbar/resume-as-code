// One-column, ATS-safe resume. Data: /data/*.yaml. Choices: /resume/variants/<variant>.yaml.
// Build: make resume V=<variant>
#let p = yaml("/data/profile.yaml")
#let variant = yaml("/resume/variants/" + sys.inputs.at("variant") + ".yaml")

#set document(title: p.name + " – " + variant.headline, author: p.name)
#set page(paper: "a4", margin: (x: 1.8cm, y: 1.6cm))
// Font and body size from the Makefile (FONT=..., files in resume/fonts/; SIZE=... in pt). Libertinus Serif is built into Typst.
#set text(font: sys.inputs.at("font", default: "Libertinus Serif"), size: float(sys.inputs.at("size", default: "10.5")) * 1pt, lang: "en")
#set par(justify: false, leading: 0.55em)

#show heading.where(level: 2): it => block(above: 1.2em, below: 0.6em)[
  #upper(it.body)
  #v(-0.6em)
  #line(length: 100%, stroke: 0.5pt)
]

// From .env via the Makefile (--input phone=...). Never stored in data/.
#let phone = sys.inputs.at("phone", default: none)

#let strip(url) = url.replace(regex("^https://(www\.)?"), "")

// Header: looser line spacing than the body.
#block(below: 1.4em)[
  #set par(leading: 0.85em)
  #text(size: 20pt, weight: "bold")[#p.name] \
  #text(size: 12pt)[#variant.headline] \
  #p.location · #p.work_mode · #p.timezone \
  #link("mailto:" + p.contact.email)[#p.contact.email]#if phone != none [ · #phone (#link("https://wa.me/" + phone.replace(regex("\D"), ""))[WhatsApp])] \
  #p.links.map(l => link(l.url)[#strip(l.url)]).join(" · ")
]

== Summary
#variant.summary.join(" ")

== Technical Skills
#let skills = yaml("/data/skills.yaml").groups
// Each entry: a group id (all items) or (id: ..., only: [...]) (a subset, never a new item).
#for e in variant.skills [
  #let id = if type(e) == str { e } else { e.id }
  #let g = skills.find(g => g.id == id)
  #assert(g != none, message: "unknown skill group in variant: " + id)
  #let items = if type(e) == str { g.items } else { e.only }
  #for i in items { assert(i in g.items, message: "skill not in group " + id + ": " + i) }
  *#g.name:* #items.join(", ") \
]

== Professional Experience
#let jobs = yaml("/data/experience.yaml").jobs
#let months = ("Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec")
#let fmt(d) = months.at(int(d.slice(5)) - 1) + " " + d.slice(0, 4)
#let known = jobs.map(j => j.bullets.map(b => b.id)).flatten()
#for id in variant.experience { assert(id in known, message: "unknown experience bullet in variant: " + id) }
// Every job shows (fixed facts). The variant selects and orders its bullets.
#for j in jobs [
  #block(above: 0.9em, below: 0.4em)[
    #for r in j.roles [
      *#r.title* \
      #j.company, #j.location | #fmt(r.start) – #if "end" in r { fmt(r.end) } else [Present] \
    ]
  ]
  #let bs = variant.experience.map(id => j.bullets.find(b => b.id == id)).filter(b => b != none)
  #list(..bs.map(b => b.text))
]

#let projects = yaml("/data/projects.yaml").projects
#if variant.projects.len() > 0 [
  == Projects
  // Each entry: a project id (full stack) or (id: ..., only: [...]) (a stack subset, never a new item).
  #for e in variant.projects [
    #let id = if type(e) == str { e } else { e.id }
    #let x = projects.find(x => x.id == id)
    #assert(x != none, message: "unknown project in variant: " + id)
    #let stack = if type(e) == str { x.stack } else { e.only }
    #for i in stack { assert(i in x.stack, message: "stack item not in project " + id + ": " + i) }
    #let j = jobs.find(j => j.id == x.job)
    #assert(j != none, message: "unknown job in project " + id + ": " + x.job)
    #block(above: 0.8em, below: 0.8em)[
      *#x.name* – #j.company \
      #x.description \
      _Stack:_ #stack.join(", ")
    ]
  ]
]

== Open Source
#for r in yaml("/data/open-source.yaml").repos [
  #block(above: 0.8em, below: 0.8em)[
    *#r.name* – #link(r.url)[#strip(r.url)] \
    #r.description \
    _Stack:_ #r.stack.join(", ")
  ]
]

#let edu = yaml("/data/education.yaml")
== Education
#for d in edu.degrees [
  #block(above: 0.8em, below: 0.8em)[
    *#d.degree* \
    #d.school, #d.location | #fmt(d.start) – #fmt(d.end)
    #if "subjects" in d [\ Subjects: #d.subjects.join(", ")]
  ]
]
#if edu.certifications.len() > 0 [
  == Certifications
  #list(..edu.certifications.map(c => [#c.name#if "date" in c [ (#fmt(c.date))]#if "subjects" in c [: #c.subjects.join(", ")]]))
]

== Languages
#p.languages.map(l => l.name + " (" + l.level + ")").join(" · ")

// Two pages at most (CLAUDE.md, Format). The build fails instead of writing a longer PDF.
#context {
  let n = counter(page).final().first()
  assert(n <= 2, message: "resume has " + str(n) + " pages, max 2: remove bullets or projects in the variant")
}
