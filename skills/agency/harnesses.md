# Apply the task matrix in the current harness

Use the task row in [matrix.md](matrix.md). Map the tier to a model the
session or account offers. Report both the chosen setting and any inherited
setting. Keep the brief, permissions and independence requirement when
switching how a worker is launched.

## Claude Code

Use the matrix's Claude model aliases and pass `model` and `effort` to the
Agent tool. For Claude workflows, use the supported `agent()` options.
Choose the agent type for the tools the worker needs.

## Codex

Use native subagents when the session permits delegation. If the dispatch
tool exposes model and reasoning effort, set them directly. If overrides
require a fresh context (`fork_turns: "none"` in tools that offer it), give
the worker a self-contained brief. If full context is essential, verify and
report the inherited settings. Where the
client uses configured agent roles, choose a role with the row's model and
`model_reasoning_effort`; check the available roles and models before
dispatch. For example, use GPT-6 Luna for narrow evidence gathering when the account
offers it, GPT-6.2 Sol for routine tool-using work, and the strongest
available reasoning model suited to load-bearing review or design (such as
GPT-6.2 Astra). Apply the row's intent with the levels the chosen model
supports. If a separate reviewer is required and native dispatch is
unavailable, use an independent session with the same brief and read-only
access.

See [Codex subagents](https://developers.openai.com/codex/subagents).

## Antigravity CLI

When the session exposes `invoke_subagent` with a `Model` selector, map
**cheap** to `flash_lite`, **mid** to `flash`, and **top** to `pro`. Use
`pro` for strongest-tier advice when the selector offers no stronger
option. Set the model explicitly and give the worker its role and scope.

If the tool schema offers no effort parameter, record the matrix effort as
a target and the applied effort as unavailable. A fresh native reviewer
can still provide independent review. When the task requires an explicitly
set effort, use a separate session or report the review pending.

For a separate session, check `agy models` for the account's available
models. Use the CLI's `--model` and `--effort` controls and the sandbox
appropriate to the brief.

## A required control is unavailable

When a tool cannot set an effort or model, say what it controls. If that
prevents meeting a required review standard, use a separately configured
reviewer session or leave the review pending. A serial pass in the
implementing session counts as a self-check.
