---
publish: true
published_date: 2026-12-12
slug: tree-planting-clocks
title: "Tree planting: free, clocked and spiral"
topic: mining
factorioVersion: ["2.1.24"]
platform: ["linux-x86_64"]
cpu: "Ryzen 9800X3D (boost off)"
authors: [abucnasty, Z1K, Atlan]
chart: { removeFirstTicks: 73320, maxTicks: 109680, window: 120, metrics: [wholeUpdate, entityUpdate, AgriculturalTower, controlBehaviorUpdate, transportLinesUpdate, electricHeatFluidCircuitUpdate], groups: [{ name: "Session A (unclocked vs clocked random vs spiral)", scenarios: [{ name: "Unclocked (random)", csv: results-A/unclocked-random_verbose_metrics.csv.zst }, { name: "Clocked random (12,060t)", csv: results-A/clocked-random-12060t_verbose_metrics.csv.zst }, { name: "Clocked spiral (6,060t)", csv: results-A/clocked-spiral-6060t_verbose_metrics.csv.zst }] }, { name: "Session B (shorter active windows)", scenarios: [{ name: "Clocked random (12,060t)", csv: results-B/clocked-random-12060t_verbose_metrics.csv.zst }, { name: "Clocked random (11,500t)", csv: results-B/clocked-random-11500t_verbose_metrics.csv.zst }, { name: "Clocked spiral (6,060t)", csv: results-B/clocked-spiral-6060t_verbose_metrics.csv.zst }, { name: "Clocked spiral (5,800t)", csv: results-B/clocked-spiral-5800t_verbose_metrics.csv.zst }] }] }
---
## Question
Do circuit clocks and spiral planting lower update time across 10,080 agricultural towers, and how much harvest do shorter active windows cost?
## Answer
Yes. Clocking random planting cut whole update by 1,351.37 µs per tick (69.71% of the unclocked save's 1,938.50 µs per tick) with a harvest loss of 0.041% of its harvests, and the clocked spiral design cut another 31.17% of the clocked random save's time (79.15% of the unclocked save's time overall). Shorter active windows saved 3.66% and 2.67% of the longer clocks' update time with harvest losses under 0.02% of their harvests. All times were measured on one Ryzen 9800X3D with CPU boost off on Factorio 2.1.24; treat them as relative comparisons rather than cross-machine absolutes.
## 1. Terms
| Term | Meaning |
|---|---|
| **Tower** | An agricultural tower; every save has 10,080 normal-quality towers in 80 columns of 126 (inserters, assemblers, beacons, poles and clocked seed chests are legendary). |
| **Clock** | A combinator counter cycling 0 through 36,359 (period 36,360 ticks) that enables staggered tower groups for a fixed active window. |
| **Planting order** | Random lets the game place seeds; spiral forces a spiral order via circuits. |
| **Whole update / Harvests** | Scored mean tick time in µs per tick (per-tower figures divide by 10,080 in ns per tick); harvests are plants mined in the timed window (4 wood per harvest). |
## 2. Method
Five saves (Table 1) shared the tower grid and seed loop, timed as built after removing offline players, setting inserter update order by ascending unit number, and fixing `unclocked-random`'s heating-tower inserter threshold so its iron chests reach it. Each save settled for one 36,360-tick period after the last edit (two periods, 72,720 ticks, for `unclocked-random`) and passed a five-period stability check and two identical three-period untimed production replays. Figure 1, Figure 2, Figure 3 and Figure 4 show the three grid layouts and the spiral clock.
Table 1. Saves and active ticks per 36,360-tick cycle (ten timed runs per save per listed session).

| Saves | Planting | Active ticks | Sessions |
|---|---|---:|---|
| `unclocked-random` | random | always active | A |
| `clocked-random-12060t` / `clocked-random-11500t` | random | 12,060 / 11,500 | A, B / B |
| `clocked-spiral-6060t` / `clocked-spiral-5800t` | spiral | 6,060 / 5,800 | A, B / B |

![Unclocked tower grid and belts](screenshots/unclocked-random-wide.png)
Figure 1. `unclocked-random`: tower grid, belts and trees.

![Random planting with clock row at the bottom edge](screenshots/clocked-random-12060t-wide.png)
Figure 2. `clocked-random-12060t`: staggered growth blocks and the bottom clock row.

![Spiral planting tower grid](screenshots/clocked-spiral-6060t-wide.png)
Figure 3. `clocked-spiral-6060t`: spiral growth rings.

![Spiral planting clock and seed assembler](screenshots/clocked-spiral-6060t-clock.png)
Figure 4. `clocked-spiral-6060t`: clock combinators and seed assembler.

Each run ran 109,680 ticks on Factorio 2.1.24 with mimalloc v3.6.1 and CPU boost off; the first 73,320 ticks (two periods plus 600 ticks) were trimmed to measure the third period (36,360 ticks). Each session ran `unclocked-random` five times first and five times last for drift, with session saves run ten times each in random order between.
## 3. Results
Drift held in both sessions: `unclocked-random` moved −11.77 µs per tick in Session A (limit 42.66) and −1.14 µs per tick in Session B (limit 8.84). Table 2 gives the pairwise verdicts (all five cheaper beyond their floors by mean and median) and Table 3 gives the means, per-tower costs and harvests. Figure 5, Figure 6, Figure 7 and Figure 8 plot whole update, UPS, Session A deltas and entity update (Ryzen 9800X3D, boost off, Factorio 2.1.24).
Table 2. Whole-update comparisons in µs per tick (ten runs per save, each pair within its session; side minus reference; change and 2% mark of reference mean; floor = max(3u, 0.5% of reference mean); harvest gap of reference harvests).

| Pair (session) | Mean diff | Median diff | Change | u / old u | Floor | 2% mark | Harvest gap | Verdict |
|---|---:|---:|---:|---:|---:|---|---:|---|
| P1. Clocked random vs unclocked (A) | −1,351.37 | −1,348.58 | −69.71% | 4.76 / 3.54 | 14.27 | above | −0.041% | cheaper |
| P2. Spiral vs clocked random (A) | −183.02 | −182.07 | −31.17% | 1.54 / 1.31 | 4.61 | above | +0.002% | cheaper |
| P3. Spiral vs unclocked (A) | −1,534.39 | −1,530.65 | −79.15% | 4.76 / 3.44 | 14.27 | above | −0.039% | cheaper |
| R1. 11,500t vs 12,060t random (B, reported) | −21.41 | −21.68 | −3.66% | 2.03 / 1.62 | 6.10 | above | −0.008% | cheaper |
| R2. 5,800t vs 6,060t spiral (B, reported) | −10.82 | −10.26 | −2.67% | 0.71 / 0.55 | 2.13 | above | −0.014% | cheaper |

| Save | Whole (µs per tick) A / B | Whole per tower (ns per tick) A / B | Tower per tower (ns per tick) A / B | UPS | Harvests |
|---|---:|---:|---:|---:|---:|
| Unclocked (random) | 1,938.50 / — | 192.3 / — | 175.9 / — | 516 | 473,960 |
| Clocked random (12,060t) | 587.13 / 584.53 | 58.2 / 58.0 | 43.1 / 42.9 | 1,711 | 473,766 |
| Clocked random (11,500t) | — / 563.12 | — / 55.9 | — / 40.8 | 1,776 | 473,729 |
| Clocked spiral (6,060t) | 404.11 / 404.46 | 40.1 / 40.1 | 25.7 / 25.7 | 2,472 | 473,777 |
| Clocked spiral (5,800t) | — / 393.64 | — / 39.1 | — / 24.7 | 2,540 | 473,713 |

Table 3. Mean whole update (µs per tick), per-tower costs (ns per tick, divided by 10,080), UPS (last listed session) and timed-window harvests across ten runs per save.

![Whole update in Sessions A and B](charts/1-whole-update.png)
Figure 5. Whole update in µs per tick, ten runs per save (whiskers show 95% confidence intervals of the run means).

![UPS in Sessions A and B](charts/2-ups.png)
Figure 6. Updates per second, ten runs per save (whiskers show 95% confidence intervals of the run means).

![Clocked designs compared with unclocked planting](charts/3-vs-unclocked.png)
Figure 7. P1 and P3: change from unclocked in µs per tick, ten runs per save, Session A.

![Entity update by entity type](charts/4-entity-update.png)
Figure 8. Entity update by entity type in µs per tick, ten runs per save.

## 4. Analysis
Agricultural towers dominate entity update in every save (Figure 8), dropping from 175.9 ns per tick per tower unclocked to 43.1 ns per tick clocked random and 25.7 ns per tick clocked spiral. Shortening the active windows saves another 2.7% to 3.7% of the longer clocks' update time at a cost under 0.02% of their harvests. Because the 40 clocks run at staggered phases, per-tick update time stays flat across the 36,360-tick period.
## 5. Limitations
- One machine (Ryzen 9800X3D, boost off) and one game version (2.1.24); the four clocked saves were made on 2.1.23 and `unclocked-random` on 2.1.24, then all five were settled and timed on 2.1.24.
- The timed window is the third period after load because the first period runs cheaper (~1% of later periods' time in clocked saves, ~6% of it in `unclocked-random`). The five-period stability check of `unclocked-random` passed narrowly (+0.49% of its mean at p = 0.015 against a 0.5% of the mean limit at p < 0.01).
- `clocked-spiral-6060t` against `clocked-random-12060t` changes both planting order and active window, comparing two designs rather than planting order alone. Harvests come from separate untimed replays; seed-chest drift below 40 stacks per period is below the production check threshold.
- During Session A, a brief background process ran on the host from about 10:12 to 10:13, overlapping the third `unclocked-random` reference run (mostly in its untimed trim and start of its timed window); it is not an outlier and excluding it gives −8.64 µs per tick drift against the same 42.66 µs per tick limit.
## 6. Reproduction
Requires `belt` and `belt-charts` (1.25.0+). Point `FACTORIO_LAUNCHER` at a Factorio binary (or use `launchers/factorio-mimalloc`) and move any existing `results-*` aside before a rerun. Published result CSVs are pruned to charted columns and the measured window (ticks 73,320 to 109,679); dropped columns and warm-up ticks are not needed for the charts or interactive plots:
```sh
./benchmark.sh A
./benchmark.sh B
./charts.sh
```
## References
None.
