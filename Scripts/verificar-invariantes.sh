#!/usr/bin/env bash
# Verifica as invariantes de segurança e conteúdo do repositório público rubenslopes:
#   1. OpSec: nenhum IP privado/Tailscale, domínio interno, cliente não liberado ou VMID.
#   2. Paridade bilíngue: todo estudo de caso em src/content/projects/en/ tem par em pt-br/ e vice-versa.
#   3. Política de privacidade: src/pages/[lang]/privacy-policy.astro mantém as 6 seções GDPR/LGPD.
set -euo pipefail

raiz="$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
cd "$raiz"

erros=0

echo "── Invariante 1: OpSec (repositório público) ──"
# Verifica todos os arquivos versionados (e novos não ignorados), exceto .build e este próprio script.
arquivos_opsec=()
while IFS= read -r f; do
  [ -f "$f" ] || continue
  case "$f" in
    .build|.build/*|Scripts/verificar-invariantes.sh|pnpm-lock.yaml) continue ;;
  esac
  arquivos_opsec+=("$f")
done < <( { git ls-files; git ls-files --others --exclude-standard; } | sort -u )

# Padrões proibidos em repositório público (construídos sem ativar falsos positivos aqui)
padrao_ip='(\b10\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\b|\b192\.168\.[0-9]{1,3}\.[0-9]{1,3}\b|\b100\.(6[4-9]|[7-9][0-9]|1[01][0-9]|12[0-7])\.[0-9]{1,3}\.[0-9]{1,3}\b)'
padrao_interno='(\.rals\.me\b|\bvmid[[:space:]:=]+[0-9]{2,4}\b|\bkehe\b|\bfoundant\b)'

if [ "${#arquivos_opsec[@]}" -gt 0 ]; then
  if grep -nIE "$padrao_ip" "${arquivos_opsec[@]}" 2>/dev/null; then
    echo "::error::Encontrado IP privado/Tailscale em arquivo versionado."
    erros=$((erros + 1))
  fi
  if grep -nIE "$padrao_interno" "${arquivos_opsec[@]}" 2>/dev/null; then
    echo "::error::Encontrado hostname interno, VMID ou nome de cliente não liberado em arquivo versionado."
    erros=$((erros + 1))
  fi
fi

echo "── Invariante 2: Paridade bilíngue (src/content/projects) ──"
if [ -d "src/content/projects/en" ] && [ -d "src/content/projects/pt-br" ]; then
  en_list=$(cd src/content/projects/en && find . -maxdepth 1 -name '*.md' -exec basename {} \; | sort)
  pt_list=$(cd src/content/projects/pt-br && find . -maxdepth 1 -name '*.md' -exec basename {} \; | sort)
  if [ "$en_list" != "$pt_list" ]; then
    echo "::error::Paridade en/pt-br quebrada em src/content/projects/:"
    diff -u <(printf '%s\n' "$en_list") <(printf '%s\n' "$pt_list") || true
    erros=$((erros + 1))
  else
    echo "Paridade en/pt-br ok ($(printf '%s\n' "$en_list" | grep -c '\.md$' || true) estudo(s) de caso)."
  fi
else
  echo "::error::Pastas src/content/projects/en ou pt-br ausentes."
  erros=$((erros + 1))
fi

echo "── Invariante 3: Política de Privacidade (Meta WhatsApp Business / GDPR / LGPD) ──"
pp="src/pages/[lang]/privacy-policy.astro"
if [ ! -f "$pp" ]; then
  echo "::error::$pp ausente."
  erros=$((erros + 1))
else
  for secao in controller data cookies third-party contact rights; do
    if ! grep -q "privacy-policy\.section\.${secao}\.heading" "$pp"; then
      echo "::error::$pp não contém a seção obrigatória '$secao'."
      erros=$((erros + 1))
    fi
  done
  echo "Política de privacidade ok (6 seções intactas)."
fi

if [ "$erros" -gt 0 ]; then
  echo "Invariantes falharam ($erros erro(s))."
  exit 1
fi
echo "Todas as invariantes passaram."
