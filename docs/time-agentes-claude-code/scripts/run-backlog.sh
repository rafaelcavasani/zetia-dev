#!/usr/bin/env bash
# Fluxo contínuo: processa cada demanda de backlog/inbox/*.md em uma sessão nova do Claude Code
# (contexto limpo por demanda = mais barato e mais estável). Não pede aprovação humana.
# Uso: ./scripts/run-backlog.sh            (rode dentro de um ambiente isolado: container/VM/worktree)
set -uo pipefail
cd "$(dirname "$0")/.."
mkdir -p backlog/inbox backlog/done backlog/blocked logs

shopt -s nullglob
for demanda in $(printf '%s\n' backlog/inbox/*.md | sort); do
  [ "$(basename "$demanda")" = "README.md" ] && continue
  log="logs/$(date +%Y%m%d-%H%M%S)-$(basename "$demanda" .md).log"
  echo ">>> $demanda"
  claude -p "Você é o orquestrador do time de agentes. Execute o fluxo completo (etapas 0 a 5) de docs/PIPELINE.md para a demanda descrita em $demanda. Não peça aprovação. Termine com a linha RESULT: DONE <id> ou RESULT: BLOCKED <id> — <motivo>." \
    --permission-mode acceptEdits > "$log" 2>&1
  if tail -n 5 "$log" | grep -q "RESULT: DONE"; then
    mv "$demanda" backlog/done/
  else
    mv "$demanda" backlog/blocked/
  fi
  tail -n 1 "$log"
  # Cada feature termina em sua própria branch; volte à branch principal antes da próxima.
  git switch - >/dev/null 2>&1 || true
done
