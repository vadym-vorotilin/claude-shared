# Apply the task matrix in the current harness

Use the task row in [matrix.md](matrix.md). Map the tier to a model the
session or account offers. Report both the chosen setting and any inherited
setting. Keep the brief, permissions and independence requirement when
switching how a worker is launched.

## Claude Code

Use the matrix's Claude model aliases and pass `model` and `effort` to the
Agent tool. This skill explicitly requests setting the Agent tool's
`effort` for each dispatch. For Claude workflows, use the supported
`agent()` options.
Choose the agent type for the tools the worker needs.

## Codex

Use native subagents when the session permits delegation. If the dispatch
tool exposes model and reasoning effort, set them directly. If overrides
require a fresh context (`fork_turns: "none"` in tools that offer it), give
the worker a self-contained brief. If full context is essential, verify and
report the inherited settings. With configured agent roles, check the
available roles and choose one with the appropriate model and
`model_reasoning_effort`. For narrow evidence gathering, GPT-6 Luna can
fill the cheap tier when available. If selecting Luna explicitly, start
at `high` per Codex guidance. Use GPT-6.2 Sol for routine tool-using work
and the strongest suitable reasoning model for load-bearing review or
design (such as GPT-6.2 Astra). If a separate reviewer is required and native dispatch is
unavailable, use an independent session with the same brief and read-only
access.

See [Codex subagents](https://developers.openai.com/codex/subagents).

## Antigravity CLI

When the session exposes `invoke_subagent` with a `Model` selector, map
**cheap** to `flash_lite`, **mid** to `flash`, and **top** to `pro`. Use
`pro` for strongest-tier advice when the selector offers no stronger
option. Set the model explicitly and give the worker its role and scope.

If the tool schema offers no effort parameter, record the matrix effort as
a target and the applied effort as unavailable. Use a separate session
with effort set for work that requires an explicit setting. If no such
session is available, report that work pending. A native reviewer can
provide independent feedback while the required review remains pending.

For a separate session, check `agy models` for the account's available
models. Use the CLI's `--model` and `--effort` controls and the sandbox
appropriate to the brief.

## A required control is unavailable

When a tool cannot set an effort or model, say what it controls. If that
prevents meeting a required review standard, use a separately configured
reviewer session or leave the review pending. A serial pass in the
implementing session counts as a self-check.
