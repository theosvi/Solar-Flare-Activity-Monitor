# Solar Flare Activity Monitor

A MATLAB App Designer dashboard for exploring solar-wind measurements and
detecting periods of high geomagnetic activity. It is built around the
May 2024 solar storm dataset.

![App screenshot](docs/screenshot.png)

## Features

- Imports and cleans one-minute solar-wind data (missing-value flags,
  duplicate and gap checks)
- Plots the interplanetary magnetic field (IMF magnitude, By, Bz),
  solar-wind plasma (speed, density, temperature) and plasma beta
- Detects high-activity periods with adjustable thresholds
- Highlights storm periods directly on the plots
- Compares conditions during storms with the rest of the data
- Exports a screenshot of the dashboard
- Dark theme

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
4. The app loads `data/raw/may2024_solar_storm.lst` automatically. Use
   **Load file** to open a different dataset with the same format.

## How detection works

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

## Dataset

The data file has 11 columns: year, day of year, hour, minute, IMF
magnitude, By (GSM), Bz (GSM), flow speed, proton density, proton
temperature and plasma beta. Fill values such as 9999.99 are treated as
missing.

Source: [https://omniweb.gsfc.nasa.gov/form/omni_min.html]

## Project structure

```
src/        Application and analysis functions
scripts/    Standalone scripts (static plots)
data/raw/   Raw dataset
docs/       Screenshots and background theory
results/    Generated output
```


## Limitations

- Thresholds are simple fixed values, not a validated storm classification
- Designed for one-minute data; other time resolutions are not handled


## Author

Theodora Svintridi, Democritus University of Thrace, dept of Electrical and Computer Engineering, year 3s

## License

MIT