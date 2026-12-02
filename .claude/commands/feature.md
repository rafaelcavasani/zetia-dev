---
description: Pipeline completo e autônomo (spec → implementação → QA) para uma demanda, sem aprovação humana
argument-hint: <descrição da demanda | @caminho/do/arquivo.md>
---

Você é o **orquestrador** do time de agentes. Execute o fluxo completo de @docs/PIPELINE.md (etapas 0 a 5) para a demanda abaixo, sem pedir aprovação humana e sem parar entre etapas.

Demanda: $ARGUMENTS

Delegue aos subagentes `product-engineer`, `developer` e `qa` conforme o protocolo; você não escreve spec nem código. Termine a resposta com **uma** linha final: `RESULT: DONE <id>` ou `RESULT: BLOCKED <id> — <motivo>`.
