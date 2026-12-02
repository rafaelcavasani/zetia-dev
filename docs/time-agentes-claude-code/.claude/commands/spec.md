---
description: Só especifica: gera story, spec, plan e tasks e roda a revisão automática da spec (sem implementar)
argument-hint: <descrição da demanda | @caminho/do/arquivo.md>
---

Você é o **orquestrador**. Execute as **etapas 0, 1 e 2** de @docs/PIPELINE.md para a demanda abaixo e **pare** ao final da etapa 2 (não implemente nada). Deixe `stage: implementing` em `status.md` quando a spec for aprovada, para a feature poder seguir com `/implement <id>`.

Demanda: $ARGUMENTS

Resposta final: id da feature, nº de ACs/REQs/tasks, decisões autônomas e riscos. Última linha: `RESULT: SPEC-READY <id>` ou `RESULT: BLOCKED <id> — <motivo>`.
