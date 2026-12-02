

<!-- README.md is generated from README.qmd. Please edit that file -->

# Monash Certificate Format Template

This is a Quarto template for Typst that creates Monash University
certificates of completion or attendance for professional development
education (PDE) programs. It follows the Monash Enterprise Education
[digital
credentials](https://www.monash.edu/learning-teaching/enterprise-education/digital-credentials)
sample certificate and the certification rules in the [Professional
Development Education
Procedure](https://publicpolicydms.monash.edu/Monash/documents/1935782).

One render produces one page per recipient.

## Creating a new certificate

``` bash
quarto use template quarto-monash/certificate
```

This will install the extension and create an example qmd file that you
can use as a starting place.

## Installation for existing document

From the quarto project or document directory, run:

``` bash
quarto install extension quarto-monash/certificate
```

## Options

``` yaml
format: certificate-typst
certificate-type: completion    # completion (default) or attendance
program: Introduction to data visualization
assessed: true                  # required: true or false
date: today                     # shown as "Date Issued"
recipients:                     # one certificate page per name
  - Marie Curie
  - Ada Lovelace
recipients-file: participants.csv  # optional CSV with a `name` column
signatory:                      # the PDE program leader
  name: Professor Dianne Cook
  title: Program Leader         # default
  affiliation: Monash University  # default
  signature: signature.png      # optional image
m-device: photo.jpg             # optional photo, cut into the "M" device
partner-logos: [partner.png]    # optional
wording:                        # optional overrides of the template text
  heading: Certificate of Completion
  awarded: This certificate is awarded to
  recognition: In recognition of successfully completing
  date: Date Issued
  assessed: This was an assessed program.
  not-assessed: This was a non-assessed program.
```

Any text in the body of the document appears below the program name,
e.g. the program hours and dates.

Recipients can be given in `recipients`, in `recipients-file`, or both.
In the CSV file, names are taken from the `name` column (or the first
column if there is no `name` column).

## Monash rules

Section 6.3 of the Professional Development Education Procedure says a
certificate must state whether the program was assessed, may be signed
by the PDE program leader or the dean (or delegate), and must not
include the Monash coat of arms or seal or refer to the Council or the
Vice-Chancellor. The format enforces what it can:

- rendering fails unless `assessed` is set to `true` or `false`;
- rendering fails if the signatory, wording, program or body refers to
  the Council or the Vice-Chancellor (Deputy and Pro Vice-Chancellors
  are allowed);
- the signatory defaults to the program leader;
- only the Monash logo is used, never the coat of arms or seal.

## One PDF per recipient

Each page has a PDF bookmark with the recipient’s name. To split the
combined PDF into one file per recipient (requires the R packages
pdftools and qpdf):

``` bash
Rscript split-certificates.R template.pdf certificates
```

## Example

[![](examples/template.png)](examples/template.pdf)
