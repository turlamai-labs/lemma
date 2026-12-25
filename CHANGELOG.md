# Changelog

All notable changes to Lemma are recorded here. The format is based on
[Keep a Changelog](https://keepachangelog.com/), and the project adheres to
[Semantic Versioning](https://semver.org/) once a public release is tagged.

## [Unreleased]

### Added

- `lemma/sorting`: `merge-sort`, a stable merge sort for lists that takes
  one strict comparator.
- `lemma/searching`: `lower-bound`, `upper-bound` and `binary-search` over
  sorted vectors, returning an index or `#f`.
- `lemma/dynamic-programming`: `levenshtein-distance` with a rolling row and
  `longest-common-subsequence`.
- The Scribble manual, with rationale, invariant, cost and executed examples
  for every public function, plus property tests for each invariant.
