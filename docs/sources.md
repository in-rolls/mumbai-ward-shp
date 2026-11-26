# Sources and licences

## Mumbai

**2026 election results.** The [State Election Commission's official downloads](https://mahasecelec.in/Forms/Admin/DownloadUploadDocument.aspx), under MUNICIPAL CORPORATION > Brihanmumbai, supply the **Result** gazette and **Elected Candidates with Party Affiliation** (Statement 7). Both PDFs are preserved under [data/elections/mumbai_2026/source](../data/elections/mumbai_2026/source). The gazette is dated 19 January 2026, notification MGC/F/9591/2025-26. All 227 winning vote totals and parties reconcile. Gender is retained as reported in Statement 7; internal reservation conflicts and the ward 119 margin discrepancy are documented in the [results README](../data/elections/mumbai_2026/README.md).

**Final 2025 electoral map.** BMC's [official final map](https://portal.mcgm.gov.in/irj/go/km/docs/documents/MCGM%20Department%20List/Assessment%20And%20Collection%20%28Election%29/Docs/Election%20Department/BMC%20General%20Election%202025/Ward%20Formation/Final/Final%20Prabhag%20Maps%202025/BMC%20All%20Final%20Prabhag%20in%20One%20Map_2025.pdf) records approval on 3 October 2025 and 227 electoral wards. The [election programme](https://egazette.servantsofknowledge.in/details/in.gazette.maharashtra.2025-12-16.Extra-Ordinary_CENTRAL-SECTION_Maharashtra-Shasan-Rajpatra-Part-II/) schedules the poll for 15 January 2026.

`mumbai_electoral_2025_pdf` extracts vector paths and ward labels from that PDF. The PDF has no embedded geographic reference. An affine transformation was fitted against [CityResource's rendering](https://cityresource.in/councillorwards2025/), credited to Abhijit Ekbote. Source geometry, control points, and seam repairs are preserved in the dataset's `source/` directory. The approximately 3.13 m registration RMS measures agreement with that rendering, not independent positional accuracy. The source PDF's internal layer name is `Ward2022`; the published document and approval date establish its 2025 identity.

Source self-crossings were repaired, and narrow shared-boundary overlap/gap faces were partitioned using the nearest printed ward label among candidate wards. This is an inferred repair rule. Wards 118/125 require particular review. A small unnumbered coastal component was assigned to ward 9. No explicit source reuse licence was located in the inspected map.

**Existing community vectors.** [shijithpk's Gist](https://gist.github.com/shijithpk/5b3e01d9f576f5b3008737a4a817d008), created in January 2026, contains 227 post-delimitation geometries and cites the same final map. The original TopoJSON and ward-information CSV are preserved. Its polygons are individually valid but overlap along some adjacent boundaries. The CSV's `party_2017` describes 2017 party information, not 2026 winners. No explicit reuse licence is stated.

[Ansh Shetty's repository](https://github.com/shetty-ansh/mumbai2025-wardoutline) describes 2025 BMC ward outlines and links CityResource. It supplies 228 polygons for 227 ward numbers, including two parts for ward 49. The seven invalid source polygons are preserved. No explicit source licence is stated in the inspected repository.

**Historical and administrative layers.** The excluded [Bharatlas 2017 electoral layer](https://bharatlas.com/view/electoral_wards_mumbai_2017) contains 227 wards. Publisher licence labels vary; its upstream [DataMeet Mumbai data](https://github.com/datameet/Municipal_Spatial_Data/tree/master/Mumbai) identify CC BY-SA 2.5 India terms. Preserve the upstream attribution. The [Simply GIS download](https://simplygis.in/2026/04/29/download-mumbai-municipal-boundary-shapefile/) contains 24 administrative wards; its publication date is not a documented boundary vintage, and no explicit licence was verified in the download.

## Navi Mumbai

[Bharatlas](https://bharatlas.com/view/wards_navi_mumbai) supplies 111 ward polygons, labels the delimitation 2024, and identifies [OpenCity](https://data.opencity.in/dataset/navi-mumbai-wards-map) as the upstream publisher. The API lists CC0; the indexed viewer lists ODbL; the indexed OpenCity resource lists Other (Public Domain). The metadata labels are retained without asserting that they are interchangeable.

The [State Election Commission's 2025-26 results](https://mahasec.maharashtra.gov.in/Site/Upload/Pdf/Municipal%20Corporations%20final%20party%20wise%20position.pdf) distinguish **28 Navi Mumbai wards from 111 councillor seats**. The downloaded 111-polygon file is therefore not the 2026 panel map. A 28-panel layer or an official crosswalk is still needed for an analysis using that election geography.

## Delhi

[Hindustan Times](https://github.com/HindustanTimesLabs/shapefiles/tree/master/city/delhi/ward) explicitly identifies its 272 municipal wards as the 2017 delimitation. North and South Delhi each have 104 wards; East Delhi has 64. The repository licence is MIT. This historical dataset is excluded from this collection. The file omits ward names. Its original ZIP has no projection file; WGS84 is inferred from the companion longitude/latitude GeoJSON. The file also contains twenty-one invalid source polygons.

The [Delhi SEC](https://sec.delhi.gov.in/sec/about-sec-delhi) records the 17 October 2022 delimitation reducing the unified MCD to **250 wards**, used for the 4 December 2022 election. [OpenCity's Delhi ward inventory](https://data.opencity.in/dataset/delhi-wards-information) describes a 2022 KML sourced from GSDL Delhi; a [DataMeet discussion](https://groups.google.com/g/datameet/c/Dm9ESRDAP8A) points to that file. Downloading it was blocked during collection, so no 250-ward layer is included. The supplied Kaggle mirror returned 404 and was not used as a data source.

## Hugging Face catalog screening

The pinned [ixrbhii/indian-shapefiles catalog](https://huggingface.co/datasets/ixrbhii/indian-shapefiles/blob/d71ef17ddb25dd09c409fc6b224357dfef8b0803/catalog.json) was inspected, including the actual Navi Mumbai GeoJSON:

| Entry | Features | Eligibility |
| --- | ---: | --- |
| `METROPOLITAN CITIES/NAVI MUMBAI.geojson` | 111 | Excluded: does not represent the 28 wards used in the 2026 election |
| `METROPOLITAN CITIES/DELHI.geojson` | 273 | Excluded: not the 250-ward MCD electoral scheme |
| `METROPOLITAN CITIES/MUMBAI.geojson` | 28 | Excluded: not Mumbai's 227 electoral wards; this is a different city from Navi Mumbai |

All 111 Navi Mumbai features are valid polygons individually. That does not make their boundary scheme current. No aggregation to 28 panels is attempted without an official crosswalk or the final panel boundaries.

## Reuse

Only the three latest-election Mumbai interpretations described above are distributed. Older Mumbai, Navi Mumbai and Delhi candidates discussed here were screened out, not retained as usable layers.

The boundary files retain their upstream attribution and applicable terms. No blanket licence is asserted over the collection. This repository is intended for private research collaboration; redistribution of individual source layers should follow their stated terms and provenance.
