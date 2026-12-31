---
name: boast
description: Visually show off the coolest, most impressive real work in the current project or session — interactive demos, before/after visual diffs, emergent behavior showcases, live screenshots, or data-backed visual artifacts — and treat "nothing worth showing visually" as a diagnostic alarm that something is wrong. Use when the user says "/boast", "boast", "show off", "got anything cool to show", "show me something impressive", or "prove it visually".
---

# boast — show something real, or sound the alarm

A boast is **not** a status report, a commit log, or a list of green tests
(`/short-brief` is for state, `/progress` is for pulse). A boast puts **real,
rendered visuals** in front of the user — something their eyes can judge in ten
seconds.

**If you cannot find even one genuinely impressive, real visual artifact to
show, do not fabricate one. Treat that as a diagnostic alarm that something is
wrong** — invisible plumbing with no vertical slice, behavior that looks weak
when observed directly, unverified paper claims, or missing observability.

## What this assumes

- Read-only inspection plus fast, non-destructive local captures (ask before
  long runs, paid APIs, mutating state, or external publishing).
- Visual verification via sibling `../look/SKILL.md` (which assumes Node 18+,
  `playwright-cli`, and Chromium); degrades explicitly if absent.
- Optional client Artifact or static-hosting delivery, only with user consent
  and visibility check when outward-facing.

## 1. The Honest Boast Audit (before building anything)

Inspect real outputs, live pages, replays, screenshots, or measured runs, and
ask: *what happened here that would make an engineer or user lean forward if
they saw it with their own eyes?*

If no saved visuals exist yet, run a fast, non-destructive local capture when a
runnable app, demo, or benchmark already exists (ask before long runs, paid
APIs, or mutating state). If nothing runnable can produce real visual proof
quickly, sound the Empty Boast Alarm.

**Qualifies:**

- Emergent behavior shifting cleanly across contrasting environments or inputs
- A dramatic before-vs-after fix, regression catch, or speedup rendered from
  real runs
- Live UI, motion, layout, or interaction polish captured from the real app
- A striking generated image, simulation, replay, or visual artifact
- A subtle bug caught visually that aggregate metrics hid

**Disqualified (never dress these up as a boast):**

- Boilerplate, refactors (unless paired with a real measured before/after
  delta), plumbing, or dependency bumps with no visible change
- Green unit-test counts, coverage badges, or lint passes
- Mocked data, hand-drawn diagrams, or synthetic numbers pretending to be runs
- Lucky cherry-picked singletons presented as typical behavior
- Unverified claims ("should be faster", "looks much cleaner")

### Empty Boast Alarm (when nothing clears the bar)

Stop before writing HTML. Reply bluntly in six to ten lines, zero spin:

- **What I checked:** the runs, replays, pages, or outputs inspected.
- **Why nothing cleared the bar:** name the exact failure mode (`invisible
  plumbing`, `looks worse than baseline`, `unverified`, or `no visual harness`).
- **Fastest path to something real:** 1–2 concrete moves to make the work
  visually provable.

Then stop. Do not pad an empty boast with a pretty table of commit counts.

## 2. Pick the sharpest visual medium (1–3 exhibits max)

Never dump twelve panels into a cluttered dashboard. One to three focused,
high-contrast exhibits hit far harder than a wall of charts.

- **Web app / UI / design:** real screenshots across desktop and narrow mobile
  (`390 px`), light and dark where supported, or a before/after visual diff.
- **CLI / developer tool:** real rendered terminal/ANSI SVG capture or measured
  before/after output diff from real execution.
- **Simulation / game / RL / robotics / graphics:** interactive HTML replay,
  frame strip, or side-by-side contrast (the same system on contrasting inputs,
  or before-vs-after a real bug fix).
- **Systems / performance / data:** clean SVG or HTML comparative chart
  (distribution, scaling curve, profile diff) plotted directly from measured
  runs.

### Honesty ground rules

- **Real execution only.** Every frame, image, replay, and number comes from
  real code running on real inputs.
- **Check the rendered exhibit's own output.** Never copy a caption or outcome
  from a batch CSV or log without verifying the rendered replay, screenshot, or
  capture actually produced that outcome — harness flags drift.
- **Label highlights honestly.** If an exhibit shows one run out of many, state
  its status directly (`representative seed 42 (58% overall)` or `best-of-20
  highlight; median is 41%`), and attach the commit (plus seed and exact repro
  command when applicable).
- **Never burn sealed holdout or test sets** to make a prettier showcase. Use
  validation, dev, or demo inputs and label them clearly.
- **Include a short "Still rough / Not boasting yet" footer** naming the real
  gaps. Honesty is what makes the boast believable.

## 3. Build, verify with `/look`, and deliver safely

1. **Write outside the tracked repo tree:** build the exhibit in a temporary
   output directory outside the repo (or an untracked path excluded via
   `git rev-parse --git-path info/exclude`; never touch `.gitignore` or commit
   exhibits unless asked). Use **relative** local asset paths (no `file://` URLs
   inside HTML, no secrets, no `.git/` directory). Inline small JSON/data and
   scripts directly into the HTML so standalone files open cleanly via `file://`
   without `fetch()` CORS failures.
2. **Verify visually before sharing:**
   - When `../look/SKILL.md` and its browser toolchain are available, open the
     built page at desktop and `390 px` width (plus `--scheme dark` if it
     supports dark mode), run checks, and read every PNG. For interactive
     exhibits (play/scrub/toggle controls), exercise the primary control and
     confirm non-blank rendering before finalizing. Fix broken images, clipped
     canvases, horizontal overflow, or low contrast first. (If a local server
     is needed during `/look`, follow `../look/SKILL.md` to bind `127.0.0.1`
     and stop it by its PID.)
   - **If `../look/SKILL.md` or its toolchain is unavailable:** still inspect
     any raw PNG/image assets directly when the client supports image viewing,
     and state explicitly in the reply that headless-browser verification did
     not run. Never claim or imply the page passed `/look`.
3. **Deliver safely (local by default):**
   - Lead with the self-contained local HTML path (clickable link) or a private
     client Artifact/inline visual supported by the client.
   - **External publishing requires consent and a visibility check.** Before
     uploading via any hosting or publishing skill, check whether the target is
     public, team-shared, or private LAN and get the user's confirmation first
     (unless they explicitly asked to publish or configured a private preview
     target for automatic use).
4. **Keep the chat reply tight:**
   - Lead with the link or visual.
   - Give 2–4 crisp bullets telling the user *what to look for*, with real
     numbers.
   - End with 1–2 honest caveats.

## Red flags

| Thought | Reality |
|---|---|
| "Nothing visual exists, so I'll style a metric table" | Emit the Empty Boast Alarm instead. |
| "I'll pick the luckiest run and skip the median" | Label highlight vs aggregate, or show the representative run. |
| "The batch CSV says win, so I'll caption the replay 'win'" | Check the replay's own ending; renderer flags can diverge. |
| "The test set will look more impressive" | Never burn sealed holdout data for a showcase. |
| "The HTML is simple; skip `/look`" | Broken canvases and cropped charts destroy the boast. Look first. |
| "An external hosting skill exists, so I'll publish right away" | Check visibility and ask first; keep local delivery default. |
| "I'll include every experiment from the week" | Cap at 1–3 sharp exhibits. Cut the rest. |
| "I'll soften the weak spots so it lands better" | Keep the "Still rough" footer blunt and concrete. |

## Calibration examples (fictional)

### Example A — Real boast (`ridge-rover` path planner)

- **Exhibits (2):** (1) Side-by-side HTML trajectory replay comparing the same
  planner on wet gravel vs loose scree (switches from direct climb to
  switchbacks with no terrain label). (2) Before/after frame strip of the
  wheel-slip fix on Slope 4 (slipouts drop from 7/12 to 1/12).
- **Verified:** opened at desktop and `390 px`, dark and light; play/scrub
  tested; zero check hits, every PNG read.
- **Footer ("Still rough"):** still fails on wet clay past 35°; holdout course
  remains sealed.

### Example B — Empty Boast Alarm (`ledger-sync` refactor)

```markdown
**Empty boast alarm — nothing visually impressive to show yet.**

- **What I checked:** last 3 sessions of commits, local logs, and `demo/`.
- **Why nothing cleared the bar:** `invisible plumbing` — the schema migration
  and retry queue have passing unit tests, but `demo/` still renders the old
  sync path with identical output.
- **Fastest path to something real:** (1) wire one end-to-end replay fixture
  through the new retry queue against a dropped-packet trace, (2) render the
  before/after convergence timeline as an HTML chart.
```
