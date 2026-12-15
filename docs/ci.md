# Continuous integration

What each workflow runs and how to repeat it locally. When the family's lanes run, and how a release
works: the hub's
[branch-and-release-strategy.md](https://github.com/Kataglyphis/ANTfrastructure/blob/develop/docs/branch-and-release-strategy.md).

## Workflows

| Workflow | Job | What it runs | Locally |
| --- | --- | --- | --- |
| `docs.yml` | `lint` | The hub's lint gates with the ratchets | `bash third_party/ANTfrastructure/linux/scripts/run-lint-gates.sh "$(pwd)" --ratchets --agents-drift` |
| `docs.yml` | `checks` | The Dart gate in the family image, on the VM and again in Chrome | `bash scripts/run-dart-checks.sh`, then with `--test-platform chrome` |
| `docs.yml` | `docs` | The hub's `build-docs.yml`: builds and link-checks the site, and publishes it on a push to `develop` or `main` | `DOCS_BUILDER=markdown DOCS_API=dartdoc bash third_party/ANTfrastructure/linux/scripts/docs-site.sh build` |
| `release.yml` | `version`, `docs`, `release` | On a push to `main`: the version check, `docs.yml`, then the tag `v<version>` and its notes | `gh workflow run release.yml --ref develop -f dry-run=true` |
| `submodule-pins.yml` | `pins` | The hub's pin suite | none |
| `code-quality-report.yml` | `report` | The hub's quality report | none |
| `renovate-entrypoint.yml` | `renovate-entrypoint`, `renovate-bootstrap` | The hub's check of the Renovate wrapper and config, then the wrapper's offline fixture; no upgrade | `bash scripts/tests/test-renovate-wrapper.sh` |

`docs.yml` runs on pull requests too: its gates are this repository's only verdict before a merge.
