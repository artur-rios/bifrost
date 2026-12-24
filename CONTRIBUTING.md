# Contributing

This repository lives at <https://git.techcraftsmen.net/artur-rios/bifrost>; the GitHub repository is a read-only
mirror of it, so clone from there and open pull requests there:

```bash
git clone https://git.techcraftsmen.net/artur-rios/bifrost.git
```

## Prerequisites

- Node.js 24 or later
- Git

## Build and test

```bash
npm ci --prefix tools
npm test --prefix tools
ci/tools.sh
ci/analyze-and-test.sh
```

Every test is named with the Given / When / Then pattern (`given x, when y, then z`). `ci/tools.sh` and
`ci/analyze-and-test.sh` are the scripts CI runs; run them on your machine before pushing.

## Branching and pull requests

`develop` is the integration branch and the base for all new work; `main` only holds released code.

Branch off `develop` — `feature/<name>` for features, `fix/<name>` for fixes (lowercase letters, digits, `.`, `_` and `-` in the
name) — and open a pull request back into `develop`. Renovate's `renovate/*` dependency-update branches are accepted into
`develop` too, and `main` only receives `release/<version>` pull requests.

Commit messages follow [Conventional Commits](https://www.conventionalcommits.org/) with a lowercase subject, e.g.
`feat: add the colour contrast report`.

Record every change a consumer would notice under `## [Unreleased]` in [CHANGELOG.md](./CHANGELOG.md), in the
same pull request that makes it.

## Versioning

Bifrost follows [Semantic Versioning 2.0.0](https://semver.org/spec/v2.0.0.html). Its public surface is the token
file, the generated outputs and the Flutter package:

- **Major** — a token or component removed or renamed, or a value changed in a way consumers can observe as a break.
- **Minor** — a backwards-compatible addition: a new token, component or app.
- **Patch** — a backwards-compatible fix, or a dependency update that changes nothing for consumers.

## Releasing

1. A release branch is a snapshot of `develop` and carries no commits of its own, so prepare the release on `develop` first, in a
   `feature/` or `fix/` branch merged like any other: rename `## [Unreleased]` in [CHANGELOG.md](./CHANGELOG.md) to
   `## [<version>] - <yyyy-mm-dd>` above a fresh, empty `## [Unreleased]`, and update the compare links at the bottom.
2. Cut `release/<version>` from the updated `develop`, push it and open a pull request into `main`. Only `release/*`
   branches can be merged into `main`.
3. Once its checks have passed, the owner merges it with a merge commit. Then tag the merge commit on `main` with the bare
   version, annotated:

   ```bash
   git switch main && git pull
   git tag -a <version> -m <version> && git push origin <version>
   ```

Only the repository owner can push version tags.
