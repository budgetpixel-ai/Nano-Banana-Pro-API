#!/usr/bin/env bash
# Generate with Nano Banana Pro through the BudgetPixel API with curl + jq: quote, start, poll, download.
#   export BUDGETPIXEL_API_KEY=bpx_live_...      # https://budgetpixel.com/developers
#   ./generate.sh "your prompt"
set -euo pipefail
: "${BUDGETPIXEL_API_KEY:?Set BUDGETPIXEL_API_KEY (create a key at https://budgetpixel.com/developers)}"
API="https://api.budgetpixel.com/v1"
PROMPT="${1:?Usage: ./generate.sh \"your prompt\"}"
AUTH="Authorization: Bearer $BUDGETPIXEL_API_KEY"

BODY=$(jq -n --arg prompt "$PROMPT" '{prompt: $prompt, size: "2K", aspect_ratio: "1:1"}')

echo "Price: $(curl -sf -X POST "$API/cost" -H "$AUTH" -H "Content-Type: application/json" \
  -d "$(jq -c '. + {model: "nano-banana-pro"}' <<<"$BODY")" | jq -r .credits) credits"

ID=$(curl -sf -X POST "$API/images/nano-banana-pro" -H "$AUTH" -H "Content-Type: application/json" -d "$BODY" | jq -r .id)
echo "Job $ID started"

while :; do
  sleep 3
  JOB=$(curl -sf "$API/images/$ID" -H "$AUTH")
  STATUS=$(jq -r .status <<<"$JOB")
  echo "  $STATUS"
  case "$STATUS" in
    succeeded) break ;;
    failed|timeout) echo "Job $STATUS (failed jobs are not charged)"; exit 1 ;;
  esac
done

jq -r '.images[] | "\(.position) \(.url)"' <<<"$JOB" | while read -r POS URL; do
  curl -sfL -o "nano-banana-pro-$POS.png" "$URL"
  echo "Saved nano-banana-pro-$POS.png"
done
