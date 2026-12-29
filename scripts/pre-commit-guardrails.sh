#!/usr/bin/env bash
# Checagem de degrau 2 (independente de agente: Claude Code, Antigravity/agy, Codex ou humano).
# Roda como git pre-commit (ou manualmente: bash scripts/pre-commit-guardrails.sh).
#
# O que verifica no diff staged:
#   1. G13     — segredos óbvios (chaves privadas, tokens conhecidos) em arquivos staged. Bloqueia (exit 1).
#   2. G5      — rastro no PROGRESS.md: avisa se há código staged sem PROGRESS.md (não bloqueia).
#   3. Estilo  — se existir scripts/estilo/conferir.mjs e houver tela staged, roda o conferidor. Bloqueia em achado (exit 1).
#   4. G12/G16 — se existir scripts/auditar-referencias.py e o commit mexer em arquivos de instrução, roda o auditor. Bloqueia.
#   5. G14     — se docs-dev/painel.json estiver staged, valida JSON e schema mínimo. Bloqueia.
set -euo pipefail

REPO="$(git rev-parse --show-toplevel)"
STAGED="$(git -C "$REPO" diff --cached --name-only --diff-filter=ACM)"

[ -z "$STAGED" ] && exit 0

ERROS=0

achar_node() {
  local c
  for c in \
    "${FABRICA_NODE:-}" \
    "$HOME/.local/share/fnm/aliases/default/bin/node" \
    /opt/homebrew/bin/node \
    /usr/local/bin/node; do
    [ -n "$c" ] && [ -x "$c" ] && { printf '%s\n' "$c"; return 0; }
  done
  for c in "$HOME"/.local/share/fnm/node-versions/*/installation/bin/node; do
    [ -x "$c" ] && { printf '%s\n' "$c"; return 0; }
  done
  command -v node 2>/dev/null || true
}

# --- 1. G13: segredos óbvios nas linhas adicionadas (+) ----------------------
# Padrões de alta confiança (baixo falso positivo):
# - Blocos PEM de chave privada
# - Prefixos de tokens conhecidos (OpenAI/Anthropic sk-, GitHub ghp_/github_pat_, Google AIza, Slack xoxb-/xoxp-, AWS AKIA)
PADRAO_SEGREDO='(-----BEGIN ([A-Z0-9 ]+ )?PRIVATE KEY-----|sk-[A-Za-z0-9_-]{20,}|ghp_[A-Za-z0-9]{30,}|github_pat_[A-Za-z0-9_]{30,}|AIza[0-9A-Za-z_-]{30,}|xox[bp]-[0-9A-Za-z-]{20,}|AKIA[0-9A-Z]{16})'

while IFS= read -r arq; do
  [ -z "$arq" ] && continue
  # Ignora binários ou arquivos apagados
  diff_linhas="$(git -C "$REPO" diff --cached -U0 -- "$arq" | grep -E '^\+[^+]' || true)"
  [ -z "$diff_linhas" ] && continue

  achados="$(printf '%s\n' "$diff_linhas" | grep -v 'g13-falso-positivo' | grep -En "$PADRAO_SEGREDO" || true)"
  if [ -n "$achados" ]; then
    echo "❌ [G13] Possível segredo detectado em $arq:"
    printf '%s\n' "$achados" | sed 's/^/    /'
    echo "    → Remova o valor (use .env/cofre). Se for teste/fixture falso, marque a linha com 'g13-falso-positivo'."
    ERROS=$((ERROS + 1))
  fi
done <<< "$STAGED"

# --- 2. G5: aviso se mudou código sem atualizar PROGRESS.md ------------------
if [ -f "$REPO/PROGRESS.md" ]; then
  TEM_CODIGO="$(printf '%s\n' "$STAGED" | grep -E '\.(py|ts|tsx|js|jsx|mjs|java|kt|go|rs|sql|sh|css|html)$' || true)"
  TEM_PROGRESS="$(printf '%s\n' "$STAGED" | grep -E '^PROGRESS\.md$' || true)"
  if [ -n "$TEM_CODIGO" ] && [ -z "$TEM_PROGRESS" ]; then
    echo "⚠ [G5] Este commit altera código, mas PROGRESS.md não está staged. Confira se precisa registrar a entrega."
  fi
fi

# --- 3. Estilo do projeto (scripts/estilo/conferir.mjs) ----------------------
if [ -f "$REPO/scripts/estilo/conferir.mjs" ]; then
  ARQS_TELA=()
  while IFS= read -r arq; do
    [ -z "$arq" ] && continue
    if printf '%s\n' "$arq" | grep -qE '(^|/)frontend/src/.*\.(html|scss|component\.ts)$'; then
      [ -f "$REPO/$arq" ] && ARQS_TELA+=("$REPO/$arq")
    fi
  done <<< "$STAGED"
  if [ "${#ARQS_TELA[@]}" -gt 0 ]; then
    NODE_BIN="$(achar_node)"
    if [ -n "$NODE_BIN" ]; then
      set +e
      SAIDA_ESTILO="$("$NODE_BIN" "$REPO/scripts/estilo/conferir.mjs" "${ARQS_TELA[@]}" 2>&1)"
      RC_ESTILO=$?
      set -e
      if [ "$RC_ESTILO" -eq 1 ]; then
        echo "❌ [estilo] Achados fora do design system em arquivos staged:"
        printf '%s\n' "$SAIDA_ESTILO" | sed 's/^/    /'
        ERROS=$((ERROS + 1))
      elif [ "$RC_ESTILO" -ne 0 ]; then
        echo "⚠ [estilo] Conferidor não rodou (exit $RC_ESTILO): $(printf '%s\n' "$SAIDA_ESTILO" | head -n 1)"
      fi
    else
      echo "⚠ [estilo] node não encontrado: conferidor de estilo pulado."
    fi
  fi
fi

# --- 3b. Arquitetura do frontend (scripts/arquitetura-front/conferir.mjs) ----
if [ -f "$REPO/scripts/arquitetura-front/conferir.mjs" ]; then
  ARQS_ARQ=()
  while IFS= read -r arq; do
    [ -z "$arq" ] && continue
    if printf '%s\n' "$arq" | grep -qE '(^|/)frontend/src/.*\.(ts|html)$' && ! printf '%s\n' "$arq" | grep -qE '\.spec\.ts$'; then
      [ -f "$REPO/$arq" ] && ARQS_ARQ+=("$REPO/$arq")
    fi
  done <<< "$STAGED"
  if [ "${#ARQS_ARQ[@]}" -gt 0 ]; then
    NODE_BIN="$(achar_node)"
    if [ -n "$NODE_BIN" ]; then
      set +e
      SAIDA_ARQ="$("$NODE_BIN" "$REPO/scripts/arquitetura-front/conferir.mjs" "${ARQS_ARQ[@]}" 2>&1)"
      RC_ARQ=$?
      set -e
      if [ "$RC_ARQ" -eq 1 ]; then
        echo "❌ [arquitetura-front] Achados fora do padrão Angular em arquivos staged:"
        printf '%s\n' "$SAIDA_ARQ" | sed 's/^/    /'
        ERROS=$((ERROS + 1))
      elif [ "$RC_ARQ" -ne 0 ]; then
        echo "⚠ [arquitetura-front] Conferidor não rodou (exit $RC_ARQ): $(printf '%s\n' "$SAIDA_ARQ" | head -n 1)"
      fi
    fi
  fi
fi

# --- 4. G12/G16: auditor de referências quando altera arquivo que instrui ----
if [ -f "$REPO/scripts/auditar-referencias.py" ] && command -v python3 >/dev/null 2>&1; then
  TEM_INSTRUCAO="$(printf '%s\n' "$STAGED" | grep -E '^(CLAUDE\.md|AGENTS\.md|GEMINI\.md|\.claude/|\.agents/)' || true)"
  if [ -n "$TEM_INSTRUCAO" ]; then
    set +e
    SAIDA_AUD="$(python3 "$REPO/scripts/auditar-referencias.py" "$REPO" 2>&1)"
    RC_AUD=$?
    set -e
    if [ "$RC_AUD" -ne 0 ]; then
      echo "❌ [G12/G16] Referências mortas detectadas em arquivos que instruem:"
      printf '%s\n' "$SAIDA_AUD" | sed 's/^/    /'
      ERROS=$((ERROS + 1))
    fi
  fi
fi

# --- 5. G14: schema de docs-dev/painel.json ----------------------------------
if printf '%s\n' "$STAGED" | grep -qx 'docs-dev/painel.json' && command -v python3 >/dev/null 2>&1; then
  set +e
  SAIDA_PAINEL="$(python3 - "$REPO/docs-dev/painel.json" <<'PY' 2>&1
import json, re, sys
p = sys.argv[1]
try:
    d = json.load(open(p, encoding="utf-8"))
except Exception as e:
    print(f"JSON inválido: {e}"); sys.exit(1)
erros = []
if not isinstance(d, dict):
    erros.append("raiz precisa ser objeto JSON")
else:
    if "plano" not in d:
        erros.append("falta a chave 'plano'")
    elif d["plano"] is not None:
        pl = d["plano"]
        if not isinstance(pl, dict) or not isinstance(pl.get("nome"), str) or not isinstance(pl.get("fases"), list):
            erros.append("'plano' precisa ser null ou {nome, fases: [...]}")
        else:
            for i, f in enumerate(pl["fases"]):
                if not isinstance(f, dict) or not isinstance(f.get("nome"), str) or f.get("estado") not in ("feito", "andamento", "a fazer"):
                    erros.append(f"plano.fases[{i}] precisa de nome e estado em (feito, andamento, a fazer)")
    if "entregas" not in d or not isinstance(d["entregas"], list):
        erros.append("falta 'entregas' como lista")
    else:
        ant = None
        for i, e in enumerate(d["entregas"]):
            if not isinstance(e, dict) or not re.fullmatch(r"\d{4}-\d{2}-\d{2}", str(e.get("data", ""))) or not isinstance(e.get("o_que"), str) or not isinstance(e.get("como"), str):
                erros.append(f"entregas[{i}] precisa de data (AAAA-MM-DD), o_que e como")
            else:
                if ant is not None and e["data"] > ant:
                    erros.append(f"entregas[{i}] fora de ordem decrescente ({e['data']} > {ant})")
                ant = e["data"]
if erros:
    print("\n".join(erros))
    sys.exit(1)
PY
)"
  RC_PAINEL=$?
  set -e
  if [ "$RC_PAINEL" -ne 0 ]; then
    echo "❌ [G14] docs-dev/painel.json inválido:"
    printf '%s\n' "$SAIDA_PAINEL" | sed 's/^/    /'
    ERROS=$((ERROS + 1))
  fi
fi

if [ "$ERROS" -gt 0 ]; then
  exit 1
fi
exit 0
