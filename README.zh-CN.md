# Lemma

[English](README.md)

用地道的 Racket 写的算法与数据结构库，每个算法都有来由、不变式和复杂度说明。

```sh
raco pkg install --auto https://github.com/turlamai-labs/lemma.git
```

```racket
(require lemma)
(merge-sort '(5 1 4 1 5 9 2 6))            ; '(1 1 2 4 5 5 6 9)
(levenshtein-distance (string->list "kitten")
                      (string->list "sitting")) ; 3
```

当前状态：预览。包可以安装，手册随每次提交构建，但还没有打过发布标签，API 仍可能变动。

## Lemma 用来做什么

当你需要一个经典算法作为可靠的基础构件，并且想知道它到底承诺了什么时，用它。每个公开函数都有：

- **契约**：参数和返回值都有 contract 约束。
- **写下来的不变式**：让代码成立的那个性质，写在手册里，也写在维护它的循环旁边。
- **复杂度**：时间和空间开销。
- **可执行的示例**：手册里的示例会真实运行，并一一对应到测试；另有属性测试，用参照实现或代数定律检验不变式。

整个库只用一个约定：凡是需要顺序的地方，函数都接受一个严格比较器 `(less-than? a b)`，默认是 `<`。同一个比较器可以通用于 `merge-sort`、`lower-bound`、`upper-bound` 和 `binary-search`。

## 包含什么

| 模块 | 内容 |
| --- | --- |
| `lemma/sorting` | `merge-sort`：针对列表的稳定归并排序 |
| `lemma/searching` | `lower-bound`、`upper-bound`、`binary-search`：针对有序向量 |
| `lemma/dynamic-programming` | `levenshtein-distance`、`longest-common-subsequence` |

这个库有意保持精简。Racket 自带了很多经典算法的成熟实现，Lemma 在手册里直接给出链接，而不是再包一层。只有当标准库没有带文档化不变式的等价实现时，才会新增模块。

## 文档

- **API 手册**：<https://lemma.jrtx.site/doc/lemma/>（随站点每次发布，由 Scribble 构建）
- **入门指南**：[docs/getting-started.zh-CN.md](docs/getting-started.zh-CN.md)
- **English guide**: [docs/getting-started.md](docs/getting-started.md)

## 与 TheAlgorithms/C 的关系

[TheAlgorithms/C](https://github.com/TheAlgorithms/C) 是本库立志要超越的参照，值得和 Lemma 对照着读：它的 C 实现展示的是算法在内存和指针层面长什么样，而同一个算法在这里展示的是它以不可变数据、契约和尾位置循环的形式长什么样。

两个仓库没有共享任何代码。C 仓库采用 GPL-3.0，Lemma 采用 MIT，所以 Lemma 里没有复制或翻译它的代码。

## 开发

```sh
raco pkg install --auto --no-docs --name lemma --link .
raco fmt -i <file>           # 格式化
racket scripts/fmt-check.rkt # 格式检查门禁
raco test -p lemma
raco setup --doc-index --check-pkg-deps --pkgs lemma
```

新算法需要达到的标准见 [CONTRIBUTING.md](CONTRIBUTING.md)。CI 在 Linux、macOS、Windows 上用 Racket 9.0 和 9.3 运行同样的检查。

## 许可

[MIT](LICENSE)
