#lang racket/base

;; One entry point for the whole library.
;;
;; > (require lemma)
;; > (merge-sort '(3 1 2))
;; '(1 2 3)

(require "sorting.rkt"
         "searching.rkt"
         "dynamic-programming.rkt")

(provide (all-from-out "sorting.rkt" "searching.rkt" "dynamic-programming.rkt"))
