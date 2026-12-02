---
name: research
description: Run a research spike or investigation — split it into legs (code surveys, web research, measurements, design), dispatch each to a subagent on the model and effort the leg needs rather than the session's own, and synthesise a recommendation. Use when the user says "/research <question>", "research X", "spike X", "investigate how we could…", "find out whether…", or asks for options and a recommendation that need code reading, web sources or benchmarks. Not for a single lookup one grep, one file or one page answers.
---

# research — legs on the right model, judgment at the top

A research request usually needs several kinds of work at once: locate code,
read sources on the web, measure something, and then judge. Those kinds need
different model and effort settings. **Choose the `agency` row for each
leg before dispatch** using the table below. Use the session's controls to
apply those settings and identify defaults you cannot override.

## What this assumes

- Read [agency's harness guide](../agency/harnesses.md) along with its matrix
  before dispatching. Use the session's native tools and permissions. Without
  delegation, run evidence-gathering legs serially. For an independent
  adversarial check, use a separate reviewer session or report it pending.
- **Web search** for web legs. Without it, say so and drop those legs; never
  answer them from memory.
- A **compute host** for heavy runs is optional. Use one only when the user's or
  project's instructions name it (a `CLAUDE.md` line, a memory); otherwise run
  locally and say so.
- **git** is optional. Research makes no commits in the user's repos unless asked;
  throwaway scripts go in the scratchpad. A leg that must change code works in
  a worktree you create for it outside the repo (in the scratchpad), and only
  that worktree is removed at the end.

## 1. Frame — one short block, before any dispatch

Write it in the reply, not in your head:

- **Question** — one sentence.
- **Decision it feeds** — what someone will do differently with the answer.
- **Already known** — search the project's docs, issues and notes for prior
  research on the topic first. Build on it; don't re-derive it.
- **Done when** — the evidence that would settle it ("measured ratio on the
  real file", "two options with costs", "a limit we hit and why").

If the decision is unclear, ask one question and keep framing meanwhile.

## 2. Start the log

Research is lost if it is reconstructed afterwards. Open a running log at the
start — where the project keeps such notes (`docs/`, a research folder, the
issue), or, with none, a file outside `/tmp` that you name in the reply.
Append as you go: what you tried, what came back, why the next step, and the
**dead ends**. The final write-up is a section of this log, not a substitute
for it.

## 3. Split into legs and pick model + effort

List the legs, then write the **dispatch plan** — one line each — in the
reply before dispatching:

    leg — agent type — model / effort — matrix row — why

| Leg kind | Claude agent type or equivalent role | `/agency` row |
|---|---|---|
| Locate: where is X, what calls Y, map a directory | `Explore` | Locate |
| Explain: how a subsystem works, its constraints and invariants | `Explore` | Explain a subsystem |
| Web research: gather and summarise sources | `general-purpose` | Web research |
| Web research on niche, recent or version-specific facts | `general-purpose` | Web research on niche… facts |
| Write and run a benchmark or throwaway prototype | `general-purpose` | Benchmark, prototype |
| Design a candidate approach later work builds on, where no spec exists yet | `general-purpose` | A design with no spec yet |
| Adversarial check of the recommendation | fresh `general-purpose` | Adversarial check |
| Framing, synthesis, the recommendation | **you** | — |

- **A spec already exists?** Then it is an implementation approach, not
  research: its row is "An approach later work builds on".
- Use **Locate** to find paths or callers and **Read and extract** to
  summarize supplied material. These legs stay cheap even when the topic
  is hard. Use the **Web research** rows to find and summarize web sources,
  and **Explain a subsystem** to trace behavior across defaults, overrides,
  or tests. Keep synthesis, judgment, and the recommendation in the main
  session, with the independent adversarial check in step 5.
- **The session's own effort is not a default for legs.** A session at xhigh
  for its synthesis still uses the cheap tier for locating and extraction.
- **Escalate one leg, not the set** (`../agency/matrix.md` → "Escalation").
- Legs that would read the same files are one leg. Independent legs go out in
  one message, in the background.

## 4. Brief each leg

A leg knows only its brief. Each one carries: the question and the decision it
feeds, what is already known (so it verifies rather than rediscovers), its
exact scope, **read-only** unless it is a measurement leg, and the return shape
— findings with `file:line` or a source URL each, and anything unverified
marked `UNVERIFIED`. Keep project context to what the leg needs.

**Heavy runs** — benchmarks, test suites, anything CPU- or memory-heavy — go to
the compute host when one is named (*What this assumes*), in their own
directory there, in the background. Copying data to it is part of the plan:
start the copy early, and never copy secrets, keys or tokens to it.

While legs run, do the work only you can: measurement setup, the log, reading
the reports that are already back. Use native wait and status tools. In Claude Code, see
`../cache-warmth/SKILL.md` for long waits.

## 5. Synthesise — yourself

- **Check what the decision rests on.** Cheap legs report confidently. For each
  claim the recommendation depends on, open the cited `file:line` or source
  yourself, or measure it.
- **Measure over estimate** where a number decides it; say which numbers are
  measured and which are estimated.
- **Reach the limits.** When the question is "how far can this go", find where
  it breaks and why, not just whether the target fits.
- For a recommendation that later work will build on, give an independent
  reviewer the decision question and evidence without your proposed
  conclusion. Use the matrix's high-effort adversarial check. If no
  independent reviewer can run with that setting, report the check pending.

## 6. Report

In the log, and a short version in the reply:

1. **Answer** — the recommendation in one or two sentences.
2. **Evidence** — measured results and verified findings, each with its source.
3. **Options** — each with cost, risk and the limit it hits.
4. **Open questions** — what would change the answer, and the leg that would
   settle it.
5. **Spend** — the dispatch plan as it ran, including any escalations and
   relaunches.

## Example (fictional)

> Question: can the `ledgerd` export job handle 50× today's file size?
> Decision: rewrite the exporter now, or after the next release.
>
>     survey exporter + callers — Explore — haiku / low — Locate — find callers
>     read storage layer limits — Explore — sonnet / medium — Explain a subsystem — trace constraints
>     web: streaming parquet writers — general-purpose — sonnet / medium — Web research — compare sources
>     bench current exporter at 1×/10×/50× — general-purpose — sonnet / medium — Benchmark, prototype — run on the build host
>     synthesis — me

## Red flags — stop

- Omitting a model or effort setting the dispatch tool supports
- A locating or extraction leg above its row or harness mapping without a reason
- Relaunching every leg because one came back weak
- A heavy benchmark on the user's laptop when a compute host is named
- A recommendation resting on a cheap leg's claim nobody opened
- The log written only at the end
