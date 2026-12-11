```
date: 2026-12-11T20:33:59Z
muter: 17 (commit 9e46bd62c69ab0c89651dc59d3bca4687ad88a77)
xcmutate: 0.18.0
workload: https://github.com/RyoHirota68/xcmutate-action-test.git smoke=6e04adb734c744ed273ebc987d3ba9e508462453 base=abcad5c796f3b351a7204d8e36c40f6fac963316 head=264968fefec54cf137dda337dc478d2a68bd9b09
xcode: Xcode 26.6 Build version 17F113 
macos: 26.7.2 (25G332), arm64
cpu: Apple M1 (Virtual), 3 logical cores, 3 performance cores
memory: 7 GB
runner: GitHub-hosted macOS ARM64, image macos26 20261130.0538.1
simulator: benchmark, iPhone-17, iOS-26-5, Booted
setup, not in the run times: muter build: 904.7 s
setup, not in the run times: xcmutate download: 1.2 s
```

## pr

| Configuration | Wall time per run (s), in run order | Median (s) | Phases, median (s) | Mutants | Verdicts (first run) | Exit |
|---|---|---:|---|---:|---|---|
| muter | 1076, 1077, 824 | 1076 | coverage run 60, build 22, baseline 22, mutants 932, other 13 | 25 | Killed 24, Survived 1; the same in every run | 0, 0, 0 |
| xcmutate | 255, 238, 145 | 238 | build 21, baseline 16, mutants 181, final baseline 9, other 5 | 12 | Killed 8, Survived 4; the same in every run | 0, 0, 0 |
| xcmutate-pr | 98, 81, 42 | 81 | build 28, baseline 33, mutants 14, final baseline 0, other 5 | 12 | Killed 8, Survived 4; the same in every run | 0, 0, 0 |

**Muter and xcmutate:** 4 mutants made by both, 21 by Muter only, 8 by xcmutate only. Verdicts of the shared mutants: 4 the same, 0 different.

Undetected mutants (Survived, NotReached, not run) on changed lines and elsewhere in the changed files:

| Tool | On changed lines | Outside the diff | Mutants on changed lines | Outside the diff |
|---|---:|---:|---:|---:|
| muter | 0 | 1 | 6 | 19 |
| xcmutate | 4 | 0 | 12 | 0 |

| Undetected mutant | Tool | Verdict | Changed line |
|---|---|---|---|
| Shipping.swift:35:31 ChangeLogicalConnector `&&` → `||` | muter | Survived (Muter: `passed`) | no |
| OrderRules.swift:34:25 boundary `>=` → `>` | xcmutate | Survived | yes |
| OrderRules.swift:34:34 operand-removal `order.isBusinessCustomer` → `false` | xcmutate | Survived | yes |
| Shipping.swift:16:73 operand-removal `quantity <= 20` → `true` | xcmutate | Survived | yes |
| Shipping.swift:16:82 boundary `<=` → `<` | xcmutate | Survived | yes |

**Muter and xcmutate-pr:** 4 mutants made by both, 21 by Muter only, 8 by xcmutate-pr only. Verdicts of the shared mutants: 4 the same, 0 different.

Undetected mutants (Survived, NotReached, not run) on changed lines and elsewhere in the changed files:

| Tool | On changed lines | Outside the diff | Mutants on changed lines | Outside the diff |
|---|---:|---:|---:|---:|
| muter | 0 | 1 | 6 | 19 |
| xcmutate-pr | 4 | 0 | 12 | 0 |

| Undetected mutant | Tool | Verdict | Changed line |
|---|---|---|---|
| Shipping.swift:35:31 ChangeLogicalConnector `&&` → `||` | muter | Survived (Muter: `passed`) | no |
| OrderRules.swift:34:25 boundary `>=` → `>` | xcmutate-pr | Survived | yes |
| OrderRules.swift:34:34 operand-removal `order.isBusinessCustomer` → `false` | xcmutate-pr | Survived | yes |
| Shipping.swift:16:73 operand-removal `quantity <= 20` → `true` | xcmutate-pr | Survived | yes |
| Shipping.swift:16:82 boundary `<=` → `<` | xcmutate-pr | Survived | yes |
