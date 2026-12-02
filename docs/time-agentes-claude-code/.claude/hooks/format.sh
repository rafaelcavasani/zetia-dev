#!/usr/bin/env bash
# Hook PostToolUse (Edit|Write): formata só o arquivo .py editado, em milissegundos.
# Só formata: NÃO usa `ruff check --fix` aqui, pois removeria imports "não usados"
# que o agente acabou de adicionar e ainda vai usar na próxima edição.
# Nunca falha: um erro de formatação não deve interromper o agente.
file="$(python3 -c 'import json,sys; print(json.load(sys.stdin).get("tool_input",{}).get("file_path",""))' 2>/dev/null)"
case "$file" in
  *.py) uv run --quiet ruff format "$file" >/dev/null 2>&1 ;;
esac
exit 0
