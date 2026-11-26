# mumbai_electoral_2025_pdf

Vector paths extracted from final 2025 PDF; approximate georeferencing to CityResource tiles; narrow seams partitioned. Review wards 118/125 and the small coastal component assigned to 9. Not an official GIS release.

| Item | Value |
| --- | --- |
| City | mumbai |
| Boundary type | electoral |
| Boundary vintage | 2025-10-03 |
| Source records / distinct wards | 227 / 227 |
| Invalid source records | 0 |
| CRS | WGS 84 (EPSG:4326) |
| Source | https://portal.mcgm.gov.in/irj/go/km/docs/documents/MCGM%20Department%20List/Assessment%20And%20Collection%20%28Election%29/Docs/Election%20Department/BMC%20General%20Election%202025/Ward%20Formation/Final/Final%20Prabhag%20Maps%202025/BMC%20All%20Final%20Prabhag%20in%20One%20Map_2025.pdf |

Attribution: BMC / State Election Commission, Maharashtra; georeferencing reference: Abhijit Ekbote / CityResource.

Licence: No explicit reuse licence located in source map.

`wards.shp` and `wards.geojson` have standardized ward identifiers. `source/` preserves the supplied source data. Standardization changes attributes and file format only; geometry is preserved. `attributes.csv` lists identifiers, and source attributes are retained in the GeoJSON's `source_properties` object.
