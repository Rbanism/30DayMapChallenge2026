# Process

This is a raster map that needs only one input: a land mask. I took it from WorldClim 2.1 at 10 arc-minutes (about 18 km), where every cell with a value is land, and saved it as `data/land.tif` (44 KB).

The antipode of (lon, lat) is (lon + 180, -lat). On a global lon/lat grid that is two raster moves: flip the grid north to south, then shift it half way round. In terra that is `flip()`, then setting the extent to 0-360 and calling `rotate()`. Adding the original mask and the moved one gives the three classes on the map.

The 15.4% is weighted by cell area, since lon/lat cells shrink towards the poles. It matches the figure usually quoted, about 15% of land, which is roughly 4.5% of the Earth's surface.

For display I projected to Equal Earth. GDAL filled the corners outside the map outline by wrapping round, so I masked the result with the projected outline of the globe.
