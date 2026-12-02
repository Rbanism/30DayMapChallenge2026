# Process

The new tool is `rayshader`, which turns an elevation raster into a shaded 3D model.

The elevation comes from the AWS Terrain Tiles through `elevatr::get_elev_raster()` at zoom 8, reprojected to UTM 45N at 400 m and cropped to a box from 26.2°N to 28.8°N. It is saved as `data/himalaya.tif` (0.9 MB), so later runs don't download anything. Negative heights in the plain are tile errors and are set to 0.

The colours come from `height_shade()` with my own colour stops: green below 300 m, olive and brown in the hills, grey above 3,500 m and white only above about 5,800 m. My first try made the whole Tibetan plateau white. Shadows from `ray_shade()` (sun low in the west-south-west) and `ambient_shade()` give the relief.

`plot_3d()` usually needs an OpenGL window. With `options(rgl.useNULL = TRUE)` and `render_snapshot(software_render = TRUE)` it renders without one, which makes the script work from `Rscript`. The snapshot is trimmed to its content and placed in ggplot for the title, credits and logo.

The 114 km is the straight-line distance from Everest to the nearest 400 m cell below 200 m.
