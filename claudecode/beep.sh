#!/usr/bin/env bash

[ -f ~/.claude/beep-enabled ] || exit 0

# Stop fires after *every* turn, including turns Claude takes on its own
# (e.g. "Monitor expired ... re-arm it"). If a background task/monitor is still
# running when Claude stops, Claude will be woken again by it, so it isn't
# really waiting on me: stay quiet.
input=$(cat)
if command -v jq &>/dev/null; then
    running=$(jq -r '
        select(.hook_event_name == "Stop")
        | [.background_tasks[]? | select(.status == "running")] | length
    ' <<<"$input" 2>/dev/null)
    [ -n "$running" ] && [ "$running" -gt 0 ] && exit 0
fi

case "$(uname -s)" in
    Darwin)
        afplay /System/Library/Sounds/Glass.aiff
        ;;
    Linux)
        if command -v paplay &>/dev/null; then
            paplay /usr/share/sounds/freedesktop/stereo/complete.oga 2>/dev/null
        fi
        ;;
esac
