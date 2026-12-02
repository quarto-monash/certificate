# Split a combined certificate PDF into one file per recipient.
#
# Each certificate page carries a PDF bookmark with the recipient's name,
# which is used to name the output files.
#
# Usage (from a shell):
#   Rscript split-certificates.R template.pdf [output-directory]
# or from R:
#   source("split-certificates.R"); split_certificates("template.pdf")
#
# Requires the pdftools and qpdf packages.

split_certificates <- function(pdf, outdir = "certificates") {
  toc <- pdftools::pdf_toc(pdf)
  names <- vapply(toc$children, function(x) x$title, character(1))
  pages <- pdftools::pdf_info(pdf)$pages
  if (length(names) != pages) {
    stop("Found ", length(names), " recipient bookmarks but ", pages, " pages.")
  }
  dir.create(outdir, showWarnings = FALSE, recursive = TRUE)
  slug <- tolower(iconv(names, to = "ASCII//TRANSLIT"))
  slug <- gsub("[^a-z0-9]+", "-", slug)
  slug <- gsub("^-|-$", "", slug)
  slug <- make.unique(slug, sep = "-")
  files <- file.path(outdir, paste0(slug, ".pdf"))
  for (i in seq_along(files)) {
    qpdf::pdf_subset(pdf, pages = i, output = files[i])
  }
  invisible(files)
}

if (!interactive() && sys.nframe() == 0L) {
  args <- commandArgs(trailingOnly = TRUE)
  if (length(args) < 1) stop("Usage: Rscript split-certificates.R file.pdf [outdir]")
  files <- split_certificates(args[1], if (length(args) > 1) args[2] else "certificates")
  cat(files, sep = "\n")
}
