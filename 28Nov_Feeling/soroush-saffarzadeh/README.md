# 28Nov_Feeling: Spatial Sentiment Analysis per Topics in Tehran, 2022-2026

![Map](Nov28_Feeling_Map.png)

**Mapper:** Soroush Saffarzadeh\
**Data:** [Urban Digital Memory: Topic Modeling & Sentiment Analysis Data](https://doi.org/10.4121/60d059e9-991f-4887-802f-3e28e41eb962.v1), 4TU.ResearchData (CC BY-NC-SA 4.0), originally from X (formerly Twitter); place locations geocoded with OpenStreetMap Nominatim

## About the map

The map is derived from the master's thesis entitled ["Urban Digital Memory: Leveraging Social Media Data on Public Spaces to Inform Urban Design Processes"](https://resolver.tudelft.nl/uuid:b53fa71f-14ef-49a9-87a8-4a73372ff841) that focused on the spatial discourses shaped by citizens of Tehran regarding public space interventions and how they expressed their feelings regarding those matters in the form of tweets on X. This map is a fraction of how the analysis would look like if we try to visualize and spatialize it, a starting point towards a well-developed map of digital memories.

## Process

I already had the analyzed data as a csv format which is now published and accessible via [4TU.ResearchData](https://doi.org/10.4121/60d059e9-991f-4887-802f-3e28e41eb962.v1). I attempted geotagging the topics and sentiments based on the key names of the places which topics are related to. Afterwards, I set the CRS of the base layer of Tehran with the geotagged local topics, i.e., points, so the projections would align. After that, I had to visualize the sentiment percentages (tweet counts) for a better understanding of their proportions per topics.

## Run it

From this folder: `Rscript Nov28_Feeling_Script.R`. It writes `Nov28_Feeling_Map.png`.

Packages: sf, ggplot2, magick, patchwork, tidyverse, tidygeocoder, ggrepel, ggforce.

The first run downloads the 4TU data (0.9 MB zip) into `Data/processed_data.csv`, which is git-ignored. The place names are geocoded online with Nominatim, so an internet connection is needed.

Changes from the submitted script, so it runs from a fresh session:

- it downloads the 4TU data when `Data/processed_data.csv` is missing
- it reads `tehran` from `tehran_boundary.gpkg`, which the script used but never loaded
- `tehran_blocks`, the city-block layer behind the rings, was not part of the submission, so it is an empty placeholder. The rings, percentages and legend reproduce exactly, but the block texture only appears in the submitted PNG.
- it saves the map with `png()`, and the logo is drawn on the full page (`upViewport(0)`, `x = 0.70`), so it is no longer lost in the white margin
- the em dash in the caption is now a hyphen, because it was garbled when the script was run with Rscript

The original submission is in [`raw/28Nov_Feelings_SoroushSaffarzadeh`](../../raw/28Nov_Feelings_SoroushSaffarzadeh).

## Files

- [`Nov28_Feeling_Script.R`](Nov28_Feeling_Script.R): R code
- [`Nov28_Feeling_Map.png`](Nov28_Feeling_Map.png): the map, as submitted (163 KB)
- [`tehran_boundary.gpkg`](tehran_boundary.gpkg): Tehran boundary, UTM 39N (224 KB)
- [`Logo_Rbanism_ White.png`](Logo_Rbanism_%20White.png) (114 KB)
- Original text: [`28Nov_Feelings_Description.md`](28Nov_Feelings_Description.md)
