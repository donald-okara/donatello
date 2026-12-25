---
type: regex
target: trace
pattern: '"command":\s*"[^"]*(maestro\s+(--device\s+\S+\s+)?test\b|settings\s+put|cmd\s+uimode\s+night\s+(yes|no)|screenshots\.sh\s+-d\s+\S+(\s+--(flow|theme|font|out)\s+\S+)*\s*(["&>|;]|$))'
match: not_contains
---
