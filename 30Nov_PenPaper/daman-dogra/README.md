# 30Nov_PenPaper: The world from memory

![Map](map.png)

**Mapper:** Daman Dogra\
**Data:** my own pen drawing; [Natural Earth](https://www.naturalearthdata.com/) 1:110m coastlines

A world map drawn by hand without looking, then warped onto latitude and longitude and scored against the real coastlines. On average the line is 760 km off. The continents' shapes are recognisable, but the Americas drift far into the Pacific.

What the map shows: [map.md](map.md). How it was made: [process.md](process.md).

## Run it

From this folder: `Rscript map.R`. It rewrites `map.png`. No downloads are needed.

Packages: sf, ggplot2, jpeg, png, rnaturalearth, rnaturalearthdata.

To try it yourself, print `data/sheet.pdf`, draw, photograph it, and replace `data/sketch.jpg` and the four frame-corner pixels at the top of `map.R`.

## Files

- [`map.R`](map.R): the whole pipeline
- [`map.png`](map.png): the map (2.2 MB)
- [`data/sheet.pdf`](data/sheet.pdf): the printable drawing sheet (4 KB)
- [`data/sketch.jpg`](data/sketch.jpg): photo of the drawing (321 KB)
- [`data/Logo_Rbanism_ Full.png`](data/Logo_Rbanism_%20Full.png) (118 KB)
