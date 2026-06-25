# Source Code

Four MATLAB scripts. **`Tensor1_PageRank_NBA.m`** and **`tensor2_PageRank_NBA.m`** are the main/final scripts of the project — both implement the full cumulative, month-by-month Google-matrix PageRank over the entire season, differing only in edge-weighting scheme. **`Page_Rank_NBA.m`** and **`Tensor_PageRank_NBA.m`** are earlier, preliminary prototypes kept for reference.

## Main Scripts

### Tensor1_PageRank_NBA.m (202 lines)

Full-season ranking with a **cumulative, month-by-month** Google-matrix computation, using **win-count** (+1 per game) edge weights.

**Steps:**
1. Load all 7 monthly CSVs into a cell array `A0{1..7}`
2. Determine the unique team list, and partition it into **Eastern** and **Western** Conference (hardcoded Eastern team list; Western = set difference)
3. Loop over the 7 months **sequentially**, accumulating game results into adjacency matrix `A` (loser → winner, +1 per game) after each month
4. After processing each month: row-normalize `A` (teams with no recorded losses-against get a uniform row `1/n` to avoid dangling-node issues), build the **Google matrix** `P = α·A_stochastic + (1-α)·E`, and compute its principal eigenvector (`eig`, `abs(real(...))`, normalized) — appended as a new column of `teams_pi_distr`
5. After all 7 months, retain the **final column** (end-of-season cumulative distribution)
6. Separately, recompute the full-season adjacency matrix `A1` to obtain each team's actual win percentage (`sum(A1,1)' / 82`)
7. Build and print sorted Eastern/Western tables comparing win-percentage ranking vs. PageRank ranking

A `truncated_teams` helper is also computed (team names truncated to the first word, e.g. "Boston" from "Boston Celtics") but is not used in the printed output. The script also retains an alternative `lsqr`-based linear-system solver (toggled via a `Decider` flag) for cross-checking against the eigenvector method, though the eigenvector method is the one actually used by default.

### tensor2_PageRank_NBA.m (168 lines)

Identical structure to `Tensor1_PageRank_NBA.m` (cumulative, month-by-month Google-matrix eigenvector computation), but with **margin-of-victory edge weights** instead of plain win counts:

```matlab
if PTS > PTS_1   % visitor wins
    A(home_idx, visitor_idx) += (PTS - PTS_1);     % weighted by point differential
else
    A(visitor_idx, home_idx) += (PTS_1 - PTS);
end
```

So a 20-point blowout contributes 20× the edge weight of a 1-point win, making the resulting ranking sensitive to **how convincingly** a team wins, not just whether it wins. This is the script to compare directly against `Tensor1_PageRank_NBA.m` to see the effect of margin-of-victory weighting on the final ranking.

## Preliminary Scripts (kept for reference)

These two scripts represent earlier stages of the project and are **not** the ones used for the final season-long, temporal analysis — they're included in the repository for completeness/traceability, but `Tensor1_PageRank_NBA.m` and `tensor2_PageRank_NBA.m` supersede them.

### Page_Rank_NBA.m (63 lines)

The very first prototype — uses only **one month** of data (`month_1.csv`, October), with no temporal/cumulative aspect and no Eastern/Western conference breakdown.

**Steps:**
1. Load `month_1.csv`, extract the team list
2. Build adjacency matrix `A` (loser → winner, +1 per game) and degree matrix `D` (win counts)
3. Solve `(D - α·A)ᵗ π = D·1` via `lsqnonneg`
4. Normalize `π` to sum to 1

**Output:** `pi_n` — `[normalized PageRank score, team name]` pairs, unsorted, no conference split.

### Tensor_PageRank_NBA.m (162 lines)

A second prototype — extends to the **full 7-month season**, but aggregates all months into a **single, non-temporal** adjacency matrix (no month-by-month recomputation), and adds the Eastern/Western conference comparison tables that the final scripts also use.

**Steps:**
1. Load all 7 monthly CSVs, build the team list and Eastern/Western split
2. Build the season-long adjacency matrix `A` (loser → winner, +1 per game) by looping over all 7 months **at once** (no intermediate per-month snapshots)
3. Compute the PageRank distribution via one of two methods, controlled by a `Decider` flag:
   - `Decider == 1`: linear system `(D - α·A)ᵗ π = D·1`, solved with `lsqr`
   - `Decider == 0` (default/else branch): row-normalize `A` and take its principal eigenvector directly — **note:** this branch does not apply the `(1-α)`-teleportation/Google-matrix correction that `Tensor1`/`tensor2` use
4. Split both the win-percentage ranking and the PageRank ranking into Eastern/Western tables, sort, and print

This script is essentially the non-temporal version of what `Tensor1_PageRank_NBA.m` later does cumulatively — useful for understanding the model before the month-by-month extension was added, but superseded by it.

## Common Helper Logic (repeated across scripts)

Since these are standalone scripts rather than a shared function library, several pieces of logic are duplicated across files:

- **Team list extraction:** `unique([data.Visitor_Neutral; data.Home_Neutral])` (or via the `A0` cell array for multi-month scripts)
- **Eastern Conference team list:** hardcoded array of 15 team names; Western = `setdiff(teams, eastern)`
- **Win/loss adjacency construction:** the `if PTS > PTS_1 ... else ...` block recording `A(loser_idx, winner_idx) += weight`
- **Conference table construction & sorting:** loop matching each conference's teams against the full team list, then `sort(..., 'descend')` on the relevant score column

## Dependencies

All four scripts rely only on core MATLAB functionality:
- `readtable` — CSV import (semicolon-delimited; MATLAB auto-detects column names like `Visitor/Neutral` → `Visitor_Neutral`)
- `lsqnonneg`, `lsqr` — linear system solvers (preliminary scripts / alternative `Decider` branches)
- `eig` — eigendecomposition (Google-matrix / Markov-chain method, used by the two main scripts)
- `strcmp`, `find`, `unique`, `setdiff`, `sort` — standard data-wrangling functions

No additional MATLAB toolboxes are required.
