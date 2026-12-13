# SolarGrid-MK13
Abul Bashar Foysal · 1 kW class PV boost study for a 190 V DC sink

Run `matlab -batch "run_study"` in this folder with Simulink R2024a. The script builds SolarGrid.slx from plant.m, executes two discrete simulations and checks the last 80 ms of each irradiance plateau. The averaged mode uses fractional conduction. Switching mode resolves a 50 kHz period into 20 steps and carries rounding error into the next period to preserve mean duty. CSV columns are time, PV voltage, inductor current, array power, bus voltage, instantaneous output power and requested duty. The 1 ms snapshots alias PWM. Use full-rate means for efficiency.

![Simulation](response.png)

## Design basis
A synthetic series string has 120 V open circuit and 10.5 A short circuit at reference irradiance. I = 10.5 max(0, G − (V/120)^18). Differentiating VI gives Vmpp = 120(G/19)^(1/18), about 102 V at G=1 and 99 V at G=0.6. The reference peak is about 1.01 kW. No measured module or temperature curve is assumed. At 0.3 s irradiance falls from 1000 to 600 W/m². Perturb and observe compares 20 ms energy windows and steps duty by 0.005. A cloud transient can reverse the search.

## Sizing and limits
Nominal duty ≈ 1−102/190 = 0.463. For 1 A ripple, L ≥ Vin D/(f ΔI) = 0.945 mH. Model 1 mH, 90 mΩ and a 470 µF input buffer. At 5.3 A output and 1 V ripple, Cout ≥ Io D/(f ΔV) ≈ 50 µF. Candidate 100 µF output, 250 V minimum, subject to ripple rating. Consider a 400 V switch and diode with at least 20 A peak capability, a 25 A saturation minimum inductor and 200 V input capacitor. The stiff bus absorbs all power and excludes output capacitor dynamics. Model losses cover 50 mΩ switch, winding and 0.85 V diode only. Switching energy, reverse recovery, thermal performance and startup remain unverified.

Simulation only. A physical converter would require independently validated isolation, disconnect, precharge, overcurrent shutdown, overvoltage clamping, reverse polarity protection and thermal limits. No grid connection or inverter is modeled.

[Simulink model](SolarGrid.slx) · [Simulation results](simulation.log)
