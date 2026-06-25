# Source Code

Four MATLAB scripts, each a self-contained script (not function) that loads data, builds a win/loss graph, computes a PageRank-style ranking, and prints Eastern/Western Conference comparison tables.

## Page_Rank_NBA.m (63 lines)

The simplest version — uses only **one month** of data (`month_1.csv`, October).

**Steps:**
1. Load `month_1.csv` via `readtable`
2. Extract the unique list of teams from the `Visitor/Neutral` and `Home/Neutral` columns
3. Build adjacency matrix `A`: for each game, increment `A(loser_idx, winner_idx)` by 1
4. Build degree matrix `D`: `D(i,i)` = total wins of team `i` (or 1, if team `i` has zero wins, to keep `D` non-singular)
5. Solve `(D - α·A)ᵗ π = D·1` via `lsqnonneg` (α = 0.85)
6. Normalize `π` to sum to 1

**Output variable:** `pi_n` — `[normalized PageRank score, team name]` pairs (not sorted, not split by conference).

## Tensor_PageRank_NBA.m (162 lines)

Extends the single-month approach to the **full 7-month season**, aggregating all games into a single adjacency matrix, and offers **two alternative solvers** via the `Decider` flag.

**Steps:**
1. Load all 7 monthly CSVs into a cell array `A0{1..7}`
2. Determine the unique team list, and partition it into **Eastern** and **Western** Conference (hardcoded Eastern team list; Western = set difference)
3. Build the season-long adjacency matrix `A` (loser → winner, +1 per game) by looping over all 7 months
4. Compute each team's actual win percentage: `sum(A, 1)' / 82` (82 = NBA regular-season game count per team)
5. Compute the PageRank distribution via one of two methods:
   - `Decider == 1`: linear system `(D - α·A)ᵗ π = D·1`, solved with `lsqr`
   - `Decider == 0` (default/else branch): row-normalize `A`, compute the principal eigenvector of `A` directly (note: this branch does **not** apply the `(1-α)`-teleportation/Google-matrix correction — see `Tensor1`/`tensor2` for the full Google-matrix version)
6. Split both the win-percentage ranking and the PageRank ranking into Eastern/Western tables, sort each in descending order, and print them side by side

## Tensor1_PageRank_NBA.m (202 lines)

Full-season ranking with a **cumulative, month-by-month** Google-matrix computation, using **win-count** (+1 per game) edge weights.

**Key difference from `Tensor_PageRank_NBA.m`:** instead of building the adjacency matrix once from all 7 months and solving a single PageRank problem, this script:

1. Loops over the 7 months **sequentially**, accumulating game results into `A` after each month
2. After processing each month, builds the **Google matrix**: `P = α·(A / row-sums) + (1-α)·E`, where `E` is the uniform teleportation matrix (`1/n` everywhere) — teams with zero recorded losses-against get a uniform row to avoid dangling-node issues
3. Computes the principal eigenvector of `P` (via `eig`, taking `abs(real(...))` and normalizing) and appends it as a new column of `teams_pi_distr`
4. After all 7 months, retains the **final column** (end-of-season cumulative distribution) for the Eastern/Western comparison tables

This script also contains the alternative `lsqr`-based linear-system solver (toggled via its own `Decider` flag), mirroring `Page_Rank_NBA.m`/`Tensor_PageRank_NBA.m`, for cross-checking against the eigenvector method.

A `truncated_teams` helper is also computed (team names truncated to the first word, e.g. "Boston" from "Boston Celtics") but is not used in the printed output.

## tensor2_PageRank_NBA.m (168 lines)

Identical structure to `Tensor1_PageRank_NBA.m` (cumulative, month-by-month Google-matrix eigenvector computation), but with **margin-of-victory edge weights** instead of plain win counts:

```matlab
if PTS > PTS_1   % visitor wins
    A(home_idx, visitor_idx) += (PTS - PTS_1);     % weighted by point differential
else
    A(visitor_idx, home_idx) += (PTS_1 - PTS);
end
```

So a 20-point blowout contributes 20× the edge weight of a 1-point win, making the resulting ranking sensitive to **how convincingly** a team wins, not just whether it wins.

## Common Helper Logic (repeated across scripts)

Since these are standalone scripts rather than a shared function library, several pieces of logic are duplicated across files:

- **Team list extraction:** `unique([data.Visitor_Neutral; data.Home_Neutral])` (or via the `A0` cell array for multi-month scripts)
- **Eastern Conference team list:** hardcoded array of 15 team names; Western = `setdiff(teams, eastern)`
- **Win/loss adjacency construction:** the `if PTS > PTS_1 ... else ...` block recording `A(loser_idx, winner_idx) += weight`
- **Conference table construction & sorting:** loop matching each conference's teams against the full team list, then `sort(..., 'descend')` on the relevant score column

## Dependencies

All four scripts rely only on core MATLAB functionality:
- `readtable` — CSV import (semicolon-delimited; MATLAB auto-detects column names like `Visitor/Neutral` → `Visitor_Neutral`)
- `lsqnonneg`, `lsqr` — linear system solvers (`Page_Rank_NBA.m`, `Decider==1` branches)
- `eig` — eigendecomposition (Google-matrix / Markov-chain branches)
- `strcmp`, `find`, `unique`, `setdiff`, `sort` — standard data-wrangling functions

No additional MATLAB toolboxes are required.
