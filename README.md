# SolarGrid-MK13

**1 kW PV boost converter**

Simulink model with MPPT and irradiance sweeps.

![Project output](Results/response.png)

Simulation only; no physical converter test.

## Project files

[Simulink model](MATLAB/SolarGrid.slx) · [MATLAB scripts](MATLAB/plant.m) · [Results](Results/sweep.csv) · [Validation](Results/sweep.log)

<details>
<summary>Technical notes and reproduction instructions</summary>

Abul Bashar Foysal · 1 kW class PV boost study for a 190 V DC sink

From the `MATLAB/` folder, run `matlab -batch "validate_model"` with Simulink R2024a to exercise the saved diagram. Use `matlab -batch "run_study"` in a working copy to generate SolarGrid_candidate.slx from plant.m and refresh the two original traces. The generator leaves SolarGrid.slx intact. The averaged mode uses fractional conduction. Switching mode resolves a 50 kHz period into 20 steps and carries rounding error into the next period to preserve mean duty. The original trace0.csv and trace1.csv columns are time, PV voltage, inductor current, array power, bus voltage, instantaneous output power and requested duty. The 1 ms snapshots alias PWM. Use full-rate means for efficiency.

![Simulation](Results/response.png)

## Design basis
A synthetic series string has 120 V open circuit and 10.5 A short circuit at reference irradiance. I = 10.5 max(0, G − (V/120)^18). Differentiating VI gives Vmpp = 120(G/19)^(1/18), about 102 V at G=1 and 99 V at G=0.6. The reference peak is about 1.01 kW. No measured module or temperature curve is assumed. At 0.3 s irradiance falls from 1000 to 600 W/m². Perturb and observe compares 20 ms energy windows and steps duty by 0.005. A cloud transient can reverse the search.

## Sizing and limits
Nominal duty ≈ 1−102/190 = 0.463. For 1 A ripple, L ≥ Vin D/(f ΔI) = 0.945 mH. Model 1 mH, 90 mΩ and a 470 µF input buffer. At 5.3 A output and 1 V ripple, Cout ≥ Io D/(f ΔV) ≈ 50 µF. Candidate 100 µF output, 250 V minimum, subject to ripple rating. Consider a 400 V switch and diode with at least 20 A peak capability, a 25 A saturation minimum inductor and 200 V input capacitor. The stiff bus absorbs all power and excludes output capacitor dynamics. Model losses cover 50 mΩ switch, winding and 0.85 V diode only. Switching energy, reverse recovery, thermal performance and startup remain unverified.

Simulation only. A physical converter would require independently validated isolation, disconnect, precharge, overcurrent shutdown, overvoltage clamping, reverse polarity protection and thermal limits. No grid connection or inverter is modeled.

[Simulink model](MATLAB/SolarGrid.slx) · [Simulation results](Results/simulation.log)

### Tracking versus conversion

[Six simulation runs](Results/sweep.csv) · [Averaged model](Results/averages0.csv) · [Switched model](Results/averages1.csv) · [MATLAB validation output](Results/sweep.log)

Both models start at reference irradiance. At 0.3 s the normalized input changes to 0.6 or 0.8, or remains at 1.0 as a control case. Each row below covers the last 80 ms of the switched run. Tracking compares PV power to the analytical maximum. Conversion compares bus power to PV power.

| Irradiance (W/m²) | Ideal PV (W) | PV (W) | Bus (W) | Tracking | Conversion |
|---:|---:|---:|---:|---:|---:|
| 600 | 591.12 | 590.80 | 584.12 | 99.946% | 98.870% |
| 800 | 800.85 | 800.42 | 789.63 | 99.945% | 98.652% |
| 1000 | 1013.56 | 1012.98 | 997.20 | 99.944% | 98.442% |

Use averages0.csv and averages1.csv for power analysis. Each row averages all 1000 samples in a 1 ms interval. The older trace files are instantaneous snapshots at a fixed PWM phase. The peak column in sweep.csv spans the entire run, including startup. These results describe a synthetic array and a stiff DC bus. They do not predict field efficiency.

## Source checks

Install Python 3.12 or later. From the repository root, run `python -m unittest discover -s Tests -v` in this directory. The [GitHub workflow](.github/workflows/checks.yml) runs the same host checks. Hardware verification is separate.

</details>
