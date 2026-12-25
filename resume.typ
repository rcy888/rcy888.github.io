/// Apply the cv layout to the document.
/// Sets up a header for the front page.
/// Additional sections should be created using other functions, such as `exp` and `edu`.
/// -> content
#let cv(
  /// The person to be listed at the top of the CV.
  /// This is probably where your name goes.
  /// -> content
  author: "",
  /// Your address, preferably in two-line format. -> str | content
  address: "",
  /// A list of contact information. Email, GitHub, and LinkedIn are all good things to put here. -> array
  contacts: (),
  /// Date updated. -> datetime | str
  updated: datetime.today(),
  /// The content of the cv. -> content
  accent_color: (),
  body,
) = {
  // Sets document metadata
  set document(author: author, title: author, date: updated)

  // Document-wide formatting, including font and margins
  set text(
    font: "IBM Plex Sans",
    size: 11pt,
    lang: "en",
  )

  set page(
    margin: (
      top: 1cm,
      bottom: 2cm,
      left: 2cm,
      right: 2cm,
    ),
    footer: [
      #align(center)[
        #smallcaps[#author -- Resume -- #context { counter(page).display("1 of 1", both: true) }]
      ]
    ],
  )

  // Inter headings
  show heading: set text(font: "Inter")

  // shrink headings
  show heading: it => text(it.body, fill: rgb(accent_color))
  show heading.where(level: 1): it => block(below: 6pt, smallcaps(it))
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 2): it => pad(bottom: 6pt, it)
  show heading.where(level: 2): set text(size: 12pt)

  // show heading.where(level: 1): it => [
  //   #pad(top: 0pt, bottom: -15pt, text(size: 12pt)[#smallcaps(it.body)])
  //   #line(length: 100%, stroke: 1pt)
  // ]
  //
  // show heading.where(level: 2): it => text(size: 12pt, it.body)

  // Author (nudged up into the top margin)
  v(-0.4cm)
  align(center)[
    #block(below: 0.8em, text(font: ("Georgia", "Gelasio"), size: 18pt, fill: black, weight: 700, [#smallcaps(author)]))
  ]

  // Contact
  block(
    width: 100%,
    below: 0.6em,
    align(center)[
      #smallcaps[#contacts.join("  |  ")]
    ],
  )

  // Location
  if address != "" {
    align(center)[
      #smallcaps[#address]
    ]
  }

  // Main body.
  set par(justify: true)

  body
}


/// Create an education entry, suitable for one degree and accompanying information.
/// -> content
#let edu(
  /// Degree-granting institution. -> str | content
  institution: "",
  /// Date of graduation / attaining degree. -> str | datetime
  date: "",
  /// Degrees obtained.
  /// Majors are traditionally listed directly with the degree type.
  /// Minors might be listed as an additional entry in the array:
  /// `([Degree], [Minor: Basketweaving])`
  /// -> array
  degrees: "",
  /// Location of institution. -> str | content
  location: "",
  /// (optional) GPA and additional honors. -> str | content
  gpa: "",
  /// (optional) Additional details. -> str | content
  details: "",
) = {
  block[#set par(spacing: 0.65em)
  #grid(
      columns: (1fr, auto),
      column-gutter: 1em,
      align(left)[#set par(justify: false)
        #strong[#institution] \
        #degrees
      ],
      align(right)[
        #emph[#location]\
        #date
      ],
    )
    #{ if details != "" [#details] }
  ]
}


/// Create an entry detailing work experience.
/// -> content
#let exp(
  /// Role at the organization. -> str
  role: "",
  /// Organization that the work took place at. -> str
  org: (),
  /// Start date of employment. -> datetime | str | none
  start: "",
  /// End date of employment. -> datetime | str | none
  end: "",
  /// Location that the work took place at.
  /// List where you actually worked, rather than where the company's main office might be.
  /// -> str
  location: "",
  /// One-sentence summary of the work. -> str | none
  advisor: "",
  /// Detailed description of the work, traditionally in bullet points.
  /// -> content | none
  details: [],
) = {
  block[#set par(spacing: 0.65em)
  #grid(
      columns: (1fr, auto),
      column-gutter: 1em,
      align(left)[#set par(justify: false)
        #strong[#role]
        \ #org
        #{
          if advisor != "" [
            \ #advisor
          ]
        }
      ],
      align(right)[
        #{
          if location != "" [
            #emph[#location]
          ]
        }
        #text[
          \ #{
            if type(start) == datetime {
              start.display("[month repr:long] [year]")
            } else { start }
          } #{
            if end != "" [
              #{
                if type(end) == datetime {
                  end.display("- [month repr:long] [year]")
                } else [\- #end]
              }
            ]
          }]
      ],
    )
  #details]
}


/// Create an entry detailing service to the field.
/// -> content
#let ser(
  /// Role in which you served. -> str
  role: "",
  /// Organization that the service was done with. -> str | none
  org: "",
  /// Start date of work. -> datetime | str | none
  start: "",
  /// End date of work. -> datetime | str | none
  end: "",
  /// One-sentence summary of work. -> str | none
  summary: none,
) = {
  grid(
    columns: (1fr, auto),
      column-gutter: 1em,
    align(left)[#set par(justify: false)
      #org, #strong[#role]
      #{
        if summary != none [
          \ #summary
        ]
      }
    ],
    align(right)[
      #text[
        #{
          if type(start) == datetime {
            start.display("[month repr:long] [year]")
          } else { start }
        } #{
          if end != "" [
            #{
              if type(end) == datetime {
                end.display("- [month repr:long] [year]")
              } else [\- #end]
            }
          ]
        }]
    ],
  )
}


/// Creates an entry for an award, such as a scholarship or fellowship.
/// -> content
#let award(
  /// The name of the award. If it is a specific grant, the identifier can also go here. -> content | str | none
  name: "",
  /// Date the award was given. -> datetime | str | none
  date: "",
  /// Institution that granted the award. -> content | str | none
  from: "",
  /// (optional) Amount of the award. -> content | str | int | none
  amt: "",
  /// (optional) Detailed description of the award. -> content | str | none
  details: "",
) = {
  grid(
    columns: (3em, auto, 3em),
    align(left)[
      #{ if type(date) == datetime [#date.display("[year]")] else [#date] }
    ],
    align(left)[
      #strong[#name,] #text[#from. #details]
    ],
  )
}

#let presentation(
  type: (),
  event: "",
  date: "",
  location: "",
  name: "",
) = {
  grid(
    columns: (4em, auto, 3em),
    align(left)[
      #type
    ],
    align(left)[
      #emph[#name] \ #text[#event. #location. #date.]
    ],
  )
}


/// Skills section formatting, responsible for collapsing individual entries into a single list.
/// -> content
#let skills(
  /// A list of skills in a particular area.
  /// -> array(str, array)
  areas,
) = {
  for area in areas {
    strong[#area.at(0): ]
    area.at(1).join(" | ")
    linebreak()
  }
}

// Public (website) build: typst compile --input public=true resume.typ resume.pdf
// Full build (with phone): typst compile resume.typ resume-full.pdf
#let public = sys.inputs.at("public", default: "false") == "true"

#show: cv.with(
  author: "River Chen",
  address: "",
  contacts: (
    [#link("mailto:riverychen@gmail.com")[riverychen\@gmail.com]],
    ..if not public { ("(240) 401-6568",) },
    [#link("https://linkedin.com/in/river-chen")[linkedin.com/in/river-chen]],
  ),
  accent_color: "#2a4b9e"
)

#align(center)[
  #emph[Physics senior with diverse experience in hardware and software engineering of quantum systems, looking for summer internships with the possibility of extending to an offer.]
]

= Education

#edu(
  institution: "University of Illinois Urbana-Champaign",
  location: "Champaign, IL, USA",
  degrees: "B.S. Physics, Minor in Mathematics & Quantum Information Science",
  date: "Expected May 2027",
  details: [GPA: 3.95 #h(1fr) James Scholar Honors Program in the Grainger College of Engineering],
)

= Experience

#exp(
  role: "Intern, Genesis Program",
  org: [XSD Detector Group, Advanced Photon Source, Argonne National Lab],
  location: "Lemont, IL, USA",
  start: datetime(year: 2026, month: 5, day: 1),
  end: datetime(year: 2026, month: 8, day: 1),
  details: [
    - Automated S#sub[21] measurements of nonlinear superconducting resonators and superconducting nanowire single photon detection devices with a Python scientific instrumentation interface.
    - Performed numerical optimization (lmfit) to fit Lorentzians to resonator data.
  ],
)

#exp(
  role: "Undergraduate Researcher",
  org: [Anderson Lab, IQUIST],
  location: "Champaign, IL, USA",
  start: datetime(year: 2024, month: 8, day: 1),
  end: datetime(year: 2026, month: 11, day: 1),
  details: [
    - Built out and ordered parts for various photonic systems and control hardware.
  ],
)

#exp(
  role: "Research Aide",
  org: [Quantum Information Science and Technology Group, Argonne National Laboratory],
  location: "Lemont, IL, USA",
  start: datetime(year: 2025, month: 5, day: 1),
  end: datetime(year: 2025, month: 8, day: 1),
  details: [
    - Optics and RF signal chain for NV#super[−] spin defect systems.
  ],
)

#exp(
  role: "Undergraduate Researcher",
  org: [NNCI Research Experience for Undergraduates, Cornell NanoScale Facility],
  location: "Ithaca, NY, USA",
  start: datetime(year: 2024, month: 6, day: 1),
  end: datetime(year: 2024, month: 8, day: 1),
  details: [
    - Collaborated with expert technicians to develop a process for fabricating superconducting resonators on a novel material substrate under NSF grant no. NNCI-2025233.
  ],
)

= Leadership and Activities

#exp(
  role: "Lead Organizer",
  org: [Midwest Quantum Hackathon 2026, #link("https://midqwest.dev")[midqwest.dev]],
  location: "Chicago, IL, USA",
  start: "November 2026",
  details: [
    - Led organization of an in-person quantum hackathon with student societies, academic partners, and corporate sponsors (BlueQubit, Infleqtion, Northrop Grumman).
    - Directed event scheduling, sponsor outreach, participant outreach, and creation of promotional materials, and chaired planning committees.
  ],
)

#exp(
  role: "President",
  org: [SIGQuantum, Association for Computing Machinery at UIUC],
  location: "Champaign, IL, USA",
  start: datetime(year: 2025, month: 8, day: 1),
  end: "Present",
  details: [
    - Overseeing weekly event programming, including technical lectures and project teams, for a student organization of more than 40 active members.
    - Coauthored project proposals for corporate funding.
  ],
)

#strong[Previous Activities:] Department of Materials Science and Engineering -- Communications Intern | Illinois Semiconductor Student Association -- Treasurer | Material Advantage -- Treasurer | NSFE Orientation Leader | iGEM at UIUC -- President

= Coursework

Electromagnetic Fields (PHYS 435/436), Quantum Phys (PHYS 486/487), Quantum Optics (ECE 406), Photonic Device Lab (ECE 495), Partial Differential Equations (MATH 442), Abstract Algebra (MATH 417), Quantum Info. Theory (ECE 404), Modern Experimental Physics (PHYS 403).

#emph[Next Semester:] Statistical Phys (PHYS 427), Quantum Algos and Complexity (CS 478), Neural Interface Engineering (ECE 421), Computational Neuroscience (ECE 498 RE).

= Skills

- Programming: Python (pyvisa, lmfit, numpy, matplotlib, pandas), Linux, Git, GitHub.
- Fabrication & Characterization: Photolithography, Sputtering, RIE, AFM, SEM, Probe Station.
- Hardware: Optical alignment, Laser systems, Microwave engineering, ADR fridges, Vacuum systems.
