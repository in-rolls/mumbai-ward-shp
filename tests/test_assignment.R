source('scripts/boundaries.R')
rectangle <- function(x1,x2) st_polygon(list(matrix(c(x1,0,x2,0,x2,10,x1,10,x1,0),ncol=2,byrow=TRUE)))
wards <- st_sf(ward_key=c('a','b'),geometry=st_sfc(rectangle(0,10),rectangle(10,20),crs=32643))
index <- make_index(wards)
point <- function(x,y) st_coordinates(st_transform(st_sfc(st_point(c(x,y)),crs=32643),4326))[1,]
p <- point(5,5); stopifnot(assign_coordinate(index,p[1],p[2])$ward_key=='a')
p <- point(30,5); stopifnot(assign_coordinate(index,p[1],p[2])$match_status=='outside')
stopifnot(assign_coordinate(index,'bad',19)$match_status=='invalid_coordinate')
stopifnot(assign_coordinate(index,Inf,19)$match_status=='invalid_coordinate')
overlap <- wards; st_geometry(overlap)[2] <- st_sfc(rectangle(5,15),crs=32643)
p <- point(7,5); stopifnot(assign_coordinate(make_index(overlap),p[1],p[2])$match_status=='ambiguous')
overlap$ward_key <- c('a','a');stopifnot(assign_coordinate(make_index(overlap),p[1],p[2])$ward_key=='a')
stopifnot(inherits(try(load_dataset('mumbai_electoral_2025_pdf',2017),silent=TRUE),'try-error'))
stopifnot(inherits(try(load_dataset('navi_mumbai_111_wards'),silent=TRUE),'try-error'))
stopifnot(assign_coordinate(index,point(5,5)[1],point(5,5)[2],6)$near_boundary)
results <- read.csv('data/elections/mumbai_2026/ward_results.csv')
mapped <- st_read('data/elections/mumbai_2026/ward_results.geojson',quiet=TRUE)
stopifnot(nrow(results)==227, !anyDuplicated(results$ward_no),identical(results$ward_no,1:227),
          identical(results$ward_key,mapped$ward_key),
          all(results$margin_votes==results$winner_votes-results$runner_up_votes),
          identical(results$ward_no[tolower(results$winner_gender_reservation_conflict)=="true"],c(186L,212L)),
          identical(results$ward_no[tolower(results$margin_matches_reported)=="false"],119L))
cat('Spatial assignment and 227-ward result checks passed.\n')
