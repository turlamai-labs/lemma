# Security policy

Lemma is a library of pure functions with no network, file or process
access. The latest release and the current `main` branch receive fixes.

Do not disclose a suspected problem in a public issue. Use GitHub's private
vulnerability reporting for this repository, and include the version, a
minimal input and the expected versus actual result. The maintainers will
acknowledge a complete report within seven days.

What counts as a defect with security impact here:

- A function whose result violates a documented invariant, for example a
  sort that is not stable or a bound that is not a valid insertion point.
- Unbounded memory use or non-termination on inputs the contract allows.
- A contract that accepts arguments outside the documented domain and then
  returns a wrong result instead of raising.

Callers that feed attacker-controlled sizes still need their own limits:
`longest-common-subsequence` uses time and space proportional to the
product of the two input lengths.
