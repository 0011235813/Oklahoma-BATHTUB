# Oklahoma reservoir morphometry dataset

A data frame containing morphometric and geographic characteristics for
major reservoirs in Oklahoma, compiled from publicly available sources
to enable rapid setup of okBATHTUB pipelines without manual morphometric
lookup.

## Usage

``` r
ok_reservoirs
```

## Format

A data frame with one row per reservoir and the following columns:

- lake_name:

  Character. Canonical lake name.

- alt_name:

  Character. Common alternate name, if any.

- county:

  Character. Primary Oklahoma county.

- managing_agency:

  Character. Primary managing agency.

- primary_use:

  Character. Primary designated use.

- surface_area_ha:

  Numeric. Normal pool surface area (hectares).

- mean_depth_m:

  Numeric. Mean depth at normal pool (metres).

- max_depth_m:

  Numeric. Maximum depth at normal pool (metres).

- volume_m3:

  Numeric. Total storage at normal pool (m^3).

- watershed_area_km2:

  Numeric. Contributing watershed area (km^2).

- eco_l3_code:

  Character. EPA Level III ecoregion code.

- eco_l3_name:

  Character. EPA Level III ecoregion name.

- latitude:

  Numeric. Approximate dam latitude (WGS84 decimal degrees).

- longitude:

  Numeric. Approximate dam longitude (WGS84 decimal degrees).

- year_completed:

  Integer. Year dam was completed.

- data_quality:

  Character. Data quality code: `"A"` = direct from authoritative source
  (USACE design memoranda, published bathymetric surveys, or National
  Inventory of Dams); `"B"` = mean depth estimated from Oklahoma
  regional regression.

- notes:

  Character. Data source or caveat.

## Source

Compiled from publicly available sources including U.S. Army Corps of
Engineers (USACE) Tulsa District design memoranda, the National
Inventory of Dams (NID), U.S. Bureau of Reclamation (BOR) design data,
and published Oklahoma Water Resources Board reports. This dataset is
provided as a convenience starting point and should be verified against
the most current authoritative source for any decision-relevant
application.

## Data quality

Mean depth is the most critical morphometric parameter for okBATHTUB
modelling (it drives hydraulic residence time). For reservoirs coded
`"B"`, mean depth was estimated using an Oklahoma regional log-log
regression fitted to reservoirs with known bathymetry:
\$\$\log\_{10}(\text{mean depth}) = 0.28 \times \log\_{10}(\text{area in
ha}) - 0.34\$\$ This regression has substantial residual scatter; the
resulting depth carries roughly a factor-of-1.5 prediction interval.
Users with access to authoritative bathymetric data for specific
reservoirs are encouraged to supply those values directly to
[`ok_hydraulics()`](https://0011235813.github.io/Oklahoma-BATHTUB/reference/ok_hydraulics.md)
rather than relying on the estimated values here.

## See also

[`ok_reservoir()`](https://0011235813.github.io/Oklahoma-BATHTUB/reference/ok_reservoir.md)

## Examples

``` r
# View all reservoirs
head(ok_reservoirs)
#>              lake_name       alt_name    county       managing_agency
#> 1         Arcadia Lake           <NA>  Oklahoma        City of Edmond
#> 2         Lake Eufaula           <NA>  McIntosh                 USACE
#> 3          Lake Texoma           <NA>  Marshall                 USACE
#> 4 Tenkiller Ferry Lake Lake Tenkiller  Cherokee                 USACE
#> 5     Lake Thunderbird           <NA> Cleveland Bureau of Reclamation
#> 6         Lake Oologah   Oologah Lake    Rogers                 USACE
#>    primary_use surface_area_ha mean_depth_m max_depth_m volume_m3
#> 1 Water Supply             716          4.6        17.4 3.290e+07
#> 2 Multipurpose           41280          7.0        30.5 2.891e+09
#> 3 Multipurpose           35840         11.6        30.5 4.150e+09
#> 4 Multipurpose            5060         15.5        52.4 7.850e+08
#> 5 Water Supply            2386          5.5        18.3 1.560e+08
#> 6 Multipurpose           11900          5.4        18.6 6.560e+08
#>   watershed_area_km2 eco_l3_code              eco_l3_name latitude longitude
#> 1                275          29            Cross Timbers  35.6470  -97.4178
#> 2              20040          37          Arkansas Valley  35.3033  -95.3414
#> 3             103600          29            Cross Timbers  33.8186  -96.5747
#> 4               4140          39          Ozark Highlands  35.6064  -95.0364
#> 5                665          29            Cross Timbers  35.2231  -97.2331
#> 6              11050          40 Central Irregular Plains  36.4181  -95.6800
#>   year_completed data_quality                notes
#> 1           1986            A USACE Tulsa District
#> 2           1964            A            USACE NID
#> 3           1944            A USACE Tulsa District
#> 4           1952            A            USACE NID
#> 5           1965            A          USBR design
#> 6           1972            A            USACE NID

# Filter to a specific ecoregion
ok_reservoirs[ok_reservoirs$eco_l3_name == "Cross Timbers", ]
#>                  lake_name         alt_name       county
#> 1             Arcadia Lake             <NA>     Oklahoma
#> 3              Lake Texoma             <NA>     Marshall
#> 5         Lake Thunderbird             <NA>    Cleveland
#> 7            Keystone Lake             <NA>       Pawnee
#> 13     Lake Stanley Draper   Stanley Draper    Cleveland
#> 14           Skiatook Lake             <NA>        Osage
#> 15              Birch Lake             <NA>        Osage
#> 16              Hulah Lake             <NA>        Osage
#> 20           Lake McMurtry             <NA>        Payne
#> 22             Lake Murray             <NA>       Carter
#> 31        Lake Wes Watkins             <NA> Pottawatomie
#> 32             Lake Konawa             <NA>     Seminole
#> 38 Lake Murray Holdenville Holdenville Lake       Hughes
#>               managing_agency  primary_use surface_area_ha mean_depth_m
#> 1              City of Edmond Water Supply             716          4.6
#> 3                       USACE Multipurpose           35840         11.6
#> 5       Bureau of Reclamation Water Supply            2386          5.5
#> 7                       USACE Multipurpose           10570          7.7
#> 13      City of Oklahoma City Water Supply            1296          7.2
#> 14                      USACE Multipurpose            4350         11.5
#> 15                      USACE Multipurpose             440          7.7
#> 16                      USACE Multipurpose            1500          4.2
#> 20         City of Stillwater Water Supply             476          4.6
#> 22           Oklahoma Tourism   Recreation            2225          7.6
#> 31            City of Shawnee Water Supply             440          4.7
#> 32 Public Service of Oklahoma Cooling Pond            1370          5.8
#> 38        City of Holdenville Water Supply             212          3.4
#>    max_depth_m volume_m3 watershed_area_km2 eco_l3_code   eco_l3_name latitude
#> 1         17.4 3.290e+07                275          29 Cross Timbers  35.6470
#> 3         30.5 4.150e+09             103600          29 Cross Timbers  33.8186
#> 5         18.3 1.560e+08                665          29 Cross Timbers  35.2231
#> 7         25.6 8.180e+08             194300          29 Cross Timbers  36.1539
#> 13        16.8 9.330e+07                228          29 Cross Timbers  35.3094
#> 14        32.6 5.000e+08                910          29 Cross Timbers  36.3458
#> 15        17.7 3.390e+07                162          29 Cross Timbers  36.5083
#> 16        12.5 6.280e+07               1900          29 Cross Timbers  36.9319
#> 20        12.2 2.190e+07                 77          29 Cross Timbers  36.1622
#> 22        23.5 1.700e+08                206          29 Cross Timbers  34.0578
#> 31        11.9 2.068e+07                 84          29 Cross Timbers  35.3508
#> 32        16.8 7.950e+07                140          29 Cross Timbers  34.9286
#> 38         9.4 7.200e+06                 40          29 Cross Timbers  35.0833
#>    longitude year_completed data_quality                notes
#> 1   -97.4178           1986            A USACE Tulsa District
#> 3   -96.5747           1944            A USACE Tulsa District
#> 5   -97.2331           1965            A          USBR design
#> 7   -96.2547           1968            A            USACE NID
#> 13  -97.3683           1963            A        OKC Utilities
#> 14  -96.0700           1984            A            USACE NID
#> 15  -96.3289           1977            A            USACE NID
#> 16  -96.0903           1951            A            USACE NID
#> 20  -97.1408           1973            A        OKC Utilities
#> 22  -97.0653           1937            A            USACE NID
#> 31  -96.9533           1991            A        OKC Utilities
#> 32  -96.7461           1976            A                  NID
#> 38  -96.4014           1962            B      Estimated depth
```
