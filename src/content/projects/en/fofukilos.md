---
projectSlug: "fofukilos"
lang: "en"
cardTitle: "FofuKilos"
title: "FofuKilos — A solo .NET 10 & SolidJS micro SaaS shipped with coding agents and strict CI gates"
year: "2026"
dateLabel: "March 2026 – Present · 190+ merged PRs"
summary: "A solo micro SaaS for weekly pet and household weight & health tracking built with .NET 10, SolidJS, and PostgreSQL — shipped across 190+ agent-assisted PRs guarded by 10 mandatory CI checks."
tags: [".NET 10", "C#", "SolidJS", "PostgreSQL", "Playwright", "CI Gates"]
externalUrl: "https://www.fofukilos.com.br"
order: 1
---

## The problem

Tracking the weekly weight of cats and dogs at home without a veterinary scale sounds trivial until you actually try to keep it up: numbers end up scattered across notes and chat threads, and when a vet appointment comes around, there is no reliable trend line.

**FofuKilos** solves that end-to-end as a live production micro SaaS:

- **Lap-weighing wizard:** weigh yourself first, then step on the scale holding one pet at a time; the app computes each pet's net weight live, timestamps entries in UTC on the server, and generates a shareable summary card.
- **Household sharing:** family members share visibility over the same pets while keeping data scoped strictly to each household.
- **Longitudinal canine pain tracking (HCPI):** implements the *Helsinki Chronic Pain Index* for chronic pain monitoring in dogs, with baselines, trend charts, and a printable PDF report for veterinarians.
- **Low-friction, privacy-first access:** passwordless OTP login via WhatsApp or SMS (Twilio), JWT + refresh token sessions in `HttpOnly` cookies, phone numbers encrypted at rest, and a sustainable **Free vs. Supporter** tier backed by Pix donations (Mercado Pago).

## Architecture and stack

- **Backend:** **.NET 10 / C#** Minimal APIs structured into explicit bounded contexts (*Identity*, *Beings*, *Weighing*, *Subscriptions*, and *Health*) backed by **PostgreSQL 17**.
- **Frontend:** **SolidJS** and TypeScript, bilingual (`pt-BR` and `en-US` across both UI copy and API validation messages), with an in-app feedback channel that turns user reports directly into GitHub issues.
- **Test-enforced Design System:** alongside **Vitest** unit tests, a static source-code test inspects frontend files during CI and rejects ad-hoc buttons or alerts written outside the canonical `Button` and `Alert` components.

## Working with coding agents

Over **190 pull requests** have been merged into FofuKilos with AI coding agents in the loop. The single rule that made the biggest difference is deliberately mechanical:

> Any process rule that gets broken once leaves the prose documentation and becomes a hook or CI job that rejects the mistake automatically.

In day-to-day delivery, that takes three forms:

1. **Physical isolation via git worktrees:** a `PreToolUse` hook denies edits to tracked files in the main checkout; every issue runs in its own worktree (`type/<id>-description`), and a `SessionEnd` hook cleans up already-merged worktrees automatically.
2. **Collision-free parallel E2E runs:** the E2E runner isolates Docker Compose project names per worktree, making it safe to coordinate up to three agents in parallel delivering independent issues to `staging` without port or database collisions.
3. **Disciplined promotion flow:** small, focused issues land in `staging` first, with automated `main` → `staging` sync and GitHub Project status updates tied to PR events.

## CI gates that say no

A GitHub Ruleset protects `staging` and `main` **with zero bypass — not even for the repository owner**. Nothing merges without a PR and **10 mandatory green checks** running in parallel:

| Gate | What it enforces |
| :--- | :--- |
| `Branch Name` | Enforces `type/<issue-id>-description` on every PR |
| `Issue Citation` | Requires `Refs #N` on PRs targeting `staging` and `Closes #N` when promoting to `main` |
| `Unit Tests` | Runs the `.NET` unit test suite in `Release` configuration |
| `Integration Tests` | Runs `.NET` integration tests against a real `postgres:17` instance via **Testcontainers** |
| `Frontend Tests` | Runs **Vitest** on the SolidJS app, including static Design System enforcement |
| `E2E Tests` | Boots the full stack in **Docker Compose** and runs end-to-end **Playwright** flows |
| `Landing Build` | Verifies the landing page build and security audit |
| `Dependency Scan` | Runs `dotnet list package --vulnerable` and `pnpm audit` |
| `Secret Detection` | Runs **gitleaks** to block accidental credential leaks |
| `Coverage Gate` | Compares .NET/frontend coverage and total E2E test count against the `main` baseline to block silent regressions |

All ten checks are required by explicit name so a skipped job can never count as a pass. With those guardrails in place, coding agents stop being a gamble and operate inside verifiable boundaries on every commit.
