# Stop hook: every $KB_CHECKPOINT_TURNS turns (default 20), keep the session
# going for one more step and ask Claude to run the kb-update skill.
# Input: the Stop hook JSON on stdin (session_id, stop_hook_active).

input=$(cat)

# Never re-trigger while Claude is already continuing because of a Stop hook.
[ "$(jq -r '.stop_hook_active // false' <<<"$input")" = "true" ] && exit 0
[ -d "$HOME/KB" ] || exit 0

session=$(jq -r '.session_id // empty' <<<"$input")
[ -n "$session" ] || exit 0

state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/claude-kb-checkpoint"
mkdir -p "$state_dir"
counter="$state_dir/$session"
# Drop counters of sessions untouched for a week.
find "$state_dir" -type f -mtime +7 -delete 2>/dev/null

turns=$(( $(cat "$counter" 2>/dev/null || echo 0) + 1 ))
if [ "$turns" -lt "${KB_CHECKPOINT_TURNS:-20}" ]; then
  echo "$turns" >"$counter"
  exit 0
fi
echo 0 >"$counter"

jq -n '{
  decision: "block",
  reason: "KB checkpoint: load the kb-update skill and record anything durable from this session since the last checkpoint into ~/KB. If nothing qualifies, reply only with \"KB: nothing new.\""
}'
