library(terra); library(ggplot2); library(ggrepel)

f <- "data/land.tif"
if (!file.exists(f)) {
  pr <- geodata::worldclim_global("prec", 10, path = "C:/personal/SA-rbanism/cache")[[1]]
  writeRaster(!is.na(pr), f, datatype = "INT1U", gdal = "COMPRESS=DEFLATE", overwrite = TRUE)
}
land <- rast(f)

# The antipode of (lon, lat) is (lon + 180, -lat): flip north-south, then move half way round
anti <- flip(land, "vertical")
ext(anti) <- ext(0, 360, -90, 90)
anti <- rotate(anti)
both <- land & anti

a <- cellSize(land, unit = "km")
share <- global(both * a, "sum")[[1]] / global(land * a, "sum")[[1]]
stopifnot(share > 0.02, share < 0.2)

edge <- rbind(cbind(-180, -90:90), cbind(-180:180, 90), cbind(180, 90:-90), cbind(180:-180, -90))
globe <- project(vect(edge, "polygons", crs = "EPSG:4326"), "+proj=eqearth")
cls <- land + 2 * anti
df <- setNames(as.data.frame(mask(project(cls, "+proj=eqearth", res = 20000, method = "near"), globe), xy = TRUE), c("x", "y", "c"))
df <- df[df$c > 0, ]
df$c <- factor(df$c, 1:3, c("Land with sea on the other side", "Sea with land on the other side", "Land with land on the other side"))

pairs <- data.frame(n = rep(1:5, each = 2),
                    name = c("Spain", "New Zealand", "Argentina", "China", "Colombia", "Indonesia", "Hawaii", "Botswana", "Greenland", "Antarctica"),
                    lon = c(-4, 176, -62, 118, -74, 106, -157, 24, -40, 140), lat = c(40, -40, -32, 32, 4, -4, 20, -20, 72, -72))
pairs[c("x", "y")] <- crds(project(vect(pairs, geom = c("lon", "lat"), crs = "EPSG:4326"), "+proj=eqearth"))
pairs$label <- paste(pairs$n, pairs$name)
logo <- png::readPNG("data/Logo_Rbanism_ White.png")

p <- ggplot() +
  geom_sf(data = sf::st_as_sf(globe), fill = "#15121f", colour = NA) +
  geom_raster(data = df, aes(x, y, fill = c)) +
  geom_text_repel(data = pairs, aes(x, y, label = label), size = 2.6, colour = "white", bg.colour = "black", bg.r = 0.15,
                  min.segment.length = 0, segment.colour = "grey80", segment.size = 0.3, box.padding = 0.6, seed = 29) +
  scale_fill_manual(NULL, values = c("#3b3150", "#0d4f4b", "#F7931E")) +
  annotation_custom(grid::rasterGrob(logo, x = 0.995, y = 1.13, hjust = 1, vjust = 1, height = unit(0.11, "npc"))) +
  coord_sf(crs = "+proj=eqearth", expand = FALSE, clip = "off") +
  labs(
    title = "29Nov_Raster: Dig straight through the Earth",
    subtitle = sprintf("From almost anywhere on land you would come out in the ocean. Only %.1f%% of the world's land\nhas land on the other side. Numbers mark the pairs: Spain sits opposite New Zealand, Argentina opposite China.", 100 * share),
    caption = "Data from WorldClim 2.1 land mask (10 arc-minutes). Equal Earth projection.\nMap by Daman Dogra for Rbanism's #30DayMapChallenge 2026."
  ) +
  theme_void() +
  theme(
    plot.background = element_rect(fill = "#0d0b14", colour = NA),
    text = element_text(colour = "grey85"),
    plot.title = element_text(face = "bold", size = 17, colour = "white"),
    plot.subtitle = element_text(size = 9, margin = margin(4, 0, 10, 0)),
    plot.caption = element_text(size = 6.5, colour = "grey60", hjust = 0.5),
    legend.position = "bottom", legend.text = element_text(size = 7.5),
    plot.margin = margin(15, 20, 10, 20)
  )

ggsave("map.png", p, width = 3000, height = 2000, units = "px", dpi = 300, bg = "#0d0b14")
