#!/usr/bin/env bash
# Claude Code status line - Starship-inspired style

input=$(cat)

cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // empty')
model=$(echo "$input" | jq -r '.model.display_name // empty')
effort=$(echo "$input" | jq -r '.effort.level // empty')
used_pct=$(echo "$input" | jq -r '.context_window.used_percentage // empty')
five_hour=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
seven_day=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')
five_hour_resets=$(echo "$input" | jq -r '.rate_limits.five_hour.resets_at // empty')
seven_day_resets=$(echo "$input" | jq -r '.rate_limits.seven_day.resets_at // empty')
vim_mode=$(echo "$input" | jq -r '.vim.mode // empty')

RESET="\033[0m"
BOLD="\033[1m"
BLUE="\033[34m"
CYAN="\033[36m"
GREEN="\033[32m"
YELLOW="\033[33m"
RED="\033[31m"
MAGENTA="\033[35m"
DIM="\033[2m"

now=$(date +%s)

is_stale() {
    local resets_at="$1"
    [ -n "$resets_at" ] && [ "$resets_at" -lt "$now" ]
}

make_stale_bar() {
    printf "${BLUE}········ (  ↻  )${RESET}"
}

# Render a geometric progress bar with color applied to filled blocks
make_bar() {
    local pct="$1"
    local color="$2"
    local width=8
    local filled=$(( (pct * width + 50) / 100 ))
    local empty=$(( width - filled ))
    local bar=""
    for ((i=0; i<filled; i++)); do bar+="▰"; done
    for ((i=0; i<empty; i++)); do bar+="▱"; done
    printf "${color}%s${RESET}" "$bar"
}

# Render a relative rate-limit bar: full = on pace, empty = 0 tokens left, ▲ = ahead of pace
make_relative_bar() {
    local used_pct="$1"   # integer 0-100: % of limit consumed
    local elapsed_pct="$2" # integer 0-100: % of window elapsed
    local width=8

    local remaining=$(( 100 - used_pct ))
    local remaining_at_pace=$(( 100 - elapsed_pct ))

    local ahead=0
    local fill_pct
    if [ "$remaining_at_pace" -le 0 ]; then
        fill_pct=$remaining
    elif [ "$remaining" -gt "$remaining_at_pace" ]; then
        ahead=1
        fill_pct=100
    else
        fill_pct=$(( remaining * 100 / remaining_at_pace ))
    fi

    local color
    if [ "$fill_pct" -gt 50 ]; then color="$GREEN"
    elif [ "$fill_pct" -gt 25 ]; then color="$YELLOW"
    else color="$RED"
    fi

    local filled=$(( (fill_pct * width + 50) / 100 ))
    [ "$filled" -gt "$width" ] && filled=$width
    [ "$filled" -lt 0 ] && filled=0
    local empty=$(( width - filled ))

    local bar=""
    if [ "$ahead" -eq 1 ] && [ "$filled" -gt 0 ]; then
        for ((i=0; i<filled-1; i++)); do bar+="▰"; done
        bar+="▲"
    else
        for ((i=0; i<filled; i++)); do bar+="▰"; done
        for ((i=0; i<empty; i++)); do bar+="▱"; done
    fi
    printf "${color}%s${RESET}" "$bar"
}

parts=()

# Directory segment
if [ -n "$cwd" ]; then
    display_dir="${cwd/#$HOME/\~}"
    parts+=("$(printf "${CYAN}${BOLD}%s${RESET}" "$display_dir")")
fi

# Model + effort segment
if [ -n "$model" ]; then
    model_str="$(printf "${MAGENTA}%s${RESET}" "$model")"
    if [ -n "$effort" ]; then
        model_str="$model_str $(printf "${DIM}[%s]${RESET}" "$effort")"
    fi
    parts+=("$model_str")
fi

# Context window usage
if [ -n "$used_pct" ]; then
    rounded=$(printf "%.0f" "$used_pct")
    if [ "$rounded" -ge 90 ]; then
        color="$RED"
    elif [ "$rounded" -ge 70 ]; then
        color="$YELLOW"
    else
        color="$GREEN"
    fi
    parts+=("📖 $(make_bar "$rounded" "$color")")
fi

# Rate limits: both 5h and 7d as one segment with expiry times
limits=""
if [ -n "$five_hour" ]; then
    if is_stale "$five_hour_resets"; then
        limits=$(make_stale_bar)
    else
        rounded_5h=$(printf "%.0f" "$five_hour")
        elapsed_5h=0
        if [ -n "$five_hour_resets" ]; then
            remaining_sec=$(( five_hour_resets - now ))
            [ "$remaining_sec" -lt 0 ] && remaining_sec=0
            elapsed_5h=$(( (18000 - remaining_sec) * 100 / 18000 ))
            [ "$elapsed_5h" -lt 0 ] && elapsed_5h=0
            [ "$elapsed_5h" -gt 100 ] && elapsed_5h=100
        fi
        bar_5h=$(make_relative_bar "$rounded_5h" "$elapsed_5h")
        time_str=""
        if [ -n "$five_hour_resets" ]; then
            time_str=" $(printf "${DIM}(${RESET}")$(date -d "@$five_hour_resets" +"%H:%M")$(printf "${DIM})${RESET}")"
        fi
        limits="$bar_5h$time_str"
    fi
fi
if [ -n "$seven_day" ]; then
    if is_stale "$seven_day_resets"; then
        week_str=$(make_stale_bar)
    else
        rounded_7d=$(printf "%.0f" "$seven_day")
        elapsed_7d=0
        if [ -n "$seven_day_resets" ]; then
            remaining_sec=$(( seven_day_resets - now ))
            [ "$remaining_sec" -lt 0 ] && remaining_sec=0
            elapsed_7d=$(( (604800 - remaining_sec) * 100 / 604800 ))
            [ "$elapsed_7d" -lt 0 ] && elapsed_7d=0
            [ "$elapsed_7d" -gt 100 ] && elapsed_7d=100
        fi
        bar_7d=$(make_relative_bar "$rounded_7d" "$elapsed_7d")
        date_str=""
        if [ -n "$seven_day_resets" ]; then
            date_str=" $(printf "${DIM}(${RESET}")$(date -d "@$seven_day_resets" +"%-d.%m.")$(printf "${DIM})${RESET}")"
        fi
        week_str="$bar_7d$date_str"
    fi
    if [ -n "$limits" ]; then
        limits="$limits $(printf "${DIM}|${RESET}") $week_str"
    else
        limits="$week_str"
    fi
fi
if [ -n "$limits" ]; then
    parts+=("🔋 $limits")
fi

# Vim mode segment
if [ -n "$vim_mode" ]; then
    case "$vim_mode" in
        INSERT)  vcolor="$GREEN" ;;
        VISUAL*) vcolor="$YELLOW" ;;
        *)       vcolor="$BLUE" ;;
    esac
    parts+=("$(printf "${vcolor}${BOLD}[%s]${RESET}" "$vim_mode")")
fi

# Join: "via" between dir and model, "·" between everything else
result=""
idx=0
for part in "${parts[@]}"; do
    if [ -n "$result" ]; then
        if [ "$idx" -eq 1 ]; then
            result="$result $(printf "${DIM}via${RESET}") $part"
        else
            result="$result $(printf "${DIM}·${RESET}") $part"
        fi
    else
        result="$part"
    fi
    idx=$((idx + 1))
done

printf "%b\n" "$result"
