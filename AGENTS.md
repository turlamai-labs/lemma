# Lemma maintainer agent contract

## Positioning

Lemma is a library of algorithms and data structures in idiomatic Racket:
immutable values, contracts on every public function, one comparator
convention, and documentation that explains the reasoning. It depends on
nothing beyond `base`, `rackunit` and `rackcheck` (the latter two for the
tests that ship in the package).

It does not re-implement what Racket already ships. `racket/list`,
`math/*`, `data/heap` and `data/queue` are linked from the manual, not
wrapped. A module earns its place by offering something the standard
library lacks, with an invariant that is written down.

Portfolio decisions live in [PORTFOLIO](https://github.com/turlamai-labs/turlamai.github.io/blob/master/PORTFOLIO.md).

## Source map

- `lemma/`: the library, one module per algorithm family (`sorting`, `searching`, `dynamic-programming`)
- `lemma-doc/scribblings/lemma.scrbl`: the manual. Rationale, invariant, cost and executed examples for every public function
- `lemma-test/`: rackunit examples plus property tests (private `lemma-test` collection, not the shared `tests` one)
- `scripts/release-check.rkt`: reads `CHANGELOG.md` and `info.rkt` for the release workflow
- `docs/`: getting-started guides (English and Chinese) and the catalog release gate
- `site/`: lemma.jrtx.site, the bilingual product homepage

## Required validation

```sh
raco test -p lemma
raco setup --doc-index --check-pkg-deps --pkgs lemma
```

CI runs both on ubuntu and windows with Racket 9.0 and 9.3, and on the
organization's self-hosted arm64 macOS runner with 9.3 (hosted macOS minutes
are unavailable); it gates formatting with `racket scripts/fmt-check.rkt`
and renders the manual to a real HTML file. Run the narrowest relevant
tests locally and rely on CI before merging.

## Rules every algorithm follows

- The comparator is a strict order `(less-than? a b)`; the default is `<`.
  There is no `<=?` variant.
- A module's manual section states why the approach was chosen, the
  invariant that makes it correct, and its cost. Code comments in English
  restate the invariant next to the loop that maintains it.
- Every documented example is mirrored in `lemma-test/`, and property tests
  check the invariant against an oracle or an algebraic law.
- A change to a public function updates its contract, manual section,
  examples and tests in the same change.

## Family contracts

Lemma has no family dependencies and is not consumed by Rivet, Glaze or
Keel. It is published to the official Racket package catalog as `lemma`
(see `docs/package-catalog-release.md`). The catalog is the only
distribution channel; do not vendor it.

## Current decisions

- Build as a first-class product rather than a teaching repository, with
  TheAlgorithms/C as the reference to exceed, not to copy. Its GPL-3.0 code
  is never translated line by line. The catalog-overlap review that
  justifies this positioning is kept in the repository's design issue.

## Handoff standard

Leave the repository understandable without chat history: a completed
change ships code, tests, manual text and a CHANGELOG entry under
`Unreleased`. Never claim a property from unit tests alone; record the
Racket versions and platforms actually exercised. Treat repository state
as the agent-to-agent handoff.

## Documentation languages

Public entry points are English by default. Maintain a complete Chinese
README and getting-started path with reciprocal links; preserve commands,
API names and semantics. Technical references remain one normative source.
