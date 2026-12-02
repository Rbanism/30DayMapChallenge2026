library(sf); library(ggplot2)

img <- jpeg::readJPEG("data/sketch.jpg")

# Frame corners in the photo (x, y pixels), clockwise from top left, and what they stand for
px <- cbind(c(291, 1696, 1709, 276), c(287, 293, 998, 996))
ll <- cbind(c(-180, 180, 180, -180), c(90, 90, -90, -90))
A <- rbind(cbind(px, 1, 0, 0, 0, -px * ll[, 1]), cbind(0, 0, 0, px, 1, -px * ll[, 2]))
h <- solve(A, c(ll[, 1], ll[, 2]))

ink <- which(pmax(img[, , 1], img[, , 2], img[, , 3]) < 0.7 & img[, , 3] - img[, , 1] > 0.05, arr.ind = TRUE)
x <- ink[, 2]; y <- ink[, 1]; den <- h[7] * x + h[8] * y + 1
pen <- data.frame(lon = (h[1] * x + h[2] * y + h[3]) / den, lat = (h[4] * x + h[5] * y + h[6]) / den)
pen <- unique(round(pen[abs(pen$lon) < 178 & abs(pen$lat) < 88, ] * 4) / 4)

coast <- rnaturalearth::ne_coastline(110)
pen$km <- as.numeric(st_distance(st_as_sf(pen, coords = c("lon", "lat"), crs = 4326), st_union(coast))) / 1000
err <- mean(pen$km)
stopifnot(err > 50, err < 1500)

real <- as.data.frame(st_coordinates(coast))
sheet <- img[150:1075, 255:1735, ]
top <- 100 + 360 * dim(sheet)[1] / dim(sheet)[2]
logo <- png::readPNG("data/Logo_Rbanism_ Full.png")

p <- ggplot() +
  annotation_custom(grid::rasterGrob(sheet), xmin = -180, xmax = 180, ymin = 100, ymax = top) +
  annotation_custom(grid::rasterGrob(logo), xmin = 135, xmax = 180, ymin = -135, ymax = -95) +
  annotation_custom(grid::rectGrob(gp = grid::gpar(fill = "white", col = "grey80")), xmin = -180, xmax = 180, ymin = -90, ymax = 90) +
  geom_path(data = real, aes(X, Y, group = L1), colour = "grey55", linewidth = 0.3) +
  geom_point(data = pen, aes(lon, lat, colour = km), size = 0.35, shape = 15) +
  scale_colour_gradientn("How far my line is from the real coast (km)", colours = c("#00A99D", "#F7931E", "#93278F"),
                         limits = c(0, 1500), oob = scales::squish, breaks = c(0, 500, 1000, 1500), labels = c("0", "500", "1,000", "1,500+")) +
  coord_fixed(xlim = c(-180, 180), ylim = c(-135, top), expand = FALSE) +
  guides(colour = guide_colourbar(title.position = "top", barwidth = unit(6, "cm"), barheight = unit(0.25, "cm"))) +
  labs(
    title = "30Nov_PenPaper: The world from memory",
    subtitle = sprintf("Top: the world as I drew it, pen on paper, without looking. Bottom: my lines warped onto latitude\nand longitude, over the real coastlines in grey. On average my coast is %s km from the real one.",
                       format(round(err, -1), big.mark = ",")),
    caption = "Data from my own drawing and Natural Earth coastlines.\nMap by Daman Dogra for Rbanism's #30DayMapChallenge 2026."
  ) +
  theme_void() +
  theme(
    plot.background = element_rect(fill = "#f4f1ea", colour = NA),
    text = element_text(colour = "grey25"),
    plot.title = element_text(face = "bold", size = 17, colour = "grey10"),
    plot.subtitle = element_text(size = 9, margin = margin(4, 0, 8, 0)),
    plot.caption = element_text(size = 6.5, colour = "grey45", hjust = 0.5),
    legend.position = "inside", legend.position.inside = c(0.45, 0.04), legend.direction = "horizontal", legend.title = element_text(size = 8, hjust = 0.5), legend.text = element_text(size = 7),
    plot.margin = margin(15, 15, 10, 15)
  )

ggsave("map.png", p, width = 2400, height = 3000, units = "px", dpi = 300, bg = "#f4f1ea")
