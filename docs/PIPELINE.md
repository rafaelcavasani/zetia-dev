# Pipeline do time (protocolo do orquestrador)

O **orquestrador** é a sessão principal do Claude Code. Subagentes não chamam outros subagentes, então **só o orquestrador delega**. Ele não especifica nem implementa: lê artefatos, delega, atualiza `status.md` e decide o próximo passo. Passe **caminhos** aos subagentes, não o conteúdo dos arquivos. Não há aprovação humana: os "gates" são verificações automáticas.

## Agentes e modelos

| Agente | Modelo | Função |
|---|---|---|
| `product-engineer` | opus | Demanda → story, spec, plan, tasks. Decide produto e técnica. |
| `developer` | sonnet | Implementa uma task por vez (TDD). Se a task for `complexity: mechanical`, o orquestrador pode delegar com modelo `haiku`, se a sua versão do Claude Code aceitar escolher o modelo por chamada. |
| `qa` | sonnet | Valida: `spec-review`, `task-review`, `final-review`. |

## Estados (`stage` em `status.md`)

`new → specifying → spec-review → implementing → final-qa → done` · qualquer estado → `blocked`.

## Limites anti-loop

| Laço | Máximo | Ao estourar |
|---|---|---|
| Revisão de spec (PE ⇄ QA) | 2 voltas | `blocked` |
| Correção por task (Dev ⇄ QA) | 2 voltas | feature `blocked` |
| Emendas de spec (`SPEC_ISSUE`) | 2 por feature | `blocked` |
| Rodadas de QA final | 2 | `blocked` |

Contadores ficam em `status.md` (`loops`).

## Etapa 0: Preparar

1. `id` = maior número em `specs/` + 1 (3 dígitos); `slug` curto em kebab-case.
2. `git status` limpo. Crie a branch `feat/<id>-<slug>` a partir da branch principal atual.
3. Crie `specs/<id>-<slug>/` copiando `specs/_templates/status.md`. Adicione a linha em `specs/INDEX.md`. `stage: specifying`.

## Etapa 1: Especificar

Delegue ao `product-engineer`: texto da demanda + pasta da feature. Espera `story.md`, `spec.md`, `plan.md`, `tasks.md`.
Se devolver `BLOCKED: <pergunta>`, vá a **Bloqueio**.

## Etapa 2: Revisão automática da spec

`stage: spec-review`. Delegue ao `qa` em modo `spec-review`.
- `VERDICT: APROVADO` → commit `docs(<id>): spec e tasks` e siga.
- `VERDICT: REPROVADO` → envie ao `product-engineer` (modo `amend`) apenas os achados **BLOQUEANTES** e repita (respeite o limite).

## Etapa 3: Implementar

`stage: implementing`. Para cada task `todo`, em ordem e respeitando `depends_on`:
1. Atualize `current_task` em `status.md`.
2. Delegue ao `developer` (caminho da feature + id da task).
3. Resultado do Dev:
   - `RESULT: DONE` → passo 4.
   - `RESULT: SPEC_ISSUE` → `product-engineer` em modo `amend` com o problema; atualize as tasks; repita o passo 2 (limite de emendas).
   - `RESULT: BLOCKED` → **Bloqueio**.
4. Delegue ao `qa` em modo `task-review` (task + commit).
   - `APROVADO` → marque a task `done`.
   - `REPROVADO` → `developer` em modo `fix` com os achados BLOQUEANTES; repita o passo 4 (limite).

## Etapa 4: QA final

`stage: final-qa`. Delegue ao `qa` em modo `final-review`: ele roda `make full` (e `make e2e-critical` se a feature toca fluxos `critical`), monta a rastreabilidade e escreve `qa-report.md`.
- `APROVADO` → Etapa 5.
- `REPROVADO` → transforme os achados BLOQUEANTES em tasks de correção (`T-F01…`) em `tasks.md`, execute a Etapa 3 só para elas e repita a Etapa 4 (limite).

## Etapa 5: Encerrar

1. `stage: done`; atualize `specs/INDEX.md`; commit `docs(<id>): artefatos finais`.
2. **Não** faça push, merge nem deploy.
3. Resposta final curta: branch, nº de commits, resultado de `make full`, lista de "Decisões autônomas" e riscos de `qa-report.md`.
4. Última linha: `RESULT: DONE <id>`.

## Bloqueio

`stage: blocked`; preencha `blocked_reason` com a pergunta ou o problema objetivo; atualize `specs/INDEX.md`; commite o estado parcial na branch. Resposta final termina com `RESULT: BLOCKED <id> — <motivo>`. Em fila (backlog), siga para a próxima demanda.

## Faixa rápida (`/fix`)

Para bug pequeno ou ajuste isolado: crie `specs/<id>-fix-<slug>/` só com `status.md` e `tasks.md` (1 task com `covers` e `done_when` derivados da descrição). Pule o `product-engineer`. Rode Etapa 3 (Dev + QA `task-review`) e uma `final-review` curta (`make full`). Se descobrir que a mudança é maior que uma task ou toca arquitetura, escale para `/feature`.

## Regras do orquestrador

- Nunca escreva código de produção ou de teste, nem edite spec: delegue.
- Atualize `status.md` a cada transição, para a feature poder ser retomada (`/implement <id>`).
- Resuma achados em ≤ 10 linhas ao repassá-los; aponte o arquivo para detalhes.
- Mantenha o contexto enxuto. Em fila de várias demandas, prefira uma sessão por demanda (`scripts/run-backlog.sh`).
- Paralelismo: entre features, use `git worktree` e uma sessão por feature. Dentro de uma feature, execute tasks em sequência.
