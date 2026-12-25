#lang racket/base

;; Tests for lemma/sorting. Each example in the Scribble manual is
;; mirrored here so the documentation cannot drift from the code.

(require racket/list
         rackunit
         rackcheck
         rackcheck/rackunit
         "../lemma/sorting.rkt")

;; Fixed seed so a failure reproduces; 200 cases exercise the shrinker.
(define cfg (make-config #:seed 20261225 #:tests 200))

(define (sorted-by? lst less-than?)
  (or (null? lst)
      (for/and ([a (in-list lst)]
                [b (in-list (if (pair? lst)
                                (cdr lst)
                                '()))])
        (not (less-than? b a)))))

(define (same-multiset? a b)
  (equal? (sort a <) (sort b <)))

(test-case "documented examples"
  (check-equal? (merge-sort '(3 1 2)) '(1 2 3))
  (check-equal? (merge-sort '("pear" "fig" "apple") string<?) '("apple" "fig" "pear")))

(test-case "edge cases"
  (check-equal? (merge-sort '()) '())
  (check-equal? (merge-sort '(7)) '(7))
  (check-equal? (merge-sort '(2 1 2 1)) '(1 1 2 2))
  (check-equal? (merge-sort '(5 4 3 2 1) >) '(5 4 3 2 1)))

(test-case "the input is never mutated"
  (define input (list 3 1 2))
  (merge-sort input)
  (check-equal? input '(3 1 2)))

(test-case "stability: equal keys keep their input order"
  (define input (list (cons 2 'a) (cons 1 'x) (cons 2 'b) (cons 1 'y) (cons 2 'c)))
  (define sorted (merge-sort input (lambda (p q) (< (car p) (car q)))))
  (check-equal? (map cdr sorted) '(x y a b c)))

(test-case "matches the built-in sort on random integer lists"
  (check-property cfg
                  (property ([lst (gen:list (gen:integer-in -1000 1000))])
                            (equal? (merge-sort lst) (sort lst <)))))

(test-case "output is ordered and a permutation of the input"
  (define (lte a b)
    (< (remainder a 7) (remainder b 7)))
  (check-property cfg
                  (property ([lst (gen:list gen:natural)])
                            (define sorted (merge-sort lst lte))
                            (and (sorted-by? sorted lte) (same-multiset? sorted lst)))))

(test-case "stability on random keys"
  ;; Tag every element with its input position, sort by key alone and
  ;; require positions to be non-decreasing among equal keys.
  (check-property cfg
                  (property ([keys (gen:list gen:natural)])
                            (define tagged
                              (for/list ([k (in-list keys)]
                                         [position (in-naturals)])
                                (cons k position)))
                            (define sorted (merge-sort tagged (lambda (p q) (< (car p) (car q)))))
                            (for/and ([p (in-list sorted)]
                                      [q (in-list (if (pair? sorted)
                                                      (cdr sorted)
                                                      '()))])
                              (or (< (car p) (car q)) (<= (cdr p) (cdr q)))))))
