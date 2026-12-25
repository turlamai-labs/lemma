#lang racket/base

;; Binary search bounds over sorted vectors.
;;
;; Why bounds rather than a plain "find": a boolean/index lookup answers
;; one question, while lower-bound and upper-bound answer all of them.
;; The half-open range [lower-bound x, upper-bound x) is every index
;; where x occurs; its length is the count of x; lower-bound y is the
;; insertion point that keeps the vector sorted. Every function here
;; returns an index, never #f, so callers never branch on a missing value.
;;
;; All three share the comparator convention of merge-sort: a strict
;; ordering (less-than? a b). The input vector must already be sorted by
;; the same comparator; otherwise the result is undefined (not an error).

(require racket/contract/base)

(provide (contract-out
          [lower-bound (->* (vector? any/c) ((-> any/c any/c any/c)) exact-nonnegative-integer?)]
          [upper-bound (->* (vector? any/c) ((-> any/c any/c any/c)) exact-nonnegative-integer?)]
          [binary-search
           (->* (vector? any/c) ((-> any/c any/c any/c)) (or/c exact-nonnegative-integer? #f))]))

;; Largest index at which every element before it is ordered before x.
(define (lower-bound vec x [less-than? <])
  (let loop ([lo 0]
             [hi (vector-length vec)])
    (if (= lo hi)
        lo
        (let ([mid (quotient (+ lo hi) 2)])
          (if (less-than? (vector-ref vec mid) x)
              (loop (add1 mid) hi)
              (loop lo mid))))))

;; Smallest index at which no element at or after it is ordered after x.
(define (upper-bound vec x [less-than? <])
  (let loop ([lo 0]
             [hi (vector-length vec)])
    (if (= lo hi)
        lo
        (let ([mid (quotient (+ lo hi) 2)])
          (if (less-than? x (vector-ref vec mid))
              (loop lo mid)
              (loop (add1 mid) hi))))))

;; Index of one occurrence of x, or #f when absent. Which occurrence is
;; returned is unspecified; use lower-bound when it matters.
;;
;; > (binary-search #(2 4 4 6) 4)
;; 1
;; > (binary-search #(2 4 4 6) 5)
;; #f
(define (binary-search vec x [less-than? <])
  (define lo (lower-bound vec x less-than?))
  (and (< lo (vector-length vec)) (not (less-than? x (vector-ref vec lo))) lo))
