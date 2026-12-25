# xcmutate-action-test

A repository for checking the GitHub Action of [xcmutate](https://github.com/RyoHirota68/xcmutate) on GitHub-hosted runners. It holds a small Swift package (`Shop`) and a small iOS app with unit tests (`App`), and workflows that run the action on them.

## Start here

The example pull requests are kept open so that their checks, warnings and comments stay visible. Three of them show the main parts of a report:

- [A boundary gap](https://github.com/RyoHirota68/xcmutate-action-test/pull/3): the test checks totals of 120 and 10 but not the free-shipping threshold of 50, so `>` changed to `>=` passes every test. See the warning on the line in "Files changed" and the comment on the pull request.
- [A pseudo-tested function](https://github.com/RyoHirota68/xcmutate-action-test/pull/5): a test calls the function and checks nothing. See "Per declaration" in the job summary (open the check, then "Summary").
- [An iOS app on a simulator](https://github.com/RyoHirota68/xcmutate-action-test/pull/9): the action boots a simulator and runs the app's unit tests. See the job log for the simulator, and the warning on `App/App/Cart.swift`.

[The list of examples](https://github.com/RyoHirota68/xcmutate/blob/main/docs/examples.md) covers all nine: an untested function, a passing and a failing gate, an accepted equivalent mutant, Linux, and a run split across jobs.
