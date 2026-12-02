# ------------------------------------------------------------------
# #30DayMapChallenge (Rbanism) - Day 30: Pen & Paper
# Delft binnenstad as a rough pencil sketch
# Packages: osmdata, sf, roughsf, dplyr, pagedown, magick
# ------------------------------------------------------------------

# First time only:
# install.packages(c("osmdata", "sf", "roughsf", "dplyr", "htmlwidgets", "pagedown", "magick"))

library(osmdata)
library(sf)
library(dplyr)
library(roughsf)
library(magick)

# --- 1. Area: the historic centre inside the canal ring ------------
bb <- c(xmin = 4.3490, ymin = 52.0040, xmax = 4.3680, ymax = 52.0175)

# Several Overpass servers: if one is busy (HTTP 504 / 429), try the next.
overpass_servers <- c(
  "https://overpass-api.de/api/interpreter",
  "https://overpass.kumi.systems/api/interpreter",
  "https://maps.mail.ru/osm/tools/overpass/api/interpreter",
  "https://overpass.private.coffee/api/interpreter"
)

# Downloads are cached in .rds files, so re-running the script is instant
# and only the layers that failed are fetched again.
get_osm <- function(key, value = NULL) {
  cache <- paste0("osm_", key, ".rds")
  if (file.exists(cache)) return(readRDS(cache))
  
  for (attempt in 1:2) {
    for (server in overpass_servers) {
      set_overpass_url(server)
      message("Downloading '", key, "' from ", server, " ...")
      res <- tryCatch({
        q <- opq(bbox = bb, timeout = 180)
        q <- if (is.null(value)) add_osm_feature(q, key = key) else add_osm_feature(q, key = key, value = value)
        osmdata_sf(q)
      }, error = function(e) { message("  failed: ", conditionMessage(e)); NULL })
      if (!is.null(res)) { saveRDS(res, cache); return(res) }
      Sys.sleep(5)
    }
  }
  stop("All Overpass servers are busy right now - wait a few minutes and run again.")
}

# --- 2. Download OSM data ------------------------------------------
buildings_raw <- get_osm("building")
water_raw     <- get_osm("natural", "water")
canals_raw    <- get_osm("waterway", c("canal", "river"))
parks_raw     <- get_osm("leisure", c("park", "garden"))
streets_raw   <- get_osm("highway", c("primary", "secondary", "tertiary",
                                      "residential", "unclassified",
                                      "living_street", "pedestrian"))

# --- 3. Helpers ------------------------------------------------------
# Dutch national grid (RD New) so the drawing keeps true proportions
crs_nl <- 28992
clip_box <- st_as_sfc(st_bbox(bb, crs = 4326)) |> st_transform(crs_nl)

# roughsf draws only simple POLYGON / LINESTRING / POINT
as_polys <- function(osm) {
  parts <- Filter(Negate(is.null), list(osm$osm_polygons, osm$osm_multipolygons))
  do.call(rbind, lapply(parts, \(p) st_sf(geometry = st_geometry(p)))) |>
    st_make_valid() |>
    st_transform(crs_nl) |>
    st_intersection(clip_box) |>
    st_collection_extract("POLYGON") |>
    st_cast("MULTIPOLYGON") |>
    st_cast("POLYGON") |>
    st_simplify(dTolerance = 0.5) |>
    filter(!st_is_empty(geometry))
}

as_lines <- function(osm, cols = "geometry") {
  osm$osm_lines |>
    select(any_of(cols)) |>
    st_transform(crs_nl) |>
    st_intersection(clip_box) |>
    st_collection_extract("LINESTRING") |>
    st_cast("MULTILINESTRING") |>
    st_cast("LINESTRING")
}

# --- 4. Style the layers (pencil palette) ---------------------------
graphite <- "#3a3a3a"

water <- as_polys(water_raw) |>
  mutate(fill = "#7d9fb5", color = "#4f6f84", stroke = 1,
         fillstyle = "hachure", fillweight = 0.6,
         hachureangle = 20, hachuregap = 4)

canals <- as_lines(canals_raw) |>
  mutate(color = "#4f6f84", stroke = 1.2)

parks <- as_polys(parks_raw) |>
  mutate(fill = "#8aa27a", color = "#5d7350", stroke = 0.8,
         fillstyle = "cross-hatch", fillweight = 0.4, hachuregap = 5)

buildings <- as_polys(buildings_raw) |>
  filter(as.numeric(st_area(geometry)) > 15) |>          # drop sheds & slivers
  mutate(fill = graphite, color = graphite, stroke = 0.6,
         fillstyle = "hachure", fillweight = 0.35,
         hachureangle = -41, hachuregap = 3.5)

streets <- as_lines(streets_raw, c("highway", "geometry")) |>
  mutate(color = "#8c8c8c",
         stroke = ifelse(highway %in% c("primary", "secondary", "tertiary"), 1.6, 0.7)) |>
  select(-highway)

# A few landmarks, hand-labelled
landmarks <- st_as_sf(
  data.frame(
    label = c("Nieuwe Kerk", "Oude Kerk", "Stadhuis", "Oostpoort"),
    lon   = c(4.36070, 4.35530, 4.35780, 4.36560),
    lat   = c(52.01200, 52.01290, 52.01140, 52.00780)
  ),
  coords = c("lon", "lat"), crs = 4326
) |>
  st_transform(crs_nl) |>
  mutate(fill = "#b3392f", color = "#b3392f", size = 9,
         label_pos = c("e", "e", "e", "w"))   # Oostpoort label on the left, so it stays inside the map

# --- 5. Draw ----------------------------------------------------------
# keep the canvas in the same aspect ratio as the area
bx <- st_bbox(clip_box)
w  <- 620   # keep <= ~650 so the PNG snapshot isn't cut off on the right
h  <- round(w * (bx$ymax - bx$ymin) / (bx$xmax - bx$xmin))

sketch <- roughsf(
  list(water, parks, canals, streets, buildings, landmarks),
  title        = "Delft, in pencil",
  caption      = NULL,   # added later with magick (section 7), which allows line breaks
  title_font   = "34px Pristina, 'Segoe Print', 'Comic Sans MS', cursive",
  font         = "16px 'Segoe Print', 'Comic Sans MS', cursive",
  roughness    = 1.6,
  bowing       = 1.2,
  simplification = 0.6,
  width  = w,
  height = h
)

sketch   # opens in the RStudio Viewer / browser. Re-run for a new "hand".

# --- 6. Save -----------------------------------------------------------
# Interactive HTML (always works):
htmlwidgets::saveWidget(sketch, "delft_pen_and_paper.html", selfcontained = TRUE)

# PNG with a paper-coloured background (needs: install.packages("pagedown"))
Sys.setenv(PAGEDOWN_CHROME = "C:/Program Files/Google/Chrome/Application/chrome.exe")
save_roughsf(sketch, "delft_pen_and_paper.png", background = "#f6f1e4", wait = 6)

# --- 7. Final layout with magick: drawing + caption + logo ----------
paper     <- "#f6f1e4"
logo_path <- "C:/Users/arist/Documents/UNI/Rbanism Challenge/Logo_Rbanism_ CL.png"

# 7a. The drawing: cut away all the empty paper around title + map,
#     then add an even 30 px margin on all sides.
#     After this, the centre of the image is the centre of the map.
drawing <- image_read("delft_pen_and_paper.png") |>
  image_trim(fuzz = 10) |>
  image_border(paper, "30x30")

width_px <- image_info(drawing)$width

# 7b. Caption: three centred lines, same width as the drawing
caption <- image_blank(width_px, 75, paper) |>
  image_annotate(
    paste(
      "Day 30: Pen & Paper",
      "Data from OpenStreetMap contributors",
      "Map by Athanasia Aristotelous for Rbanism's #30DayMapChallenge",
      sep = "\n"
    ),
    gravity = "center",
    size    = 15,          # lower to 14 if the last line is too wide
    font    = "Baskerville Old Face",
    color   = "#3a3a3a"
  )

# 7c. Logo: white background made transparent, scaled to 80 px tall, centred
logo <- image_read(logo_path) |>
  image_transparent("white", fuzz = 10) |>
  image_scale("x80")

logo_row <- image_blank(width_px, 110, paper) |>
  image_composite(logo, gravity = "center")

# 7d. Stack them and save
final <- image_append(c(drawing, caption, logo_row), stack = TRUE)
image_write(final, "delft_pen_and_paper_final.png")
final   # preview in the Viewer
