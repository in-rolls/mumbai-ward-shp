source('scripts/boundaries.R')
if (!requireNamespace('pdftools',quietly=TRUE)) stop('Run Rscript scripts/setup.R first')
directory <- file.path(root,'data/elections/mumbai_2026')
source_file <- file.path(directory,'source/sec_statement_7.pdf')
pages <- pdftools::pdf_data(source_file)
cuts <- c(50,128,155,191,223,266,341,390,443,491,581,628,694,741,792)
records <- list()
for (page_no in seq_along(pages)) {
  words <- pages[[page_no]]
  anchors <- sort(words$y[words$text=='BMC'])
  boundaries <- c(anchors[1]-if(page_no==1) 12 else 30,head(anchors,-1)+diff(anchors)/2,tail(anchors,1)+30)
  if (page_no==1) boundaries[9] <- 412 # Taller runner-up cell in printed row eight.
  words$row <- findInterval(words$y,boundaries)
  words$column <- findInterval(words$x+words$width/2,cuts)
  for (i in seq_along(anchors)) {
    row <- vapply(seq_len(14),function(j) {
      part <- words[words$row==i & words$column==j,]
      paste(part$text[order(part$y,part$x)],collapse=' ')
    },'')
    stopifnot(row[1]=='BMC')
    records[[length(records)+1L]] <- list(cells=row,page=page_no)
  }
}
stopifnot(length(records)==227)
party <- function(x) {
  map <- c('SS (UBT)'='SS-UBT','SAMAJWADI PARTY'='SP','NCP (SP)'='NCP-SP',
           'INDEPENDENT'='IND','VANCHIT BAHUJAN AGHADI'='VBA',
           'JAN PARIVARTAN PARTY'='JPP','AKHIL BHARTIYA SENA'='ABS')
  if (x %in% names(map)) unname(map[x]) else x
}
gazette <- pdftools::pdf_data(file.path(directory,'source/official_results_gazette_2026-01-19.pdf'))
gazette_rows <- list()
for (p in 2:length(gazette)) {
  x <- gazette[[p]]
  x$number <- suppressWarnings(as.integer(chartr('०१२३४५६७८९','0123456789',x$text)))
  wards <- x[!is.na(x$number)&x$x>55&x$x<110&x$y>100,]
  previous <- if(length(gazette_rows)) max(as.integer(names(gazette_rows))) else 0
  wards <- wards[wards$number>previous & wards$number<=227,]
  votes <- x[!is.na(x$number)&x$x>440&x$y>100,]
  for(i in seq_len(nrow(wards))) {
    hit <- which.min(abs(votes$y-wards$y[i]))
    stopifnot(length(hit)==1,abs(votes$y[hit]-wards$y[i])<=3)
    gazette_rows[[as.character(wards$number[i])]] <- c(votes=votes$number[hit],page=p)
  }
}
stopifnot(setequal(names(gazette_rows),as.character(1:227)))
wards <- load_dataset('mumbai_electoral_2025_pdf',2026)$wards
wards <- wards[match(as.character(1:227),wards$ward_no),]
centroids <- st_coordinates(st_transform(st_centroid(st_geometry(st_transform(wards,32643))),4326))
output <- lapply(seq_along(records),function(i) {
  r <- records[[i]]$cells; n <- as.integer(r[3]); g <- gazette_rows[[as.character(n)]]
  stopifnot(n==i,as.integer(r[2])==n,as.integer(r[4])==n,r[7] %in% c('F','M'),as.integer(r[9])==g['votes'])
  winner_votes <- as.integer(r[9]); runner_votes <- as.integer(r[13]); margin <- as.integer(r[14])
  stopifnot(winner_votes>runner_votes,runner_votes>=0,!is.na(margin))
  data.frame(city='Mumbai',election_date='2026-01-15',ward_no=n,winner_name=r[6],
    winner_gender_reported=r[7],winner_party=party(r[8]),winner_votes=winner_votes,
    runner_up_name=r[10],runner_up_party=party(r[12]),runner_up_votes=runner_votes,
    margin_votes=winner_votes-runner_votes,margin_votes_reported=margin,
    margin_matches_reported=winner_votes-runner_votes==margin,reservation_reported=r[5],
    winner_gender_reservation_conflict=grepl('(W)',r[5],fixed=TRUE)&r[7]!='F',
    centroid_latitude=round(centroids[i,2],6),centroid_longitude=round(centroids[i,1],6),
    ward_key=wards$ward_key[i],boundary_file='data/boundaries/mumbai_electoral_2025_pdf/wards.shp',
    statement_page=records[[i]]$page,gazette_page=unname(g['page']),
    official_source_url='https://mahasecelec.in/Forms/Admin/DownloadUploadDocument.aspx')
})
output <- do.call(rbind,output)
stopifnot(identical(output$ward_no,1:227),all(is.finite(output$centroid_latitude)))
csv <- output
for(n in names(csv)[vapply(csv,is.logical,logical(1))]) csv[[n]] <- tolower(as.character(csv[[n]]))
write.csv(csv,file.path(directory,'ward_results.csv'),row.names=FALSE,na='')
mapped <- st_sf(output,geometry=st_geometry(wards))
st_write(mapped,file.path(directory,'ward_results.geojson'),delete_dsn=TRUE,quiet=TRUE)
metadata <- read_json(file.path(directory,'metadata.json'))
metadata$rebuild <- list(language='R',pdf_extractor='pdftools',winning_vote_totals_verified_against_gazette=227,
                          geometry_join='One to one by ward_no',date=as.character(Sys.Date()))
write_json(metadata,file.path(directory,'metadata.json'))
cat('Rebuilt 227 official ward results and mapped polygons.\n')
