source('scripts/boundaries.R')
a <- cli(); entries <- catalogue()
if (!is.null(a$dataset)) { if (!a$dataset %in% names(entries)) stop('Unknown dataset'); entries <- entries[a$dataset] }
for (meta in entries) {
  wards <- st_read(file.path(root, meta$geojson), quiet = TRUE)
  shp <- st_read(file.path(root, meta$shapefile), quiet = TRUE)
  stopifnot(nrow(wards) == meta$feature_count, length(unique(wards$ward_key)) == meta$unique_ward_count,
            identical(as.character(shp$ward_key), as.character(wards$ward_key)))
  invalid <- !st_is_valid(st_transform(wards,32643))
  metres <- make_index(wards, TRUE)$wards
  overlaps <- list(); neighbors <- st_intersects(metres)
  for (i in seq_len(nrow(metres))) for (j in neighbors[[i]]) {
    if (j <= i || metres$ward_key[i] == metres$ward_key[j]) next
    area <- sum(as.numeric(st_area(suppressWarnings(st_intersection(st_geometry(metres)[i],st_geometry(metres)[j])))))
    if (area > .01) overlaps[[length(overlaps)+1L]] <- list(wards=c(metres$ward_key[i],metres$ward_key[j]),area_m2=area)
  }
  valid_rows <- which(!invalid)
  stopifnot(all(vapply(valid_rows,function(i) isTRUE(st_equals(st_geometry(st_transform(wards[i,],32643)),
             st_geometry(st_transform(shp[i,],32643)),sparse=FALSE)[1,1]),logical(1))))
  report <- list(dataset_id=meta$dataset_id, features=nrow(wards), distinct_wards=length(unique(wards$ward_key)),
                  invalid_ward_records=wards$ward_key[invalid], empty_records=sum(st_is_empty(wards)),
                  overlap_area_threshold_m2=.01, overlap_pair_count=length(overlaps), overlaps=overlaps,
                  pairwise_overlap_area_m2=sum(vapply(overlaps,`[[`,numeric(1),'area_m2')),
                  geometry_repairs_used_for_overlap_measurement=any(invalid),source_geometry_preserved=TRUE,
                  shapefile_record_count_verified=TRUE,geojson_sha256=hash_file(file.path(root,meta$geojson)))
  write_json(report,file.path(root,'reports/validation',paste0(meta$dataset_id,'.json')))
  cat(meta$dataset_id, nrow(wards),'records;',sum(invalid),'invalid;',length(overlaps),'overlap pairs\n')
}
