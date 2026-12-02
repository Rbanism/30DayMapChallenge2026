# 30Nov_PenPaper: Delft, in pencil

![Map](delft_pen_and_paper_final.png)

**Mapper:** Athanasia Aristotelous (Instagram: [@athar_arch](https://www.instagram.com/athar_arch))\
**Data:** © OpenStreetMap contributors

## About the map

This map portrays the centre of Delft as a hand-drawn sketch made in R. For Pen&Paper day, I was contemplating drawing a map by hand but ultimately decided to use code to replicate the pen & paper feel.

## Process

I am an Urbanism student and this is only my second map made with R and experience with code overall, so I did use AI to draft lines of code to build upon. I then experimented with all the variables and colours to make my map more 'sketchy' and my lines wobbly and looking hand-drawn.

As my data base I used OpenStreetMap data for RDS files for a simple map that portrays the main spatial elements of Delft in this scale.

The Rbanism challenge 2026 was such a fun experience for me and I'm completing this November not so intimidated with using code. I will definitely be using R and Rstudio for maps in the future and for my graduation.

## Run it

From this folder: `Rscript "pen and paper map.R"`. It writes `delft_pen_and_paper.html`, the bare drawing `delft_pen_and_paper.png`, and the final map `delft_pen_and_paper_final.png`.

Packages: osmdata, sf, dplyr, roughsf, magick, htmlwidgets, pagedown.

- The OSM layers are cached in the `osm_*.rds` files, so no download is needed. Delete them to fetch fresh data from Overpass.
- Saving the PNG needs pandoc, which comes with RStudio, and Chrome or Edge, which pagedown finds on its own.
- roughsf draws with randomness, so every run gives a slightly different "hand".
- The fonts (Pristina, Segoe Print, Baskerville Old Face) are Windows/Office fonts. On other systems, a fallback font is used.

Changes from the submitted script: the logo and Chrome paths pointed to the author's own computer. The logo is now read from this folder, and Chrome is found automatically. The submitted map was renamed from `delft_pen_and_paper.png` to `delft_pen_and_paper_final.png`, the name the script gives the final layout.

The original submission is in [`raw/30Nov_PenPaper_AthanasiaAristotelous`](../../raw/30Nov_PenPaper_AthanasiaAristotelous).

## Files

- [`pen and paper map.R`](pen%20and%20paper%20map.R): R code
- [`delft_pen_and_paper_final.png`](delft_pen_and_paper_final.png): the map (875 KB)
- `osm_building.rds`, `osm_highway.rds`, `osm_leisure.rds`, `osm_natural.rds`, `osm_waterway.rds`: cached OSM data for central Delft (3.1 MB)
- [`Logo_Rbanism_ CL.png`](Logo_Rbanism_%20CL.png)
- Original texts: [`map_description.txt`](map_description.txt), [`process.txt`](process.txt), [`handle.txt`](handle.txt)
