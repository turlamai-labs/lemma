#lang racket/base

;; Classic dynamic-programming distance and subsequence measures.
;;
;; Both functions fill one table cell at a time from cells already
;; computed, in the order the dependency allows. The recurrence is the
;; specification; the loop order is only its schedule. Each doc section
;; states the invariant that makes the table correct.
;;
;; Inputs are lists so the tables are indexed by list position. Convert
;; strings with string->list; the cost is linear and keeps this module
;; free of any particular element type.

(require racket/contract/base)

(provide (contract-out
          [levenshtein-distance (-> (listof any/c) (listof any/c) exact-nonnegative-integer?)]
          [longest-common-subsequence (-> (listof any/c) (listof any/c) (listof any/c))]))

;; Levenshtein distance: the minimum number of insertions, deletions and
;; substitutions turning a into b. Time O(|a| |b|), space O(|b|) for one
;; rolling row.
;;
;; Invariant: after processing the first i elements of a, row[j] is the
;; distance between (take a i) and (take b j).
;;
;; > (levenshtein-distance (string->list "kitten") (string->list "sitting"))
;; 3
;; > (levenshtein-distance '() '(1 2 3))
;; 3
(define (levenshtein-distance a b)
  (define previous (build-vector (add1 (length b)) (lambda (j) j)))
  (for/fold ([previous previous]
             #:result (vector-ref previous (length b)))
            ([row (in-naturals 1)]
             [a-element (in-list a)])
    (define current (make-vector (add1 (length b)) row))
    (for ([column (in-naturals 1)]
          [b-element (in-list b)])
      (vector-set! current
                   column
                   (min (add1 (vector-ref previous column))
                        (add1 (vector-ref current (sub1 column)))
                        (+ (vector-ref previous (sub1 column))
                           (if (equal? a-element b-element) 0 1)))))
    current))

;; Longest common subsequence, in original order. When several are equally
;; long, the one that uses the earliest possible elements of a is returned,
;; so the result is deterministic. Time and space O(|a| |b|).
;;
;; Invariant: table[i][j] is the length of the longest common subsequence
;; of (drop a (- n i)) and (drop b (- m j)). Reading the table from the
;; front recovers one such subsequence.
;;
;; > (longest-common-subsequence '(a b c b d) '(b d c b))
;; '(b c b)
;; > (longest-common-subsequence '() '(1))
;; '()
(define (longest-common-subsequence a b)
  (define n (length a))
  (define m (length b))
  (define a-vec (list->vector a))
  (define b-vec (list->vector b))
  ;; length-table[i][j] for suffixes starting at i and j.
  (define length-table (build-vector (add1 n) (lambda (i) (make-vector (add1 m) 0))))
  (for ([i (in-range (sub1 n) -1 -1)])
    (for ([j (in-range (sub1 m) -1 -1)])
      (vector-set! (vector-ref length-table i)
                   j
                   (if (equal? (vector-ref a-vec i) (vector-ref b-vec j))
                       (add1 (vector-ref (vector-ref length-table (add1 i)) (add1 j)))
                       (max (vector-ref (vector-ref length-table (add1 i)) j)
                            (vector-ref (vector-ref length-table i) (add1 j)))))))
  (let loop ([i 0]
             [j 0])
    (cond
      [(or (= i n) (= j m)) '()]
      [(equal? (vector-ref a-vec i) (vector-ref b-vec j))
       (cons (vector-ref a-vec i) (loop (add1 i) (add1 j)))]
      ;; On a tie, give up b[j] rather than a[i], so a[i] stays
      ;; available for a later match.
      [(> (vector-ref (vector-ref length-table (add1 i)) j)
          (vector-ref (vector-ref length-table i) (add1 j)))
       (loop (add1 i) j)]
      [else (loop i (add1 j))])))
