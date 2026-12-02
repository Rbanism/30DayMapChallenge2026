# 28Nov_Feeling: How hot it feels

![Map](map.png)

**Mapper:** Daman Dogra\
**Data:** [WorldClim 2.1](https://www.worldclim.org/data/worldclim21.html) monthly maximum temperature and vapour pressure, 1970-2000; [Natural Earth](https://www.naturalearthdata.com) India point-of-view boundary (public domain)

In 55% of India the worst month has an average afternoon wet-bulb temperature of 26 °C or more. In most places the month that feels worst is a humid monsoon month, not the hottest one.

What the map shows: [map.md](map.md). How it was made: [process.md](process.md).

## Run it

From this folder: `Rscript map.R`. It rewrites `map.png`.

Packages: sf, terra, geodata, rnaturalearth, ggplot2, ggrepel, png.

`data/wetbulb.tif` and `data/india.gpkg` are included. Without them, the script downloads about 320 MB of WorldClim rasters (about 700 MB unpacked) and the Natural Earth boundary to `C:/personal/SA-rbanism/cache`; change that path in `map.R` on another machine.

## Files

- [`map.R`](map.R): the whole pipeline
- [`map.png`](map.png): the map (764 KB)
- [`data/Logo_Rbanism_ White.png`](data/Logo_Rbanism_%20White.png) (114 KB)
- [`data/wetbulb.tif`](data/wetbulb.tif): worst-month wet-bulb temperature (°C × 10) and its month (180 KB)
- [`data/india.gpkg`](data/india.gpkg) (228 KB)
