# EPA Level III Ecoregions — Oklahoma clip (`ok_eco_l3`)

This directory bundles the EPA Level III ecoregion polygons clipped to
Oklahoma, used by `data-raw/ok_ecoregion_assignment.R` to assign an
ecoregion to each lake monitoring station by spatial join. It is shipped
in `inst/extdata/` as part of the provenance trail for the bundled
`data/ok_lake_ecoregions.rda`, **not** as data read at package load time.

## Files

ESRI shapefile (`ok_eco_l3.*`): `.shp`, `.shx`, `.dbf`, `.prj`, `.sbn`,
`.sbx`, `.shp.xml`.

## Provenance

- **Source:** U.S. EPA, Level III and IV Ecoregions of the Continental
  United States, conterminous US Level III shapefile (`us_eco_l3`),
  <https://www.epa.gov/eco-research/level-iii-and-iv-ecoregions-continental-united-states>.
- **Clip:** features intersecting Oklahoma (12 Level III ecoregions).
- **CRS:** USA Contiguous Albers Equal Area Conic (USGS version), as
  distributed by EPA. The assignment script reprojects to WGS84
  (EPSG:4326) to match station coordinates.
- **Authority:** Griffith, G.E., Bryce, S.A., Omernik, J.M., and
  Rogers, A.C. (2004). *Ecoregions of Oklahoma.* U.S. Geological Survey,
  Reston, Virginia.

## Level III ecoregions present in Oklahoma (standard EPA `US_L3CODE` / `US_L3NAME`)

| Code | Name |
|------|------|
| 25 | High Plains |
| 26 | Southwestern Tablelands |
| 27 | Central Great Plains |
| 28 | Flint Hills |
| 29 | Cross Timbers |
| 33 | East Central Texas Plains |
| 35 | South Central Plains |
| 36 | Ouachita Mountains |
| 37 | Arkansas Valley |
| 38 | Boston Mountains |
| 39 | Ozark Highlands |
| 40 | Central Irregular Plains |

> **Note (v0.1.11 correction):** Releases through v0.1.10 used a
> non-standard ecoregion code/name scheme (e.g. code 25 labelled
> "Central Great Plains", code 27 labelled "Central Oklahoma/Texas
> Plains" — the latter is not an EPA Level III region). v0.1.11 adopts
> the authoritative EPA `US_L3CODE`/`US_L3NAME` values above, assigned by
> spatial join against these polygons.
