# mumbai_electoral_2025_shetty

228 source polygon records across all 227 ward IDs; ward 49 has two parts. Seven invalid source polygons are preserved.

| Item | Value |
| --- | --- |
| City | mumbai |
| Boundary type | electoral |
| Boundary vintage | 2025-10-03 |
| Source records / distinct wards | 228 / 227 |
| Invalid source records | 7 |
| CRS | WGS 84 (EPSG:4326) |
| Source | https://github.com/shetty-ansh/mumbai2025-wardoutline |

Attribution: Ansh Shetty; manually drawn using Abhijit Ekbote / CityResource map.

Licence: No explicit licence stated in inspected repository.

`wards.shp` and `wards.geojson` have standardized ward identifiers. `source/` preserves the supplied source data. Standardization changes attributes and file format only; geometry is preserved. `attributes.csv` lists identifiers, and source attributes are retained in the GeoJSON's `source_properties` object.
