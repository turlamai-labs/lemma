#lang racket/base

;; Formatting gate: every Racket source must equal its `raco fmt` output.
;;
;; Usage: racket scripts/fmt-check.rkt
;;
;; `raco fmt` prints the formatted text and only rewrites with `-i`, so
;; this script compares the printed form with the file. Exit status is
;; non-zero when any file differs; the names of those files are printed.

(require racket/file
         racket/port
         racket/format
         racket/list
         racket/string
         racket/system)

(define roots '("lemma" "lemma-test" "scripts"))

(define (normalize text)
  (string-replace text "\r\n" "\n"))

(define (racket-files)
  (for*/list ([root (in-list roots)]
              [path (in-directory root)]
              #:when (and (file-exists? path) (string-suffix? (path->string path) ".rkt")))
    path))

(define (formatted? path)
  (define formatted
    (with-output-to-bytes
     (lambda ()
       (unless (system* (find-executable-path (if (eq? (system-type) 'windows) "raco.exe" "raco"))
                        "fmt"
                        (path->string path))
         (raise-user-error 'fmt-check "raco fmt failed on ~a" path)))))
  (string=? (normalize (file->string path)) (normalize (bytes->string/utf-8 formatted))))

(module+ main
  (define unformatted (filter (compose not formatted?) (racket-files)))
  (if (null? unformatted)
      (displayln "formatting: ok")
      (begin
        (eprintf "not formatted:\n")
        (for-each (lambda (path) (eprintf "  ~a\n" path)) unformatted)
        (exit 1))))
