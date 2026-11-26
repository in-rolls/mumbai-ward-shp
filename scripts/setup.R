packages <- c('sf','jsonlite','digest','pdftools')
missing <- packages[!vapply(packages,requireNamespace,logical(1),quietly=TRUE)]
if (length(missing)) install.packages(missing,repos='https://cloud.r-project.org')
cat('R dependencies available.\n')
