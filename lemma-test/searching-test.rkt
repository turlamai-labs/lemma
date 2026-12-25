#lang racket/base

;; Tests for lemma/searching. The oracle is a linear scan over the same
;; vector: binary search must agree with it on every input, and the
;; property tests check exactly that.

(require racket/vector
         rackunit
         rackcheck
         rackcheck/rackunit
         "../lemma/searching.rkt")

;; Fixed seed so a failure reproduces; 200 cases exercise the shrinker.
(define cfg (make-config #:seed 20261225 #:tests 200))

(define (sorted-vector-of lst)
  (list->vector (sort lst <)))

;; Linear oracles: the first index where the ordering condition flips,
;; or the vector length when it never does.
(define (linear-lower vec x less-than?)
  (or (for/first ([v (in-vector vec)]
                  [i (in-naturals)]
                  #:unless (less-than? v x))
        i)
      (vector-length vec)))

(define (linear-upper vec x less-than?)
  (or (for/first ([v (in-vector vec)]
                  [i (in-naturals)]
                  #:when (less-than? x v))
        i)
      (vector-length vec)))

(test-case "documented examples"
  (check-equal? (binary-search #(2 4 4 6) 4) 1)
  (check-false (binary-search #(2 4 4 6) 5)))

(test-case "bounds of an empty vector"
  (check-equal? (lower-bound #() 1) 0)
  (check-equal? (upper-bound #() 1) 0)
  (check-false (binary-search #() 1)))

(test-case "the half-open bound range is every occurrence"
  (define vec #(1 2 2 2 5))
  (check-equal? (lower-bound vec 2) 1)
  (check-equal? (upper-bound vec 2) 4)
  (check-equal? (lower-bound vec 3) 4)
  (check-equal? (upper-bound vec 1) 1)
  (check-equal? (lower-bound vec 0) 0)
  (check-equal? (upper-bound vec 9) 5))

(test-case "a custom comparator is honoured by all three functions"
  (define vec #(9 7 5 3))
  (check-equal? (lower-bound vec 6 >) 2)
  (check-equal? (upper-bound vec 7 >) 2)
  (check-equal? (binary-search vec 5 >) 2)
  (check-false (binary-search vec 6 >)))

(test-case "membership agrees with a linear scan"
  (check-property
   cfg
   (property ([vec (gen:list (gen:integer-in 0 8) #:max-length 12)] [x (gen:integer-in -1 9)])
             (define sorted (sorted-vector-of vec))
             (define lo (linear-lower sorted x <))
             (define hi (linear-upper sorted x <))
             (and (= (lower-bound sorted x) lo)
                  (= (upper-bound sorted x) hi)
                  (equal? (binary-search sorted x) (and (< lo hi) lo))))))

(test-case "the lower bound is a valid insertion point"
  (check-property cfg
                  (property ([vec (gen:list gen:natural)])
                            (define sorted (sorted-vector-of vec))
                            (define x (vector-length sorted))
                            (define at (lower-bound sorted x))
                            (define with-x
                              (vector->list (vector-append (vector-take sorted at)
                                                           (vector x)
                                                           (vector-drop sorted at))))
                            (equal? with-x (sort with-x <)))))
