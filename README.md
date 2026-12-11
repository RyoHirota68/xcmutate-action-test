# Benchmark results: xcmutate and Muter

Raw reports of the runs described in [xcmutate's comparison with Muter](https://github.com/RyoHirota68/xcmutate/blob/main/docs/comparison.md#measured-against-muter).

`2026-12-11/` holds the artifacts of workflow run [48866970158](https://github.com/RyoHirota68/xcmutate-action-test/actions/runs/48866970158), one folder per job:

- `smoke`: `App/Cart.swift` of the iOS app at `6e04adb`
- `matched`: the `Bench` app at `abcad5c`, the same 49 mutants for both tools
- `pr`: the `Bench` app, base `abcad5c` and head `264968f`

Each folder has `environment.txt` (versions and machine), `summary.md` and `summary.json`, and under `runs/` one folder per run with the command (`command.txt`), the tool's log and JSON report, and its times (`run.json`, plus `progress.jsonl` for xcmutate and `xcodebuild-times.tsv` for Muter). Muter's logs are in `muter-logs/`, with colons in their names replaced by hyphens.

The workflow is `.github/workflows/benchmark.yml` on the `benchmark` branch, and the script is `scripts/benchmark-muter.sh` in xcmutate.
