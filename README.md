# Lemma

[简体中文](README.zh-CN.md)

Algorithms and data structures in idiomatic Racket, documented by rationale, invariant and cost.

```sh
raco pkg install --auto https://github.com/turlamai-labs/lemma.git
```

```racket
(require lemma)
(merge-sort '(5 1 4 1 5 9 2 6))            ; '(1 1 2 4 5 5 6 9)
(levenshtein-distance (string->list "kitten")
                      (string->list "sitting")) ; 3
```

Status: preview. The package installs and the manual builds on every
commit, but no release has been tagged yet and the API may still change.

## What Lemma is for

Use it when you need a classic algorithm as a dependable building block
and want to know exactly what it promises. Every public function has:

- **A contract** on its arguments and result.
- **A written invariant**, the property that makes the code correct,
  stated in the manual and as a comment next to the loop that maintains it.
- **A cost** in time and space.
- **Executed examples** in the manual, mirrored as tests, plus a property
  test that checks the invariant against an oracle or an algebraic law.

One convention runs through the library: wherever an ordering is needed,
the function takes a strict `(less-than? a b)` comparator that defaults to
`<`. The same comparator works with `merge-sort`, `lower-bound`,
`upper-bound` and `binary-search`.

## What is in it

| Module | Provides |
| --- | --- |
| `lemma/sorting` | `merge-sort`: stable merge sort for lists |
| `lemma/searching` | `lower-bound`, `upper-bound`, `binary-search` over sorted vectors |
| `lemma/dynamic-programming` | `levenshtein-distance`, `longest-common-subsequence` |

The library is deliberately small. Racket already ships well-tested
implementations of many classics; Lemma links to them in the manual
instead of wrapping them. A module is added only when the standard library
has no equivalent with a documented invariant.

## Documentation

- **API manual**: <https://lemma.jrtx.site/doc/lemma/> (built from Scribble
  on every release of the site)
- **Getting started**: [docs/getting-started.md](docs/getting-started.md)
- **Chinese guide**: [docs/getting-started.zh-CN.md](docs/getting-started.zh-CN.md)

## How it compares with TheAlgorithms/C

[TheAlgorithms/C](https://github.com/TheAlgorithms/C) is the reference
this library set out to exceed, and it is worth reading alongside Lemma:
its C implementations show what an algorithm looks like at the level of
memory and pointers, while the same algorithm here shows what it looks
like as immutable data, contracts and tail-position loops.

The two repositories share no code. The C repository is GPL-3.0 and Lemma
is MIT, so nothing in Lemma is copied or translated from it.

## Development

```sh
raco pkg install --auto --no-docs --name lemma --link .
raco fmt -i <file>           # format
racket scripts/fmt-check.rkt # formatting gate
raco test -p lemma
raco setup --doc-index --check-pkg-deps --pkgs lemma
```

See [CONTRIBUTING.md](CONTRIBUTING.md) for the bar a new algorithm must
meet. CI runs the same checks on Linux, macOS and Windows with Racket 9.0
and 9.3.

## License

[MIT](LICENSE)
