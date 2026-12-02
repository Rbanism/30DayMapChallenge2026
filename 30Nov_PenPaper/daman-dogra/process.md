# Process

1. Sheet. A4 landscape with a 260 × 130 mm frame, made with grid in R and printed as `data/sheet.pdf`. The 2:1 frame is what makes the drawing measurable: each corner is a known point on the globe.
2. Drawing. Coastlines only, in pen, without a reference map.
3. Photo. A phone photo (HEIC), converted to a 2000 px JPG with magick.
4. Warp. I read the four frame corners off the photo in pixels. A homography (eight linear equations, solved with `solve()`) maps those to (±180°, ±90°), which also corrects for the camera not being square to the paper.
5. Ink. Pixels that are dark and bluer than red count as pen, which leaves out the black frame and printed text. Points within 2° of the frame edge are dropped, and the rest are thinned to one per 0.25° cell, about 21,000 in all.
6. Score. The great-circle distance from each point to the Natural Earth 110 m coastline, using sf and s2.

What I learned: a photo is fine as data once you have four known corners. The homography is only a few lines of base R.
