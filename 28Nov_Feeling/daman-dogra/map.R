library(sf); library(terra); library(ggplot2); library(ggrepel)

f <- "data/wetbulb.tif"
if (!file.exists(f)) {
  cache <- "C:/personal/SA-rbanism/cache"
  ind <- rnaturalearth::ne_download(10, "admin_0_countries_ind", "cultural", destdir = cache, load = TRUE, returnclass = "sf")
  ind <- ind[ind$ADM0_A3 == "IND", "NAME"]
  st_write(ind, "data/india.gpkg", append = FALSE)
  tx <- mask(crop(geodata::worldclim_global("tmax", 2.5, path = cache), vect(ind)), vect(ind))
  vp <- mask(crop(geodata::worldclim_global("vapr", 2.5, path = cache), vect(ind)), vect(ind))
  rh <- clamp(100 * vp / (0.6108 * exp(17.27 * tx / (tx + 237.3))), upper = 100)
  # Stull (2011) wet-bulb from temperature and relative humidity
  tw <- tx * atan(0.151977 * sqrt(rh + 8.313659)) + atan(tx + rh) - atan(rh - 1.676331) + 0.00391838 * rh^1.5 * atan(0.023101 * rh) - 4.686035
  r <- c(round(10 * max(tw)), which.max(tw))
  names(r) <- c("tw10", "month")
  writeRaster(r, f, datatype = "INT2S", gdal = "COMPRESS=DEFLATE", overwrite = TRUE)
}
r <- rast(f)
ind <- st_transform(st_read("data/india.gpkg", quiet = TRUE), 7755)

a <- cellSize(r, unit = "km")
share <- global((r$tw10 >= 260) * a, "sum", na.rm = TRUE)[[1]] / global(a * !is.na(r$tw10), "sum", na.rm = TRUE)[[1]]
stopifnot(share > 0.3, share < 0.7)

df <- setNames(as.data.frame(project(r$tw10 / 10, "EPSG:7755", res = 4000), xy = TRUE), c("x", "y", "tw"))
towns <- data.frame(name = c("Chennai", "Kolkata", "Mumbai", "Delhi", "Patna", "Jaisalmer", "Bengaluru"),
                    lon = c(80.27, 88.36, 72.88, 77.20, 85.14, 70.91, 77.59), lat = c(13.08, 22.57, 19.07, 28.61, 25.60, 26.92, 12.97))
v <- extract(r, towns[, c("lon", "lat")])
towns$label <- sprintf("%s %.1f\u00b0C, %s", towns$name, v$tw10 / 10, month.abb[v$month])
towns[c("x", "y")] <- st_coordinates(st_transform(st_as_sf(towns, coords = c("lon", "lat"), crs = 4326), 7755))
logo <- png::readPNG("data/Logo_Rbanism_ White.png")

p <- ggplot() +
  geom_raster(data = df, aes(x, y, fill = tw)) +
  geom_sf(data = ind, fill = NA, colour = "grey60", linewidth = 0.2) +
  geom_point(data = towns, aes(x, y), size = 1, colour = "white") +
  geom_text_repel(data = towns, aes(x, y, label = label), size = 2.8, colour = "white", bg.colour = "black", bg.r = 0.15,
                  min.segment.length = 0, seed = 28) +
  scale_fill_gradientn("Wet-bulb temperature of an average afternoon in the worst month (\u00b0C)",
                       colours = c("#0b3a53", "#00A99D", "#f3e3c3", "#F7931E", "#d7301f", "#93278F"),
                       values = scales::rescale(c(0, 18, 23, 26, 27.5, 29.5), from = c(0, 29.5)), limits = c(0, 29.5), breaks = c(0, 10, 20, 26, 29), oob = scales::squish) +
  annotation_custom(grid::rasterGrob(logo, x = 0.99, y = 0.99, hjust = 1, vjust = 1, height = unit(0.09, "npc"))) +
  coord_sf(crs = 7755, expand = FALSE) +
  guides(fill = guide_colourbar(title.position = "top", barwidth = unit(7, "cm"), barheight = unit(0.25, "cm"))) +
  labs(
    title = "28Nov_Feeling: How hot it feels",
    subtitle = sprintf("Wet-bulb temperature combines heat and humidity, which is what the body feels when it sweats.\nIn %.0f%% of India the worst month averages 26\u00b0C or more. In most places that is not the hottest\nmonth but a humid monsoon month after it: Delhi is hottest in May but feels worst in July.", 100 * share),
    caption = "Data from WorldClim 2.1 (1970-2000 averages) and Natural Earth. Wet-bulb from the Stull (2011) formula.\nMap by Daman Dogra for Rbanism's #30DayMapChallenge 2026."
  ) +
  theme_void() +
  theme(
    plot.background = element_rect(fill = "#14101a", colour = NA),
    text = element_text(colour = "grey85"),
    plot.title = element_text(face = "bold", size = 17, colour = "white"),
    plot.subtitle = element_text(size = 9, margin = margin(4, 0, 8, 0)),
    plot.caption = element_text(size = 6.5, colour = "grey60", hjust = 0.5),
    legend.position = "bottom", legend.title = element_text(size = 8, hjust = 0.5), legend.text = element_text(size = 7),
    plot.margin = margin(15, 15, 10, 15)
  )

ggsave("map.png", p, width = 2400, height = 3000, units = "px", dpi = 300, bg = "#14101a")
