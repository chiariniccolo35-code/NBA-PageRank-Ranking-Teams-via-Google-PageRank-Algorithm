# NBA PageRank — Ranking Teams via Google's PageRank Algorithm

A MATLAB project applying **PageRank** (and a temporal, month-by-month extension of it) to rank NBA teams from the 2023–2024 regular season schedule, using only game results (no box-score statistics beyond final scores).

## Project Overview

The core idea is to treat the NBA regular season as a **directed graph**: every game result contributes a link from the **losing team** to the **winning team** (a "vote of confidence" for the winner, analogous to a hyperlink/citation pointing to an authoritative page). Running PageRank on this graph produces a ranking of teams based on the structure of *who-beat-whom*, not merely the raw win count — beating a strong team counts for more than beating a weak one.

Four MATLAB scripts implement this idea with increasing sophistication:

| Script | Scope | Edge weight | Method |
|---|---|---|---|
| `Page_Rank_NBA.m` | Single month (October) | Win count (+1 per game) | Non-negative least squares (`lsqnonneg`) |
| `Tensor_PageRank_NBA.m` | Full season (7 months, aggregated) | Win count (+1 per game) | `lsqr` solve **or** principal eigenvector of the Google matrix (toggle) |
| `Tensor1_PageRank_NBA.m` | Full season, **cumulative month-by-month** | Win count (+1 per game) | Principal eigenvector of the Google matrix, recomputed after each month |
| `tensor2_PageRank_NBA.m` | Full season, **cumulative month-by-month** | **Point differential** (margin of victory) | Principal eigenvector of the Google matrix, recomputed after each month |

All four scripts also compute each team's **real win percentage** from the data, and compare it against the PageRank-based ranking — split into **Eastern** and **Western** Conference tables, since the NBA regular season is not a round-robin (inter-conference imbalance makes raw win% an imperfect ranking signal).

## The PageRank Model

### Graph Construction

For each game, let `PTS` be the visiting team's score and `PTS_1` the home team's score. The **loser** is recorded as the source of a directed edge to the **winner**:

```matlab
if PTS > PTS_1   % visitor wins
    A(home_idx, visitor_idx) += 1;   % home (loser) -> visitor (winner)
else              % home wins
    A(visitor_idx, home_idx) += 1;   % visitor (loser) -> home (winner)
end
```

So `A(i, j)` accumulates the number of times team `i` lost to team `j`. Summing a column of `A` therefore gives the **total wins** of the corresponding team.

### Two Equivalent Solution Strategies

1. **Linear-system formulation** (`Page_Rank_NBA.m`, and the `Decider == 1` branch of `Tensor_PageRank_NBA.m`):
   - `D` is the diagonal matrix of team win-counts (1 on the diagonal for teams with zero wins, to keep `D` invertible)
   - Solve `(D - αA)ᵗ π = D·1` for the rank vector `π` (via `lsqnonneg` or `lsqr`, since the system is not guaranteed to be well-conditioned / `π` must be non-negative)
   - Normalize `π` to sum to 1

2. **Markov-chain / Google-matrix formulation** (`Tensor1_PageRank_NBA.m`, `tensor2_PageRank_NBA.m`, and the `Decider == 0` branch of `Tensor_PageRank_NBA.m`):
   - Row-normalize `A` into a stochastic matrix (teams with no recorded wins get a uniform row `1/n`, to avoid dangling nodes)
   - Build the **Google matrix** `P = α·A_stochastic + (1-α)·E`, where `E` is the uniform `n×n` teleportation matrix and `α = 0.85` (standard PageRank damping factor)
   - The PageRank vector is the **left eigenvector of P associated with eigenvalue 1** (extracted via `eig`, taking the real part and normalizing to sum to 1)

### Temporal Extension (`Tensor1`, `tensor2`)

Rather than building the graph once from the full season, `Tensor1_PageRank_NBA.m` and `tensor2_PageRank_NBA.m` process the season **month by month**, accumulating game results into `A` progressively and **recomputing the Google matrix and its principal eigenvector after every month**. This produces a sequence of ranking distributions (`teams_pi_distr`, one column per month) that tracks how each team's standing evolves as the season unfolds, before finally reporting the cumulative end-of-season distribution.

### Win-Count vs. Margin-of-Victory Weighting

- `Tensor1_PageRank_NBA.m` weights every edge by **+1 per game** (a win is a win, regardless of score difference)
- `tensor2_PageRank_NBA.m` instead weights each edge by the **point differential** of that specific game — a blowout win contributes a much stronger "link" than a narrow win, giving a margin-of-victory-aware ranking

## Project Structure

```
.
├── README.md                              # This file
├── src/
│   ├── README.md
│   ├── Page_Rank_NBA.m                    # Single-month PageRank (October only)
│   ├── Tensor_PageRank_NBA.m               # Full-season PageRank (aggregated), two solver options
│   ├── Tensor1_PageRank_NBA.m              # Full-season, cumulative month-by-month, win-count weighted
│   └── tensor2_PageRank_NBA.m              # Full-season, cumulative month-by-month, margin-of-victory weighted
│
└── data/
    ├── README.md
    ├── NBA_october.csv                     # Raw October schedule/results (source data, pre-split)
    └── NBA_RegularSeason_2023_2024/
        ├── month_1.csv                     # October (54 games)
        ├── month_2.csv                     # November (219 games)
        ├── month_3.csv                     # December (208 games)
        ├── month_4.csv                     # January (231 games)
        ├── month_5.csv                     # February (174 games)
        ├── month_6.csv                     # March (230 games)
        └── month_7.csv                     # April (115 games)
```

## How to Use

### Prerequisites

- MATLAB R2019a or later (no toolboxes beyond base MATLAB are required — `readtable`, `lsqnonneg`, `lsqr`, and `eig` are all in core MATLAB)

### Running a Script

```matlab
cd src
Page_Rank_NBA          % single-month (October) PageRank
% or
Tensor_PageRank_NBA    % full-season PageRank (aggregated)
% or
Tensor1_PageRank_NBA   % full-season, cumulative month-by-month, win-count weighted
% or
tensor2_PageRank_NBA   % full-season, cumulative month-by-month, margin-of-victory weighted
```

Each script expects to be run from a working directory where `data/` (or the relevant CSV folder) is reachable via the relative path `NBA_RegularSeason_2023_2024/month_N.csv` — adjust the path or use `addpath`/`cd` accordingly if you reorganize the folders.

### Toggling Solver Method

`Tensor_PageRank_NBA.m` exposes a `Decider` flag:

```matlab
Decider = 1;   % linear-system solve via lsqr
% or
Decider = 0;   % principal eigenvector of the Google matrix
```

`Tensor1_PageRank_NBA.m` also contains both code paths (controlled by its own `Decider` flag), defaulting to the eigenvector method.

### Output

Each script prints two ranked tables to the console — **Eastern Conference** and **Western Conference** — each showing the team order according to (a) actual win percentage and (b) the PageRank-derived score, side by side for comparison.

## Data Source

Game-by-game results (date, teams, final score, attendance, arena) for the NBA 2023–2024 regular season, split into 7 monthly CSV files (mid-October through mid-April). `NBA_october.csv` is the original single-month file kept alongside the split `month_*.csv` series.

## Author

**Niccolò Chiari**  
Master's degree in Mathematics (Applied Curriculum)  
University of Bologna

Course: *Computational Mathematics* (Matematica Computazionale)

## License

Educational project. Available for academic use.
