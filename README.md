# SolarGrid-MK13 · PV boost converter and MPPT

Two Simulink models compare how a boost converter tracks available solar power as irradiance changes.

## Hardware and software

MATLAB and Simulink R2024a, a synthetic PV curve, a 1 mH inductor and a fixed 190 V DC bus. Python checks the exported data.

## Working principle

Every 20 ms the controller compares energy with the previous interval and adjusts duty by 0.005. At 0.3 s the irradiance steps to 60%, 80% or remains at 100%.

## System design

The averaged model uses fractional conduction. The switching model resolves each 50 kHz cycle in 20 steps. [Model assumptions](MATLAB/design.md) describe the loss terms and sampling limits.

## Results

At full irradiance the switching model delivers 997.2 W, tracks 99.94% of the analytical peak and converts 98.44% of PV input power. At 60% irradiance it delivers 584.1 W.

![Simulated response to a step in irradiance](Results/response.png)

## Project files

[Model](MATLAB/SolarGrid.slx) · [Plant](MATLAB/plant.m) · [Sweep](Results/sweep.csv) · [Switching averages](Results/averages1.csv) · [Validation](Results/sweep.log)

## How to run

```powershell
python -m unittest discover -s Tests -v
cd MATLAB
matlab -batch "validate_model"
```

The MATLAB command runs six cases and refreshes the sweep and averages. Use the 1 ms averages for power analysis. Instantaneous snapshots can alias the switching waveform.

## Validation status and limitations

Simulation only. The stiff bus excludes output capacitor dynamics. Switching losses, temperature, startup protection and grid operation are outside this model.

[Automated checks](.github/workflows/checks.yml) · [Tests](Tests/)
