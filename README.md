# Quality Compass

**An assessment tool for waste sources and the Cost of Poor Quality (COPQ) in healthcare facilities, based on the DEMATEL method.**

Graduation project, Industrial Engineering Department, Imam Mohammad Ibn Saud Islamic University (2026–2027).
Team: Ziyad Tariq Ali · Fahad Sulaiman Altuwaijri · Ahmed Saleh Alrsheed · Abdullah Sulaiman Alkhudheir. Supervisor: Dr. Abdullah Alfar.

## What it does

A respondent enters the average rating of how strongly each waste source directly influences every other source (0 = no influence, 4 = very high influence; 272 items for 17 sources). The tool then:

- builds the average direct-relation matrix and runs the DEMATEL steps,
- classifies every source as a cause or an effect, in four categories (core causes, driving causes, core effects, independent effects),
- ranks what to address first and lists suggested prevention actions,
- draws the cause-and-effect chart and the map of the strongest relations.

The site is bilingual (Arabic / English).

## DEMATEL steps

1. Average direct-relation matrix `Z` from the questionnaire answers (scale 0–4).
2. Normalization factor `s = max(largest row sum, largest column sum)`.
3. Normalized matrix `X = Z / s`.
4. Total-relation matrix `T = X (I − X)^-1`.
5. `D` (row sums of `T`), `R` (column sums), prominence `D + R`, net influence `D − R`, and classification.

## Repository layout

| Path | Content |
|---|---|
| `index.html` | The public website (deployed on Vercel). The analysis runs in the browser with a JavaScript port of the MATLAB code that gives the same results. |
| `matlab/` | The full MATLAB code of the solution steps, plus the local website linked to MATLAB. |

## Running with MATLAB

```matlab
cd matlab
COPQ_Website   % opens the website in the browser; MATLAB performs every analysis
COPQ_App       % opens the same interface inside a MATLAB window
```

See `matlab/README.md` for details.
