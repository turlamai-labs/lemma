#lang racket/base

;; Tests for lemma/dynamic-programming. Distance has a rich algebra that
;; can be checked without a second implementation: non-negativity,
;; identity, symmetry, the triangle inequality and known bounds.

(require rackunit
         rackcheck
         rackcheck/rackunit
         "../lemma/dynamic-programming.rkt")

;; Fixed seed so a failure reproduces; 200 cases exercise the shrinker.
(define cfg (make-config #:seed 20261225 #:tests 200))

(define ((subsequence? xs) ys)
  (cond
    [(null? xs) #t]
    [(null? ys) #f]
    [else
     (if (equal? (car xs) (car ys))
         ((subsequence? (cdr xs)) (cdr ys))
         ((subsequence? xs) (cdr ys)))]))

(test-case "documented examples"
  (check-equal? (levenshtein-distance (string->list "kitten") (string->list "sitting")) 3)
  (check-equal? (levenshtein-distance '() '(1 2 3)) 3)
  (check-equal? (longest-common-subsequence '(a b c b d) '(b d c b)) '(b c b))
  (check-equal? (longest-common-subsequence '() '(1)) '()))

(test-case "distance identities"
  (check-equal? (levenshtein-distance '(1 2 3) '(1 2 3)) 0)
  (check-equal? (levenshtein-distance '(1) '()) 1)
  (check-equal? (levenshtein-distance '(1 2 3) '(9 2 8)) 2))

(test-case "distance is symmetric and bounded by the longer input"
  (check-property cfg
                  (property ([a (gen:list gen:natural)] [b (gen:list gen:natural)])
                            (define d (levenshtein-distance a b))
                            (and (= d (levenshtein-distance b a))
                                 (<= d (max (length a) (length b)))))))

(test-case "distance satisfies the triangle inequality"
  (check-property cfg
                  (property ([a (gen:list (gen:integer-in 0 3))] [b (gen:list (gen:integer-in 0 3))]
                                                                 [c (gen:list (gen:integer-in 0 3))])
                            (<= (levenshtein-distance a c)
                                (+ (levenshtein-distance a b) (levenshtein-distance b c))))))

(test-case "distance is at least the difference of lengths"
  (check-property cfg
                  (property ([a (gen:list gen:natural)] [b (gen:list gen:natural)])
                            (>= (levenshtein-distance a b) (abs (- (length a) (length b)))))))

(test-case "a common subsequence is ordered in both inputs"
  (check-property cfg
                  (property ([a (gen:list (gen:integer-in 0 4))] [b (gen:list (gen:integer-in 0 4))])
                            (define lcs (longest-common-subsequence a b))
                            (and ((subsequence? lcs) a)
                                 ((subsequence? lcs) b)
                                 (<= (length lcs) (min (length a) (length b)))))))

(test-case "an equal element is always part of the result"
  (check-property cfg
                  (property ([a (gen:list (gen:integer-in 0 3))] [v (gen:integer-in 0 3)])
                            (>= (length (longest-common-subsequence (cons v a) (cons v a))) 1))))
