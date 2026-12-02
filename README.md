

<!-- README.md is generated from README.qmd. Please edit that file -->

# Monash Certificate Format Template

This is a Quarto template that assists you in creating Monash University
certificates of completion or attendance for professional development
education (PDE) programs. It uses Typst (`certificate-typst`), and
follows the Monash Enterprise Education [digital
credentials](https://www.monash.edu/learning-teaching/enterprise-education/digital-credentials)
sample certificate and the [Professional Development Education
Procedure](https://publicpolicydms.monash.edu/Monash/documents/1935782).
One render produces one page per recipient.

## Creating a new certificate

You can use this as a template to create a certificate. To do this, use
the following command:

``` bash
quarto use template quarto-monash/certificate
```

This will install the extension and create an example qmd file that you
can use as a starting place for your certificate.

## Installation for existing document

You may also use this format with an existing Quarto project or
document. From the quarto project or document directory, run the
following command to install this format:

``` bash
quarto install extension quarto-monash/certificate
```

## Example

[![](examples/template.png)](examples/template.pdf)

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
  signature: signature.png      # optional image (PNG, JPG or SVG)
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

## Signature

The signature image is shown 14mm high above the signatory’s name. A
transparent PNG or an SVG works best; a clean scan on white paper is
also fine, as the page behind it is white. A phone photo or a grey scan
will show its background as a box, so clean it first (requires the R
package magick):

``` bash
Rscript clean-signature.R signature.jpg    # writes signature-clean.png
```

This evens out the lighting, makes the paper transparent, gives the ink
a single solid colour and crops to the signature. Add a third argument
to choose the ink colour,
e.g. `Rscript clean-signature.R signature.jpg signature-clean.png black`.
Check the result before using it.

## One PDF per recipient

Each page has a PDF bookmark with the recipient’s name. To split the
combined PDF into one file per recipient (requires the R packages
pdftools and qpdf):

``` bash
Rscript split-certificates.R template.pdf certificates
```
