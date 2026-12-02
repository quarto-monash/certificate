# Prepare a signature image for `signatory.signature`.
#
# Turns a scan or phone photo of a signature into a transparent PNG:
# uneven lighting is evened out, the paper is made transparent, the ink is
# given a single solid colour, and the image is cropped to the signature.
# Run it once, check the result, and use the PNG in the certificate.
#
# Usage (from a shell):
#   Rscript clean-signature.R signature.jpg [output.png] [ink-colour]
# or from R:
#   source("clean-signature.R"); clean_signature("signature.jpg", ink = "black")
#
# Requires the magick package.

clean_signature <- function(
  input,
  output = sub("(\\.[^.]+)?$", "-clean.png", input),
  ink = NULL,
  paper = 0.85,
  max_width = 2000
) {
  img <- magick::image_read(input) |>
    magick::image_background("white") |>
    magick::image_flatten()
  if (magick::image_info(img)$width > max_width) {
    img <- magick::image_resize(img, as.character(max_width))
  }
  info <- magick::image_info(img)
  gray <- magick::image_convert(img, colorspace = "gray")

  # Estimate the paper by closing (removing the dark strokes) and blurring,
  # then divide by it so the paper is about 1 everywhere. This is done on a
  # small copy, so that thick strokes are removed too, and quickly.
  bg <- gray |>
    magick::image_scale("200x200") |>
    magick::image_morphology("Close", "Disk:8") |>
    magick::image_blur(8, 8) |>
    magick::image_resize(paste0(info$width, "x", info$height, "!"))
  v <- as.integer(magick::image_data(gray, "gray"))[, , 1] / 255
  b <- as.integer(magick::image_data(bg, "gray"))[, , 1] / 255
  v[] <- pmin(1, v / pmax(b, 1 / 255))

  # Opacity: 0 at or above `paper`, rising to 1 at the darkest ink.
  dark <- min(stats::quantile(v, 0.002), paper - 0.2)
  alpha <- v
  alpha[] <- pmin(1, pmax(0, (paper - v) / (paper - dark)))
  if (!any(alpha > 0.5)) stop("No signature found in ", input, ".")

  # Ink colour: the median colour of solid ink, unless given.
  rgb <- as.integer(magick::image_data(img, "rgb")) / 255
  if (is.null(ink)) {
    solid <- alpha >= 0.9
    ink <- apply(rgb, 3, function(ch) stats::median(ch[solid]))
  } else {
    ink <- grDevices::col2rgb(ink)[, 1] / 255
  }

  out <- array(0, dim = c(dim(alpha), 4))
  for (k in 1:3) out[, , k] <- ink[k]
  out[, , 4] <- alpha
  magick::image_read(out) |>
    magick::image_trim() |>
    magick::image_border("transparent", "4x4") |>
    magick::image_write(output, format = "png")
  invisible(output)
}

if (!interactive() && sys.nframe() == 0L) {
  args <- commandArgs(trailingOnly = TRUE)
  if (length(args) < 1) {
    stop("Usage: Rscript clean-signature.R signature.jpg [output.png] [ink-colour]")
  }
  out <- if (length(args) > 1) args[2] else sub("(\\.[^.]+)?$", "-clean.png", args[1])
  ink <- if (length(args) > 2) args[3] else NULL
  cat(clean_signature(args[1], out, ink = ink), "\n")
}
