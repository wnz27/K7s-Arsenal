#!/bin/sh
set -eu

MODE="archive"
TARGET_ID=""

while [ "$#" -gt 0 ]; do
  case "$1" in
    --check)
      MODE="check"
      shift
      ;;
    --id)
      if [ "$#" -lt 2 ]; then
        echo "error: --id requires a conversation ID" >&2
        exit 2
      fi
      TARGET_ID="$2"
      shift 2
      ;;
    -h|--help)
      echo "Usage: archive_conversation.sh [--check] [--id <conversation-id>]"
      exit 0
      ;;
    *)
      echo "error: unknown argument: $1" >&2
      exit 2
      ;;
  esac
done

LS_ADDR="${ANTIGRAVITY_LS_ADDRESS:-}"
CSRF="${ANTIGRAVITY_CSRF_TOKEN:-}"
CID="${TARGET_ID:-${ANTIGRAVITY_CONVERSATION_ID:-}}"

if [ -z "$LS_ADDR" ]; then
  echo "error: ANTIGRAVITY_LS_ADDRESS is not set" >&2
  exit 1
fi
if [ -z "$CSRF" ]; then
  echo "error: ANTIGRAVITY_CSRF_TOKEN is not set" >&2
  exit 1
fi
if [ -z "$CID" ]; then
  echo "error: ANTIGRAVITY_CONVERSATION_ID is not set" >&2
  exit 1
fi

case "$CID" in
  *[!A-Za-z0-9_-]*)
    echo "error: invalid conversationId format: $CID" >&2
    exit 1
    ;;
esac

if [ "$MODE" = "check" ]; then
  URL="http://${LS_ADDR}/product.v1.ConversationService/GetConversation"
  BODY="{\"conversationId\":\"${CID}\"}"
else
  URL="http://${LS_ADDR}/product.v1.ConversationService/UpdateConversation"
  BODY="{\"conversationId\":\"${CID}\",\"annotations\":{\"archived\":true}}"
fi

RESP_FILE="$(mktemp)"
trap 'rm -f "$RESP_FILE"' EXIT HUP INT TERM

CURL_RC=0
HTTP_CODE="$(
  curl --noproxy '*' --connect-timeout 5 --max-time 15 -sS \
    -o "$RESP_FILE" -w '%{http_code}' \
    -X POST "$URL" \
    -H "Content-Type: application/json" \
    -H "Connect-Protocol-Version: 1" \
    -H "x-antigravity-csrf-token: ${CSRF}" \
    -d "$BODY"
)" || CURL_RC=$?

if [ "$CURL_RC" -ne 0 ]; then
  echo "error: curl failed (exit ${CURL_RC}) reaching ${LS_ADDR} (loopback may be blocked by sandbox)" >&2
  exit "$CURL_RC"
fi

if [ "$HTTP_CODE" != "200" ]; then
  echo "error: ConversationService returned HTTP ${HTTP_CODE}" >&2
  cat "$RESP_FILE" >&2
  echo "" >&2
  exit 1
fi

if [ "$MODE" = "check" ]; then
  echo "ok: GetConversation succeeded for ${CID}"
  exit 0
fi

if grep -Eq '"archived"[[:space:]]*:[[:space:]]*true' "$RESP_FILE"; then
  echo "ok: archived=true conversationId=${CID}"
  exit 0
fi

echo "error: UpdateConversation returned HTTP 200 but archived=true was not confirmed" >&2
cat "$RESP_FILE" >&2
echo "" >&2
exit 1
