options(stringsAsFactors = FALSE)
suppressPackageStartupMessages(library(sf))
library(jsonlite)
library(digest)

root <- normalizePath(if (file.exists('data/catalog.json')) '.' else '..', mustWork = TRUE)
hash_file <- function(path) digest(path, algo = 'sha256', file = TRUE)
read_json <- function(path) fromJSON(path, simplifyVector = FALSE)
write_json <- function(x, path) {
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  write_json_impl <- jsonlite::write_json
  write_json_impl(x, path, auto_unbox = TRUE, pretty = TRUE, null = 'null', digits = NA)
}
catalogue <- function() {
  entries <- read_json(file.path(root, 'data/catalog.json'))$datasets
  setNames(entries, vapply(entries, `[[`, '', 'dataset_id'))
}
load_dataset <- function(name, election_year = NULL) {
  meta <- catalogue()[[name]]
  if (is.null(meta)) stop('Unknown boundary dataset: ', name)
  if (!isTRUE(meta$latest_election_eligible)) stop('Boundary is not latest-election eligible')
  if (!is.null(election_year) && !election_year %in% unlist(meta$election_years)) stop('Election year does not match boundary')
  list(meta = meta, wards = st_read(file.path(root, meta$geojson), quiet = TRUE))
}
cli <- function() {
  args <- commandArgs(trailingOnly = TRUE); out <- list(); i <- 1L
  while (i <= length(args)) {
    key <- sub('^--', '', args[i])
    if (!startsWith(args[i], '--')) stop('Expected --option')
    if (key == 'repair-invalid') { out[[key]] <- TRUE; i <- i + 1L
    } else { if (i == length(args)) stop('Missing option value'); out[[key]] <- args[i+1L]; i <- i+2L }
  }
  out
}
make_index <- function(wards, repair_invalid = FALSE) {
  wards <- st_transform(wards, 32643)
  invalid <- !st_is_valid(wards)
  if (any(st_is_empty(wards))) stop('Empty source geometry')
  if (any(invalid) && !repair_invalid) stop('Invalid source geometry; review or use --repair-invalid')
  if (any(invalid)) st_geometry(wards)[invalid] <- st_make_valid(st_geometry(wards)[invalid])
  if (any(!st_is_valid(wards))) stop('Unusable geometry after repair')
  list(wards = wards, repaired = invalid)
}
assign_coordinate <- function(index, longitude, latitude, buffer_m = 50) {
  if (length(buffer_m) != 1 || !is.finite(buffer_m) || buffer_m < 0) stop('Invalid boundary distance')
  result <- list(ward_key = '', match_status = 'invalid_coordinate', candidate_ward_keys = character(),
                 distance_to_boundary_m = NA_real_, near_boundary = NA, geometry_repair_used = FALSE)
  xy <- suppressWarnings(as.numeric(c(longitude, latitude)))
  if (length(xy) != 2 || any(!is.finite(xy)) || abs(xy[1]) > 180 || abs(xy[2]) > 90) return(result)
  point <- st_transform(st_sfc(st_point(xy), crs = 4326), 32643)
  hits <- st_intersects(point, index$wards)[[1]]
  keys <- sort(unique(index$wards$ward_key[hits]))
  result$candidate_ward_keys <- keys
  result$geometry_repair_used <- any(index$repaired[hits])
  result$match_status <- if (!length(keys)) 'outside' else if (length(keys) > 1) 'ambiguous' else 'matched'
  if (length(keys) == 1) {
    geometry <- st_union(st_geometry(index$wards[index$wards$ward_key == keys, ]))
    distance <- as.numeric(st_distance(point, st_boundary(geometry)))
    result$ward_key <- keys; result$distance_to_boundary_m <- round(distance, 3)
    result$near_boundary <- distance <= buffer_m
  }
  result
}
