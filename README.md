# Solar Flare Activity Monitor

A MATLAB App Designer dashboard for exploring solar-wind measurements and
detecting periods of high geomagnetic activity. It works with **any
solar-wind `.lst` file in the format described below**, so you can analyse
any event you download. The May 2024 solar storm is included as the main
example.

![App screenshot](docs/screenshot.png)

## Features

- Opens any compatible `.lst` dataset: a file dialog appears at startup,
  starting in `data/raw`
- Imports and cleans the data (missing-value flags, duplicate and gap checks)
- Plots the interplanetary magnetic field (IMF magnitude, By, Bz),
  solar-wind plasma (speed, density, temperature) and plasma beta
- Detects high-activity periods with adjustable thresholds
- Highlights storm periods directly on the plots
- Compares conditions during storms with the rest of the data
- Exports a screenshot of the dashboard


## Requirements

- MATLAB R2020b or later (developed and tested on R2020b)
- No additional toolboxes required

## Getting started

1. Clone or download this repository.
2. Open MATLAB and set the Current Folder to the repository root.
3. Run:
   ```matlab
   addpath('src')
   SolarMonitorApp
   ```
4. A file dialog opens in `data/raw`. Choose a dataset and the dashboard
   fills in. If you cancel, the app opens empty.
5. Use **Load file** at any time to open a different event.

## Using your own data

You can analyse any event, not just the included ones. The app accepts any
text file with the **same 11 columns**, in the **same order**, as the
example files.


### Required format

Plain numbers separated by spaces, one row per time step, with these
columns:

| Column | Content | Unit | Missing-value flag |
|---|---|---|---|
| 1 | Year | | |
| 2 | Day of year (1 to 366) | | |
| 3 | Hour (0 to 23) | | |
| 4 | Minute (0 to 59) | | |
| 5 | IMF magnitude, \|B\| | nT | 9999.99 |
| 6 | By (GSM) | nT | 9999.99 |
| 7 | Bz (GSM) | nT | 9999.99 |
| 8 | Solar-wind flow speed | km/s | 99999.9 |
| 9 | Proton density | n/cc | 999.99 |
| 10 | Proton temperature | K | 9999999 |
| 11 | Plasma beta | none | 999.99 |

Rows are sorted by time automatically. Values equal to a missing-value flag
are treated as missing (shown as gaps in the plots and ignored in the
statistics).

### Where to get data

The data file has 11 columns: year, day of year, hour, minute, IMF
magnitude, By (GSM), Bz (GSM), flow speed, proton density, proton
temperature and plasma beta. 

The files follow the layout of the **High Resolution OMNI (HRO)** data from
NASA's [OMNIWeb](https://omniweb.gsfc.nasa.gov/form/omni_min.html)
(NASA SPDF). OMNI combines solar-wind measurements from several spacecraft
and shifts them to the Earth's bow shock nose, which makes it a convenient
source for any storm since the mid-1990s.

To download an event:

1. Open the [High Resolution OMNI form](https://omniweb.gsfc.nasa.gov/form/omni_min.html).
2. Choose **Create file** (or **List data** and save the text).
3. Choose **1-min averaged** resolution.
4. Enter the start and stop dates of your event (`YYYYMMDD`).
5. Select these seven variables: IMF magnitude, By (GSM), Bz (GSM), flow
   speed, proton density, proton temperature and plasma beta.
6. Submit, download the `.lst` file and save it in `data/raw/`.

Check the column order of the downloaded file against the table above.
The app stops with a clear message if the file does not have 11 columns.
If you edit a file by hand, keep only the numeric rows.

[Optional: add one line about which dates you picked for the May 2024 file.]

### Resolution

All development and testing used 1-minute data. The code reads the time
step from the file itself, so 5-minute files with the same columns should
also work, but this has not been tested.

## Example datasets

`data/raw/` contains files for trying the app and for testing:

| File | Description |
|---|---|
| `may2024_solar_storm.lst` | May 2024 solar storm, the main example |
| `[test_file_1.lst]` | [What it contains, e.g. a quiet period] |
| `[test_file_2.lst]` | [What it contains, e.g. another storm] |




## How detection works

Quick checks to confirm everything works:

- **Switch events:** load each example file in turn. The plots, summary
  cards and tables should update every time.
- **Quiet period:** a dataset with no storm shows `0` storm periods and
  empty tables. This is expected. Lower the thresholds and click
  **Detect activity** to see weaker activity.
- **Wrong file:** loading a file that does not match the format shows an
  error message and keeps the previous data on screen.
- **Cancel:** closing the file dialog at startup opens an empty app.

A measurement counts as high activity when at least two of these three
conditions are true (and at least two of the three parameters have valid
values):

| Condition | Default threshold |
|---|---|
| Solar-wind flow speed | above 500 km/s |
| IMF magnitude | above 10 nT |
| Bz (GSM) | below -5 nT (southward) |

Consecutive high-activity minutes are merged into one period. The
thresholds can be changed in the app and applied with **Detect activity**.

## The Comparison tab

The table compares the mean, median and maximum of every parameter during
high activity with all other measurements where all three detection
parameters were valid. The chart shows how far the high-activity mean is
from the other mean, measured in standard deviations, so all parameters
share one scale.

# Credits

Solar-wind data: NASA / GSFC Space Physics Data Facility,
[OMNIWeb](https://omniweb.gsfc.nasa.gov/).


## Limitations

- Thresholds are simple fixed values, not a validated storm classification
- Designed for one-minute data; other time resolutions are not handled


## Author

Theodora Svintridi, Democritus University of Thrace, dept of Electrical and Computer Engineering, year 3

## License

MIT
