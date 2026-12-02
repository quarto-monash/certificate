// Monash certificate of completion or attendance.
//
// The layout follows the Monash Enterprise Education sample certificate:
// A4 landscape, text panel on the left, photographic "M" device on the right.
// Content rules follow the Monash Professional Development Education
// Procedure: the certificate must state whether the program was assessed,
// and must not refer to the Council or the Vice-Chancellor.

// Convert Pandoc-rendered content (e.g. a file path) back to a plain string.
#let _cert-to-string(it) = {
  if it == none {
    none
  } else if type(it) == str {
    it
  } else if it.has("text") {
    it.text
  } else if it.has("children") {
    it.children.map(_cert-to-string).filter(x => x != none).join()
  } else if it.has("body") {
    _cert-to-string(it.body)
  } else if it.func() == [ ].func() {
    " "
  } else if it.func() == smartquote {
    if it.double { "\"" } else { "'" }
  } else {
    ""
  }
}

// Default wording for each certificate type.
#let _cert-wording = (
  completion: (
    heading: [Certificate of Completion],
    recognition: [In recognition of successfully completing],
  ),
  attendance: (
    heading: [Certificate of Attendance],
    recognition: [In recognition of attending],
  ),
)

// Fail if text refers to the Council or the Vice-Chancellor.
// Deputy and Pro Vice-Chancellors are not the Vice-Chancellor, so are allowed.
#let _cert-check-references(field, value) = {
  let s = _cert-to-string(value)
  if s == none { return }
  let t = s.replace(regex("(?i)(deputy|pro)[- ]vice[- ]chancellor"), "")
  if t.contains(regex("(?i)vice[- ]chancellor|\bcouncil\b")) {
    panic(
      "certificate: `" + field + "` must not refer to the Council or the "
        + "Vice-Chancellor (Monash PDE Procedure). Found: " + s,
    )
  }
}

// The "M" device: a photo with three white wedges cut out to form an M.
// Wedge geometry (fractions of width and height) is measured from the
// Monash brand artwork.
#let _cert-m-device(path, width, height) = box(
  width: width,
  height: height,
  clip: true,
  {
    image(path, width: width, height: height, fit: "cover")
    let wedge(..pts) = place(
      top + left,
      polygon(
        fill: white,
        stroke: none,
        ..pts.pos().map(((x, y)) => (x * width, y * height)),
      ),
    )
    // Top centre wedge
    wedge((0.429, -0.01), (0.563, -0.01), (0.495, 0.355))
    // Bottom left and bottom right wedges
    wedge((0.271, 0.646), (0.271, 1.01), (0.336, 1.01))
    wedge((0.721, 0.646), (0.721, 1.01), (0.655, 1.01))
  },
)

// Text that shrinks to fit the available width.
#let _cert-fit(body, size: 28pt, min-size: 14pt, ..args) = layout(avail => {
  let w = measure(text(size: size, ..args, body)).width
  let s = if w <= avail.width { size } else {
    calc.max(min-size, size * (avail.width / w))
  }
  text(size: s, ..args, body)
})

#let certificate(
  kind: "completion",
  program: none,
  assessed: "",
  date: none,
  recipients: (),
  recipients-file: none,
  signatory: (:),
  m-device: none,
  partner-logos: (),
  wording: (:),
  logo: "monash2.png",
  font: "Fira Sans",
  lang: "en",
  region: "AU",
  doc,
) = {
  // ---- Validate inputs ----------------------------------------------------
  if kind not in _cert-wording {
    panic("certificate: `certificate-type` must be `completion` or `attendance`, not `" + kind + "`.")
  }
  if program == none {
    panic("certificate: `program` must be set.")
  }
  let assessed = if assessed == "true" { true } else if assessed == "false" { false } else {
    panic(
      "certificate: set `assessed: true` or `assessed: false`. The Monash PDE "
        + "Procedure requires certificates to state whether the program was assessed.",
    )
  }

  // Recipients: from the YAML list, then from a CSV file (column `name`,
  // or the first column if there is no `name` column).
  let names = recipients
  if recipients-file != none {
    let rows = csv(_cert-to-string(recipients-file), row-type: dictionary)
    names += rows.map(r => r.at("name", default: r.values().first())).filter(n => n.trim() != "")
  }
  if names.len() == 0 {
    panic("certificate: no recipients. Set `recipients` or `recipients-file`.")
  }

  // Wording, with user overrides
  let words = (
    heading: _cert-wording.at(kind).heading,
    awarded: [This certificate is awarded to],
    recognition: _cert-wording.at(kind).recognition,
    date: [Date Issued],
    assessed: [This was an assessed program.],
    not-assessed: [This was a non-assessed program.],
  ) + wording

  // Signatory: the program leader
  let signatory = (
    name: none,
    title: [Program Leader],
    affiliation: [Monash University],
    signature: none,
  ) + signatory
  for (field, value) in signatory {
    if field != "signature" { _cert-check-references("signatory." + field, value) }
  }
  for (field, value) in words {
    _cert-check-references("wording." + field, value)
  }
  _cert-check-references("program", program)
  _cert-check-references("document body", doc)

  // ---- Page geometry (A4 landscape) ---------------------------------------
  let page-w = 297mm
  let page-h = 210mm
  let m-h = page-h
  let m-w = 0.4344 * m-h // aspect ratio of the brand M device
  let m-right = 14mm
  let m-x = page-w - m-right - m-w
  let margin = (left: 14mm, top: 12mm, bottom: 14mm, right: page-w - m-x + 16mm)

  let m-path = if m-device == none { "m-device.jpg" } else { _cert-to-string(m-device) }

  let ink = rgb("#1a1a1a")
  let grey = rgb("#3c3c3c")

  set document(
    title: _cert-to-string(words.heading) + ": " + _cert-to-string(program),
    author: "Monash University",
  )
  set page(
    width: page-w,
    height: page-h,
    margin: margin,
    numbering: none,
    header: none,
    footer: none,
    background: place(top + left, dx: m-x, _cert-m-device(m-path, m-w, m-h)),
  )
  set text(font: font, lang: lang, region: region, fill: ink)
  set par(justify: false)

  let caps(body) = text(size: 12pt, weight: "regular", fill: grey, tracking: 0.02em, upper(body))

  let description = if doc == [] or doc == none { none } else { doc }

  let signatory-block = block(width: 75mm, {
    set text(size: 9pt)
    set par(leading: 0.55em)
    if signatory.signature != none {
      image(_cert-to-string(signatory.signature), height: 14mm)
      v(1mm)
    }
    if signatory.name != none { text(weight: "bold", signatory.name); linebreak() }
    if signatory.title != none { signatory.title; linebreak() }
    if signatory.affiliation != none { signatory.affiliation }
  })

  let logos-block = if partner-logos.len() > 0 {
    stack(
      dir: ltr,
      spacing: 6mm,
      ..partner-logos.map(p => image(_cert-to-string(p), height: 12mm)),
    )
  }

  // ---- One page per recipient ---------------------------------------------
  // Main text. `s` scales the vertical gaps: 1 reproduces the sample layout;
  // smaller values tighten the spacing when long content would not fit.
  let main-text(name, s) = {
    image(logo, height: 14mm)
    v(12mm * s)
    text(size: 24pt, weight: "bold", upper(words.heading))
    v(9mm * s)
    caps(words.awarded)
    v(7mm * s)
    _cert-fit(name, size: 28pt, min-size: 18pt, weight: "semibold")
    line(length: 100%, stroke: 0.6pt + ink)
    v(9mm * s)
    caps(words.recognition)
    v(4mm * s)
    block(text(size: 18pt, weight: "semibold", program))
    if description != none {
      v(1mm)
      block(text(size: 11pt, fill: grey, description))
    }
    v(8mm * s)
    text(size: 10.5pt, fill: grey)[#words.date: #date]
    linebreak()
    text(size: 10.5pt, fill: grey, if assessed { words.assessed } else { words.not-assessed })
  }

  // Signatory and partner logos, at the bottom of the page.
  let bottom-row = block(breakable: false, grid(
    columns: (1fr, auto),
    align: (left + bottom, right + bottom),
    signatory-block, logos-block,
  ))
  let min-gap = 6mm

  // ---- One page per recipient ---------------------------------------------
  for (i, name) in names.enumerate() {
    if i > 0 { pagebreak() }
    // Invisible PDF bookmark naming the recipient; used for navigation and
    // by split-certificates.R to name one file per recipient.
    place(hide(heading(level: 1, numbering: none, outlined: false, bookmarked: true, name)))
    layout(size => {
      let h(body) = measure(block(width: size.width, body)).height
      let full = h(main-text(name, 1))
      let tight = h(main-text(name, 0))
      let avail = size.height - h(bottom-row) - min-gap
      let s = if full <= avail or full <= tight { 1 } else {
        calc.max(0, (avail - tight) / (full - tight))
      }
      block(height: size.height, breakable: false, {
        main-text(name, s)
        v(1fr)
        bottom-row
      })
    })
  }
}
