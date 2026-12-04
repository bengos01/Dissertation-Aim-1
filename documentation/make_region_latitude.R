# Builds documentation/region_latitude.csv: midpoint latitude (degrees south) of each region's
# mainland extent (offshore islands west of 77°W excluded; Chilean Antarctica not in the source maps).
# Source: chilemapas package data (github.com/pachadotdev/chilemapas). Usage:
# Rscript documentation/make_region_latitude.R <path-to-chilemapas/data> documentation/region_latitude.csv
suppressMessages(library(sf))
args <- commandArgs(TRUE); dd <- args[1]; out <- args[2]
load(file.path(dd,"mapa_comunas.rda")); load(file.path(dd,"codigos_territoriales.rda"))
m <- sf::st_as_sf(mapa_comunas)
# Exclude insular comunas far from the mainland: Isla de Pascua (05201), Juan Fernandez (05104)
m <- m[!m$codigo_comuna %in% c("05201","05104"), ]
res <- do.call(rbind, lapply(split(m, m$codigo_region), function(d){
  g <- sf::st_cast(sf::st_union(d$geometry), "POLYGON"); cx <- sf::st_coordinates(suppressWarnings(sf::st_centroid(g)))[,1]; g <- g[cx > -77]
  b <- sf::st_bbox(g); data.frame(region_code=as.integer(d$codigo_region[1]), north_deg_s=round(-b[["ymax"]],2), south_deg_s=round(-b[["ymin"]],2)) }))
res$latitude_mid_deg_s <- round((res$north_deg_s+res$south_deg_s)/2,1)
nm <- unique(codigos_territoriales[,c("codigo_region","nombre_region")]); nm$region_code <- as.integer(nm$codigo_region)
res <- merge(res, nm[,c("region_code","nombre_region")], by="region_code")
res <- res[order(res$latitude_mid_deg_s), c("region_code","nombre_region","north_deg_s","south_deg_s","latitude_mid_deg_s")]
names(res)[2] <- "region_name"
print(res, row.names=FALSE)
x <- res$latitude_mid_deg_s; cat("median", median(x), "Q1", quantile(x,.25,type=7), "Q3", quantile(x,.75,type=7), "range", range(x), "\n")
write.csv(res, out, row.names=FALSE)
