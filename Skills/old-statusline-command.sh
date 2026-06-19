#!/bin/sh
input=$(cat)

model=$(echo "$input" | jq -r '.model.display_name // ""')
ctx_size=$(echo "$input" | jq -r '.context_window.context_window_size // 0')
input_tokens=$(echo "$input" | jq -r '.context_window.current_usage.input_tokens // 0')
used_pct=$(echo "$input" | jq -r '.context_window.used_percentage // 0')

# Format context window size as shorthand (e.g. 200000 -> 200k)
ctx_k=$(awk "BEGIN { printf \"%dk\", $ctx_size / 1000 }")

# Build progress bar: 10 chars wide, # for used, . for remaining
bar=$(awk "BEGIN {
  total = 10
  filled = int($used_pct / 10 + 0.5)
  if (filled > total) filled = total
  bar = \"[\"
  for (i = 0; i < filled; i++) bar = bar \"#\"
  for (i = filled; i < total; i++) bar = bar \".\"
  bar = bar \"]\"
  print bar
}")

# Format numbers with commas
fmt_tokens=$(printf "%d" "$input_tokens" | awk '{
  n = $0; result = ""
  while (length(n) > 3) {
    result = "," substr(n, length(n)-2) result
    n = substr(n, 1, length(n)-3)
  }
  print n result
}')
fmt_total=$(printf "%d" "$ctx_size" | awk '{
  n = $0; result = ""
  while (length(n) > 3) {
    result = "," substr(n, length(n)-2) result
    n = substr(n, 1, length(n)-3)
  }
  print n result
}')

pct=$(awk "BEGIN { printf \"%.0f\", $used_pct }")

printf "%s | %s ctx | %s %s%% | %s / %s" \
  "$model" "$ctx_k" "$bar" "$pct" "$fmt_tokens" "$fmt_total"
