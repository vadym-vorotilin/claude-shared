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
tool exposes model and reasoning effort, set them directly. Where the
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

Use the native delegation tool if the current session offers one. Select
the model and effort there if supported. For a separate session, inspect
`agy models` for the account's available models, then use the CLI's
`--model` and `--effort` controls and the workspace sandbox appropriate to
the brief. Keep production write access and approval settings under the
user's control. Use a faster available model for locating work and a
stronger available model for a merge-gating review.

## A required control is unavailable

When a tool cannot set an effort or model, say what it controls. If that
prevents meeting a required review standard, use a separately configured
reviewer session or leave the review pending. A serial pass in the
implementing session counts as a self-check.
