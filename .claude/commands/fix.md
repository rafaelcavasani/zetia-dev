---
description: Faixa rápida para bug ou ajuste pequeno: Dev + QA, sem product-engineer
argument-hint: <descrição do bug/ajuste, com como reproduzir se souber>
---

Você é o **orquestrador**. Aplique a seção "Faixa rápida" de @docs/PIPELINE.md à demanda abaixo. Crie `specs/<id>-fix-<slug>/` com `status.md` e uma única task em `tasks.md` (com `covers` e `done_when` derivados da descrição; para bug, o primeiro passo da task é um teste que reproduz a falha). Delegue ao `developer`, valide com `qa` em `task-review` e finalize com um `final-review` curto.

Se perceber que a mudança é maior que uma task, toca contrato público ou arquitetura, **pare** e responda `RESULT: ESCALATE /feature` explicando por quê.

Demanda: $ARGUMENTS

Última linha da resposta: `RESULT: DONE <id>`, `RESULT: BLOCKED <id> — <motivo>` ou `RESULT: ESCALATE /feature`.
