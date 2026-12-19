# Remote Sensing of the Environment Project

## Project Overview:

The data products used for this projects are:

- MODIS - MCD64A1 Burned Area
- Sentinel 1 GRD imagery with VV and VH polarisation

The study area is located in the Llanos de Moxos savannas in Beni, northern Bolivia,
defined by the following bounding box:

- minimum and maximum latitude [-15, -13]
- minimum and maximum longitude [-66, -64]

## Data Acquisition

### MODIS Burning Events Observation

MODIS MCD64A1 data has been downloaded through the NASA's `earthdata` API.

### Copernicus Data portal exploration

Acquire Sentinel 1 GRD imagery from Copernicus Data Portal, [here](https://browser.dataspace.copernicus.eu/).

1. Switch acquisition mode to IW (Interferometric Wide Swath), and polarization `VV+VH`.

2. Set area of to Beni box: **west −66°, south −15°, east −64°, north −13°.** Therefore, bounding box domain be
   | Field | Value |
   | --------- | ----: |
   | **MIN X** | `-66` |
   | **MIN Y** | `-15` |
   | **MAX X** | `-64` |
   | **MAX Y** | `-13` |

3. Start with **August-October 2020** as a candidate period.

Then go under `SEARCH`, look for Sentinel-1, IW, GRD, with both orbit directions, over August–October 2020.

Click Filters beside Sentinel-1 and select IW and VV+VH, leaving both orbit directions available.
Remove the Immediate × filter for the initial coverage check so availability restrictions don’t narrow the results.
Scroll down the left panel, set August 1–October 31, 2020, and run the search.

## Workflow

I’d now:

1. Keep the same AOI. No need to expand it yet.
2. Inspect August 2020 MCD64A1 to identify burned pixels and their estimated burn dates.
3. Choose one substantial burn cluster with nearby unburned land.
4. Find matching Sentinel-1 scenes immediately before and after that cluster’s burn dates, expanding the search into July and September as needed.
   Also, your FIRMS URL shows August 2–September 1, 2020, rather than exactly August 1–31. Align those dates when comparing datasets.

The next useful step is finding when one selected cluster burned, rather than collecting more scenes across the entire region.

## Now

**That’s a useful candidate pool—you don’t need to expand the search yet.** Your screenshot confirms **87 products**, but these are not 87 independent observation dates: several visible files are consecutive segments from the same pass.

Before downloading, narrow them down:

1. **Choose a burn cluster and its burn dates using MCD64A1.**
2. **Check which scene footprints cover that cluster** and nearby unburned land.
3. **Group those scenes by relative orbit**, keeping IW and VV+VH consistent.
4. Start with **one pre-fire and one post-fire acquisition** to test your local processing. For the analysis, aim for several acquisitions on each side where available, so a single unusual observation doesn’t determine the result.

Create a small inventory with:

| Product name | Acquisition date | Relative orbit | Ascending/descending | Covers selected burn? |
| ------------ | ---------------- | -------------- | -------------------- | --------------------- |

At roughly **1.7 GB per product**, all 87 would total approximately **148 GB**, before processing outputs. Selecting the relevant track and footprint first should substantially reduce that.

**Your next step is matching these available scenes to a specific mapped burn—not collecting more records.**

## Processing Sentinel-1 SAR Images in SNAP

to orient the raw image in snap, use `range-doppler terrain correction`
