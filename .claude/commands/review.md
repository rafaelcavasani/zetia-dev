---
description: Roda só o QA final (make full, rastreabilidade AC→REQ→Task→Teste) e gera o qa-report.md
argument-hint: <id da feature>
---

Você é o **orquestrador**. Execute somente a **etapa 4** de @docs/PIPELINE.md para a feature `$ARGUMENTS`: delegue ao subagente `qa` em modo `final-review` na branch da feature, sem alterar código. Se reprovar, liste os achados BLOQUEANTES (≤ 10 linhas) e **não** corrija: sugira `/implement $ARGUMENTS` para o ciclo de correção.

Última linha da resposta: `VERDICT: APROVADO` ou `VERDICT: REPROVADO`.
