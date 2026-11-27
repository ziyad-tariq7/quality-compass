# Quality Compass – MATLAB code

## Run the website (analysed by MATLAB)

```matlab
COPQ_Website          % starts on http://localhost:8080 (moves to the next free port if busy)
COPQ_Website(8090)    % choose another port
```
Stop it with **Ctrl+C** in the Command Window.

When a visitor presses "Analyse", the answers are sent to MATLAB as a 17 × 17 matrix. MATLAB prints the solution steps (STEP 1–7) in the Command Window, puts `Z s X T D R D_plus_R D_minus_R` in the Workspace, saves the response in `results/responses/`, adds a line to `results/responses_log.csv`, and returns the results to the page.

The web page is served by Windows PowerShell (`copq_server.ps1`, built into Windows) or by Python on macOS/Linux (`copq_server.py`). No Java or toolbox is required.

## Other entry points

```matlab
COPQ_App                                   % the interface inside a MATLAB window
[res, rec] = copq_analyze('answers.csv');  % 17 x 17 matrix from a CSV file
[res, rec] = copq_analyze(Z);              % 17 x 17 average matrix
[res, rec] = copq_analyze(A);              % 17 x 17 x H answers of H respondents (averaged first)
```

## Files

| File | Purpose |
|---|---|
| `COPQ_Website.m` | Runs the website and serves the analysis requests |
| `COPQ_App.m` | Opens the interface inside MATLAB |
| `copq_handle_request.m` | Receives a questionnaire, runs the analysis, prints, saves |
| `dematel_analysis.m` | DEMATEL steps: `s`, `X = Z/s`, `T = X(I−X)^-1`, `D`, `R`, `D+R`, `D−R`, classification |
| `copq_recommendations.m` | Priority ranking and prevention actions |
| `copq_api.m` | JSON request / response |
| `copq_analyze.m` | Analysis from the Command Window |
| `copq_aggregate.m`, `consensus_gap.m`, `kendall_w.m` | Averaging several respondents and agreement measures |
| `copq_print_results.m`, `copq_print_matrix.m` | Printing the steps |
| `copq_plot_relationship_chart.m`, `copq_plot_impact_map.m` | Charts |
| `copq_export_results.m` | CSV export |
| `copq_causes.m`, `copq_now.m` | The 17 waste sources; time stamps |
| `copq_server.ps1`, `copq_server.py` | Small web server for the page |
| `web/index.html` | The interface |
