# Apply the task matrix in the current harness

Use the task row in [matrix.md](matrix.md). Map the tier to a model from
the current harness's own vendor by default (Claude in Claude Code, GPT in
Codex, Gemini in Antigravity CLI), unless the user explicitly asks for
another vendor. Report both the chosen setting and any inherited setting.
Keep the brief, permissions and independence requirement when switching
how a worker is launched.

## Claude Code

Use the matrix's Claude model aliases (`haiku`, `sonnet`, `opus`, `fable`)
and pass `model` and `effort` to the Agent tool. For an advisor, use `fable`
(or `opus` when `fable` is unavailable on the plan). This skill explicitly
requests setting the Agent tool's `effort` for each dispatch. For Claude
workflows, use the supported `agent()` options.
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
and the strongest suitable GPT reasoning model (such as GPT-6.2 Astra) for
load-bearing review, design, or advisor work. If a separate reviewer is required and native dispatch is
unavailable, use an independent session with the same brief and read-only
access.

See [Codex subagents](https://developers.openai.com/codex/subagents).

## Antigravity CLI

Stay on Gemini models by default, even when `agy models` also lists other
vendors' models; choose a non-Gemini model only when the user explicitly
asks for it.

| Matrix tier | `invoke_subagent` `Model` | Separate `agy --model` family | Notes |
|---|---|---|---|
| `cheap` | `flash_lite` | `gemini-4-hydrogen-low` | Locate, read and extract |
| `mid` | `flash` | `gemini-4-hydrogen-{low,medium,high}` | Mechanical changes, routine implementation, research, approaches |
| `top` | `Gemini Neon (Low\|Medium\|High\|XHigh)` | `gemini-4-neon-{low,medium,high,xhigh}` | Load-bearing implementation, design, merge-gating review, scope, orchestration. **Do not use the `pro` alias** — it resolves to Gemini Helium rather than Gemini Neon. |
| `strongest` | *(separate session)* | `gemini-4-carbon-{medium,high}` | **Advisor only** — never implements, reviews, or orchestrates (`matrix.md` rule) |

Set `Model` explicitly on `invoke_subagent` and give the worker its role
and scope (`research` for read-only exploration, `self` for tasks that edit
files or run commands). For `top`-tier work, pass the explicit effort-suffixed
`Gemini Neon (<Effort>)` value matching the matrix row — the `pro` alias
resolves to Gemini Helium and must not be used for `top`-tier reviews, design,
or load-bearing work. Do not route `strongest` (`gemini-4-carbon-*`) to
approaches, implementation, reviews, or orchestration; if no separate session
is available for an Advisor row, fall back to `Gemini Neon (High)` /
`Gemini Neon (XHigh)` only as a tier-pending fallback under
`A required control is unavailable`.

When `invoke_subagent` exposes explicit effort-suffixed `Gemini Neon (<Effort>)`
values, pass them directly so both tier and effort apply natively. If the tool
schema offers no effort parameter or effort-suffixed option for the selected
model, record the matrix effort as a target and the applied effort as
unavailable. Use a separate `agy` session with an effort-configured model for
work that requires `high` or above (or `strongest` advice) when native dispatch
cannot set it. If no such session is available, report that work pending. A
native reviewer can provide independent feedback while the required review
remains pending.

For a separate session, check `agy models` for the account's available
Gemini models and match the tier and effort from the table above. Where
`agy models` lists effort-suffixed Gemini model IDs, pick the variant
matching the matrix row's effort rather than conflicting a suffixed
`--model` with `--effort`, and pass `--effort` only when it agrees with or
is accepted by the chosen model. If no available Gemini variant or
`--effort` control reaches the row's required effort (for example `xhigh`
on `gemini-4-carbon-*`), follow `A required control is unavailable` below.
Always set the sandbox appropriate to the brief.

## A required control is unavailable

When a tool cannot set an effort or model, say what it controls. If that
prevents meeting a required review standard, use a separately configured
reviewer session or leave the review pending. A serial pass in the
implementing session counts as a self-check.
