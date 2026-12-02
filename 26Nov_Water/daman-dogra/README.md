# 26Nov_Water: Four wet months

![Map](map.png)

**Mapper:** Daman Dogra\
**Data:** [WorldClim 2.1](https://www.worldclim.org/data/worldclim21.html) monthly precipitation, 1970-2000; [Natural Earth](https://www.naturalearthdata.com) India point-of-view boundary (public domain)

78% of the rain that falls on India comes between June and September. Chennai and Srinagar are the exceptions.

What the map shows: [map.md](map.md). How it was made: [process.md](process.md).

## Run it

From this folder: `Rscript map.R`. It rewrites `map.png`.

Packages: sf, terra, geodata, rnaturalearth, ggplot2, ggrepel, png.

`data/rain.tif` and `data/india.gpkg` are included. Without them, the script downloads about 70 MB of WorldClim rasters and the Natural Earth boundary to `C:/personal/SA-rbanism/cache`; change that path in `map.R` on another machine.

## Files

- [`map.R`](map.R): the whole pipeline
- [`map.png`](map.png): the map (635 KB)
- [`data/Logo_Rbanism_ Full.png`](data/Logo_Rbanism_%20Full.png) (118 KB)
- [`data/rain.tif`](data/rain.tif): June-September and yearly rain in mm (543 KB)
- [`data/india.gpkg`](data/india.gpkg) (228 KB)
