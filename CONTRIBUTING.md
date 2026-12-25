# Contributing

Lemma is a curated library, not a collection. Every algorithm that enters
stays documented, tested and maintained, so a contribution is accepted when
it meets the bar below, not merely because it is correct.

## The bar for a new algorithm

1. **It is not already in Racket.** Check `racket/list`, `math/*`,
   `data/*` and the package catalog first. If a standard library function
   covers the need, the manual links to it instead of adding a module.
2. **The module explains itself.** Its manual section says why this
   approach was chosen over the alternatives, states the invariant that
   makes it correct, and gives the cost. The same invariant sits as a
   comment next to the loop that maintains it.
3. **It follows the conventions.** Immutable values, contracts on every
   public function, a strict `(less-than? a b)` comparator where an
   ordering is needed, and the `lemma/<family>` module path.
4. **It is tested two ways.** The documented examples are mirrored as
   rackunit cases, and a property test checks the invariant against an
   oracle or an algebraic law with `rackcheck`.
5. **It is written from scratch.** Algorithms are public knowledge, but
   code from other repositories, including TheAlgorithms/*, is not copied
   or translated line by line. Their licenses differ from ours.

## Before opening a pull request

```sh
raco pkg install --auto --no-docs --name lemma --link .
raco fmt lemma lemma-test scripts
raco test -p lemma
raco setup --doc-index --check-pkg-deps --pkgs lemma
```

CI also runs `raco fmt --check` and renders the manual to HTML. Tests live
in the private `lemma-test/` collection. Never put test modules in a
top-level `tests/` directory; that collection name is shared by every
installed package, and two packages claiming it cannot coexist.

Add a line under `Unreleased` in `CHANGELOG.md` for anything a user can
observe. Pull requests are squash-merged and must reference the issue they
close.

## Releasing

1. Bump the version in `info.rkt` and turn the `Unreleased` section of
   `CHANGELOG.md` into `## [x.y.z] - YYYY-MM-DD` in the same change.
2. Merge to `main`. The release workflow checks that the two versions
   agree, that the notes are non-empty, that `main` is green at that
   commit, and only then tags and publishes.
3. Re-run the catalog release gate described in
   [`docs/package-catalog-release.md`](docs/package-catalog-release.md)
   and confirm the package installs by name on a clean Racket.
