# mumbai_electoral_2025_gist

Pre-existing January 2026 TopoJSON, decoded without geometry repairs. All 227 polygons valid individually; adjacent ward strips overlap. Use as a sensitivity check, not independent geographic ground truth.

| Item | Value |
| --- | --- |
| City | mumbai |
| Boundary type | electoral |
| Boundary vintage | 2025-10-03 |
| Source records / distinct wards | 227 / 227 |
| Invalid source records | 0 |
| CRS | WGS 84 (EPSG:4326) |
| Source | https://gist.github.com/shijithpk/5b3e01d9f576f5b3008737a4a817d008 |

Attribution: shijithpk / Shijith Kunhitty; author cites official final BMC 2025 map.

Licence: No explicit reuse licence stated in Gist.

`wards.shp` and `wards.geojson` have standardized ward identifiers. `source/` preserves the supplied source data. Standardization changes attributes and file format only; geometry is preserved. `attributes.csv` lists identifiers, and source attributes are retained in the GeoJSON's `source_properties` object.
