# 27Nov_NewTool: The Himalaya rising from the plain

![Map](map.png)

**Mapper:** Daman Dogra\
**Data:** [AWS Terrain Tiles](https://registry.opendata.aws/terrain-tiles/) (SRTM and other sources) via [elevatr](https://cran.r-project.org/package=elevatr)

A 3D view from the Bihar plain to Everest, which is only 114 km from ground below 200 m. Made with rayshader.

What the map shows: [map.md](map.md). How it was made: [process.md](process.md).

## Run it

From this folder: `Rscript map.R`. It rewrites `map.png`. Rendering takes about a minute.

Packages: sf, terra, elevatr, rayshader, ggplot2, png.

`data/himalaya.tif` is included. Without it, the script downloads the terrain tiles (a few MB). No OpenGL window is needed: the 3D view uses rayshader's software renderer.

## Files

- [`map.R`](map.R): the whole pipeline
- [`map.png`](map.png): the map (2.4 MB)
- [`data/Logo_Rbanism_ White.png`](data/Logo_Rbanism_%20White.png) (114 KB)
- [`data/himalaya.tif`](data/himalaya.tif): elevation, 400 m cells, UTM 45N (882 KB)
