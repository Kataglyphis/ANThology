# Continuous integration

What each workflow runs and how to repeat it locally. When the family's lanes run, and how a release
works: the hub's
[branch-and-release-strategy.md](https://github.com/Kataglyphis/ANTfrastructure/blob/develop/docs/branch-and-release-strategy.md).

## Workflows

| Workflow | Job | What it runs | Locally |
| --- | --- | --- | --- |
| `lint-gates.yml`; `docs.yml` when called by `nightly.yml` or `release.yml` | `lint` | The hub's lint gates, with the flags in `quality-report.toml` | `bash third_party/ANTfrastructure/linux/scripts/run-lint-gates.sh "$(pwd)"` |
| `docs.yml` | `checks` | The Dart gate in the family image on the VM; the Chrome pass only when called by `nightly.yml` or `release.yml` | `bash scripts/run-dart-checks.sh`, then with `--test-platform chrome` |
| `docs.yml` | `docs` | The hub's `build-docs.yml`: builds and link-checks the site, and publishes it; only when called by `nightly.yml` or `release.yml` | `DOCS_BUILDER=markdown DOCS_API=dartdoc bash third_party/ANTfrastructure/linux/scripts/docs-site.sh build` |
| `nightly.yml` | `changed`, `docs`, `verdict` | At 01:37 UTC when `develop` moved: all of `docs.yml`, then `Nightly verdict` | `gh workflow run nightly.yml --ref develop -f force=true` |
| `codeql.yml` | `analyze` | The hub's CodeQL for `actions`, weekly and on a push to `main` | none |
| `release.yml` | `version`, `docs`, `release` | By hand on `develop`: a candidate, which is the version check and `docs.yml`. On a push to `main`: the tag `v<version>` and its notes ([how](https://github.com/Kataglyphis/ANTfrastructure/blob/develop/docs/release-build-once.md)); without a candidate of that commit, `docs.yml` first | `gh workflow run release.yml --ref develop -f candidate=true` |
| `submodule-pins.yml` | `pins` | The hub's pin suite | none |
| `code-quality-report.yml` | `report` | The hub's quality report | none |
| `renovate-entrypoint.yml` | `renovate-entrypoint` | The hub's check of the Renovate wrapper and config; no upgrade | `python3 third_party/ANTfrastructure/linux/scripts/verify_renovate_entrypoint.py .` |

A pull request or a push to `develop` runs the cheap tier: the lint gates, the VM Dart gate, the pins, the quality
report and the Renovate check. The Chrome pass and the site build run nightly and on a release, so the site follows
`develop` once a night.
