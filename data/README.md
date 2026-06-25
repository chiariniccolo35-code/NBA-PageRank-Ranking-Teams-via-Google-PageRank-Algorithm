# Data — NBA 2023–2024 Regular Season Results

Game-by-game results for the NBA 2023–2024 regular season, semicolon-delimited CSV, one row per game.

## Columns

| Column (as in CSV header) | MATLAB name after `readtable` | Description |
|---|---|---|
| `Date` | `Date` | Game date |
| `Start (ET)` | `Start_ET_` | Tip-off time (Eastern Time) |
| `Visitor/Neutral` | `Visitor_Neutral` | Visiting team name |
| `PTS` | `PTS` | Visiting team's final score |
| `Home/Neutral` | `Home_Neutral` | Home team name |
| `PTS_1` | `PTS_1` | Home team's final score |
| `Column1` | `Column1` | "Box Score" link placeholder (unused) |
| `_2` | `_2` | Unused/empty column |
| `Attend.` | `Attend_` | Attendance |
| `LOG` | `LOG` | Game length |
| `Arena` | `Arena` | Venue |
| `Notes` | `Notes` | Game notes (mostly empty) |

Only **`Visitor/Neutral`, `PTS`, `Home/Neutral`, `PTS_1`** are used by the MATLAB scripts; the remaining columns are imported but not used in the PageRank computation.

## Files

### NBA_october.csv
The original raw schedule/results file for the season's first month, kept alongside the split monthly series below. Identical content to `NBA_RegularSeason_2023_2024/month_1.csv` (54 games). Not directly referenced by any of the `src/` scripts (which read from the `NBA_RegularSeason_2023_2024/` folder), but retained as the original source file.

### NBA_RegularSeason_2023_2024/

The full regular season split into 7 monthly files (mid-October through mid-April):

| File | Approx. period | Games |
|---|---|---|
| `month_1.csv` | Mid/late October | 54 |
| `month_2.csv` | November | 219 |
| `month_3.csv` | December | 208 |
| `month_4.csv` | January | 231 |
| `month_5.csv` | February | 174 |
| `month_6.csv` | March | 230 |
| `month_7.csv` | April (through regular-season end) | 115 |

**Total: 1,231 games** — close to the expected 1,230 regular-season games for a 30-team, 82-game-per-team NBA season (30 × 82 / 2).

## Teams

30 NBA teams, split by the scripts into:

**Eastern Conference (15 teams):** Atlanta Hawks, Boston Celtics, Brooklyn Nets, Charlotte Hornets, Chicago Bulls, Cleveland Cavaliers, Detroit Pistons, Indiana Pacers, Miami Heat, Milwaukee Bucks, New York Knicks, Orlando Magic, Philadelphia 76ers, Toronto Raptors, Washington Wizards

**Western Conference (15 teams):** the remaining 15 teams, computed in the scripts as `setdiff(teams, eastern)`

## Loading the Data in MATLAB

```matlab
data = readtable("data/NBA_RegularSeason_2023_2024/month_1.csv");
disp(head(data));

teams = unique([data.Visitor_Neutral; data.Home_Neutral]);
```

For the multi-month scripts, all 7 files are loaded into a cell array:

```matlab
for j = 1:7
    A0{j} = readtable(sprintf("data/NBA_RegularSeason_2023_2024/month_%d.csv", j));
end
```

## Notes on Encoding

The CSV files use a UTF-8 BOM (byte-order mark) at the start of the header row and `\r\n` line endings (Windows-style), which is why the raw header shows a leading `﻿` character before `Date` — this does not affect `readtable` parsing in MATLAB.
