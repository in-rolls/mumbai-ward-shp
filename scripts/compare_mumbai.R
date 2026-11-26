source('scripts/boundaries.R')
ids <- c('mumbai_electoral_2025_pdf','mumbai_electoral_2025_gist')
layers <- lapply(ids,function(id) st_transform(load_dataset(id,2026)$wards,32643))
layers <- lapply(layers,function(x) x[order(as.integer(x$ward_no)),])
stopifnot(all(layers[[1]]$ward_no == layers[[2]]$ward_no),nrow(layers[[1]])==227)
rows <- lapply(seq_len(227),function(i) {
  a <- st_geometry(layers[[1]])[i]; b <- st_geometry(layers[[2]])[i]
  shared <- sum(as.numeric(st_area(suppressWarnings(st_intersection(a,b)))))
  union <- as.numeric(st_area(st_union(c(a,b))))
  data.frame(ward_no=i,pdf_area_m2=as.numeric(st_area(a)),gist_area_m2=as.numeric(st_area(b)),
               intersection_m2=shared,union_m2=union,iou=shared/union,
               symmetric_difference_m2=union-shared,
               centroid_distance_m=as.numeric(st_distance(st_centroid(a),st_centroid(b))),
               vertex_hausdorff_distance_m=as.numeric(st_distance(a,b,which='Hausdorff')))
})
rows <- do.call(rbind,rows)
a <- st_union(layers[[1]]); b <- st_union(layers[[2]])
summary <- list(datasets=ids,metric_crs='EPSG:32643',ward_count=227,
                 coverage_iou=as.numeric(st_area(st_intersection(a,b))/st_area(st_union(c(a,b)))),
                 weighted_ward_iou=sum(rows$intersection_m2)/sum(rows$union_m2),
                 median_ward_iou=median(rows$iou),minimum_ward_iou=min(rows$iou),
                 median_centroid_distance_m=median(rows$centroid_distance_m),
                 input_sha256=setNames(lapply(ids,function(id)hash_file(file.path(root,catalogue()[[id]]$geojson))),ids))
write.csv(rows,file.path(root,'reports/mumbai_ward_comparison.csv'),row.names=FALSE)
write_json(summary,file.path(root,'reports/mumbai_boundary_comparison_r.json'))
print(summary[3:7])
