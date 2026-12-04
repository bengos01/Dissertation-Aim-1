# Run once after each EndNote export, from the project folder:
#   source("manuscript/fix_bib.R")
#
# EndNote's BibTeX export drops the trailing comma on organization authors
# (e.g., "Instituto Nacional de Estadisticas"), so citations show only the
# last word ("Estadisticas 2024"). This wraps any author with no comma in
# braces so it is printed as one name.

bib_file <- "manuscript/references.bib"
bib <- readLines(bib_file, encoding = "UTF-8", warn = FALSE)

is_author <- grepl("^\\s*author = \\{", bib)

fix_line <- function(line) {
  inner <- sub("^(\\s*author = \\{)(.*)(\\},?)$", "\\2", line)
  prefix <- sub("^(\\s*author = \\{).*$", "\\1", line)
  suffix <- sub("^.*(\\},?)$", "\\1", line)
  people <- strsplit(inner, " and ", fixed = TRUE)[[1]]
  people <- ifelse(!grepl(",", people) & !grepl("^\\{.*\\}$", people),
                   paste0("{", people, "}"), people)
  paste0(prefix, paste(people, collapse = " and "), suffix)
}

bib[is_author] <- vapply(bib[is_author], fix_line, character(1), USE.NAMES = FALSE)
writeLines(bib, bib_file, useBytes = TRUE)
message("Fixed organization authors in ", bib_file)

# Keep surname particles (e.g., "van der Ven") in short citations: citeproc
# otherwise prints "Ven et al." Wrap "van der Ven" as one surname.
bib <- readLines(bib_file, encoding = "UTF-8", warn = FALSE)
bib <- gsub("van der Ven, ", "{van der Ven}, ", bib, fixed = TRUE)
writeLines(bib, bib_file, useBytes = TRUE)

# Tidy fields EndNote exports oddly for specific records.
bib <- readLines(bib_file, encoding = "UTF-8", warn = FALSE)
bib <- sub("volume = {Volume 71 - 2026},", "volume = {71},\n   pages = {1608806},\n   DOI = {10.3389/ijph.2026.1608806},", bib, fixed = TRUE)
bib <- sub("note = {doi: 10.1016/j.lana.2026.101721},", "pages = {101721},", bib, fixed = TRUE)
writeLines(bib, bib_file, useBytes = TRUE)
