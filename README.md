# CogSci 2026 Submission Reproducibility Package

This repository accompanies a CogSci 2026 submission. It provides the minimal code and derived tables required to reproduce the analyses reported in the paper and to support Methods/Appendix documentation. The materials are organized for transparent review and reproducibility in the context of CogSci paper submission.

## Data Notice (Third-Party Benchmark Data)
- `mazes.mat` and `humans.mat` are third-party benchmark files.
- They are **not included** here to avoid license violations.
- For public release:
  - Provide citation and download links (recommended), or
  - Include the files in `data/` **only if redistribution is explicitly permitted**, and retain the original license/citation.

## Requirements
- MATLAB (for `.m` scripts)
- Python 3 (optional, for E1 predictive analysis)
  - Packages: `numpy`, `pandas`, `scikit-learn`, `openpyxl`

## Repository Contents

### A) Model simulation and metrics
- `Exo_target_combine_AA_50.m`  
  Sweep mixture weights and output success/steps/correlation (human-likeness).
- `Exo_target_combine_AA_50_25maze.m`  
  25-maze version used in the paper.
- `Exo_target_combine_AA_4dir.m`  
  4-direction variant for sensitivity analysis.
- `trajectory_human.m`  
  Organize human trajectories into analysis-ready format.
- `PPT_success_rate.m`  
  Compute human success rates (participants × mazes × starts).
- `compare.m`  
  Plot or compare correlation scores across models.

### B) Core EXO / Angular functions
- `map2likelihood.m`  
  EXO action preference mapping.
- `map2angleslikelihood.m`  
  Angular (target-angle) action preference mapping.
- `coords2state.m`, `state2coords.m`  
  Coordinate ↔ state ID conversions.

### C) Feature extraction
- `feature_analysis.m`  
  Maze structural features (obstacle density, dead-ends, aggregation, etc.).
- `feature_analysis_start.m`  
  Path-based features using A* shortest paths.
- `feature_analysis_shortestPath.m`  
  Additional shortest-path analysis.
- `find_shortest_path.m`  
  A* implementation.
- `draw_mazeFeature2.m`  
  Visualization helper.

### D) Exported tables
- `MazeFeatures1.xlsx`  
  25-maze structural features (one row per maze).
- `PathFeatures.xlsx`  
  25-maze path features (from 10 start points).
- `overall ranking.xlsx`  
  Per-maze metrics: `CorrelationScores`, `SuccessRates`, `AverageSteps`, and `OverallScores`.
- `maze_feature_analysis.xlsx`, `MazeFeatures.xlsx`  
  Intermediate feature tables for verification.

## Minimal Reproduction (MATLAB)

**Prerequisite:** Place `mazes.mat` and `humans.mat` in the working directory (or update the `load(...)` paths).

1) **(Optional) Generate features**
   - Run `feature_analysis.m` for structural features.
   - Run `feature_analysis_start.m` for path features (requires `find_shortest_path.m`).

2) **Run model simulation**
   - Run `Exo_target_combine_AA_50.m` (or the 25-maze/4dir variants).
   - Outputs: success, steps, and correlation (human-likeness).

3) **Summarize results**
   - Use `overall ranking.xlsx` and `compare.m` for reporting/plots.

## E1 Predictive Analysis (Python)

Purpose: predict whether Angular or EXO is more human-like for each maze.

- Input X: `MazeFeatures1.xlsx` + `PathFeatures.xlsx`
- Labels y: from `overall ranking.xlsx` → `CorrelationScores`
  - `EXO` row vs `EXO_target_angle` row
  - Tie rule (B1): remove mazes with `|Δ| < 10th percentile of |Δ|`

Run:
```
python e1_predict_exo_vs_angular.py
```

## Release Checklist (for CogSci submission)
- Verify third-party data licensing and add citations/links.
- If redistribution is permitted, include `mazes.mat` and `humans.mat` under `data/` with the original license.
- Keep output filenames stable to avoid overwriting results.
