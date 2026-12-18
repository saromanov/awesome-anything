#!/usr/bin/env bash
# Inputs: YYYY-MM-DD, exact counts TSV, snapshot history JSON, README.
set -euo pipefail
today=$1
week=$(date -u -d "$today -7 days" +%F)
jq -S --arg today "$today" --arg week "$week" --rawfile counts "$2" '
  with_entries(select(.key >= $week and .key <= $today))
  | .[$today] = ($counts | split("\n") | map(select(length>0) | split("\t")
    | {key:.[0],value:(.[1]|tonumber)}) | from_entries)
' "$3" > "$3.next"
mv "$3.next" "$3"
jq -r --arg today "$today" --arg week "$week" '
  .[$week] as $old |
  if $old == null then
    "Collecting weekly data. Next comparison available on " +
    ((keys[0] | strptime("%Y-%m-%d") | mktime) + 604800 | strftime("%B %d, %Y")) + " (UTC)."
  else
    [.[$today] | to_entries[] | select($old[.key] != null)
      | .gain = (.value - $old[.key]) | select(.gain > 0)]
    | sort_by(-.gain, -.value, .key) | .[:10]
    | "**\($week) → \($today) UTC**\n",
      (if length == 0 then "No projects gained stars this week."
       else "| Rank | Project | 7-day gain | Stars |", "| ---: | --- | ---: | ---: |",
         (to_entries[] | "| \(.key+1) | [\(.value.key)](https://github.com/\(.value.key)) | +\(.value.gain) | \(.value.value) |")
       end)
  end' "$3" > "$3.block"
awk '/^<!-- trending:start -->$/ {print; inside=1; starts++; while ((getline line < block)>0) print line; next}
     /^<!-- trending:end -->$/ {inside=0; ends++}
     !inside {print}
     END {if(starts!=1 || ends!=1 || inside) exit 1}' block="$3.block" "$4" > "$4.next"
mv "$4.next" "$4"
