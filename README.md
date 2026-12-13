# SolarGrid-MK13 · Solar PV boost converter and MPPT

A 1 kW-class photovoltaic model compares averaged and switched boost conversion into a fixed 190 V DC bus as irradiance changes.

**MATLAB · Simulink R2024a**

![Direct export of SolarGrid.slx. Sun supplies irradiance and Switching selects the model. The central block implements the plant and tracker.](Images/model.png)

*Direct export of SolarGrid.slx. Sun supplies irradiance and Switching selects the model. The central block implements the plant and tracker.*

## Results

At reference irradiance the switching model sends 997.20 W to the bus. At 600 W/m² it sends 584.12 W. Tracking compares extracted PV power with the analytical maximum. Conversion compares bus power with extracted PV power.

| Irradiance | PV input | Bus output | MPPT tracking | Conversion |
|---:|---:|---:|---:|---:|
| 600 W/m² | 590.80 W | 584.12 W | 99.946% | 98.870% |
| 800 W/m² | 800.42 W | 789.63 W | 99.945% | 98.652% |
| 1000 W/m² | 1012.98 W | 997.20 W | 99.944% | 98.442% |

*Switching model, final 80 ms of each 0.6 s run.*

![Simulated response to an irradiance step at 0.30 s. Power comparisons use interval averages.](Results/response.png)

*Simulated response to an irradiance step at 0.30 s. Power comparisons use interval averages.*

## Key specifications

| Parameter | Design basis |
|---|---|
| Array at reference | 120 V open circuit, 10.5 A short circuit |
| Boost stage | 1 mH with 90 mΩ winding resistance, 470 µF input |
| Switching | 50 kHz with 1 µs integration steps |
| Control | 20 ms perturbation interval, duty step 0.005, limits 0.30–0.70 |

## Working principle

The tracker reverses its search direction when the latest energy window falls below the previous one. At 102 V input, ideal duty is 1 − 102/190 ≈ 0.463. Limiting nominal ripple to 1 A requires about 0.945 mH. The 1 mH choice gives about 0.945 A peak-to-peak in that approximation.

One PWM cycle spans 20 solver steps. Carrying fractional pulse width forward limits rounding bias. A cloud transient can reverse the search even if the previous duty adjustment helped. Use the last 80 ms of full-rate averages for each comparison. The largest difference in bus power between the two models is under 0.003 W in these cases. See [model equations and limits](MATLAB/design.md).

## Engineering files

[Model](MATLAB/SolarGrid.slx) · [Plant](MATLAB/plant.m) · [Sweep](Results/sweep.csv) · [Switching averages](Results/averages1.csv) · [Validation](Results/sweep.log) · [Tests](Tests/)

[Reproduction instructions](Docs/reproduce.md) · [Automated checks](.github/workflows/checks.yml)

## Verification and limitations

All six Simulink cases and the Python export checks passed. The array is synthetic and the DC sink is ideal. The loss model excludes switching energy and temperature effects. No physical efficiency, inverter or grid connection is claimed.
