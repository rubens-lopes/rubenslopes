---
name: entrega
description: Passo a passo da Fase 4 — começar uma issue (branch, worktree), rodar o portão local, abrir o PR para a main com Closes #N, aguardar CI e Vercel Preview e mesclar com merge commit. Use ao começar a trabalhar numa issue, ao abrir qualquer PR e quando o usuário disser para entregar em produção.
---
<!-- .build v3.2.0 · templates/skills/entrega/SKILL.md -->

# Entrega

O fluxo e os motivos estão em `docs/fluxo.md`, Fase 4. Este projeto usa **branch única permanente (`main`)** com preview automático por PR na Vercel e deploy de produção no merge para a `main`.

## Dados do projeto

| | |
|---|---|
| Repositório | `rubens-lopes/rubenslopes` |
| Branch base | `main` |
| Produção | `https://rubenslop.es` (Vercel) |

## Começar uma issue

1. A issue existe e tem milestone. Se não existe, use a skill `backlog`.
2. Crie ou entre numa git worktree com a branch `tipo/<id>-descricao`, a partir da `origin/main` (ex.: `.worktrees/feat-13-case-study-mcp`). No checkout principal a edição é negada por hook (`.claude/settings.json` e `.agents/hooks.json`).
3. Confira que `user.email` local está em `github@rubenslop.es` e use `GH_TOKEN="$(gh auth token --user rubens-lopes)"` nas chamadas ao `gh`.

## PR para a `main`

1. `Scripts/portao.sh` passou (roda `Scripts/verificar-invariantes.sh` e `pnpm build` conforme o diff).
2. A branch contém a ponta da `origin/main`: `git fetch origin && git merge origin/main`.
3. Abra o PR:
   ```bash
   gh pr create -R rubens-lopes/rubenslopes --base main --title "<tipo(escopo): descrição>" --body "$(cat <<'CORPO'
   <o que muda e por quê, em poucas linhas>

   Closes #<id>
   CORPO
   )"
   ```
   Uma linha `Closes #N` por issue.
4. Espere todos os jobs verdes (`Nome da Branch`, `Citação de Issue`, `Build & Verify`, `Secret Detection`) e o Vercel Preview em estado `READY`. Job vermelho se corrige na branch; não se pula.
5. Merge com merge commit: `gh pr merge -R rubens-lopes/rubenslopes --merge`. A branch remota some sozinha.
6. Confira o deploy de produção em `https://rubenslop.es` (incluindo `/en/privacy-policy` retornando HTTP 200) e avise o usuário.

## Não faça

- Push direto na `main`. O ruleset `Branch permanente` recusa.
- Squash ou rebase no merge.
- Mesclar com job vermelho ou pendente.
