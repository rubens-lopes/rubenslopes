# ADR-001: Adoção do AI Extreme Programming Flow v3.2.0 no perfil `nucleo`

- **Data:** 2026-12-22
- **Status:** Aceito
- **Issue:** #12

## Contexto

O portfólio `rubens-lopes/rubenslopes` é um site público em Astro 7 + Svelte 5 + Tailwind CSS 4 hospedado na Vercel, mantido em par com múltiplos agentes de IA (Antigravity e Claude Code). Precisamos de guardrails mecanizados (edição apenas em worktree, padrão de branch e citação de issue, CI obrigatório, verificação de invariantes de OpSec/i18n/privacidade) sem carregar infraestrutura desnecessária de backend .NET, Archify ou branch `staging`.

## Decisão

Adotar o [`ai-extreme-programming-flow`](https://github.com/rubens-lopes/ai-extreme-programming-flow) `v3.2.0` via submódulo público HTTPS em `.build/`, usando o perfil **`nucleo`**:

- **Branch permanente única (`main`)**: cada PR gera Preview Deployment na Vercel; o merge em `main` publica em `https://rubenslop.es`.
- **Suporte multi-agente**: `AGENTS.md` como fonte canônica (`CLAUDE.md` via `@AGENTS.md`), skills em `.agents/skills/` com symlinks relativos em `.claude/skills/`, hooks duais em `.claude/hooks/` ativados tanto via `.claude/settings.json` (Claude Code) quanto `.agents/hooks.json` (Antigravity).
- **Portão local (`Scripts/portao.sh`) e invariantes (`Scripts/verificar-invariantes.sh`)**: checagem proporcional ao diff cobrindo OpSec (sem IPs privados, domínios internos, VMIDs ou nomes de clientes), paridade bilíngue `en`/`pt-br` em `src/content/projects/` e integridade das 6 seções GDPR/LGPD em `src/pages/[lang]/privacy-policy.astro`.
- **CI e Ruleset `Branch permanente` na `main`**: exige por nome exatamente 4 jobs — `Nome da Branch`, `Citação de Issue`, `Build & Verify` e `Secret Detection` (Gitleaks).

## Alternativas consideradas

- **Perfil `fatias` ou `camadas` (.NET) com branch `staging`**: descartado porque traz arquivos `.NET`, Archify, E2E em Docker Compose e `Sync Staging`, sem benefício para um site Astro/Vercel que já tem Preview Deployments por PR.
- **Incluir `pnpm audit` como job bloqueante no CI**: descartado por ora porque dependências transitivas de build em `@astrojs/vercel` (`@vercel/nft`) e `svgo` reportam advisories sem correção upstream no momento; bloquearia todo PR por ruído fora do runtime. A auditoria continua sendo revisada periodicamente em upgrades de stack.
- **Manter apenas regras em texto no `AGENTS.md`**: descartado porque regras de forma em texto são esquecidas entre sessões e harnesses; hooks e jobs de CI garantem cumprimento automático.

## Consequências

- Toda alteração versionada passa por issue + worktree + PR com `Closes #N` + 4 jobs verdes + merge commit.
- Atualizações do processo vêm avançando `.build` para uma nova tag e rodando `Scripts/conferir-build.sh`.
- Esta decisão deve ser revista se o projeto ganhar backend próprio com banco de dados ou necessidade de ambiente de `staging` dedicado, ou quando as dependências transitivas de `@astrojs/vercel` zerarem os advisories do `pnpm audit`.
