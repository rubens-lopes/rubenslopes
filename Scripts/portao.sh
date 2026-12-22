#!/usr/bin/env bash
# .build v3.0.0 · templates/scripts/portao.sh
#
# Portão local proporcional ao diff: olha o que mudou em relação à base e roda
# só as verificações que esse diff pede. O CI roda tudo em todo PR.
#
# Uso:
#   Scripts/portao.sh                 verifica o diff contra a base padrão
#   Scripts/portao.sh --base <ref>    usa outra base
#   Scripts/portao.sh --mostrar       só diz o que rodaria
#   Scripts/portao.sh --tudo          roda todas as verificações
set -euo pipefail

# ── ADAPTE ───────────────────────────────────────────────────────────────────
BASE_PADRAO="origin/main"

# Uma regra por linha: "expressão regular => verificações". Para cada arquivo
# do diff vale a primeira regra que casar. Verificações: invariantes, build.
REGRAS=(
  '^(docs|\.claude|\.agents|\.github)/|^(AGENTS|CLAUDE|README)\.md$ => invariantes'
  '^Scripts/ => invariantes'
  '^(src|public)/|^(package\.json|pnpm-lock\.yaml|pnpm-workspace\.yaml|astro\.config\.mjs|tsconfig\.json)$ => invariantes build'
)
# Arquivo que não casa com nenhuma regra.
SEM_REGRA="invariantes build"

verificar_invariantes() { Scripts/verificar-invariantes.sh; }
verificar_build() { pnpm build; }
# ─────────────────────────────────────────────────────────────────────────────

base="$BASE_PADRAO" mostrar="" tudo=""
while [ $# -gt 0 ]; do
  case "$1" in
    --base) base="$2"; shift ;;
    --mostrar) mostrar=1 ;;
    --tudo) tudo=1 ;;
    *) echo "Parâmetro desconhecido: $1" >&2; exit 2 ;;
  esac
  shift
done

raiz="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
cd "$raiz"

pedida_invariantes="" pedida_build=""
pedir() {  # pedir <verificação> <motivo>: guarda só o primeiro motivo
  local nome="pedida_$1"
  [ -n "${!nome}" ] || printf -v "$nome" '%s' "$2"
}

if [ -n "$tudo" ]; then
  for v in $SEM_REGRA; do pedir "$v" "--tudo"; done
else
  git rev-parse -q --verify "$base" >/dev/null || { echo "Base não encontrada: $base (rode git fetch)." >&2; exit 2; }
  ancestral="$(git merge-base "$base" HEAD)"
  # Commits da branch, alterações ainda não commitadas e arquivos novos.
  arquivos="$( { git diff --name-only "$ancestral"; git ls-files --others --exclude-standard; } | sort -u )"
  if [ -z "$arquivos" ]; then
    echo "Nenhuma diferença em relação a $base. Nada a verificar."
    exit 0
  fi
  while IFS= read -r arquivo; do
    escolhidas="$SEM_REGRA"
    for regra in "${REGRAS[@]}"; do
      padrao="${regra%% => *}"
      if [[ "$arquivo" =~ $padrao ]]; then
        escolhidas="${regra#* => }"
        break
      fi
    done
    for v in $escolhidas; do pedir "$v" "$arquivo"; done
  done <<< "$arquivos"
fi

if [ -z "$pedida_invariantes$pedida_build" ]; then
  echo "O diff só toca arquivos que não pedem verificação local."
  exit 0
fi

for v in invariantes build; do
  nome="pedida_$v"
  if [ -n "${!nome}" ]; then echo "• $v (por causa de ${!nome})"; fi
done
[ -z "$mostrar" ] || exit 0

for v in invariantes build; do
  nome="pedida_$v"
  [ -n "${!nome}" ] || continue
  echo
  echo "── $v ──"
  "verificar_$v"
done
echo
echo "Portão local: passou."
