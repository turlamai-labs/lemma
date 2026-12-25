# Getting started

[简体中文](getting-started.zh-CN.md)

## Install

```sh
raco pkg install --auto https://github.com/turlamai-labs/lemma.git
```

The package depends only on `base` and the two test libraries that ship
inside it. No C extension is compiled.

## First use

Require the whole library, or just the module you need:

```racket
(require lemma)                 ; everything
(require lemma/searching)       ; one family
```

Sorting a list of records by one key, keeping the order of equal keys:

```racket
(require lemma)

(define people
  (list (list 2 "Bo")
        (list 1 "Ada")
        (list 2 "Cy")))

(merge-sort people (lambda (p q) (< (car p) (car q))))
;; '((1 "Ada") (2 "Bo") (2 "Cy"))
```

`merge-sort` is stable, so "Bo" stays before "Cy". Passing a comparator
that is not a strict order (one built from `<=`, for example) is outside
the contract and gives an unspecified result.

Searching a sorted vector without ever getting `#f` from a lookup:

```racket
(require lemma/searching)

(define scores #(60 75 75 75 90))

(lower-bound scores 75)  ; 1, the first occurrence
(upper-bound scores 75)  ; 4, one past the last occurrence
(lower-bound scores 80)  ; 4, where 80 would be inserted
(binary-search scores 60)  ; 0
(binary-search scores 70)  ; #f
```

Comparing two sequences:

```racket
(require lemma/dynamic-programming)

(levenshtein-distance (string->list "flaw") (string->list "lawn"))  ; 2
(longest-common-subsequence '(a b c d) '(b d c))  ; '(b c)
```

`longest-common-subsequence` returns one longest subsequence. When several
are equally long, it returns the one that uses the earliest possible
elements of its first argument, so the result is deterministic.

## Where to go next

- The [API manual](https://lemma.jrtx.site/doc/lemma/) explains why each
  algorithm was chosen, the invariant that makes it correct, and its cost.
- The last manual section lists what Racket already provides, so you can
  prefer the standard library when it fits.
