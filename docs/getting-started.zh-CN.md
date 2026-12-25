# 入门指南

[English](getting-started.md)

## 安装

```sh
raco pkg install --auto https://github.com/turlamai-labs/lemma.git
```

这个包只依赖 `base` 和随包自带的两个测试库，不编译任何 C 扩展。

## 第一次使用

可以引入整个库，也可以只引入需要的模块：

```racket
(require lemma)                 ; 全部
(require lemma/searching)       ; 只引入一个算法族
```

按一个键给记录列表排序，并保持键相同的记录原有的先后顺序：

```racket
(require lemma)

(define people
  (list (list 2 "Bo")
        (list 1 "Ada")
        (list 2 "Cy")))

(merge-sort people (lambda (p q) (< (car p) (car q))))
;; '((1 "Ada") (2 "Bo") (2 "Cy"))
```

`merge-sort` 是稳定的，所以 "Bo" 仍然排在 "Cy" 前面。如果传入的比较器不是严格顺序（比如用 `<=` 构造的），就超出了契约范围，结果不作保证。

在有序向量里查找，而且查找结果永远不会是 `#f`：

```racket
(require lemma/searching)

(define scores #(60 75 75 75 90))

(lower-bound scores 75)  ; 1，第一次出现的位置
(upper-bound scores 75)  ; 4，最后一次出现位置的后一位
(lower-bound scores 80)  ; 4，80 应当插入的位置
(binary-search scores 60)  ; 0
(binary-search scores 70)  ; #f
```

比较两个序列：

```racket
(require lemma/dynamic-programming)

(levenshtein-distance (string->list "flaw") (string->list "lawn"))  ; 2
(longest-common-subsequence '(a b c d) '(b d c))  ; '(b c)
```

`longest-common-subsequence` 返回其中一个最长子序列。当有多个等长的结果时，它返回的是尽可能使用第一个参数中靠前元素的那一个，所以结果是确定的。

## 接下来看什么

- [API 手册](https://lemma.jrtx.site/doc/lemma/)说明了每个算法为什么这样选、让它成立的不变式，以及它的复杂度。
- 手册的最后一节列出了 Racket 已经提供的实现，遇到合适的场景可以直接用标准库。
