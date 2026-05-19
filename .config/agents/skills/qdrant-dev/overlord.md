# Overlord 😈

Overlord (https://overlord.qdrant.tech) is Qdrant's shared code review and development
board. An AI agent reviews every PR that a watch picks up, and people ask it follow-up
questions in threads next to the code. It can read code, run tests and benchmarks, and
write and push commits when asked. Projects hold tasks that aren't PRs; the agent works on
them with several repositories checked out. Source and README:
https://github.com/qdrant/overlord.

## API Docs

- Guide: https://overlord.qdrant.tech/api/docs (Markdown: concepts and request bodies for
  common tasks). Fetch it first, it's short.
- Endpoint list: https://overlord.qdrant.tech/api/openapi.json (request bodies are not
  typed there)

## Token

The user gives an `ovl_…` token in chat. It acts as the user. Keep it off command lines:
write `Authorization: Bearer ovl_…` to a header file in the scratchpad with the Write tool,
make it mode 600, and pass it with `curl -H @file`:

```sh
chmod 600 "$HDR"
curl -sS -H @"$HDR" https://overlord.qdrant.tech/api/me
```

## URLs

- `/r/{review}` is a review (a board card): a PR or a project task
- `/r/{review}/t/{thread}` is a thread in that review. The thread id is the id of the
  thread's first message, and replies are messages with `parent_id` set to it.

## Reading and Writing

Read with GET only, unless the user asks for more. These POSTs change state the user sees:
`/api/reviews/{id}/seen`, `/api/threads/{id}/view` and `/api/messages/{id}/view`.

Posting a message starts an agent run as the user, and every run costs money (shown next to
each answer). Show the user the exact text and get approval before posting. Omit `model`
and `effort` to keep the thread's defaults.

## Examples

Read a thread and its latest answer:

```sh
curl -sS -H @"$HDR" https://overlord.qdrant.tech/api/reviews/1301 > r.json

# messages of thread 8798, with role and status (running, done, ...)
jq -r '.messages[] | select(.id == 8798 or .parent_id == 8798)
       | "\(.id) \(.role) \(.status)"' r.json

# the answer is the last "text" part of the last assistant message
jq -r '[.messages[] | select(.parent_id == 8798 and .role == "assistant")] | last
       | [.parts[] | select(.t == "text")] | last | .v' r.json
```

In `parts`, tool calls have `t: "tool"`, the tool's `name`, and the input in `v`.

Reply in a thread. Write the text to a file first, so shell quoting can't break it:

```sh
jq -n --rawfile text reply.md '{text: $text, parent_id: 8798}' > reply.json
curl -sS -X POST -H @"$HDR" -H 'Content-Type: application/json' \
  --data @reply.json https://overlord.qdrant.tech/api/reviews/1301/messages
# -> {"thread": 8798}
```

The answer is written in the background. Poll `GET /api/reviews/{id}` until the new
assistant message is no longer `running`.
