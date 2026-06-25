# NBA PageRank — Ranking Teams via Google's PageRank Algorithm

A MATLAB project applying **PageRank** to rank NBA teams from the 2023–2024 regular season, using only game results (no box-score statistics beyond final scores), with a temporal/month-by-month extension of the model.

## Project Overview

The core idea is to treat the NBA regular season as a **directed graph**: every game result contributes a link from the **losing team** to the **winning team** (a "vote of confidence" for the winner, analogous to a hyperlink/citation pointing to an authoritative page). Running PageRank on this graph produces a ranking of teams based on the structure of *who-beat-whom*, not merely the raw win count — beating a strong team counts for more than beating a weak one.

The project's main contribution is **`Tensor1_PageRank_NBA.m`** and **`tensor2_PageRank_NBA.m`**: both build the win/loss graph **cumulatively, month by month**, and recompute a **Google-matrix** PageRank distribution after every month, comparing two different edge-weighting schemes:

| Script | Edge weight | Idea |
|---|---|---|
| `Tensor1_PageRank_NBA.m` | Win count (+1 per game) | A win is a win, regardless of score margin |
| `tensor2_PageRank_NBA.m` | Point differential (margin of victory) | A blowout win counts more than a narrow win |

Both scripts also compute each team's **real win percentage** from the data and compare it against the PageRank-based ranking — split into **Eastern** and **Western** Conference tables, since the NBA regular season is not a round-robin (inter-conference imbalance makes raw win% an imperfect ranking signal on its own).

`Page_Rank_NBA.m` and `Tensor_PageRank_NBA.m` are earlier, preliminary versions kept in `src/` for completeness — see `src/README.md` for details on how they differ from (and were superseded by) the two main scripts above.

## The PageRank Model

### Graph Construction

For each game, let `PTS` be the visiting team's score and `PTS_1` the home team's score. The **loser** is recorded as the source of a directed edge to the **winner**:

```matlab
if PTS > PTS_1   % visitor wins
    A(home_idx, visitor_idx) += weight;   % home (loser) -> visitor (winner)
else              % home wins
    A(visitor_idx, home_idx) += weight;   % visitor (loser) -> home (winner)
end
```

So `A(i, j)` accumulates a weighted count of how often team `i` lost to team `j`. In `Tensor1_PageRank_NBA.m`, `weight = 1` (a plain win count); in `tensor2_PageRank_NBA.m`, `weight = |PTS - PTS_1|` (the point differential of that specific game).

### Cumulative, Month-by-Month Google Matrix

Rather than building the graph once from the full season, both main scripts process the season **month by month**, accumulating game results into `A` progressively. After each month:

1. Row-normalize `A` into a stochastic matrix (teams with no recorded losses-against get a uniform row `1/n`, to avoid dangling-node issues)
2. Build the **Google matrix**: `P = α·A_stochastic + (1-α)·E`, where `E` is the uniform `n×n` teleportation matrix and `α = 0.85` (standard PageRank damping factor)
3. Compute the **principal eigenvector of P** (eigenvalue 1) via `eig`, take its real part, and normalize it to sum to 1

This produces a sequence of ranking distributions (`teams_pi_distr`, one column appended per month), tracking how each team's standing evolves as the season unfolds, before finally reporting the **cumulative end-of-season distribution** in the printed output tables.

### Win-Count vs. Margin-of-Victory Weighting

This is the key comparison the project investigates:

- **`Tensor1_PageRank_NBA.m`** — a win is a win; a 1-point win and a 30-point blowout contribute the same edge weight
- **`tensor2_PageRank_NBA.m`** — edges are weighted by point differential, so dominant wins are rewarded with a stronger "vote" than narrow ones

Comparing the two scripts' output rankings shows how sensitive the PageRank-based ranking is to incorporating *margin of victory* rather than just binary win/loss outcomes.

## Project Structure

```
.
├── README.md                              # This file
├── src/
│   ├── README.md
│   ├── Tensor1_PageRank_NBA.m              # MAIN: full-season, cumulative month-by-month, win-count weighted
│   ├── tensor2_PageRank_NBA.m              # MAIN: full-season, cumulative month-by-month, margin-of-victory weighted
│   ├── Page_Rank_NBA.m                     # Preliminary: single-month-only prototype
│   └── Tensor_PageRank_NBA.m               # Preliminary: full-season but non-temporal (aggregated) prototype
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

- MATLAB R2019a or later (no toolboxes beyond core MATLAB are required — `readtable`, `eig`, `lsqr` are all built in)

### Running the Main Scripts

```matlab
cd src
Tensor1_PageRank_NBA   % full-season, cumulative month-by-month, win-count weighted
% or
tensor2_PageRank_NBA   % full-season, cumulative month-by-month, margin-of-victory weighted
```

Each script expects `data/NBA_RegularSeason_2023_2024/month_N.csv` to be reachable via a relative path — adjust the path or `cd`/`addpath` accordingly if you reorganize the folders.

### Output

Each script prints two ranked tables to the console — **Eastern Conference** and **Western Conference** — each showing the team order according to (a) actual win percentage and (b) the PageRank-derived score, side by side for comparison.

## Data Source

Game-by-game results (date, teams, final score, attendance, arena) for the NBA 2023–2024 regular season, split into 7 monthly CSV files (mid-October through mid-April).

## Author

**Niccolò Chiari**  
Master's degree in Mathematics (Applied Curriculum)  
University of Bologna

Course: *Computational Mathematics* (Matematica Computazionale)

## License

Educational project. Available for academic use.

---

For a breakdown of every script (including the preliminary versions), see `src/README.md`.
