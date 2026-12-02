# Process

The rain is WorldClim 2.1 monthly precipitation at 2.5 arc-minutes (about 4.5 km), downloaded with `geodata::worldclim_global()` into a cache folder outside the repo. I cropped it to India, summed June to September and the whole year, and saved just those two layers as `data/rain.tif` (0.5 MB). The map is the first divided by the second.

For the boundary I used Natural Earth's India point-of-view version (`admin_0_countries_ind`), which shows the borders as India draws them. The default world layer cuts Kashmir differently.

The 78% is weighted by cell area and by rain, so it is the share of all the water that falls on India, not the average of the pixel shares. Those differ: the median pixel is at 84%, because some of the wettest places, like Kerala and the north-east, get their rain over more of the year.

For plotting I projected the raster to the India Lambert projection (EPSG:7755) at 4 km. The town values are read from the unprojected raster.
