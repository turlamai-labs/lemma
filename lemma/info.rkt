#lang info

;; `raco setup` discovers a collection's documentation only from the
;; `scribblings` field of that collection's own info.rkt.
(define collection "lemma")
(define scribblings '(("scribblings/lemma.scrbl" () (library))))
