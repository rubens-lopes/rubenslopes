---
projectSlug: "ai-xp-flow"
lang: "pt-br"
cardTitle: "AI Extreme Programming Flow"
title: "AI Extreme Programming Flow — Como regras em texto viraram hooks e portões de CI para agentes de IA"
year: "2026"
dateLabel: "2026 · v1 → v3.2 · Open Source (MIT)"
summary: "Processo open-source para desenvolver e operar software em produção com agentes de IA — evoluído em entregas reais de instruções em prosa para perfis de stack, hooks de worktree e jobs obrigatórios de CI."
tags: ["Agentes de IA", "Claude Code", "Antigravity", "GitHub Actions", "Git Worktrees", "MIT"]
repoUrl: "https://github.com/rubens-lopes/ai-extreme-programming-flow"
order: 2
---

## O problema

Instruções escritas apenas em prosa degradam rápido quando se entrega software em alta cadência com agentes de código. Arquivos longos como `CLAUDE.md` ou `AGENTS.md` disputam atenção na janela de contexto, o agente prioriza concluir a tarefa imediata e convenções que dependem de "lembrar da regra" acabam ignoradas sob pressão.

Em uma única semana de entrega contínua no **FofuKilos** — com **55 pull requests** abertos para a `staging` e **28** promovidos para a `main` — os números deixaram essa diferença evidente:

- **18 dos 55 PRs** para a `staging` usaram palavras de fechamento (`Closes #N`), apesar de a documentação proibir explicitamente esse uso fora da branch padrão.
- No mesmo período, todas as regras conferidas por um hook executável ou por um job obrigatório de CI — padrão de nome de branch (`tipo/<id>-descricao`) e edição de arquivos versionados apenas em git worktrees isoladas — foram cumpridas em **100% das entregas**.

O **AI Extreme Programming Flow** nasceu para transformar essa lição em um processo reutilizável e open-source (`MIT`), consumido entre projetos via submódulo git em `.build/`:

> Toda regra de processo que foi descumprida uma vez sai do texto e vira um hook ou job de CI que recusa o erro automaticamente. Texto fica reservado para o que realmente exige julgamento de engenharia.

## A evolução: da v1 à v3.2

Cada versão principal nasceu de atritos concretos em projetos reais, não de desenho teórico antecipado:

### v1 → v2: Do prompt monolítico às fases com portões e skills modulares

- **O que falhou na v1:** aplicada em um primeiro projeto `.NET` do zero, a `v1` tinha sete fases lineares em que diagramas de arquitetura só entravam na Fase 5 e o CI só aparecia na Fase 6 — deixando semanas de código gerado com agentes sem verificação automática, sem ADRs e sem convenção de commits, enquanto o `CLAUDE.md` passava de 300 linhas.
- **O que mudou na v2:** o ciclo encolheu para **quatro fases com portões**, trazendo CI, ADRs e diagramas do sistema para a **Fase 0** (antes do código de domínio); o arquivo monolítico deu lugar a um índice enxuto apoiado por skills de processo reutilizáveis; e o fluxo passou a ser compartilhado via submódulo `.build/`.

### v2 → v3.0: Separação entre processo e stack e mecanização da Fase 4

- **O que falhou na v2:** a vida real do FofuKilos em produção acontecia *depois* da Fase 3, fora do que o documento descrevia. Checklists rodados pelo próprio agente (`phase-gate`) não barravam PR inválido; skills copiadas sem rastro ficavam defasadas citando pastas e bibliotecas que o projeto não usava; worktrees novas abriam com o submódulo `.build/` vazio; e duas sessões rodando E2E em paralelo derrubavam uma à outra no Docker Compose.
- **O que mudou na v3.0 (`v3.0.1`–`v3.1.0`):**
  - **Processo sem stack + perfis explícitos:** separação entre o processo central (`fluxo.md`, agora com a **Fase 4 de fluxo contínuo**) e os perfis de stack `.NET` (`fatias` e `camadas`), escolhidos por ADR.
  - **`.build/` como origem copiada e versionada:** o projeto roda `scripts/copiar.sh` e versiona apenas o que usa. Cada arquivo copiado leva um cabeçalho de versão (`.build vX.Y.Z · <caminho-de-origem>`) auditado localmente e no CI por `Scripts/conferir-build.sh` — enquanto, no próprio repositório do fluxo, o job `Versão no Cabeçalho` recusa alterações em templates sem atualização de versão.
  - **Portão local proporcional e E2E sem colisão:** `Scripts/portao.sh` escolhe o que rodar pelo diff contra a branch base, e `Scripts/e2e.sh` isola o projeto do Docker Compose pelo nome da worktree.
  - **Endurecimento em worktrees reais (`v3.0.1`–`v3.1.0`):** limpeza de runs fantasmas criados pelo `GITHUB_TOKEN` em PRs automáticos de sync, leitura e inicialização automática do submódulo em `.git/worktrees/<nome>/modules/` no início da sessão, e atualização automática do checkout principal em `HEAD` destacado ao encerrar a sessão.

### v3.2: Perfil `nucleo` agnóstico de stack e suporte multi-agente

- **Perfil `nucleo`:** `scripts/copiar.sh nucleo` instala apenas o núcleo agnóstico de stack — `docs/fluxo.md`, skills de processo (`backlog`, `entrega`, `novo-adr`), hooks de worktree, `portao-de-pr.yml`, `portao.sh`, `conferir-build.sh` e `ADR-MODELO.md` — sem carregar artefatos de `.NET`, Archify, E2E em contêineres ou branch `staging` onde Preview Deployments por PR já cumprem o papel de pré-produção.
- **Arquitetura multi-agente:** `AGENTS.md` passa a ser o índice canônico do repositório (importado pelo `CLAUDE.md` via `@AGENTS.md`), as skills moram em `.agents/skills/<nome>/SKILL.md` com symlinks relativos em `.claude/skills/`, e os hooks respondem nativamente tanto ao protocolo do **Claude Code** (`.claude/settings.json`) quanto ao do **Antigravity** (`.agents/hooks.json`), reconhecendo worktrees em `.claude/worktrees/` e `.worktrees/`.
- **Diagnóstico explícito e licença MIT:** endurecimento do workflow `Status no Project` para falhar de forma barulhenta e diagnosticar itens `REDACTED` na API GraphQL sem vazar títulos privados, acompanhado da publicação open-source sob **licença MIT**.

## O que saiu do texto e virou hook ou job de CI

| Regra que falhava em prosa | Mecanismo automatizado que garante a regra |
| :--- | :--- |
| Editar arquivos versionados apenas dentro de uma git worktree | Hook `PreToolUse` (`exigir-worktree.sh`) negando edição no checkout principal no Claude Code (`Edit\|Write\|NotebookEdit`) e no Antigravity (`write_file\|edit_file`) |
| Remover worktrees já mescladas e manter o checkout principal em dia | Hook `SessionEnd` (`limpar-worktrees.sh`) comparando com `origin` e avançando o `HEAD` destacado quando limpo |
| Detectar cópias defasadas de skills, workflows e scripts do `.build` | Cabeçalho de versão + `Scripts/conferir-build.sh` no `SessionStart` (`aviso-inicio-sessao.sh`) e no CI, casado ao job `Versão no Cabeçalho` na origem |
| Seguir o padrão `tipo/<id-da-issue>-descricao` em toda branch | Job obrigatório `Nome da Branch` em `portao-de-pr.yml` |
| Usar `Refs #N` na `staging` e `Closes #N` na `main` | Job obrigatório `Citação de Issue` validando o corpo do PR conforme a branch de destino |
| Impedir push direto ou aprovação por job pulado | GitHub Ruleset nas branches permanentes sem bypass e com todos os jobs exigidos nominalmente |
| Evitar colisão de E2E paralelo e execuções locais desnecessárias | Nome de projeto Docker Compose por worktree em `Scripts/e2e.sh` e verificação proporcional ao diff em `Scripts/portao.sh` |

## O perfil `nucleo` na prática fora do .NET

Este próprio portfólio (**rubenslop.es**, construído com **Astro 7**, **Svelte 5** e **Tailwind CSS 4** na **Vercel**) adota o `ai-extreme-programming-flow` `v3.2.0` via `.build/` usando o perfil **`nucleo`**:

- **Branch permanente única (`main`):** cada PR gera um Preview Deployment isolado na Vercel; o merge commit com `Closes #N` publica direto em produção.
- **Sessões multi-agente simétricas:** Claude Code e Antigravity partem do mesmo `AGENTS.md`, compartilham as mesmas skills em `.agents/skills/` e passam exatamente pelo mesmo bloqueio `PreToolUse` fora de worktree.
- **Invariantes do domínio plugadas no `Scripts/portao.sh`:** junto com `astro check && astro build`, `Scripts/verificar-invariantes.sh` valida automaticamente OpSec de repositório público (bloqueando IPs privados, hostnames internos ou menções fora do escopo aprovado), paridade bilíngue `en`/`pt-br` nos estudos de caso e integridade das seções GDPR/LGPD da política de privacidade — exigidos pelo nome no ruleset da `main` ao lado de `Nome da Branch`, `Citação de Issue` e `Secret Detection`.
