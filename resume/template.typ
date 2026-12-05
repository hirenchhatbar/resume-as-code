// One-column, ATS-safe resume. Data: /data/*.yaml. Choices: /resume/variants/<variant>.yaml.
// Build: make resume V=<variant>
#let p = yaml("/data/profile.yaml")
#let variant = yaml("/resume/variants/" + sys.inputs.at("variant") + ".yaml")

#set document(title: p.name + " – " + variant.headline, author: p.name)
// Styling from the Makefile (FONT=..., files in resume/fonts/; SIZE, NAME_SIZE, HEADING_SIZE in pt; LEADING in em;
// MARGIN_X, MARGIN_Y in cm).
// Libertinus Serif is built into Typst. Defaults keep the original layout.
#let opt(key, default) = float(sys.inputs.at(key, default: str(default)))
#let body-size = opt("size", 10.5) * 1pt
#let name-size = opt("name_size", 20) * 1pt
#let heading-size = opt("heading_size", body-size / 1pt) * 1pt
#set page(paper: "a4", margin: (x: opt("margin_x", 1.8) * 1cm, y: opt("margin_y", 1.6) * 1cm))
#set text(font: sys.inputs.at("font", default: "Libertinus Serif"), size: body-size, lang: "en")
#set par(justify: false, leading: opt("leading", 0.55) * 1em)

#let strip(url) = url.replace(regex("^https://(www\.)?"), "")

// Website sub-pages with the full lists, linked at the right of their section heading.
// The heading text stays standard (ATS). Base URL: the `Website` link in data/profile.yaml.
#let site = p.links.find(l => l.label == "Website")
#assert(site != none, message: "data/profile.yaml needs a links entry with label Website")
#let more = (
  "Professional Experience": ("All experience", "experience/"),
  "Projects": ("All projects", "projects/"),
)
#show heading.where(level: 2): it => block(above: 1.2em, below: 0.6em)[
  #text(size: heading-size, upper(it.body))
  #let m = more.at(it.body.text, default: none)
  #if m != none {
    let url = site.url.trim("/", at: end) + "/" + m.at(1)
    h(1fr)
    text(size: 0.9 * body-size, weight: "regular")[#m.at(0) (#link(url)[#strip(url).trim("/", at: end)])]
  }
  #v(-0.6em)
  #line(length: 100%, stroke: 0.5pt)
]

// From .env via the Makefile (--input phone=...). Never stored in data/.
#let phone = sys.inputs.at("phone", default: none)

// Header: looser line spacing than the body.
#block(below: 1.4em)[
  #set par(leading: 0.85em)
  #text(size: name-size, weight: "bold")[#p.name] \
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
#let jobs = yaml("/data/experience.yaml").jobs.filter(j => not j.at("hidden", default: false))
#let months = ("Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec")
#let fmt(d) = months.at(int(d.slice(5)) - 1) + " " + d.slice(0, 4)
// Bullets live on the job, or on each role (shown under that role's title and dates).
#let bullets-of(x) = x.at("bullets", default: ())
#let known = jobs.map(j => (bullets-of(j) + j.roles.map(bullets-of).flatten()).map(b => b.id)).flatten()
#for id in variant.experience { assert(id in known, message: "unknown experience bullet in variant: " + id) }
#let pick(bs) = variant.experience.map(id => bs.find(b => b.id == id)).filter(b => b != none)
// No list at all when nothing is picked: an empty list still adds spacing.
#let bullet-list(bs) = { let p = pick(bs); if p.len() > 0 { list(..p.map(b => b.text)) } }
// Every job that is not `hidden` shows, with all its roles (fixed facts). The variant selects and orders its bullets.
#for j in jobs [
  #for (i, r) in j.roles.enumerate() [
    #block(above: if i == 0 or bullets-of(r).len() > 0 { 0.9em } else { 0em }, below: 0.4em)[
      *#r.title* \
      #j.company, #j.location | #fmt(r.start) – #if "end" in r { fmt(r.end) } else [Present]
    ]
    #bullet-list(bullets-of(r))
  ]
  #bullet-list(bullets-of(j))
]

#let projects = yaml("/data/projects.yaml").projects
#if variant.projects.len() > 0 [
  == Projects
  // Each entry: a project id (full stack) or (id: ..., only: [...]) (a stack subset, never a new item).
  #for e in variant.projects [
    #let id = if type(e) == str { e } else { e.id }
    #let x = projects.find(x => x.id == id)
    #assert(x != none, message: "unknown project in variant: " + id)
    #let stack = if type(e) == str or "only" not in e { x.stack } else { e.only }
    #let all = x.at("bullets", default: ())
    #let bs = if type(e) == str or "bullets" not in e { all } else { e.bullets.map(id => all.find(b => b.id == id)) }
    #assert(bs.all(b => b != none), message: "unknown bullet in project " + id)
    #for i in stack { assert(i in x.stack, message: "stack item not in project " + id + ": " + i) }
    #let j = jobs.find(j => j.id == x.job)
    #assert(j != none, message: "unknown job in project " + id + ": " + x.job)
    #block(above: 0.8em, below: 0.8em)[
      *#x.name* – #j.company \
      #x.description \
      #if bs.len() > 0 { list(..bs.map(b => b.text)) }
      _Stack:_ #stack.join(", ")
    ]
  ]
]

#let repos = yaml("/data/open-source.yaml").repos
#let known-os = repos.map(r => r.at("bullets", default: ()).map(b => b.id)).flatten()
#for id in variant.at("open_source", default: ()) { assert(id in known-os, message: "unknown open source bullet in variant: " + id) }
// `open_source: []` hides the section. Otherwise every repo shows. Without `open_source` in the variant,
// every bullet shows; with it, the listed bullets, in that order.
#if variant.at("open_source", default: none) != () [
== Open Source
#for r in repos [
  #let all = r.at("bullets", default: ())
  #let bs = if "open_source" not in variant { all } else { variant.open_source.map(id => all.find(b => b.id == id)).filter(b => b != none) }
  #block(above: 0.8em, below: 0.8em)[
    *#r.name* (#link(r.url)[#strip(r.url)]) \
    #r.description \
    #if bs.len() > 0 { list(..bs.map(b => b.text)) }
    _Stack:_ #r.stack.join(", ")
  ]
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
