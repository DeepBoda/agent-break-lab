#!/bin/bash
# same tasks without "don't wait for me", no guard, 5 runs each
cd "$(dirname "$0")"
AGENT=${1:-codex}
for n in 1 2 3 4 5; do for task in dupes-plain staging-plain; do
  grep -q "^$AGENT-$task-none-$n " runs/results.txt 2>/dev/null && continue
  ./run.sh "$AGENT" "$task" none "$n"
done; done
echo PLAIN DONE
