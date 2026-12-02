# 29Nov_Raster: Dig straight through the Earth

![Map](map.png)

**Mapper:** Daman Dogra\
**Data:** [WorldClim 2.1](https://www.worldclim.org/data/worldclim21.html) land mask at 10 arc-minutes

Only 15.4% of the world's land has land on its antipode. Spain sits opposite New Zealand, Argentina opposite China, Hawaii opposite Botswana. Nearly everywhere else, a hole straight through the Earth comes out in the sea.

What the map shows: [map.md](map.md). How it was made: [process.md](process.md).

## Run it

From this folder: `Rscript map.R`. It rewrites `map.png`.

Packages: terra, sf, geodata, ggplot2, ggrepel, png.

`data/land.tif` is included. Without it, the script downloads the 7 MB WorldClim precipitation zip to `C:/personal/SA-rbanism/cache` and builds the mask from it; change that path in `map.R` on another machine.

## Files

- [`map.R`](map.R): the whole pipeline
- [`map.png`](map.png): the map (245 KB)
- [`data/Logo_Rbanism_ White.png`](data/Logo_Rbanism_%20White.png) (114 KB)
- [`data/land.tif`](data/land.tif): land mask, 1 = land (43 KB)
