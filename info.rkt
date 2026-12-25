#lang info

(define name "lemma")
(define collection 'multi)
;; Racket package versions may not end in ".0": "0.1.0" would be rejected as
;; equivalent to "0.1", so the major.minor.patch number lives in CHANGELOG.md
;; and this declaration carries the same value without trailing zeros.
(define version "0.1")
(define pkg-desc
  "Algorithms and data structures in idiomatic Racket, documented by rationale, invariants and complexity")
(define pkg-authors '(turlamai))
(define license 'MIT)

;; Tests ship inside this package (lemma-test/), so rackunit is a runtime
;; dep: `raco setup --check-pkg-deps` classifies lemma-test requires as
;; run-mode (same discipline as keel).
(define deps '(["base" #:version "9.0"] "rackunit-lib" "rackcheck-lib"))
(define build-deps '("racket-doc" "scribble-lib"))

;; The product website is not packaged library source.
(define source-omit-files '("site"))
