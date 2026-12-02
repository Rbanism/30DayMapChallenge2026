# Process

The inputs are WorldClim 2.1 monthly maximum temperature and water vapour pressure at 2.5 arc-minutes, averages for 1970-2000, downloaded with `geodata::worldclim_global()` into a cache folder outside the repo. The vapour pressure file is large (a 250 MB zip), so that download was the slowest part.

For each month I turned vapour pressure into afternoon relative humidity, using the saturation pressure at the maximum temperature. Then I computed wet-bulb temperature with the Stull (2011) formula, which needs only temperature and relative humidity. I kept the highest monthly value and the month it falls in, and saved both as `data/wetbulb.tif` (180 KB).

The 55% is weighted by cell area. I also checked the timing: in 78% of India the worst-feeling month comes after the hottest month, and in 20% they are the same month.

Averaging hides the extremes. Monthly means smooth out the heatwave days that actually hurt people, so 28 °C here does not mean nobody ever meets 31 °C or more. I chose 26 °C as the threshold because it shows the pattern, not because it is a medical limit.

The boundary is Natural Earth's India point-of-view layer. The map uses the India Lambert projection (EPSG:7755).
