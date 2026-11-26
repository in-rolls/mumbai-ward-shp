# Data dictionary

## Boundary identifiers

| Field | Meaning |
| --- | --- |
| `dataset_id` | A named city, boundary type, vintage, and source version |
| `city` | `mumbai`, `navi_mumbai`, or `delhi` |
| `ward_key` | Dataset-qualified ward identifier; the join key |
| `ward_no` | Original ward number or administrative code, stored as text |
| `ward_name` | Source ward name where supplied; blank otherwise |
| `boundary_vintage` | Delimitation approval date, historical year, or explicit publisher/unknown label |
| `geometry_valid` | Whether the supplied geometry passes polygon validity checks |
| `source_properties` | Original attributes, retained as a nested GeoJSON object |

The shapefile contains the standardized attributes. Format limits shorten `boundary_vintage` to `vintage` and `geometry_valid` to `geom_valid`; source attributes remain available in GeoJSON and preserved source files.

Ward 49 in `mumbai_electoral_2025_shetty` has two polygon records sharing one `ward_key`. The point mapper treats a ward key as the unit, not a source record. Only latest-election-eligible datasets appear in the catalogue; cities awaiting an eligible layer are listed in `data/latest_elections.json`.

## Geocoded observations

The mapper accepts any CSV with explicitly selected identifier, longitude, and latitude columns. Coordinates must be WGS84 longitude/latitude. The example file is synthetic and contains no study observations.

## Point assignment outputs

| Field | Meaning |
| --- | --- |
| `input_row` | One-based data-row index, excluding the CSV header |
| `record_id` | Input identifier copied from the selected column |
| `dataset_id` | Boundary layer used |
| `ward_key` | Populated only for a unique ward match |
| `match_status` | `matched`, `ambiguous`, `outside`, or `invalid_coordinate` |
| `candidate_ward_keys` | JSON array of all covering ward keys |
| `distance_to_boundary_m` | For a unique match, distance to that ward's boundary in UTM zone 43N |
| `near_boundary` | Whether a unique match lies within the chosen diagnostic distance |
| `geometry_repair_used` | Whether any covering source geometry required in-memory repair |

An ambiguous row is retained without a single assigned ward. For an outside point, this script does not infer a nearest ward. The companion summary records the input hash, layer hash, selected columns, election-year check, distance setting, and row counts.
