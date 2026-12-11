```
date: 2026-12-11T20:29:30Z
muter: 17 (commit 9e46bd62c69ab0c89651dc59d3bca4687ad88a77)
xcmutate: 0.18.0
workload: https://github.com/RyoHirota68/xcmutate-action-test.git smoke=6e04adb734c744ed273ebc987d3ba9e508462453 base=abcad5c796f3b351a7204d8e36c40f6fac963316 head=264968fefec54cf137dda337dc478d2a68bd9b09
xcode: Xcode 26.6 Build version 17F113 
macos: 26.7.3 (25G342), arm64
cpu: Apple M1 (Virtual), 3 logical cores, 3 performance cores
memory: 7 GB
runner: GitHub-hosted macOS ARM64, image macos26 20261207.0551.1
simulator: benchmark, iPhone-17, iOS-26-5, Booted
setup, not in the run times: muter build: 690.3 s
setup, not in the run times: xcmutate download: 1.1 s
```

## smoke

| Configuration | Wall time per run (s), in run order | Median (s) | Phases, median (s) | Mutants | Verdicts (first run) | Exit |
|---|---|---:|---|---:|---|---|
| muter | 228, 203, 254 | 228 | coverage run 47, build 16, baseline 26, mutants 116, other 11 | 4 | Killed 3, Survived 1; the same in every run | 0, 0, 0 |
| xcmutate | 143, 155, 202 | 155 | build 18, baseline 22, mutants 112, final baseline 10, other 3 | 7 | Killed 4, Survived 3; the same in every run | 0, 0, 0 |
| xcmutate-shared | 93, 76, 95 | 93 | build 14, baseline 34, mutants 29, final baseline 9, other 3 | 7 | Killed 4, Survived 3; the same in every run | 0, 0, 0 |

**Muter and xcmutate:** 0 mutants made by both, 4 by Muter only, 7 by xcmutate only. Verdicts of the shared mutants: 0 the same, 0 different.


**Muter and xcmutate-shared:** 0 mutants made by both, 4 by Muter only, 7 by xcmutate-shared only. Verdicts of the shared mutants: 0 the same, 0 different.

