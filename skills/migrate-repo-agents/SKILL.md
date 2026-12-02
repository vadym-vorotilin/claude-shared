---
name: migrate-repo-agents
description: Plan or pilot a repository migration to shared instructions and skills for Claude Code, Codex, and Antigravity. Use when asked to make an existing repo work across coding agents or extend a multi-agent pilot to another repo.
---

# Migrate a repository to multiple coding agents

Use the user's selected clients and rollout scope. A request for a plan calls for inspection and a proposal. For implementation, use an isolated branch or worktree and preserve existing local changes. Determine the Git root for every checkout you touch. An umbrella folder can contain independent repos with separate branches, instruction discovery, and PRs.

## Inventory and choose a pilot

- Read existing agent guides, skill entry points and resources, hook and tool configuration, ignore rules, and setup or migration scripts. Check tracked files and the specific ignored locations the migration would claim. When linked worktrees or standalone clones are part of the workflow, inspect those launch paths too.
- Verify discovery paths and feature support against installed client versions and official docs. Identify personal skills that shadow project names, hardcoded machine paths, missing tools, and client-specific frontmatter or tool calls.
- Start with a small, read-only skill and one repo-local workflow. Keep production, deployment, and reporting integrations for later if their required tools or permissions differ by client.

## Implement the shared layout

- Keep durable project rules in an `AGENTS.md` at each owning Git root. When Claude is in scope, keep a thin `CLAUDE.md` that imports `@AGENTS.md` and retains Claude-only instructions. When the umbrella repo is in scope, tell agents in its guide to read the owning repo's guide when crossing a Git boundary.
- Use one maintained body and resource directory per portable skill. Select entry points for the clients in scope. Use `.agents/skills/<name>/SKILL.md` for Codex and Antigravity when supported. Use a small `.claude/skills/<name>/SKILL.md` entry for Claude when it shares the portable body. Give each pointer an unambiguous path and say how to resolve resources. Preserve old executable paths with forwarding scripts when callers rely on them. Keep provider-native hooks and settings where their clients expect them.
- Keep user skills, authentication, and machine-specific tool setup outside the project. If user-skill installation is in scope, make cross-client installs opt-in and previewable. Use an existing installer such as `install-user-skills.sh` if available. Test in a temporary home. Preserve existing directories and links, including conflicts that appear while installing.
- If the repo already has a handoff workflow, reuse it. A handoff should identify the repo, worktree, starting commit, scope, and checks. Keep the result path accessible with the narrowest necessary permissions. Test that the receiver enters the intended worktree and that a stale starting commit is surfaced.

## Check rollout and verify

- Before adding paths that were ignored in existing checkouts, reproduce an update from the old baseline with personal files in those paths. Use a disposable checkout of the owning repo at the pre-migration commit. Fetch its actual upstream or selected rollout branch and verify the target contains the migration. Where supported, test `git merge --ff-only --no-overwrite-ignore <rollout-ref>`. Verify that a collision leaves HEAD and personal files intact, then remove the test collision and confirm the merge reaches the intended commit. If older tooling uses an unprotected update, put the safe first-update instructions somewhere users can see before pulling. Use that protection in update scripts and their retry instructions, where applicable.
- If there is a migration or undo script, exercise it against fresh directories, personal guides, conflicting files, and symlinked skill directories. Verify both the destination and the symlink target after a refusal or undo. Keep links whose behavior you can preserve and fail before mutation on unsupported layouts.
- Check each intended client from the owning repo root and a linked worktree. Include an umbrella root when present. Verify the loaded guide, visible skill, and correct resource paths. For handoff, test actual task and result flow when live sessions are available. Report file checks, stub tests, and live client results distinctly.
- Before publishing a public branch, inspect the exact diff and included commits for secrets, internal project references, private configuration, transcripts, and machine-specific paths. If the repo or user requires a local grill review, have an independent reviewer apply the repo’s review criteria locally to that exact head before pushing. In claude-shared, adapt the grill-review criteria locally before publication and use `/grill-review` on the PR once authorized and opened. Fix and re-review changed commits under the repo's workflow. Publish only within the user's authorization.
