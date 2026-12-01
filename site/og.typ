// Open Graph image (1200x630 PNG) for link previews, built from data/profile.yaml.
// Build: make og  ->  site/public/og.png  (600x315 pt at 144 ppi = 1200x630 px)
#let p = yaml("/data/profile.yaml")
#let url = sys.inputs.at("site", default: "").replace(regex("^https?://"), "").trim("/", at: end)

#let fg = rgb("#1a1a1a")
#let muted = rgb("#5c5c5c")
#let link = rgb("#0b4fb3")

#set page(width: 600pt, height: 315pt, margin: (x: 36pt, y: 30pt), fill: white)
#set text(font: "DejaVu Sans Mono", size: 11pt, fill: muted)

#grid(columns: (1fr, auto), [#p.location], [#p.work_mode · #p.timezone])

#v(1fr)
#text(size: 30pt, weight: "bold", fill: fg)[#p.name]
#v(2pt)
#text(size: 16pt)[#p.tagline]
#v(1fr)

#line(length: 100%, stroke: 0.5pt + muted)
#v(4pt)
#grid(columns: (1fr, auto), align: (left, right),
  text(fill: link)[#url],
  text(size: 16pt, fill: fg)[§],
)
