// Map Quarto/Pandoc metadata onto the `certificate` function
// defined in typst-template.typ.
#show: doc => certificate(
$if(certificate-type)$
  kind: "$certificate-type$",
$endif$
$if(program)$
  program: [$program$],
$endif$
  assessed: "$assessed$",
$if(date)$
  date: [$date$],
$endif$
$if(recipients)$
  recipients: (
$for(recipients)$
$if(recipients.name)$
    [$recipients.name$],
$else$
    [$recipients$],
$endif$
$endfor$
  ),
$endif$
$if(recipients-file)$
  recipients-file: [$recipients-file$],
$endif$
$if(signatory)$
  signatory: (
$if(signatory.name)$
    name: [$signatory.name$],
$endif$
$if(signatory.title)$
    title: [$signatory.title$],
$endif$
$if(signatory.affiliation)$
    affiliation: [$signatory.affiliation$],
$endif$
$if(signatory.signature)$
    signature: [$signatory.signature$],
$endif$
  ),
$endif$
$if(m-device)$
  m-device: [$m-device$],
$endif$
$if(partner-logos)$
  partner-logos: (
$for(partner-logos)$
    [$partner-logos$],
$endfor$
  ),
$endif$
$if(wording)$
  wording: (
$if(wording.heading)$
    heading: [$wording.heading$],
$endif$
$if(wording.awarded)$
    awarded: [$wording.awarded$],
$endif$
$if(wording.recognition)$
    recognition: [$wording.recognition$],
$endif$
$if(wording.date)$
    date: [$wording.date$],
$endif$
$if(wording.assessed)$
    assessed: [$wording.assessed$],
$endif$
$if(wording.not-assessed)$
    not-assessed: [$wording.not-assessed$],
$endif$
  ),
$endif$
$if(lang)$
  lang: "$lang$",
$endif$
$if(region)$
  region: "$region$",
$endif$
$if(mainfont)$
  font: "$mainfont$",
$endif$
  doc,
)
