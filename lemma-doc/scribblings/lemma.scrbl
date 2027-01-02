#lang scribble/manual

@(require (for-label racket/base racket/list lemma lemma/sorting lemma/searching lemma/dynamic-programming)
          scribble/eval)

@title[#:tag "lemma"]{Lemma: Algorithms in Idiomatic Racket}

@defmodule[lemma]

Lemma is a library of algorithms and data structures written in the style
Racket programmers actually use: immutable values by default, contracts on
every public function, one comparator convention across the library, and
documentation that explains the reasoning rather than restating the code.

Every module in this manual follows the same layout: what problem it
solves and why this approach was chosen, the invariant that makes the code
correct, the cost, and examples that are executed as part of the build.
The examples below are run against the published code, so they cannot
silently drift.

@section[#:tag "convention"]{The comparator convention}

Functions that depend on an ordering take a @racket[less-than?] argument
that defaults to @racket[<]. It must be a @deftech{strict order}: a
procedure of two arguments that returns a true value exactly when its first
argument precedes its second. There is no separate @racket[<=?] variant,
because a strict comparator is enough to sort, to search and to test for
equality (@math{(not (or (< a b) (< b a)))}).

Passing a comparator that is not a strict order (for example one built from
@racket[<=]) is not detected. It produces an unspecified result and is
outside every guarantee in this manual.

@section[#:tag "sorting"]{Sorting}

@defmodule[lemma/sorting]

@defproc[(merge-sort [lst list?] [less-than? (-> any/c any/c any/c) <]) list?]{}

Returns a new list with the elements of @racket[lst] ordered by
@racket[less-than?]. The input is never mutated.

@subsection[#:tag "sorting-1"]{Why merge sort}

Merge sort is the one comparison sort that is simultaneously stable, has a
worst case of @math{O(n log n)} comparisons, and needs no random access.
On lists, where random access costs @math{O(n)}, quicksort and heapsort
lose their usual advantage while merge sort loses nothing. The built-in
@racket[sort] is a merge sort too; @racket[merge-sort] exists so that its
behaviour is specified, documented and tested here as the reference
implementation of the convention.

@subsection[#:tag "sorting-2"]{The invariant}

At every step the algorithm holds two lists that are each already sorted.
@racket[merge] repeatedly takes the smaller front element. When the two
front elements are equal it takes the one from the left run, so an element
that came earlier in the input still comes earlier in the output. That
single rule is what makes the sort @deftech{stable}, and stability is the
property callers rely on when they sort by one key and expect earlier
sorts by other keys to survive.

@subsection[#:tag "sorting-3"]{Cost}

@math{O(n log n)} comparisons in every case, @math{O(n)} additional space
for the accumulator, and no mutation of the input.

@subsection[#:tag "sorting-4"]{Examples}

Sorting numbers with the default ordering:

@examples[
#:eval (make-base-eval '(require lemma/sorting))
(merge-sort '(5 1 4 1 5 9 2 6))
]

Sorting with a different order. A descending sort is the same function with
the comparator reversed:

@examples[
#:eval (make-base-eval '(require lemma/sorting))
(merge-sort '(5 1 4 1 5 9 2 6) >)
]

Stability: equal keys keep their input order. Records are sorted by their
first element only, and the second element shows where each came from.

@examples[
#:eval (make-base-eval '(require lemma/sorting))
(define people (list (list 2 "second of group 2")
                     (list 1 "first of group 1")
                     (list 2 "first of group 2")
                     (list 1 "second of group 1")))
(merge-sort people (lambda (p q) (< (car p) (car q))))
]

@section[#:tag "searching"]{Searching}

@defmodule[lemma/searching]

@defproc[(lower-bound [vec vector?] [x any/c] [less-than? (-> any/c any/c any/c) <]) exact-nonnegative-integer?]{}

Returns the smallest index @racket[i] such that every element before
@racket[i] is ordered before @racket[x]. The result lies in
@math{[0, (vector-length vec)]}; it equals the length when @racket[x]
is greater than every element.

@defproc[(upper-bound [vec vector?] [x any/c] [less-than? (-> any/c any/c any/c) <]) exact-nonnegative-integer?]{}

Returns the smallest index @racket[i] such that no element at @racket[i] or
after it is ordered after @racket[x].

@defproc[(binary-search [vec vector?] [x any/c] [less-than? (-> any/c any/c any/c) <]) (or/c exact-nonnegative-integer? #f)]{}

Returns the index of one occurrence of @racket[x], or @racket[#f] when
@racket[x] is absent.

@subsection[#:tag "searching-1"]{Why bounds rather than a boolean}

A plain @racket[member]-style lookup answers one question: is it there?
Bounds answer every ordering question at once. The half-open range from
@racket[lower-bound] to @racket[upper-bound] is the set of all occurrences
of a value; its length is a count; @racket[lower-bound] of an absent value
is the insertion point that keeps the vector sorted. Three lines of the same
binary search therefore replace @racket{count}, @racket{insert-position}
and @racket{first-occurrence} functions that would each duplicate it.

@subsection[#:tag "searching-2"]{The invariant}

Both functions maintain a half-open interval @math{[lo, hi)} that provably
contains the answer. At each step the element at the midpoint is compared
with @racket[x]: if it is ordered before @racket[x], the midpoint cannot be
the answer and @racket[lo] moves past it; otherwise the midpoint is a
candidate and @racket[hi] moves down to it. Because the interval strictly
shrinks, the loop terminates in @math{O(log n)} steps, and because the
invariant holds at every step, the final @racket[lo] is the answer.

@subsection[#:tag "searching-3"]{Cost}

@math{O(log n)} comparisons and @math{O(1)} space.

@subsection[#:tag "searching-4"]{Examples}

@examples[
#:eval (make-base-eval '(require lemma/searching))
(lower-bound #(1 2 2 2 5) 2)
(upper-bound #(1 2 2 2 5) 2)
(binary-search #(2 4 4 6) 4)
(binary-search #(2 4 4 6) 5)
]

The range between the bounds is every occurrence of a value:

@examples[
#:eval (make-base-eval '(require lemma/searching))
(define v #(1 2 2 2 5))
(vector-take v (upper-bound v 2))
]

@section[#:tag "dp"]{Dynamic programming}

@defmodule[lemma/dynamic-programming]

@defproc[(levenshtein-distance [a (listof any/c)] [b (listof any/c)]) exact-nonnegative-integer?]{}

Returns the minimum number of insertions, deletions and single-element
substitutions that turn @racket[a] into @racket[b].

@defproc[(longest-common-subsequence [a (listof any/c)] [b (listof any/c)]) (listof any/c)]{}

Returns one longest sequence that appears in @racket[a] and @racket[b] in
the same relative order. When several are equally long, the one using the
earliest possible elements of @racket[a] is returned.

@subsection[#:tag "dp-1"]{Why these two}

Edit distance and the longest common subsequence are the two canonical
examples of a table that is filled one cell at a time from cells already
computed. They are also the two most reused: spell correction, diff tools,
change detection and bioinformatics all reduce to one of them.

@subsection[#:tag "dp-2"]{The invariant}

For @racket[levenshtein-distance], after the first @racket[i] elements of
@racket[a] have been processed, row position @racket[j] holds the distance
between the first @racket[i] elements of @racket[a] and the first
@racket[j] elements of @racket[b]. Because that statement only refers to
earlier rows and the current row's earlier positions, one rolling row is
enough, and the cost in space drops from @math{O(|a| |b|)} to @math{O(|b|)}.

For @racket[longest-common-subsequence], the cell at @math{(i, j)} holds
the length of the longest common subsequence of the two suffixes starting
at @racket[i] and @racket[j]. The table is filled from the bottom right so
that every value depends only on cells already computed, and one
subsequence is then read off by walking the table from the top left.

@subsection[#:tag "dp-3"]{Cost}

@racket[levenshtein-distance]: @math{O(|a| |b|)} time, @math{O(|b|)} space.

@racket[longest-common-subsequence]: @math{O(|a| |b|)} time and space.

@subsection[#:tag "dp-4"]{Examples}

@examples[
#:eval (make-base-eval '(require lemma/dynamic-programming))
(levenshtein-distance (string->list "kitten") (string->list "sitting"))
(longest-common-subsequence (string->list "ABCB") (string->list "BDCAB"))
]

@section[#:tag "built-ins"]{What Lemma deliberately leaves out}

Racket already ships well-tested implementations of many classics. Lemma
does not re-implement them; it links to them here so that the library stays
small and every module earns its place.

@itemlist[
  @item{@racket[sort], @racket[argmin], @racket[argmax], @racket[group-by] in @racket[racket/list].}
  @item{Hash tables, dictionaries and the generic sequence protocol in @racket[racket/dict] and @racket[racket/sequence].}
  @item{Number theory, matrices and statistics in @tt{math/number-theory}, @tt{math/matrix} and @tt{math/statistics}.}
  @item{Heaps, queues and priority search queues in @tt{data/heap} and @tt{data/queue}.}
]

When one of these fits, use it. Lemma's modules exist for the cases where
the standard library offers no equivalent with documented invariants.

