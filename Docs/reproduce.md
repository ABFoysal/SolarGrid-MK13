# Reproduce the checks

[Project overview](../README.md)

Start in a disposable checkout at the repository root. Some examples regenerate tracked outputs.



```powershell
python -m unittest discover -s Tests -v
cd MATLAB
matlab -batch "validate_model"
```

The MATLAB command runs six cases and refreshes the sweep and averages. Use the 1 ms averages for power analysis. Instantaneous snapshots can alias the switching waveform.
