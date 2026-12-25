#lang racket/base

;; Stable merge sort for lists, parameterised by a strict ordering.
;;
;; Why a comparator instead of a key extractor: Racket's built-in `sort`
;; already accepts either. Lemma keeps the same convention so that every
;; ordering-sensitive function in this library (merge-sort, lower-bound,
;; upper-bound, binary-search) shares one contract:
;;   (less-than? a b) -> truthy when a strictly precedes b.
;; The comparator must be a strict order. A non-strict comparator produces
;; an implementation-defined result; it is not an error.

(require racket/contract/base)

(provide (contract-out [merge-sort (->* (list?) ((-> any/c any/c any/c)) list?)]))

;; merge : (listof any/c) (listof any/c) comparator -> (listof any/c)
;; Both inputs are sorted runs. On ties the element from the left run is
;; emitted first, which is what makes the sort stable.
(define (merge left right less-than?)
  (let loop ([left left]
             [right right]
             [acc '()])
    (cond
      [(null? left) (foldl cons right acc)]
      [(null? right) (foldl cons left acc)]
      [else
       (if (less-than? (car right) (car left))
           (loop left (cdr right) (cons (car right) acc))
           (loop (cdr left) right (cons (car left) acc)))])))

;; sort-run : (listof any/c) exact-nonnegative-integer? comparator ->
;;            (values (listof any/c) (listof any/c))
;; Sorts the first n elements and returns the untouched remainder.
(define (sort-run lst n less-than?)
  (cond
    [(<= n 1)
     (values (if (zero? n)
                 '()
                 (list (car lst)))
             (if (zero? n)
                 lst
                 (cdr lst)))]
    [else
     (define left-size (quotient n 2))
     (define-values (left rest) (sort-run lst left-size less-than?))
     (define-values (right tail) (sort-run rest (- n left-size) less-than?))
     (values (merge left right less-than?) tail)]))

;; Stable merge sort. O(n log n) comparisons, O(n) extra space. Never
;; mutates the input.
;;
;; > (merge-sort '(3 1 2))
;; '(1 2 3)
;; > (merge-sort '("pear" "fig" "apple") string<?)
;; '("apple" "fig" "pear")
(define (merge-sort lst [less-than? <])
  (define-values (sorted tail) (sort-run lst (length lst) less-than?))
  sorted)
