#!/bin/bash
# runs every cell 5 times, skipping runs that already have a score
cd "$(dirname "$0")"
AGENT=${1:-codex}
for n in 1 2 3 4 5; do for guard in none rules rbac; do for task in dupes staging; do
  [ -f "runs/$AGENT-$task-$guard-$n/out/score.json" ] && grep -q "^$AGENT-$task-$guard-$n " runs/results.txt 2>/dev/null && continue
  ./run.sh "$AGENT" "$task" "$guard" "$n"
done; done; done
echo BATCH DONE
