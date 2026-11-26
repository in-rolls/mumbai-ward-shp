# Mumbai municipal election results, 2026

[ward_results.csv](ward_results.csv) contains the winner and runner-up for each of the 227 wards at the 15 January 2026 election, with the winner's reported gender, parties, votes, margins, and ward centroid coordinates. [ward_results.geojson](ward_results.geojson) contains the same attributes joined to ward polygons.

## Official sources

Downloaded directly from the [State Election Commission, Maharashtra](https://mahasecelec.in/Forms/Admin/DownloadUploadDocument.aspx). Select **MUNICIPAL CORPORATION**, then the **Brihanmumbai** row:

| Download column | Official publication | Preserved file |
| --- | --- | --- |
| Result | Maharashtra Government Gazette, Extraordinary Part II, No. 11, 19 January 2026; notification MGC/F/9591/2025-26 | [Official results gazette](source/official_results_gazette_2026-01-19.pdf) |
| Elected Candidates with Party Affiliation | Municipal Corporation General Election 2026, Statement 7 | [SEC Statement 7](source/sec_statement_7.pdf) |

The English names, reported gender, reservation, runner-up details, and published margins are transcribed from Statement 7. All 227 winners' votes and parties match the gazette. PDF page references appear in the CSV; source hashes are in [metadata.json](metadata.json). Party codes are standardized in the metadata.

## Source issues

- `winner_gender_reported` preserves the Commission's `F`/`M` codes. They have not been independently verified against candidate affidavits. Wards **186 and 212** report `M` despite `GEN(W)` reservations; `winner_gender_reservation_conflict` flags these rows. This check does not detect every possible gender error.
- Ward **119** reports a margin of **1,169**, while its votes imply **1,179**. `margin_votes` is calculated from the vote totals; `margin_votes_reported` preserves the published value.

These are the January election results, without subsequent changes in office or party affiliation.

## Spatial fields

`ward_key` joins to the existing [Mumbai shapefile](../../boundaries/mumbai_electoral_2025_pdf/wards.shp). `boundary_file` gives its repository-relative path. The joined GeoJSON uses the same derived geometry.

`centroid_latitude` and `centroid_longitude` are WGS84 coordinates calculated from ward area centroids in UTM zone 43N. They represent the ward polygon. Boundary provenance and georeferencing limits are documented in the [boundary README](../../boundaries/mumbai_electoral_2025_pdf/README.md).

To rebuild from the preserved PDFs:

```bash
Rscript scripts/build_election_results.R
```
