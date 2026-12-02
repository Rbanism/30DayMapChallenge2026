library(sf); library(terra); library(ggplot2); library(ggrepel)

f <- "data/rain.tif"
if (!file.exists(f)) {
  cache <- "C:/personal/SA-rbanism/cache"
  # Natural Earth's India point-of-view boundary
  ind <- rnaturalearth::ne_download(10, "admin_0_countries_ind", "cultural", destdir = cache, load = TRUE, returnclass = "sf")
  ind <- ind[ind$ADM0_A3 == "IND", "NAME"]
  st_write(ind, "data/india.gpkg", append = FALSE)
  p <- geodata::worldclim_global("prec", 2.5, path = cache)
  p <- mask(crop(p, vect(ind)), vect(ind))
  r <- c(sum(p[[6:9]]), sum(p))
  names(r) <- c("jjas", "year")
  writeRaster(r, f, datatype = "INT2U", gdal = "COMPRESS=DEFLATE", overwrite = TRUE)
}
r <- rast(f)
ind <- st_transform(st_read("data/india.gpkg", quiet = TRUE), 7755)

a <- cellSize(r, unit = "km")
share <- global(r$jjas * a, "sum", na.rm = TRUE)[[1]] / global(r$year * a, "sum", na.rm = TRUE)[[1]]
stopifnot(share > 0.7, share < 0.85)

s <- project(r$jjas / r$year, "EPSG:7755", res = 4000)
df <- setNames(as.data.frame(s, xy = TRUE), c("x", "y", "s"))
towns <- data.frame(name = c("Chennai", "Srinagar", "Mumbai", "Jaipur", "Kolkata", "Thiruvananthapuram"),
                    lon = c(80.27, 74.80, 72.88, 75.80, 88.36, 76.95), lat = c(13.08, 34.08, 19.07, 26.90, 22.57, 8.50))
towns$s <- extract(r$jjas / r$year, towns[, c("lon", "lat")])[[2]]
towns[c("x", "y")] <- st_coordinates(st_transform(st_as_sf(towns, coords = c("lon", "lat"), crs = 4326), 7755))
towns$label <- sprintf("%s %.0f%%", towns$name, 100 * towns$s)
logo <- png::readPNG("data/Logo_Rbanism_ Full.png")

p <- ggplot() +
  geom_raster(data = df, aes(x, y, fill = s)) +
  geom_sf(data = ind, fill = NA, colour = "grey25", linewidth = 0.25) +
  geom_point(data = towns, aes(x, y), size = 1, colour = "grey10") +
  geom_text_repel(data = towns, aes(x, y, label = label), size = 2.8, colour = "grey10",
                  bg.colour = "white", bg.r = 0.15, min.segment.length = 0, seed = 26) +
  scale_fill_gradientn("Share of the year's rain that falls in June to September",
                       colours = c("#F7931E", "#fbe3bd", "#9ad6cf", "#00A99D", "#0b4f6c"),
                       values = c(0, 0.45, 0.7, 0.85, 1), limits = c(0, 1), labels = scales::percent) +
  annotation_custom(grid::rasterGrob(logo, x = 0.99, y = 0.99, hjust = 1, vjust = 1, height = unit(0.09, "npc"))) +
  coord_sf(crs = 7755, expand = FALSE) +
  guides(fill = guide_colourbar(title.position = "top", barwidth = unit(6, "cm"), barheight = unit(0.25, "cm"))) +
  labs(
    title = "26Nov_Water: Four wet months",
    subtitle = sprintf("%.0f%% of the rain that falls on India comes in the June to September monsoon.\nThe south-east coast and Kashmir get most of theirs at other times of the year.", 100 * share),
    caption = "Data from WorldClim 2.1 (1970-2000 averages) and Natural Earth.\nMap by Daman Dogra for Rbanism's #30DayMapChallenge 2026."
  ) +
  theme_void() +
  theme(
    plot.background = element_rect(fill = "#f6f3ec", colour = NA),
    text = element_text(colour = "grey15"),
    plot.title = element_text(face = "bold", size = 17),
    plot.subtitle = element_text(size = 9.5, margin = margin(4, 0, 8, 0)),
    plot.caption = element_text(size = 6.5, colour = "grey40", hjust = 0.5),
    legend.position = "bottom", legend.title = element_text(size = 8, hjust = 0.5), legend.text = element_text(size = 7),
    plot.margin = margin(15, 15, 10, 15)
  )

ggsave("map.png", p, width = 2400, height = 3000, units = "px", dpi = 300, bg = "#f6f3ec")
