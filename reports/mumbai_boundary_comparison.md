# Mumbai boundary comparison

## Finding

The PDF-derived layer and the existing January 2026 Gist encode substantially the same final October 2025 ward map. Our extraction is largely a second implementation of existing vector coverage, rather than a distinct boundary source.

| Metric | Result |
| --- | ---: |
| Matched ward IDs | 227 / 227 |
| Overall coverage intersection / union | 99.72% |
| Area-weighted ward intersection / union | 98.41% |
| Median ward intersection / union | 98.17% |
| Wards with intersection / union at least 95% | 217 / 227 |
| Median centroid distance | 5.3 m |
| Maximum centroid distance | 16.3 m |
| Median vertex Hausdorff distance | 13.5 m |
| Maximum vertex Hausdorff distance | 49.4 m |
| Difference in overall coverage, counting both sides | 1.307 sq km |

Intersection / union measures shared area divided by the combined area. The overall footprint comparison dissolves ward boundaries; the ward comparison keeps the corresponding ward numbers. Area-weighted ward agreement is the sum of ward intersection areas divided by the sum of ward union areas, not the unweighted mean of percentages.

## Overlapping strips in the Gist

There are **444 adjacent ward pairs** with overlapping area above 0.01 square metres. The sum of their pairwise intersections is **0.3476 sq km**. This sum can count a triply covered area more than once. The sum of ward areas minus their dissolved coverage is **0.3476 sq km**, or **0.0735%** of the Gist footprint. This latter measure counts excess coverage multiplicity, not the union area of all overlap strips.

The largest pairwise overlap is wards **172 and 185**, at **9891 square metres**. The PDF-derived working layer has no pairwise area overlaps above the same threshold after its documented partition repairs. That topological property does not establish which version is closer to the true geographic boundary.

## Largest ward-level differences

| Ward | Intersection / union | Centroid distance |
| --- | ---: | ---: |
| 39 | 92.07% | 14.7 m |
| 6 | 92.58% | 13.8 m |
| 28 | 93.30% | 12.1 m |
| 4 | 93.32% | 15.5 m |
| 37 | 93.52% | 13.6 m |
| 23 | 93.95% | 11.0 m |
| 21 | 94.11% | 13.8 m |
| 38 | 94.68% | 12.4 m |
| 20 | 94.71% | 13.1 m |
| 5 | 94.77% | 13.7 m |

Smaller wards can have a relatively large percentage difference from a modest coordinate shift. The per-ward CSV includes areas, shared coverage, symmetric differences, centroid distances, and vertex Hausdorff distances for all 227 wards.

## What the additional extraction contributes

The Gist was already an existing vector interpretation of the same official map. Our extraction contributes a more detailed PDF-path representation, an explicit georeferencing fit, a disjoint analysis partition, and a recorded repair audit. It does not supply an independent official GIS release or independent ground control. Both releases are derived, and the PDF-derived layer contains inferred seam decisions, particularly around wards 118/125 and a small coastal component assigned to 9.

For the research, use a declared working layer and repeat coordinate assignments with the Gist. Compare unique assignments, changed wards, ambiguity, outside coverage, and observations near boundaries. The agreement in the map alone cannot establish the fraction of study observations whose assignments will change: that depends on where the actual coordinates lie.

## Reproduction

Run `Rscript scripts/compare_mumbai.R`. Calculations use the distributed WGS84 files projected to UTM zone 43N (EPSG:32643). Source-file hashes and full-precision metrics are in `mumbai_boundary_comparison.json`; ward-level results are in `mumbai_ward_comparison.csv`. Hausdorff figures use GEOS's discrete Hausdorff calculation and are not independent positional error estimates.
