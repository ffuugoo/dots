#!/bin/zsh

# Print review threads and review bodies of a GitHub PR as plain text.
#
# Usage: threads.sh [<pr-number-or-url>] [--all]
#
# By default prints unresolved threads and reviews that are not hidden.
# With --all, also prints resolved threads and hidden reviews.

set -euo pipefail

function main {
  declare all=false pr=''

  for arg in $@; do
    case $arg in
      --all) all=true ;;
      *) pr=$arg ;;
    esac
  done

  declare -a target=( $(gh pr view $pr --json number,url --jq '.number, .url') )
  declare number=${target[1]} url=${target[2]}
  declare repo=${${url#https://github.com/}%/pull/*}

  print "# PR #$number $url"
  query ${repo%/*} ${repo#*/} $number | format $all
}

function query {
  gh api graphql -F owner=$1 -F name=$2 -F number=$3 -f query='
    query($owner: String!, $name: String!, $number: Int!) {
      repository(owner: $owner, name: $name) {
        pullRequest(number: $number) {
          headRefOid
          reviewThreads(first: 100) {
            nodes {
              id isResolved isOutdated path line originalLine
              comments(first: 50) {
                nodes { id databaseId author { login } createdAt body }
              }
            }
          }
          reviews(last: 30) {
            nodes { id databaseId author { login } state submittedAt isMinimized body }
          }
        }
      }
    }'
}

function format {
  jq -r --argjson all $1 '
    def clean:
      gsub("<!--[\\s\\S]*?-->|<picture>[\\s\\S]*?</picture>"; "")
      | gsub("\n{3,}"; "\n\n") | ltrimstr("\n") | rtrimstr("\n");
    def comment: "--- \(.databaseId) \(.author.login) \(.createdAt) \(.id)\n\(.body | clean)";

    .data.repository.pullRequest
    | "head \(.headRefOid)",
      (.reviewThreads.nodes[]
       | select($all or (.isResolved | not))
       | "\n## Thread \(.id) \(.path):\(.line // .originalLine)"
         + (if .isResolved then " [resolved]" else "" end)
         + (if .isOutdated then " [outdated]" else "" end),
         (.comments.nodes[] | comment)),
      (.reviews.nodes[]
       | select(($all or (.isMinimized | not)) and (.body | clean) != "")
       | "\n## Review \(.id) \(.databaseId) \(.author.login) \(.state) \(.submittedAt)"
         + (if .isMinimized then " [hidden]" else "" end)
         + "\n\(.body | clean)")
  '
}

main $@
