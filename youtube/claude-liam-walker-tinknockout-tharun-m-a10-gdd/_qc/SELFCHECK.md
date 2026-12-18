# SELFCHECK.md — GATE T functions on the STILL-typed beats (real images masked)

Written by `_tools/selfcheck.py` (Claude). GATE T skips STILL beats; this runs its unmodified pixel
checks, with no pattern exemptions, at 20 %, 50 % and 97 % of each beat, after masking the embedded
real image to the page colour. It checks the film's own type, not the images' diegetic text.

FAILs: 0

| beat | pattern | t | mask (4K px) | check | status | detail |
|---|---|---|---|---|---|---|
| B05 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | min-size | PASS | min text-run height 41px >= floor 41px (individual-char fallback at 2×) |
| B05 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | overflow | PASS | no text-run blobs above noise threshold |
| B05 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | contrast | PASS | contrast 10.36:1 >= 4.5:1 |
| B05 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | contrast-local | PASS | no text-run blobs found for per-blob check |
| B05 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | bbox-overlap | PASS | fewer than 2 text-run blobs — no overlaps possible |
| B05 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | min-size | PASS | min text-run height 41px >= floor 41px (individual-char fallback at 2×) |
| B05 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | overflow | PASS | no text-run blobs above noise threshold |
| B05 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | contrast | PASS | contrast 10.01:1 >= 4.5:1 |
| B05 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | contrast-local | PASS | no text-run blobs found for per-blob check |
| B05 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | bbox-overlap | PASS | fewer than 2 text-run blobs — no overlaps possible |
| B05 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | min-size | PASS | min text-run height 41px >= floor 41px (individual-char fallback at 2×) |
| B05 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | overflow | PASS | no text-run blobs above noise threshold |
| B05 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | contrast | PASS | contrast 9.97:1 >= 4.5:1 |
| B05 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | contrast-local | PASS | per-blob contrast min 6.50:1 >= 3.0:1 (1 blobs) |
| B05 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | bbox-overlap | PASS | fewer than 2 text-run blobs — no overlaps possible |
| B07 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | min-size | PASS | min text-run height 49px >= floor 41px |
| B07 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | overflow | PASS | all text runs inside safe area (192,108)→(3648,2052) |
| B07 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | contrast | PASS | contrast 9.97:1 >= 4.5:1 |
| B07 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | contrast-local | PASS | per-blob contrast min 9.29:1 >= 3.0:1 (4 blobs) |
| B07 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | bbox-overlap | PASS | no text-run bbox overlaps above 10% tolerance |
| B07 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | min-size | PASS | min text-run height 49px >= floor 41px |
| B07 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | overflow | PASS | all text runs inside safe area (192,108)→(3648,2052) |
| B07 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | contrast | PASS | contrast 9.97:1 >= 4.5:1 |
| B07 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | contrast-local | PASS | per-blob contrast min 9.25:1 >= 3.0:1 (4 blobs) |
| B07 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | bbox-overlap | PASS | no text-run bbox overlaps above 10% tolerance |
| B07 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | min-size | PASS | min text-run height 49px >= floor 41px |
| B07 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | overflow | PASS | all text runs inside safe area (192,108)→(3648,2052) |
| B07 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | contrast | PASS | contrast 9.97:1 >= 4.5:1 |
| B07 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | contrast-local | PASS | per-blob contrast min 9.25:1 >= 3.0:1 (4 blobs) |
| B07 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | bbox-overlap | PASS | no text-run bbox overlaps above 10% tolerance |
| B08 | footage | 0.20 | [200, 400, 2760, 1840] | min-size | PASS | min text-run height 49px >= floor 41px |
| B08 | footage | 0.20 | [200, 400, 2760, 1840] | overflow | PASS | all text runs inside safe area (192,108)→(3648,2052) |
| B08 | footage | 0.20 | [200, 400, 2760, 1840] | contrast | PASS | contrast 10.55:1 >= 4.5:1 |
| B08 | footage | 0.20 | [200, 400, 2760, 1840] | contrast-local | PASS | per-blob contrast min 10.24:1 >= 3.0:1 (2 blobs) |
| B08 | footage | 0.20 | [200, 400, 2760, 1840] | bbox-overlap | PASS | no text-run bbox overlaps above 10% tolerance |
| B08 | footage | 0.50 | [200, 400, 2760, 1840] | min-size | PASS | min text-run height 49px >= floor 41px |
| B08 | footage | 0.50 | [200, 400, 2760, 1840] | overflow | PASS | all text runs inside safe area (192,108)→(3648,2052) |
| B08 | footage | 0.50 | [200, 400, 2760, 1840] | contrast | PASS | contrast 10.56:1 >= 4.5:1 |
| B08 | footage | 0.50 | [200, 400, 2760, 1840] | contrast-local | PASS | per-blob contrast min 10.20:1 >= 3.0:1 (2 blobs) |
| B08 | footage | 0.50 | [200, 400, 2760, 1840] | bbox-overlap | PASS | no text-run bbox overlaps above 10% tolerance |
| B08 | footage | 0.97 | [200, 400, 2760, 1840] | min-size | PASS | min text-run height 49px >= floor 41px |
| B08 | footage | 0.97 | [200, 400, 2760, 1840] | overflow | PASS | all text runs inside safe area (192,108)→(3648,2052) |
| B08 | footage | 0.97 | [200, 400, 2760, 1840] | contrast | PASS | contrast 10.26:1 >= 4.5:1 |
| B08 | footage | 0.97 | [200, 400, 2760, 1840] | contrast-local | PASS | per-blob contrast min 10.20:1 >= 3.0:1 (2 blobs) |
| B08 | footage | 0.97 | [200, 400, 2760, 1840] | bbox-overlap | PASS | no text-run bbox overlaps above 10% tolerance |
| B09 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | min-size | PASS | min text-run height 41px >= floor 41px (individual-char fallback at 2×) |
| B09 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | overflow | PASS | no text-run blobs above noise threshold |
| B09 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | contrast | PASS | contrast 10.39:1 >= 4.5:1 |
| B09 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | contrast-local | PASS | per-blob contrast min 8.69:1 >= 3.0:1 (1 blobs) |
| B09 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | bbox-overlap | PASS | fewer than 2 text-run blobs — no overlaps possible |
| B09 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | min-size | PASS | min text-run height 41px >= floor 41px (individual-char fallback at 2×) |
| B09 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | overflow | PASS | no text-run blobs above noise threshold |
| B09 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | contrast | PASS | contrast 10.36:1 >= 4.5:1 |
| B09 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | contrast-local | PASS | per-blob contrast min 8.69:1 >= 3.0:1 (1 blobs) |
| B09 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | bbox-overlap | PASS | fewer than 2 text-run blobs — no overlaps possible |
| B09 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | min-size | PASS | min text-run height 41px >= floor 41px (individual-char fallback at 2×) |
| B09 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | overflow | PASS | no text-run blobs above noise threshold |
| B09 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | contrast | PASS | contrast 10.00:1 >= 4.5:1 |
| B09 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | contrast-local | PASS | per-blob contrast min 7.20:1 >= 3.0:1 (1 blobs) |
| B09 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | bbox-overlap | PASS | fewer than 2 text-run blobs — no overlaps possible |
| B10 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | min-size | PASS | min text-run height 41px >= floor 41px (individual-char fallback at 2×) |
| B10 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | overflow | PASS | no text-run blobs above noise threshold |
| B10 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | contrast | PASS | contrast 10.39:1 >= 4.5:1 |
| B10 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | contrast-local | PASS | no text-run blobs found for per-blob check |
| B10 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | bbox-overlap | PASS | fewer than 2 text-run blobs — no overlaps possible |
| B10 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | min-size | PASS | min text-run height 41px >= floor 41px (individual-char fallback at 2×) |
| B10 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | overflow | PASS | no text-run blobs above noise threshold |
| B10 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | contrast | PASS | contrast 10.00:1 >= 4.5:1 |
| B10 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | contrast-local | PASS | no text-run blobs found for per-blob check |
| B10 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | bbox-overlap | PASS | fewer than 2 text-run blobs — no overlaps possible |
| B10 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | min-size | PASS | min text-run height 41px >= floor 41px (individual-char fallback at 2×) |
| B10 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | overflow | PASS | no text-run blobs above noise threshold |
| B10 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | contrast | PASS | contrast 10.00:1 >= 4.5:1 |
| B10 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | contrast-local | PASS | no text-run blobs found for per-blob check |
| B10 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | bbox-overlap | PASS | fewer than 2 text-run blobs — no overlaps possible |
| B11 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | min-size | PASS | min text-run height 44px >= floor 41px |
| B11 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | overflow | PASS | all text runs inside safe area (192,108)→(3648,2052) |
| B11 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | contrast | PASS | contrast 10.42:1 >= 4.5:1 |
| B11 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | contrast-local | PASS | per-blob contrast min 9.55:1 >= 3.0:1 (4 blobs) |
| B11 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | bbox-overlap | PASS | no text-run bbox overlaps above 10% tolerance |
| B11 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | min-size | PASS | min text-run height 44px >= floor 41px |
| B11 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | overflow | PASS | all text runs inside safe area (192,108)→(3648,2052) |
| B11 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | contrast | PASS | contrast 10.03:1 >= 4.5:1 |
| B11 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | contrast-local | PASS | per-blob contrast min 9.55:1 >= 3.0:1 (4 blobs) |
| B11 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | bbox-overlap | PASS | no text-run bbox overlaps above 10% tolerance |
| B11 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | min-size | PASS | min text-run height 44px >= floor 41px |
| B11 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | overflow | PASS | all text runs inside safe area (192,108)→(3648,2052) |
| B11 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | contrast | PASS | contrast 10.03:1 >= 4.5:1 |
| B11 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | contrast-local | PASS | per-blob contrast min 9.55:1 >= 3.0:1 (4 blobs) |
| B11 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | bbox-overlap | PASS | no text-run bbox overlaps above 10% tolerance |
| B12 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | min-size | PASS | min text-run height 41px >= floor 41px (individual-char fallback at 2×) |
| B12 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | overflow | PASS | no text-run blobs above noise threshold |
| B12 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | contrast | PASS | contrast 10.39:1 >= 4.5:1 |
| B12 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | contrast-local | PASS | no text-run blobs found for per-blob check |
| B12 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | bbox-overlap | PASS | fewer than 2 text-run blobs — no overlaps possible |
| B12 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | min-size | PASS | min text-run height 41px >= floor 41px (individual-char fallback at 2×) |
| B12 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | overflow | PASS | no text-run blobs above noise threshold |
| B12 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | contrast | PASS | contrast 10.00:1 >= 4.5:1 |
| B12 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | contrast-local | PASS | no text-run blobs found for per-blob check |
| B12 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | bbox-overlap | PASS | fewer than 2 text-run blobs — no overlaps possible |
| B12 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | min-size | PASS | min text-run height 41px >= floor 41px (individual-char fallback at 2×) |
| B12 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | overflow | PASS | no text-run blobs above noise threshold |
| B12 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | contrast | PASS | contrast 10.00:1 >= 4.5:1 |
| B12 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | contrast-local | PASS | no text-run blobs found for per-blob check |
| B12 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | bbox-overlap | PASS | fewer than 2 text-run blobs — no overlaps possible |
| B14 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | min-size | PASS | min text-run height 41px >= floor 41px (individual-char fallback at 2×) |
| B14 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | overflow | PASS | no text-run blobs above noise threshold |
| B14 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | contrast | PASS | contrast 10.36:1 >= 4.5:1 |
| B14 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | contrast-local | PASS | per-blob contrast min 7.03:1 >= 3.0:1 (1 blobs) |
| B14 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | bbox-overlap | PASS | fewer than 2 text-run blobs — no overlaps possible |
| B14 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | min-size | PASS | min text-run height 41px >= floor 41px (individual-char fallback at 2×) |
| B14 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | overflow | PASS | no text-run blobs above noise threshold |
| B14 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | contrast | PASS | contrast 9.97:1 >= 4.5:1 |
| B14 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | contrast-local | PASS | per-blob contrast min 7.04:1 >= 3.0:1 (1 blobs) |
| B14 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | bbox-overlap | PASS | fewer than 2 text-run blobs — no overlaps possible |
| B14 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | min-size | PASS | min text-run height 41px >= floor 41px (individual-char fallback at 2×) |
| B14 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | overflow | PASS | no text-run blobs above noise threshold |
| B14 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | contrast | PASS | contrast 9.97:1 >= 4.5:1 |
| B14 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | contrast-local | PASS | per-blob contrast min 5.90:1 >= 3.0:1 (1 blobs) |
| B14 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | bbox-overlap | PASS | fewer than 2 text-run blobs — no overlaps possible |
| B16 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | min-size | PASS | min text-run height 50px >= floor 41px |
| B16 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | overflow | PASS | all text runs inside safe area (192,108)→(3648,2052) |
| B16 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | contrast | PASS | contrast 10.39:1 >= 4.5:1 |
| B16 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | contrast-local | PASS | per-blob contrast min 8.55:1 >= 3.0:1 (2 blobs) |
| B16 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | bbox-overlap | PASS | fewer than 2 text-run blobs — no overlaps possible |
| B16 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | min-size | PASS | min text-run height 50px >= floor 41px |
| B16 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | overflow | PASS | all text runs inside safe area (192,108)→(3648,2052) |
| B16 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | contrast | PASS | contrast 10.00:1 >= 4.5:1 |
| B16 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | contrast-local | PASS | per-blob contrast min 7.12:1 >= 3.0:1 (2 blobs) |
| B16 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | bbox-overlap | PASS | fewer than 2 text-run blobs — no overlaps possible |
| B16 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | min-size | PASS | min text-run height 50px >= floor 41px |
| B16 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | overflow | PASS | all text runs inside safe area (192,108)→(3648,2052) |
| B16 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | contrast | PASS | contrast 10.01:1 >= 4.5:1 |
| B16 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | contrast-local | PASS | per-blob contrast min 8.60:1 >= 3.0:1 (2 blobs) |
| B16 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | bbox-overlap | PASS | fewer than 2 text-run blobs — no overlaps possible |
| B18 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | min-size | PASS | min text-run height 50px >= floor 41px |
| B18 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | overflow | PASS | all text runs inside safe area (192,108)→(3648,2052) |
| B18 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | contrast | PASS | contrast 10.36:1 >= 4.5:1 |
| B18 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | contrast-local | PASS | per-blob contrast min 9.72:1 >= 3.0:1 (2 blobs) |
| B18 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | bbox-overlap | PASS | fewer than 2 text-run blobs — no overlaps possible |
| B18 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | min-size | PASS | min text-run height 50px >= floor 41px |
| B18 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | overflow | PASS | all text runs inside safe area (192,108)→(3648,2052) |
| B18 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | contrast | PASS | contrast 9.97:1 >= 4.5:1 |
| B18 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | contrast-local | PASS | per-blob contrast min 9.72:1 >= 3.0:1 (2 blobs) |
| B18 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | bbox-overlap | PASS | fewer than 2 text-run blobs — no overlaps possible |
| B18 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | min-size | PASS | min text-run height 50px >= floor 41px |
| B18 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | overflow | PASS | all text runs inside safe area (192,108)→(3648,2052) |
| B18 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | contrast | PASS | contrast 9.97:1 >= 4.5:1 |
| B18 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | contrast-local | PASS | per-blob contrast min 9.72:1 >= 3.0:1 (2 blobs) |
| B18 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | bbox-overlap | PASS | fewer than 2 text-run blobs — no overlaps possible |
| B20 | footage | 0.20 | [200, 400, 2760, 1840] | min-size | PASS | min text-run height 50px >= floor 41px |
| B20 | footage | 0.20 | [200, 400, 2760, 1840] | overflow | PASS | all text runs inside safe area (192,108)→(3648,2052) |
| B20 | footage | 0.20 | [200, 400, 2760, 1840] | contrast | PASS | contrast 10.53:1 >= 4.5:1 |
| B20 | footage | 0.20 | [200, 400, 2760, 1840] | contrast-local | PASS | per-blob contrast min 10.02:1 >= 3.0:1 (1 blobs) |
| B20 | footage | 0.20 | [200, 400, 2760, 1840] | bbox-overlap | PASS | fewer than 2 text-run blobs — no overlaps possible |
| B20 | footage | 0.50 | [200, 400, 2760, 1840] | min-size | PASS | min text-run height 50px >= floor 41px |
| B20 | footage | 0.50 | [200, 400, 2760, 1840] | overflow | PASS | all text runs inside safe area (192,108)→(3648,2052) |
| B20 | footage | 0.50 | [200, 400, 2760, 1840] | contrast | PASS | contrast 10.23:1 >= 4.5:1 |
| B20 | footage | 0.50 | [200, 400, 2760, 1840] | contrast-local | PASS | per-blob contrast min 9.99:1 >= 3.0:1 (1 blobs) |
| B20 | footage | 0.50 | [200, 400, 2760, 1840] | bbox-overlap | PASS | fewer than 2 text-run blobs — no overlaps possible |
| B20 | footage | 0.97 | [200, 400, 2760, 1840] | min-size | PASS | min text-run height 50px >= floor 41px |
| B20 | footage | 0.97 | [200, 400, 2760, 1840] | overflow | PASS | all text runs inside safe area (192,108)→(3648,2052) |
| B20 | footage | 0.97 | [200, 400, 2760, 1840] | contrast | PASS | contrast 10.23:1 >= 4.5:1 |
| B20 | footage | 0.97 | [200, 400, 2760, 1840] | contrast-local | PASS | per-blob contrast min 9.99:1 >= 3.0:1 (1 blobs) |
| B20 | footage | 0.97 | [200, 400, 2760, 1840] | bbox-overlap | PASS | fewer than 2 text-run blobs — no overlaps possible |
| B21 | GodotDevWorkbench | 0.20 | [2104, 782, 3562, 1690] | min-size | PASS | min text-run height 50px >= floor 41px (individual-char fallback at 2×) |
| B21 | GodotDevWorkbench | 0.20 | [2104, 782, 3562, 1690] | overflow | PASS | no text-run blobs above noise threshold |
| B21 | GodotDevWorkbench | 0.20 | [2104, 782, 3562, 1690] | contrast | PASS | contrast 13.00:1 >= 4.5:1 |
| B21 | GodotDevWorkbench | 0.20 | [2104, 782, 3562, 1690] | contrast-local | PASS | no text-run blobs found for per-blob check |
| B21 | GodotDevWorkbench | 0.20 | [2104, 782, 3562, 1690] | bbox-overlap | PASS | fewer than 2 text-run blobs — no overlaps possible |
| B21 | GodotDevWorkbench | 0.50 | [2104, 782, 3562, 1690] | min-size | PASS | min text-run height 50px >= floor 41px (individual-char fallback at 2×) |
| B21 | GodotDevWorkbench | 0.50 | [2104, 782, 3562, 1690] | overflow | PASS | no text-run blobs above noise threshold |
| B21 | GodotDevWorkbench | 0.50 | [2104, 782, 3562, 1690] | contrast | PASS | contrast 12.45:1 >= 4.5:1 |
| B21 | GodotDevWorkbench | 0.50 | [2104, 782, 3562, 1690] | contrast-local | PASS | no text-run blobs found for per-blob check |
| B21 | GodotDevWorkbench | 0.50 | [2104, 782, 3562, 1690] | bbox-overlap | PASS | fewer than 2 text-run blobs — no overlaps possible |
| B21 | GodotDevWorkbench | 0.97 | [2104, 782, 3562, 1690] | min-size | PASS | min text-run height 50px >= floor 41px (individual-char fallback at 2×) |
| B21 | GodotDevWorkbench | 0.97 | [2104, 782, 3562, 1690] | overflow | PASS | no text-run blobs above noise threshold |
| B21 | GodotDevWorkbench | 0.97 | [2104, 782, 3562, 1690] | contrast | PASS | contrast 12.45:1 >= 4.5:1 |
| B21 | GodotDevWorkbench | 0.97 | [2104, 782, 3562, 1690] | contrast-local | PASS | no text-run blobs found for per-blob check |
| B21 | GodotDevWorkbench | 0.97 | [2104, 782, 3562, 1690] | bbox-overlap | PASS | fewer than 2 text-run blobs — no overlaps possible |
| B30 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | min-size | PASS | min text-run height 41px >= floor 41px (individual-char fallback at 2×) |
| B30 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | overflow | PASS | no text-run blobs above noise threshold |
| B30 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | contrast | PASS | contrast 10.39:1 >= 4.5:1 |
| B30 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | contrast-local | PASS | per-blob contrast min 10.30:1 >= 3.0:1 (1 blobs) |
| B30 | GodotDesignBoard | 0.20 | [1676, 545, 3629, 1285] | bbox-overlap | PASS | fewer than 2 text-run blobs — no overlaps possible |
| B30 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | min-size | PASS | min text-run height 41px >= floor 41px (individual-char fallback at 2×) |
| B30 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | overflow | PASS | no text-run blobs above noise threshold |
| B30 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | contrast | PASS | contrast 10.00:1 >= 4.5:1 |
| B30 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | contrast-local | PASS | per-blob contrast min 10.31:1 >= 3.0:1 (1 blobs) |
| B30 | GodotDesignBoard | 0.50 | [1676, 545, 3629, 1285] | bbox-overlap | PASS | fewer than 2 text-run blobs — no overlaps possible |
| B30 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | min-size | PASS | min text-run height 41px >= floor 41px (individual-char fallback at 2×) |
| B30 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | overflow | PASS | no text-run blobs above noise threshold |
| B30 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | contrast | PASS | contrast 10.00:1 >= 4.5:1 |
| B30 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | contrast-local | PASS | per-blob contrast min 10.31:1 >= 3.0:1 (1 blobs) |
| B30 | GodotDesignBoard | 0.97 | [1676, 545, 3629, 1285] | bbox-overlap | PASS | fewer than 2 text-run blobs — no overlaps possible |
