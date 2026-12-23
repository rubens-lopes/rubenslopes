---
projectSlug: "ai-xp-flow"
lang: "en"
cardTitle: "AI Extreme Programming Flow"
title: "AI Extreme Programming Flow — Turning broken prose rules into hooks and CI gates for coding agents"
year: "2026"
dateLabel: "2026 · v1 → v3.2 · MIT Open Source"
summary: "An open-source development workflow for shipping production software with coding agents — evolved across real deliveries from prose guidelines into stack-agnostic profiles, git worktree hooks, and mandatory CI gates."
tags: ["AI Agents", "Claude Code", "Antigravity", "GitHub Actions", "Git Worktrees", "MIT"]
repoUrl: "https://github.com/rubens-lopes/ai-extreme-programming-flow"
order: 2
---

## The problem

Instructions written in prose decay fast when shipping software at high velocity with coding agents. Long `CLAUDE.md` or `AGENTS.md` files get truncated across context windows, agents optimize for finishing the prompt in front of them, and conventions that rely on memory get skipped under pressure.

During a single week of continuous delivery on **FofuKilos** — **55 pull requests** merged into `staging` and **28** promoted to `main` — the numbers made that failure mode unmistakable:

- **18 out of 55 PRs** targeting `staging` used GitHub closing keywords (`Closes #N`) even though the prose documentation explicitly forbade them on non-default branches.
- Meanwhile, rules backed by an executable hook or a required CI job — branch naming (`type/<id>-description`) and editing tracked files exclusively inside isolated git worktrees — held **100% of the time**.

**AI Extreme Programming Flow** was built to turn that observation into a reusable open-source system (`MIT`), consumed across repositories via a `.build/` git submodule:

> Any process rule that gets broken once leaves prose documentation and becomes a hook or CI job that rejects the mistake automatically. Prose is reserved for what genuinely requires engineering judgment.

## Evolution from v1 to v3.2

Each major version came directly from friction hit in real deliveries rather than upfront theory:

### v1 → v2: From a monolithic prompt to gated phases and skills

- **What broke in v1:** tested on an early greenfield `.NET` project, `v1` followed seven linear phases where architecture diagrams arrived in Phase 5 and CI arrived in Phase 6 — leaving weeks of agent-written code without automated checks, ADRs, or commit conventions, while `CLAUDE.md` ballooned past 300 lines.
- **What changed in v2:** compressed the lifecycle into **four gated phases** with CI, ADRs, and system diagrams established in **Phase 0** before feature code; replaced the monolithic instruction file with a short index plus modular process skills; and extracted the workflow into a shared `.build/` git submodule.

### v2 → v3.0: Decoupling process from stack and mechanizing Phase 4

- **What broke in v2:** real post-launch operation on FofuKilos happened *after* Phase 3, outside what the document covered. Self-run agent checklists (`phase-gate`) failed to block bad PRs; copied skills drifted silently while still referencing folders and libraries the target project didn't use; fresh git worktrees initialized with an empty `.build/` submodule; and parallel agent sessions running E2E collided on shared Docker Compose project names.
- **What changed in v3.0 (`v3.0.1`–`v3.1.0`):**
  - **Stack-free process + explicit profiles:** separated the core workflow (`fluxo.md`, including **Phase 4 continuous delivery**) from `.NET` stack profiles (`fatias` for vertical slices and `camadas` for layered DDD/CQRS), chosen explicitly by ADR.
  - **Copy-and-version origin (`.build/`):** projects copy only what they use via `scripts/copiar.sh` and commit their adapted copies. Every copied file carries a version header (`.build vX.Y.Z · <origin-path>`) verified locally and in CI by `Scripts/conferir-build.sh` — while `.build`'s own `Versão no Cabeçalho` CI job blocks upstream template edits that forget to bump the header version.
  - **Diff-proportional local gate & collision-free E2E:** `Scripts/portao.sh` runs only the checks demanded by the diff against the base branch, and `Scripts/e2e.sh` scopes Docker Compose stacks to the current worktree name.
  - **Worktree lifecycle hardening (`v3.0.1`–`v3.1.0`):** cleaned up ghost `GITHUB_TOKEN` workflow runs on automated sync PRs, taught `conferir-build.sh` and `SessionStart` hooks to resolve and auto-initialize `.git/worktrees/<name>/modules/` submodule gitdirs, and updated `SessionEnd` to fast-forward a clean detached main checkout automatically.

### v3.2: Stack-agnostic `nucleo` profile and multi-agent parity

- **`nucleo` profile:** `scripts/copiar.sh nucleo` installs only the stack-agnostic core — `docs/fluxo.md`, process skills (`backlog`, `entrega`, `novo-adr`), worktree hooks, PR form gates (`portao-de-pr.yml`), `portao.sh`, `conferir-build.sh`, and `ADR-MODELO.md` — without `.NET`, Archify, Docker E2E, or a mandatory `staging` branch when PR preview deployments already cover pre-production.
- **Multi-agent architecture:** promotes `AGENTS.md` to the canonical repository index (imported by `CLAUDE.md` via `@AGENTS.md`), installs canonical Agent Skills under `.agents/skills/<name>/SKILL.md` with relative symlinks in `.claude/skills/`, and ships dual-protocol hooks supporting both **Claude Code** (`.claude/settings.json`) and **Antigravity** (`.agents/hooks.json`), recognizing worktrees under both `.claude/worktrees/` and `.worktrees/`.
- **Loud failure diagnostics & MIT release:** hardened `Status no Project` GraphQL error handling (`REDACTED` permission diagnostics without leaking private issue titles) and published the repository under the **MIT License**.

## What moved from prose into hooks and CI

| Rule that broke in prose | Automated enforcement mechanism |
| :--- | :--- |
| Edit tracked files only inside an isolated git worktree | `PreToolUse` hook (`exigir-worktree.sh`) blocking main-checkout edits in both Claude Code (`Edit\|Write\|NotebookEdit`) and Antigravity (`write_file\|edit_file`) |
| Clean up merged worktrees and keep the main checkout current | `SessionEnd` hook (`limpar-worktrees.sh`) pruning merged worktrees against `origin` and fast-forwarding detached `HEAD` |
| Detect outdated `.build` template copies across sessions | Version headers + `Scripts/conferir-build.sh` run on `SessionStart` (`aviso-inicio-sessao.sh`) and in CI, paired with `.build`'s `Versão no Cabeçalho` check |
| Follow `type/<issue-id>-description` on every branch | Required `Nome da Branch` job in `portao-de-pr.yml` |
| Use `Refs #N` on `staging` PRs and `Closes #N` on `main` PRs | Required `Citação de Issue` job inspecting the PR body against the target branch |
| Never bypass PR checks or allow skipped jobs to pass silently | GitHub Ruleset on permanent branches with zero bypass and every required CI check listed explicitly by name |
| Isolate parallel E2E runs and keep local verification fast | Worktree-scoped `Scripts/e2e.sh` Docker Compose project names and diff-proportional `Scripts/portao.sh` |

## Adopting `nucleo` on a non-.NET stack

This portfolio itself (**rubenslop.es**, built with **Astro 7**, **Svelte 5**, and **Tailwind CSS 4** on **Vercel**) consumes `ai-extreme-programming-flow` `v3.2.0` via `.build/` under the **`nucleo`** profile:

- **Single permanent branch (`main`):** every PR gets an isolated Vercel Preview Deployment; merging with a merge commit (`Closes #N`) publishes to production.
- **Dual-harness sessions:** Claude Code and Antigravity read the same `AGENTS.md`, share the same `.agents/skills/`, and hit the exact same `PreToolUse` worktree guardrails.
- **Domain-specific invariants plugged into `Scripts/portao.sh`:** alongside `astro check && astro build`, `Scripts/verificar-invariantes.sh` enforces public-repo OpSec (blocking private IPs, internal hostnames, or unapproved project names), `en`/`pt-br` case-study parity, and GDPR/LGPD section integrity on the privacy policy — all required by name on `main` alongside `Nome da Branch`, `Citação de Issue`, and `Secret Detection`.
