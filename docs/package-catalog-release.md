# Official Racket package catalog release gate

Lemma is distributed only through the [official Racket package catalog](https://pkgs.racket-lang.org/package/lemma).
A green CI run on a Git checkout is not evidence that the published
package works, because the catalog builds from its own archive of the
repository. This gate closes that gap.

## Submitting the package

The catalog record must be created once by the package owner, since the
catalog authenticates through the GitHub account that owns the repository:

1. Sign in to <https://pkgs.racket-lang.org> with the `turlamai` account.
2. Submit the package name `lemma` with the source
   `https://github.com/turlamai-labs/lemma.git` (the `main` branch is the
   default).
3. Confirm the package page builds and links the test transcript.

Until the record exists, this document describes a gate that is not yet
armed. Add the `catalog-release-gate.yml` workflow after submission; it
installs `lemma` by name on a clean Racket and must not fail on `main`.

## What the gate checks

1. `raco pkg catalog-show lemma` reports the source URL above.
2. On a clean Racket 9.3 runner, `raco pkg install --auto lemma`
   succeeds and `raco test -p lemma` passes.
3. The documented entry module imports: every public module listed in the
   manual loads from the installed package.

Catalog propagation can lag a push to `main` by some minutes. If the
checksum shown by `raco pkg catalog-show` differs from the candidate
commit, wait and rerun; do not treat a stale build as either pass or fail.

## Failure semantics

- Catalog down or the source record points elsewhere: no-go.
- Catalog correct but a clean install or test fails: no-go. Fix on `main`
  and let the catalog rebuild before publishing anything.

## Package archive caveats

`raco pkg create` omits dot-directories, so a package installed from the
catalog does not contain `.github/`. Tests must not require files that the
archive leaves out.
