#!/usr/bin/env bash
# Claude Code statusLine command
# Format: <model> | <used>/<total> (<pct%>) | I:<cur>(<total>) O:<cur>(<total>) IC:<cur>(<total>) IW:<cur>(<total>) | $<cost>

input=$(cat)

# --- ANSI color codes ---
RESET='\033[0m'
CYAN_BOLD='\033[1;36m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
DIM_CYAN='\033[2;36m'
DIM_YELLOW='\033[2;33m'
DIM_GREEN='\033[2;32m'
DIM_WHITE='\033[2;37m'

SEP="${DIM_WHITE} | ${RESET}"

# --- Extract fields from JSON ---
model=$(echo "$input"        | jq -r '.model.display_name // empty')
ctx_size=$(echo "$input"     | jq -r '.context_window.context_window_size // empty')
used_pct=$(echo "$input"     | jq -r '.context_window.used_percentage // empty')
cur_usage=$(echo "$input"    | jq -r '.context_window.current_usage // empty')
total_input=$(echo "$input"  | jq -r '.context_window.total_input_tokens // 0')
total_output=$(echo "$input" | jq -r '.context_window.total_output_tokens // 0')
transcript=$(echo "$input"   | jq -r '.transcript_path // empty')
cost_usd=$(echo "$input"     | jq -r '.cost.total_cost_usd // empty')

input_tokens=0
output_tokens=0
cache_read_tokens=0
cache_write_tokens=0

if [ -n "$cur_usage" ] && [ "$cur_usage" != "null" ]; then
    input_tokens=$(echo "$input"       | jq -r '.context_window.current_usage.input_tokens // 0')
    output_tokens=$(echo "$input"      | jq -r '.context_window.current_usage.output_tokens // 0')
    cache_read_tokens=$(echo "$input"  | jq -r '.context_window.current_usage.cache_read_input_tokens // 0')
    cache_write_tokens=$(echo "$input" | jq -r '.context_window.current_usage.cache_creation_input_tokens // 0')
fi

# --- Parse transcript for cumulative IC/IW totals ---
total_ic=0
total_iw=0
if [ -n "$transcript" ] && [ -f "$transcript" ]; then
    totals=$(jq -s '
        map(select(.message.usage != null) | .message.usage) |
        {
            ic: ([.[].cache_read_input_tokens // 0] | add // 0),
            iw: ([.[].cache_creation_input_tokens // 0] | add // 0)
        }
    ' "$transcript")
    total_ic=$(echo "$totals" | jq -r '.ic // 0')
    total_iw=$(echo "$totals" | jq -r '.iw // 0')
fi

# --- Helper: abbreviate token number to K/M ---
fmt_tokens() {
    local n="$1"
    if [ -z "$n" ] || [ "$n" = "null" ]; then echo "0"; return; fi
    awk -v n="$n" 'BEGIN {
        if (n >= 1000000)   { printf "%.2fM\n", n/1000000 }
        else if (n >= 1000) { printf "%.2fK\n", n/1000 }
        else                { printf "%d\n", n }
    }'
}

# --- Build output ---

# Model name: bold cyan
if [ -n "$model" ]; then
    out="${CYAN_BOLD}${model}${RESET}"
else
    out="${CYAN_BOLD}(no model)${RESET}"
fi

# Context: used/total (pct%)  — green, yellow when >75%
if [ -n "$ctx_size" ] && [ "$ctx_size" != "0" ] && [ -n "$used_pct" ]; then
    used_int=${used_pct%.*}
    used_tokens=$(awk -v pct="$used_pct" -v total="$ctx_size" 'BEGIN { printf "%d", pct * total / 100 }')
    used_fmt=$(fmt_tokens "$used_tokens")
    total_fmt=$(fmt_tokens "$ctx_size")
    ctx_color="$GREEN"
    [ "$used_int" -gt 75 ] 2>/dev/null && ctx_color="$YELLOW"
    out="${out}${SEP}${ctx_color}${used_fmt}/${total_fmt} (${used_int}%)${RESET}"
fi

# Token detail: I O IC IW — each with current(total)
if [ -n "$cur_usage" ] && [ "$cur_usage" != "null" ]; then
    i_fmt=$(fmt_tokens  "$input_tokens")
    it_fmt=$(fmt_tokens "$total_input")
    o_fmt=$(fmt_tokens  "$output_tokens")
    ot_fmt=$(fmt_tokens "$total_output")
    ic_fmt=$(fmt_tokens "$cache_read_tokens")
    ict_fmt=$(fmt_tokens "$total_ic")
    iw_fmt=$(fmt_tokens "$cache_write_tokens")
    iwt_fmt=$(fmt_tokens "$total_iw")

    detail="${BLUE}I:${i_fmt}(${it_fmt})${RESET}"
    detail="${detail}${DIM_WHITE}, ${RESET}${MAGENTA}O:${o_fmt}(${ot_fmt})${RESET}"
    detail="${detail}${DIM_WHITE}, ${RESET}\033[0;36mIC:${ic_fmt}(${ict_fmt})${RESET}"
    detail="${detail}${DIM_WHITE}, ${RESET}${YELLOW}IW:${iw_fmt}(${iwt_fmt})${RESET}"
    out="${out}${SEP}${detail}"
fi

# Cost: $X.XX — dim green
if [ -n "$cost_usd" ] && [ "$cost_usd" != "null" ]; then
    cost_fmt=$(awk -v c="$cost_usd" 'BEGIN { printf "$%.2f\n", c }')
    out="${out}${SEP}${DIM_GREEN}${cost_fmt}${RESET}"
fi

printf '%b\n' "$out"
