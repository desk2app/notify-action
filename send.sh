#!/usr/bin/env bash
# desk2app notify: one push notification, or an approval request that waits for a Face ID decision.
set -euo pipefail
link="${D2A_LINK:-$RUN_URL}"
payload=$(python3 - <<'P'
import json, os
d = {"title": os.environ["D2A_TITLE"], "body": os.environ.get("D2A_BODY", ""), "deepLink": os.environ.get("D2A_LINK") or os.environ["RUN_URL"]}
if os.environ.get("D2A_USER"): d["userId"] = os.environ["D2A_USER"]
if os.environ.get("D2A_APPROVAL") == "true":
    d["actions"] = [{"id": "approve", "label": os.environ.get("D2A_OK") or "Approve"}, {"id": "reject", "label": os.environ.get("D2A_NO") or "Reject", "destructive": True}]
print(json.dumps(d))
P
)
endpoint=notifications; [ "$D2A_APPROVAL" = "true" ] && endpoint=approvals
res=$(curl -sS --fail-with-body -X POST "$D2A_URL/v1/$endpoint" -H "Authorization: Bearer $D2A_KEY" -H "Content-Type: application/json" -d "$payload")
id=$(echo "$res" | python3 -c 'import sys,json; print(json.load(sys.stdin)["id"])')
echo "id=$id" >> "$GITHUB_OUTPUT"
echo "desk2app: sent $endpoint $id"
[ "$D2A_APPROVAL" = "true" ] || exit 0
deadline=$(( $(date +%s) + ${D2A_TIMEOUT:-20} * 60 ))
while [ "$(date +%s)" -lt "$deadline" ]; do
  r=$(curl -sS "$D2A_URL/v1/approvals/$id" -H "Authorization: Bearer $D2A_KEY")
  status=$(echo "$r" | python3 -c 'import sys,json; print(json.load(sys.stdin).get("status",""))')
  if [ "$status" != "pending" ]; then
    decision=$(echo "$r" | python3 -c 'import sys,json; print(json.load(sys.stdin).get("decision") or "")')
    echo "decision=$decision" >> "$GITHUB_OUTPUT"
    echo "desk2app: $status ($decision)"
    [ "$decision" = "approve" ] && exit 0 || exit 1
  fi
  sleep 15
done
echo "desk2app: no decision within ${D2A_TIMEOUT} minutes"; exit 1
