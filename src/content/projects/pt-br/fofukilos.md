---
projectSlug: "fofukilos"
lang: "pt-br"
cardTitle: "FofuKilos"
title: "FofuKilos — Micro SaaS em .NET 10 e SolidJS operado com agentes e gates rígidos de CI"
year: "2026"
dateLabel: "Desde março de 2026 · 190+ PRs mesclados"
summary: "Micro SaaS próprio para acompanhamento semanal de peso e saúde de pets e humanos, construído solo em .NET 10, SolidJS e PostgreSQL com mais de 190 PRs entregues por agentes sob 10 checks obrigatórios de CI."
tags: [".NET 10", "C#", "SolidJS", "PostgreSQL", "Playwright", "CI Gates"]
externalUrl: "https://www.fofukilos.com.br"
order: 1
---

## O problema

Acompanhar o peso de gatos e cães em casa toda semana parece simples, mas esbarra em atritos reais: a maioria das casas só tem uma balança comum, as anotações se espalham por blocos de notas ou conversas de WhatsApp e, na consulta veterinária, falta histórico confiável de evolução.

O **FofuKilos** nasceu para resolver esse fluxo de ponta a ponta como um micro SaaS real, usado em produção:

- **Pesar no colo (wizard guiado):** a pessoa se pesa sozinha, depois sobe na balança segurando um pet por vez, e o app calcula o peso líquido ao vivo, registra tudo em UTC no servidor e gera uma imagem de resumo compartilhável.
- **Compartilhamento por lar:** membros da mesma casa acompanham os mesmos animais, mantendo visibilidade restrita aos fofos de que cada pessoa participa.
- **Saúde canina longitudinal (HCPI):** avaliação de dor crônica em cães baseada no *Helsinki Chronic Pain Index*, com linha de base, gráfico de evolução e relatório pronto para imprimir ou enviar em PDF ao veterinário.
- **Acesso simples e privacidade:** login sem senha via código OTP (WhatsApp ou SMS com Twilio), sessão com JWT e refresh token em cookies `HttpOnly`, telefones criptografados em repouso e modelo sustentável **Gratuito vs. Apoiador** via Pix (Mercado Pago).

## Arquitetura e stack

- **Backend:** **.NET 10 / C#** com Minimal APIs organizadas em bounded contexts explícitos (*Identidade*, *Fofos*, *Pesagens*, *Assinaturas* e *Saúde*) persistindo em **PostgreSQL 17**.
- **Frontend:** **SolidJS** com TypeScript, totalmente bilíngue (`pt-BR` e `en-US` na interface e nas mensagens de validação da API), incluindo canal interno de feedback que transforma relatos de usuários em issues no GitHub.
- **Design System garantido por teste:** além dos testes de componentes em **Vitest**, um teste estático lê o código-fonte do frontend no CI e recusa botões ou alertas escritos com classes manuais fora dos componentes canônicos (`Button` e `Alert`).

## Processo com agentes de IA

Mais de **190 pull requests** foram entregues no repositório trabalhando com agentes de código. A principal lição prática do projeto virou regra operacional explícita:

> Toda regra de processo que foi descumprida uma vez sai da documentação e vira um hook ou um job de CI que recusa o erro automaticamente.

Na prática, isso se traduz em três pilares:

1. **Isolamento físico por worktree:** um hook `PreToolUse` bloqueia qualquer edição de arquivo versionado no checkout principal; toda issue é trabalhada em uma git worktree dedicada (`tipo/<id>-descricao`) e um hook `SessionEnd` remove automaticamente worktrees já mescladas.
2. **E2E paralelo sem colisão:** o script de execução E2E isola o nome do projeto Docker Compose por worktree, permitindo coordenar até três agentes em paralelo entregando issues independentes em `staging` sem disputar portas ou banco de dados.
3. **Promoção controlada:** mudanças fluem por issues pequenas rumo à `staging`, com sincronização automática `main` → `staging` e atualização automática do status das issues no GitHub Project.

## Portões de CI ("CI que sabe dizer não")

Um GitHub Ruleset protege as branches permanentes (`staging` e `main`) **sem permissão de bypass — nem para o próprio dono do repositório**. Nenhum commit entra sem PR e **10 checks obrigatórios verdes** rodando em paralelo:

| Gate | O que garante |
| :--- | :--- |
| `Branch Name` | Valida o padrão `tipo/<id-da-issue>-descricao` em todo PR |
| `Citação de Issue` | Exige `Refs #N` em PRs para `staging` e `Closes #N` na promoção para `main` |
| `Unit Tests` | Executa a suíte unitária `.NET` em modo `Release` |
| `Integration Tests` | Executa testes de integração `.NET` contra um `postgres:17` real via **Testcontainers** |
| `Frontend Tests` | Roda **Vitest** no app SolidJS, incluindo a verificação estática do Design System |
| `E2E Tests` | Sobe a stack completa em **Docker Compose** e executa os fluxos reais com **Playwright** |
| `Landing Build` | Valida o build e a auditoria de segurança da landing page |
| `Dependency Scan` | Roda `dotnet list package --vulnerable` e `pnpm audit` |
| `Secret Detection` | Executa **gitleaks** para impedir vazamento acidental de credenciais |
| `Coverage Gate` | Compara cobertura .NET/frontend e a contagem total de testes E2E contra o baseline da `main` para bloquear regressões silenciosas |

Todos os dez checks são exigidos nominalmente pelo ruleset (evitando que um job pulado passe como aprovado). Com esse cinturão de segurança, o agente deixa de ser uma aposta e passa a operar dentro de limites verificáveis a cada commit.
