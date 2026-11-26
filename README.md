# Missing Women Maps

Municipal ward boundaries for studying women's presence in Mumbai public spaces. We can link ward-level election outcomes to our geocoded data to study whether women's missingness and public goods provision differ by councillor gender and party.

## Mumbai election results, 2026

[Ward results CSV](data/elections/mumbai_2026/ward_results.csv): all 227 winners, reported gender, party, votes, runner-up, margin, ward centroid latitude/longitude, and a shapefile join key. A [GeoJSON with results](data/elections/mumbai_2026/ward_results.geojson) is also available.

**Official sources:** the [State Election Commission, Maharashtra](https://mahasecelec.in/Forms/Admin/DownloadUploadDocument.aspx), Brihanmumbai **Result** and **Elected Candidates with Party Affiliation** downloads. The [19 January 2026 official gazette](data/elections/mumbai_2026/source/official_results_gazette_2026-01-19.pdf) and [SEC Statement 7](data/elections/mumbai_2026/source/sec_statement_7.pdf) are preserved. All winners' votes and parties reconcile across both. Reported gender codes and the ward 119 margin contain source issues documented in the [results README](data/elections/mumbai_2026/README.md).

**Women's reservation lottery:** The SEC order of 29 October 2025 specifies that women's reserved seats are allocated by drawing lots within the relevant reservation categories (sections 8–9, PDF page 6; Appendix 8, pages 19–20). We can use reservation assignment to study differences in women's missingness and public goods provision between women-reserved and other eligible wards within each drawing pool. Elected councillor gender and party are recorded separately. See the [preserved SEC order](data/elections/mumbai_2026/source/sec_reservation_order_2025-10-29.pdf#page=6) and [English translations with exact PDF locations](docs/mumbai_reservation_translation.md).

## Boundary coverage

| City | Status |
| --- | --- |
| Mumbai | 227 municipal electoral wards used on 15 January 2026; shapefiles available |
| Navi Mumbai | Search ongoing for shapefiles used in the latest municipal election |
| Delhi | Search ongoing for shapefiles used in the latest municipal election |

### Available layers

| City | Dataset | Coverage | Use |
| --- | --- | --- | --- |
| Mumbai | `mumbai_electoral_2025_pdf` | 227 wards; final October 2025 map used for the 2026 election | Working layer with approximate georeferencing and documented seam repairs |
| Mumbai | `mumbai_electoral_2025_gist` | 227 wards from a January 2026 community release | External comparison; adjacent ward strips overlap |
| Mumbai | `mumbai_electoral_2025_shetty` | 227 ward IDs in 228 polygon records | Additional community tracing; seven invalid polygons |

Every dataset directory contains a shapefile with its companion files, a GeoJSON, an attribute table, metadata, and preserved source data. The machine-readable inventory is [data/catalog.csv](data/catalog.csv); complete metadata is in [data/catalog.json](data/catalog.json).

## Mumbai: how much do the two versions overlap?

Our PDF extraction and the existing Gist represent substantially the same map:

| Comparison | Result |
| --- | ---: |
| Overall coverage intersection / union | 99.72% |
| Area-weighted ward intersection / union | 98.41% |
| Median ward intersection / union | 98.17% |
| Median distance between corresponding ward centroids | 5.3 m |
| Lowest ward intersection / union | 92.07%, ward 39 |

The Gist is a useful external implementation check, but both versions cite the same official map. Agreement between them does not establish positional accuracy on the ground. Our extraction adds a disjoint ward partition and a repair audit; the Gist preserves a pre-existing community vector interpretation. See the [comparison report](reports/mumbai_boundary_comparison.md) for spatial differences, overlap-strip measurements, and implications for assigning observations.

## Get started

Run commands from the repository root with R 4.1 or later:

```bash
Rscript scripts/setup.R
Rscript scripts/validate_boundaries.R
Rscript scripts/compare_mumbai.R
Rscript tests/test_assignment.R
```

To open a layer in QGIS or ArcGIS, select its `wards.shp` file and keep the `.dbf`, `.shx`, `.prj`, and `.cpg` files beside it. All distributed layers use longitude/latitude, WGS 84 (EPSG:4326).

## Assign geocoded observations to wards

Prepare a CSV containing an observation identifier and longitude/latitude columns. Specify the dataset explicitly:

```bash
Rscript scripts/assign_points.R \
  --input data/observations/observations.csv \
  --dataset mumbai_electoral_2025_pdf \
  --id-column observation_id \
  --longitude-column longitude \
  --latitude-column latitude \
  --election-year 2026 \
  --output data/derived/observations_to_wards.csv
```

The output distinguishes unique matches, multiple candidate wards, points outside coverage, and invalid coordinates. Points within a configurable distance of a boundary are flagged; they are not dropped or reassigned. The default diagnostic distance is 50 m and is not an accuracy claim. Overlapping source polygons and points exactly on shared boundaries remain ambiguous rather than being assigned arbitrarily.

The mapper refuses invalid source geometry unless `--repair-invalid` is requested. That option applies `st_make_valid` in memory and records the repair in the output summary; the distributed source layer is preserved. Only latest-election-eligible datasets can be loaded. `--election-year` additionally checks the requested election against the selected layer; this is distinct from the date of an observation.

Use the Gist layer in a second run to assess the stability of Mumbai ward assignments. Keep `dataset_id` and `ward_key` in all joins. Bare ward numbers are not unique across cities, corporations, or boundary versions.

## Repository layout

```text
data/
  boundaries/       Versioned ward layers and preserved sources
  elections/        Official election results and ward joins
  catalog.csv       Boundary inventory
  catalog.json      Provenance and election-year metadata
docs/               Sources and data dictionary
examples/           Synthetic coordinate example
reports/            Boundary validation and Mumbai comparison
scripts/            Validation, comparison, and point assignment
tests/              Spatial assignment checks
```

Study observations and generated observation-level outputs are excluded from Git.
