# Apply the task matrix in the current harness

Use the task row in [matrix.md](matrix.md). Map the tier to a model from
the current harness's own vendor by default (Claude in Claude Code, GPT in
Codex, Gemini in Antigravity CLI), unless the user explicitly asks for
another vendor or the harness section notes a cross-vendor advisor option.
Report both the chosen setting and any inherited setting. Keep the brief,
permissions and independence requirement when switching how a worker is
launched.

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

Stay on Gemini models by default for execution and review, even when
`agy models` also lists other vendors' models; choose a non-Gemini model
only when the user explicitly asks for it, or for an Advisor row
(`strongest`) when Fable or Astra is available as noted below.

| Matrix tier | `invoke_subagent` `Model` | Separate `agy --model` family | Notes |
|---|---|---|---|
| `cheap` | `flash_lite` | `gemini-4-hydrogen-low` | Locate, read and extract |
| `mid` | `flash` | `gemini-4-hydrogen-{low,medium,high}` | Mechanical changes, routine implementation, research, approaches |
| `top` | `Gemini Neon ({Low,Medium,High,XHigh})` | `gemini-4-neon-{low,medium,high,xhigh}` | Load-bearing implementation, design, merge-gating review, scope, orchestration; prefer explicit options over `pro` |
| `strongest` | `Gemini Neon (XHigh)` *(Gemini fallback)* | `gemini-4-neon-xhigh` *(Gemini fallback)* | **Advisor only** — prefer Fable or Astra via an external Claude Code/Codex session or exposed option when available and permitted; otherwise `Gemini Neon (XHigh)` per `matrix.md`; never approaches, implementation, reviews, or orchestration |

Set `Model` explicitly on `invoke_subagent` and give the worker its role
and scope (`research` for read-only exploration, `self` for tasks that edit
files or run commands). When `invoke_subagent` exposes explicit
effort-suffixed model values (such as `Gemini Neon (<Effort>)`), pass the
value matching the matrix row directly so both tier and effort apply
natively. Do not rely on the `pro` alias for `top`-tier work when explicit
`Gemini Neon (<Effort>)` options are available: `pro` omits effort selection
and can resolve to a different model (such as Gemini Helium) rather than
Gemini Neon.

If the tool schema offers no effort parameter or explicit effort-suffixed
option for the required tier or effort (for example, `flash` at `high`, or
an account/version whose schema omits `Gemini Neon (<Effort>)`), record the
matrix tier/effort as a target and what native dispatch could not control as
unavailable. Use a separate session with an effort-configured model
for work that requires `top`, `strongest` advice (see below), or `high` and above when
native dispatch cannot set it; if no separate session is available, report
that work pending under `A required control is unavailable`. A native
reviewer can provide independent feedback while the required review remains
pending.

For an Advisor row (`strongest`), prefer Fable or Astra (via an external
Claude Code or Codex session, or an exposed Fable/Astra option when
available and permitted by the user), following that harness's section above
with a self-contained read-only brief. When staying on Gemini or when
neither Fable nor Astra is available, use `Gemini Neon (XHigh)`
(`gemini-4-neon-xhigh` in a separate `agy` session) as an independent
advisor fallback per `matrix.md` (when no strongest tier is available on
the plan, use `top`). If `XHigh` is unavailable on the account or schema,
fall back to the highest available `Gemini Neon` effort (such as
`Gemini Neon (High)`), and report any unmet effort requirement — or an
explicitly requested cross-vendor advisor that is unavailable — under
`A required control is unavailable`.

For a separate `agy` session, check `agy models` for the account's available
Gemini models and match the tier and effort from the table above. Where
`agy models` lists effort-suffixed Gemini model IDs, pick the variant
matching the matrix row's effort rather than conflicting a suffixed
`--model` with `--effort`, and pass `--effort` only when it agrees with or
is accepted by the chosen model. If no available Gemini variant or
`--effort` control reaches the row's required effort (for example, when an
account's model list omits an `xhigh` variant), follow `A required control
is unavailable` below. Always set the sandbox appropriate to the brief.

## A required control is unavailable

When a tool cannot set an effort or model, say what it controls. If that
prevents meeting a required review standard, use a separately configured
reviewer session or leave the review pending. A serial pass in the
implementing session counts as a self-check.
