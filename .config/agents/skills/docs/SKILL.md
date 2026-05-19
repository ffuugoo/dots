---
name: docs
description: >-
  Use when looking up reference documentation for installed tools, languages,
  libraries, or services, including Zed, Sublime Text, Sublime Merge, Ghostty,
  GitHub, Playwright, Rust, rust-analyzer, Qdrant, and Acorn. Covers manpages,
  web-hosted and GitHub-hosted docs.
---

# Docs 👩‍⚕️

How to fetch documentation from different sources.

## Manpages

Read local manpages with `man`. Set `MANWIDTH` for wider output and pipe through `col -bx`
to strip backspace overstrike.

```zsh
MANWIDTH=100 man <page> | col -bx
```

## Web Pages

To answer a question about a page, use the `WebFetch` tool,
or the `web-fetch` agent when the tool isn't available.
Both answer from the page instead of returning it verbatim.
To read the exact text, fetch the page with `curl`
and convert HTML to GitHub-flavored Markdown with `pandoc`.

```zsh
curl -sL <url> | pandoc --from html --to gfm --wrap none
```

## GitHub-Hosted Docs

Use `gh api` to browse files and directories in a remote repository without cloning it locally.

List single directory contents:

```zsh
gh api repos/<owner>/<repo>/contents/<dir> --jq '.[].path'
```

Recursively scan the whole file tree:

```zsh
gh api repos/<owner>/<repo>/git/trees/HEAD?recursive=1 \
  --jq '.tree[] | select(.path | test("^docs/.*\\.mdx?$")) | .path'
```

Read a single file as raw content:

```zsh
gh api repos/<owner>/<repo>/contents/<file> \
  -H 'Accept: application/vnd.github.raw'
```

Or fetch raw URL directly. Raw URLs avoid base64 decoding and rate-limit weight of API calls.

```zsh
curl -sL https://raw.githubusercontent.com/<owner>/<repo>/HEAD/<file>
```


## Reference Links

Where to find documentation for specific tools, languages, and services.

### Zed

- [Docs](https://github.com/zed-industries/zed/tree/main/docs/src)
- [Index](https://github.com/zed-industries/zed/blob/main/docs/src/SUMMARY.md)

### Sublime Text

- [Docs](https://www.sublimetext.com/docs/)

- [Community Docs](https://github.com/sublimetext-io/docs.sublimetext.io/tree/master/docs)
- [Community Docs Index](https://github.com/sublimetext-io/docs.sublimetext.io/blob/master/docs/.vitepress/config.ts)

- [Sublime LSP Docs](https://github.com/sublimelsp/LSP/tree/main/docs)
- [Sublime LSP Docs Index](https://github.com/sublimelsp/LSP/blob/main/docs/mkdocs.yml)

### Sublime Merge

- [Docs](https://www.sublimemerge.com/docs/)

### Ghostty

- `ghostty(1)` and `ghostty(5)` manpages

- [Docs](https://github.com/ghostty-org/website/tree/main/docs)
- [Index](https://github.com/ghostty-org/website/blob/main/docs/nav.json)

### GitHub

- [Docs](https://docs.github.com/llms.txt)

### Playwright

- `playwright-cli --help` and `playwright-cli --help <command>`

- [CLI Docs](https://github.com/microsoft/playwright.dev/tree/main/agent-cli)
- [CLI Docs Index](https://github.com/microsoft/playwright.dev/blob/main/sidebarAgentCli.js)
- [CLI Command Reference](https://github.com/microsoft/playwright.dev/blob/main/agent-cli/capabilities.mdx)
- [CLI Reference Guides](https://github.com/microsoft/playwright-cli/tree/main/skills/playwright-cli/references)

- [Page API Reference](https://github.com/microsoft/playwright/blob/main/docs/src/api/class-page.md) for `run-code` snippets

### Rust

- [Rust Reference](https://github.com/rust-lang/reference/tree/master/src)
- [Rust Reference Index](https://github.com/rust-lang/reference/blob/master/src/SUMMARY.md)

- [Rustonomicon](https://github.com/rust-lang/nomicon/tree/master/src)
- [Rustonomicon Index](https://github.com/rust-lang/nomicon/blob/master/src/SUMMARY.md)

### rust-analyzer

- [Docs](https://github.com/rust-lang/rust-analyzer/tree/master/docs/book/src)
- [Index](https://github.com/rust-lang/rust-analyzer/blob/master/docs/book/src/SUMMARY.md)

### Qdrant

Prefer the `qdrant-docs` MCP tools (`search_docs`, `get_page`) when they are available.

- [Docs](https://qdrant.tech/documentation/index.md)
- [API Reference](https://api.qdrant.tech/llms.txt)

### Acorn

- [Docs](https://flyingmeat.com/acorn/docs/)
