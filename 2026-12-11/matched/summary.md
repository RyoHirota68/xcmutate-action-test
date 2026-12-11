```
date: 2026-12-11T20:35:35Z
muter: 17 (commit 9e46bd62c69ab0c89651dc59d3bca4687ad88a77)
xcmutate: 0.18.0
workload: https://github.com/RyoHirota68/xcmutate-action-test.git smoke=6e04adb734c744ed273ebc987d3ba9e508462453 base=abcad5c796f3b351a7204d8e36c40f6fac963316 head=264968fefec54cf137dda337dc478d2a68bd9b09
xcode: Xcode 26.6 Build version 17F113 
macos: 26.7.3 (25G342), arm64
cpu: Apple M1 (Virtual), 3 logical cores, 3 performance cores
memory: 7 GB
runner: GitHub-hosted macOS ARM64, image macos26 20261207.0551.1
simulator: benchmark, iPhone-17, iOS-26-5, Booted
setup, not in the run times: muter build: 943.3 s
setup, not in the run times: xcmutate download: 1.1 s
```

## matched

| Configuration | Wall time per run (s), in run order | Median (s) | Phases, median (s) | Mutants | Verdicts (first run) | Exit |
|---|---|---:|---|---:|---|---|
| muter | 1899, 1856, 1735 | 1856 | coverage run 35, build 31, baseline 27, mutants 1749, other 10 | 49 | Killed 46, Survived 3; runs stopped at Muter's time limit: 0, 0, 6; the same in every run | 0, 0, 0 |
| xcmutate | 835, 970, 458 | 835 | build 19, baseline 10, mutants 789, final baseline 0, other 3 | 49 | Killed 46, Survived 3; the same in every run | 0, 0, 0 |
| xcmutate-shared | 83, 81, 35 | 81 | build 24, baseline 30, mutants 19, final baseline 0, other 3 | 49 | Killed 46, Survived 3; the same in every run | 0, 0, 0 |

**Muter and xcmutate:** 49 mutants made by both, 0 by Muter only, 0 by xcmutate only. Verdicts of the shared mutants: 49 the same, 0 different.


**Muter and xcmutate-shared:** 49 mutants made by both, 0 by Muter only, 0 by xcmutate-shared only. Verdicts of the shared mutants: 49 the same, 0 different.

