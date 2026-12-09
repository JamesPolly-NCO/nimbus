#!/bin/bash
#
# slurm_unavailable_nodes.sh
#
# Report Slurm nodes that cannot accept work for reasons OTHER than being busy
# with jobs (down, drained/draining, failed, not responding, maintenance,
# reserved, rebooting, powered down, etc.). Nodes that are simply allocated,
# mixed, completing, or planned (backfill) are not reported.
#
# Also lists any partitions that are not UP, since their nodes cannot be
# reached through that partition even if the nodes themselves are healthy.
#
# Exit status: 0 = nothing unavailable, 1 = something reported, 2 = error.
# That makes it usable from cron or a monitoring check.
#
# Requires: scontrol with --json support (Slurm 21.08+), jq.

set -o pipefail

usage() {
    cat <<EOF
Usage: $(basename "$0") [-p PARTITION] [-h]

Report Slurm nodes that are unusable for reasons other than running jobs.

  -p PARTITION   Only report nodes belonging to PARTITION
  -h             Show this help
EOF
}

partition=""
while getopts ":p:h" opt; do
    case $opt in
        p) partition=$OPTARG ;;
        h) usage; exit 0 ;;
        :) echo "Option -$OPTARG requires an argument" >&2; usage >&2; exit 2 ;;
        *) echo "Unknown option -$OPTARG" >&2; usage >&2; exit 2 ;;
    esac
done

for cmd in scontrol jq column; do
    command -v "$cmd" >/dev/null || { echo "ERROR: '$cmd' not found in PATH" >&2; exit 2; }
done

nodes_json=$(scontrol show node --json) || { echo "ERROR: scontrol show node failed" >&2; exit 2; }
parts_json=$(scontrol show partition --json) || { echo "ERROR: scontrol show partition failed" >&2; exit 2; }

# State flags (as reported by Slurm's JSON output) that make a node unusable.
# Deliberately excluded: ALLOCATED, MIXED, COMPLETING, PLANNED (busy/about to
# be busy), IDLE, CLOUD, POWERING_UP, POWER_UP, RESUME, DYNAMIC_*.
# POWERED_DOWN is only a problem for non-CLOUD nodes; idle cloud nodes that
# are powered down get resumed automatically when a job needs them.
unavailable=$(jq -r --arg part "$partition" '
    ["DOWN", "DRAIN", "FAIL", "ERROR", "MAINTENANCE", "NOT_RESPONDING",
     "UNKNOWN", "INVALID", "INVALID_REG", "FUTURE", "RESERVED", "BLOCKED",
     "REBOOT_REQUESTED", "REBOOT_ISSUED", "POWER_DOWN", "POWERING_DOWN",
     "POWER_DRAIN"] as $bad
    | .nodes[]
    | select($part == "" or ((.partitions // []) | index($part)))
    | select(
        any(.state[]; . as $s | $bad | index($s))
        or ((.state | index("POWERED_DOWN")) and ((.state | index("CLOUD")) | not))
      )
    | [ .name,
        (.state | join("+")),
        ((.partitions // []) | join(",")),
        (if (.reason // "") == "" then "-" else .reason end),
        (.reason_set_by_user // "" | if . == "" then "-" else . end),
        (if .reason_changed_at.set and .reason_changed_at.number > 0
           then (.reason_changed_at.number | strflocaltime("%Y-%m-%d %H:%M"))
           else "-" end)
      ]
    | @tsv
' <<<"$nodes_json") || { echo "ERROR: failed to parse node JSON" >&2; exit 2; }

down_parts=$(jq -r --arg part "$partition" '
    .partitions[]
    | select($part == "" or .name == $part)
    | select((.partition.state | index("UP")) | not)
    | [.name, (.partition.state | join("+"))]
    | @tsv
' <<<"$parts_json") || { echo "ERROR: failed to parse partition JSON" >&2; exit 2; }

status=0

if [[ -n $unavailable ]]; then
    status=1
    count=$(wc -l <<<"$unavailable")
    echo "Unavailable nodes: $count"
    echo
    { printf 'NODE\tSTATE\tPARTITIONS\tSET_BY\tSINCE\tREASON\n'
      # Reorder so the free-text reason is the last column.
      awk -F'\t' -v OFS='\t' '{print $1, $2, $3, $5, $6, $4}' <<<"$unavailable" | sort -V
    } | column -t -s $'\t'
else
    echo "Unavailable nodes: 0"
fi

if [[ -n $down_parts ]]; then
    status=1
    echo
    echo "Partitions not UP:"
    echo
    { printf 'PARTITION\tSTATE\n'; echo "$down_parts"; } | column -t -s $'\t'
fi

exit $status
