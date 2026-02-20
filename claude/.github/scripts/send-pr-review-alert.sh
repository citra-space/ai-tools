#!/usr/bin/env bash
# Send Slack notification when AI creates a PR for a bug fix.
# Expected environment variables: SLACK_AI_PR_WEBHOOK_URL, PR_URL, ISSUE_TITLE, ISSUE_NUMBER, ISSUE_URL

set -euo pipefail

if [ -z "${SLACK_AI_PR_WEBHOOK_URL:-}" ]; then
  echo "SLACK_AI_PR_WEBHOOK_URL not configured, skipping notification"
  exit 0
fi

TIME="$(date -Iseconds)"
WORKFLOW_URL="${GITHUB_SERVER_URL}/${GITHUB_REPOSITORY}/actions/runs/${GITHUB_RUN_ID}"

payload="$(
  jq -n \
    --arg issue_url "$ISSUE_URL" \
    --arg issue_number "$ISSUE_NUMBER" \
    --arg issue_title "$ISSUE_TITLE" \
    --arg pr_url "$PR_URL" \
    --arg time "$TIME" \
    --arg workflow_url "$WORKFLOW_URL" \
    '{
      text: ":robot_face: AI Bug Fix PR Ready for Review",
      blocks: [
        {
          type: "header",
          text: {
            type: "plain_text",
            text: ":robot_face: AI Bug Fix PR Ready for Review"
          }
        },
        {
          type: "section",
          fields: [
            {
              type: "mrkdwn",
              text: ("*Issue:*\n<\($issue_url)|#\($issue_number): \($issue_title)>")
            },
            {
              type: "mrkdwn",
              text: ("*Pull Request:*\n<\($pr_url)|View PR>")
            },
            {
              type: "mrkdwn",
              text: ("*Time:*\n\($time)")
            }
          ]
        },
        {
          type: "section",
          text: {
            type: "mrkdwn",
            text: "AI has analyzed and created a fix for this bug. Please review the PR and merge if appropriate."
          }
        },
        {
          type: "context",
          elements: [
            {
              type: "mrkdwn",
              text: ("<\($workflow_url)|View workflow run>")
            }
          ]
        }
      ]
    }'
)"

curl -X POST "$SLACK_AI_PR_WEBHOOK_URL" \
  -H 'Content-Type: application/json' \
  --data-binary "$payload"

echo "Slack notification sent successfully"
