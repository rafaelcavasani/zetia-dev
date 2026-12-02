# QA Report — <NNN título>

**Veredito:** APROVADO | REPROVADO   **Data:** AAAA-MM-DD   **Branch:** feat/NNN-slug

## Resumo da entrega

<3 a 5 linhas: o que foi entregue, em quantas tasks/commits.>

## Evidências

| Verificação | Comando | Resultado | Tempo |
|---|---|---|---|
| Qualidade/tipos/arquitetura | `make lint types arch` | ok/falhou | |
| Unit + integração + cobertura | `make full` | ok/falhou (cobertura X%) | |
| E2E críticos | `make e2e-critical` | ok/falhou/não aplicável | |

## Rastreabilidade

| AC | REQ | Task | Teste | Resultado |
|---|---|---|---|---|
| AC-1 | REQ-1 | T-001 | `tests/unit/<m>/test_x.py::test_...` | passou |

## Cobertura dos arquivos alterados

| Arquivo | Cobertura |
|---|---|

## Conformidade

- Constituição (SOLID/DRY/clean code/modularidade): <ok / achados>
- `ARCHITECTURE.md`, `.importlinter`, ADRs atualizados: <sim/não>
- Definition of Done (Constituição §7): <ok / pendências>

## Achados

1. [BLOQUEANTE|MELHORIA] `<arquivo:linha>` — <problema> — <correção esperada>

## Decisões autônomas a revisar (da spec)

<Liste D-n relevantes e riscos, para o humano auditar depois.>

## Observações fora do escopo

- <bugs/melhorias vistos e não tratados>
