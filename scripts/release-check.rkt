#lang racket/base

;; Release gate for the "Verified release" workflow.
;;
;; Usage: racket scripts/release-check.rkt <notes-output-file>
;;
;; Prints `tag=vX.Y.Z` on stdout when a release is prepared, or
;; `no-release` when the newest changelog section is still unreleased. The
;; release notes are written to the given file. Exits non-zero, with the
;; reason on stderr, when the repository is not in a releasable state.

(require racket/cmdline
         racket/file
         racket/list
         racket/string)

(define changelog-path "CHANGELOG.md")
(define info-path "info.rkt")

(define release-heading #px"^## \\[([0-9]+\\.[0-9]+\\.[0-9]+)\\] - [0-9]{4}-[0-9]{2}-[0-9]{2}$")

;; Reads `(define version "...")` from the package metadata. `info.rkt`
;; starts with `#lang info`, so it is scanned as text, not read.
(define (package-version)
  (define match
    (regexp-match #px"\\(define\\s+version\\s+\"([0-9]+(?:\\.[0-9]+)+)\"" (file->string info-path)))
  (unless match
    (raise-user-error 'release-check "no version declaration in ~a" info-path))
  (list-ref match 1))

;; Returns (list version date) for the first release heading, or #f when
;; the newest section is still `## [Unreleased]`.
(define (prepared-release)
  (define lines (file->lines changelog-path))
  (define start (index-where lines (lambda (line) (string-prefix? line "## ["))))
  (and start (regexp-match release-heading (list-ref lines start))))

(define (release-notes)
  (define lines (file->lines changelog-path))
  (define start (index-where lines (lambda (line) (string-prefix? line "## ["))))
  (define end
    (or (for/first ([line (in-list lines)]
                    [i (in-naturals)]
                    #:when (and (> i start) (string-prefix? line "## [")))
          i)
        (length lines)))
  (define body (take (drop lines (add1 start)) (- end (add1 start))))
  (string-join (dropf body (lambda (line) (string=? (string-trim line) ""))) "\n"))

;; Racket rejects a package version that ends in ".0" (it would be equal to
;; the shorter form), so info.rkt says "0.1" while the changelog says
;; "0.1.0". Both denote one version; compare them without trailing zeros.
(define (normalize-version v)
  (string-join (reverse (dropf (reverse (string-split v ".")) (lambda (part) (string=? part "0"))))
               "."))

(define (main notes-file)
  (define release (prepared-release))
  (if (not release)
      (displayln "no-release")
      (let ([changelog-version (list-ref release 1)]
            [package (package-version)])
        (unless (string=? (normalize-version changelog-version) (normalize-version package))
          (raise-user-error 'release-check
                            "package version ~a and changelog version ~a disagree"
                            package
                            changelog-version))
        (define notes (string-trim (release-notes)))
        (when (string=? notes "")
          (raise-user-error 'release-check "release notes are empty"))
        ;; display, not write: the notes are Markdown text, not a datum.
        (display-to-file (string-append notes "\n") notes-file #:exists 'replace)
        (printf "tag=v~a\n" changelog-version))))

(module+ main
  (command-line #:args (notes-file) (main notes-file)))
