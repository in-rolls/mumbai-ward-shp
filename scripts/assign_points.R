source('scripts/boundaries.R')
a <- cli()
stopifnot(all(c('input', 'output', 'dataset') %in% names(a)))
if (normalizePath(a$input) == normalizePath(a$output, mustWork = FALSE)) stop('Input and output must differ')
id <- if (is.null(a[['id-column']])) 'observation_id' else a[['id-column']]
lon <- if (is.null(a[['longitude-column']])) 'longitude' else a[['longitude-column']]
lat <- if (is.null(a[['latitude-column']])) 'latitude' else a[['latitude-column']]
buffer <- if (is.null(a[['boundary-buffer-m']])) 50 else as.numeric(a[['boundary-buffer-m']])
if (!is.finite(buffer) || buffer < 0) stop('Invalid boundary distance')
year <- if (is.null(a[['election-year']])) NULL else as.integer(a[['election-year']])
dataset <- load_dataset(a$dataset, year)
index <- make_index(dataset$wards, isTRUE(a[['repair-invalid']]))
input <- read.csv(a$input, colClasses = 'character', check.names = FALSE)
stopifnot(all(c(id, lon, lat) %in% names(input)))
results <- lapply(seq_len(nrow(input)), function(i) {
  match <- assign_coordinate(index, input[[lon]][i], input[[lat]][i], buffer)
  match$candidate_ward_keys <- as.character(toJSON(match$candidate_ward_keys, auto_unbox = FALSE))
  as.data.frame(c(list(input_row = i, record_id = input[[id]][i], dataset_id = a$dataset), match))
})
empty <- data.frame(input_row=integer(), record_id=character(), dataset_id=character(), ward_key=character(),
                    match_status=character(), candidate_ward_keys=character(), distance_to_boundary_m=double(),
                    near_boundary=logical(), geometry_repair_used=logical())
output <- if (length(results)) do.call(rbind, results) else empty
dir.create(dirname(a$output), recursive = TRUE, showWarnings = FALSE)
write.csv(output, a$output, row.names = FALSE, na = '')
summary <- list(dataset_id = a$dataset, input_sha256 = hash_file(a$input),
                boundary_sha256 = hash_file(file.path(root, dataset$meta$geojson)),
                requested_election_year = year, input_columns = list(identifier=id,longitude=lon,latitude=lat),
                boundary_buffer_m = buffer, repair_invalid_requested = isTRUE(a[['repair-invalid']]),
                repaired_source_records = sum(index$repaired), row_counts = as.list(table(output$match_status)),
                total_input_rows = nrow(input), near_boundary_matches = sum(output$near_boundary, na.rm = TRUE))
write_json(summary, sub('\\.[^.]+$', '', a$output) |> paste0('.summary.json'))
print(summary$row_counts)
