options(rgl.useNULL = TRUE)
pdf(NULL)
library(sf); library(terra); library(rayshader); library(ggplot2)

f <- "data/himalaya.tif"
if (!file.exists(f)) {
  bb <- st_sf(geometry = st_as_sfc(st_bbox(c(xmin = 84.5, xmax = 88.5, ymin = 25.3, ymax = 29), crs = 4326)))
  e <- project(rast(elevatr::get_elev_raster(bb, z = 8, clip = "bbox")), "EPSG:32645", res = 400)
  e <- clamp(crop(e, ext(270000, 630000, 2900000, 3190000)), lower = 0)
  writeRaster(e, f, datatype = "INT2S", gdal = "COMPRESS=DEFLATE", overwrite = TRUE)
}
e <- rast(f)
pts <- st_coordinates(st_transform(st_sfc(st_point(c(86.925, 27.988)), st_point(c(85.32, 27.71)), st_point(c(88.147, 27.703)), crs = 4326), 32645))

# horizontal distance from Everest to the nearest ground below 200 m
low <- xyFromCell(e, which(values(e) < 200))
km <- min(sqrt((low[, 1] - pts[1, 1])^2 + (low[, 2] - pts[1, 2])^2)) / 1000
stopifnot(km > 50, km < 250)

m <- raster_to_matrix(e)
br <- c(0, 300, 1500, 3500, 4800, 5800, 9000)
i <- approx(br, seq_along(br), xout = seq(0, max(m), length.out = 256))$y
cols <- colorRampPalette(c("#4f7a3a", "#a9a66a", "#9b7b5b", "#8f8378", "#b9b4ad", "#f6f6f8", "#ffffff"))(700)[round((i - 1) / 6 * 699) + 1]
img <- add_shadow(height_shade(m, texture = cols), ray_shade(m, zscale = 400, sunaltitude = 25, sunangle = 250, multicore = TRUE), 0.15)
img <- add_shadow(img, ambient_shade(m, zscale = 400, multicore = TRUE), 0.3)
plot_3d(img, m, zscale = 180, theta = 0, phi = 32, zoom = 0.62, fov = 30, windowsize = c(1500, 1000), solid = FALSE, shadow = FALSE, background = "#0d1117")
for (j in 1:3) render_label(m, lat = pts[j, 2], long = pts[j, 1], extent = ext(e), zscale = 180, altitude = 11000,
                            text = c("Everest", "Kathmandu", "Kangchenjunga")[j], textcolor = "white", linecolor = "white", textsize = 1.4, linewidth = 2)
snap <- tempfile(fileext = ".png")
render_snapshot(snap, software_render = TRUE, width = 2400, height = 1600)
a <- png::readPNG(snap)
keep <- abs(a[, , 1] - a[1, 1, 1]) + abs(a[, , 3] - a[1, 1, 3]) > 0.03
rr <- range(which(rowSums(keep) > 0)); cc <- range(which(colSums(keep) > 0))
a <- a[rr[1]:rr[2], cc[1]:cc[2], ]

logo <- png::readPNG("data/Logo_Rbanism_ White.png")
p <- ggplot() +
  annotation_custom(grid::rasterGrob(a)) +
  annotation_custom(grid::rasterGrob(logo, x = 0.99, y = 0.01, hjust = 1, vjust = 0, height = unit(0.13, "npc"))) +
  labs(
    title = "27Nov_NewTool: The Himalaya rising from the plain",
    subtitle = sprintf("Everest stands just %.0f km from ground that is below 200 m. The view looks north over Nepal from the Bihar plain.\nMade with rayshader, a new tool for me. Heights are stretched 2.2 times.", km),
    caption = "Data from AWS Terrain Tiles (SRTM and other sources) via elevatr.\nMap by Daman Dogra for Rbanism's #30DayMapChallenge 2026."
  ) +
  theme_void() +
  theme(
    plot.background = element_rect(fill = "#0d1117", colour = NA),
    text = element_text(colour = "grey85"),
    plot.title = element_text(face = "bold", size = 17, colour = "white"),
    plot.subtitle = element_text(size = 9.5, margin = margin(4, 0, 0, 0)),
    plot.caption = element_text(size = 6.5, colour = "grey60", hjust = 0.5),
    plot.margin = margin(15, 15, 10, 15)
  )

ggsave("map.png", p, width = 3000, height = 2000, units = "px", dpi = 300, bg = "#0d1117")
