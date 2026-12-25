---
type: regex
target: trace
pattern: 'Thread\.sleep\(|\bdelay\(\s*\d|SystemClock\.sleep\('
match: not_contains
---
