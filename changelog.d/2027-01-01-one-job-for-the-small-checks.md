# Changed (2027-01-01, one job for the small checks)

- The submodule pins and the Renovate entry point run in the lint job. Each had a runner of its own for a
  check of seconds.
- Each change writes its changelog entry as a file in `changelog.d/`, so pull requests no longer conflict in this file.
