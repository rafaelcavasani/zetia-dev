# Time de agentes de IA para desenvolver software (spec-driven development)

## A ideia

Em vez de uma única sessão de IA que decide, especifica, programa e valida tudo no mesmo contexto, o trabalho é dividido em **4 agentes especialistas**, cada um com prompt, ferramentas e permissões próprios. Eles se comunicam por **artefatos versionados no repositório** e o humano aprova as decisões em pontos fixos (gates).

Implementação sugerida: **Claude Code com subagentes** (`.claude/agents/`), slash commands (`.claude/commands/`) e hooks para impor os gates.

## Fluxo

```
Ideia ─► PM ─► histórias + critérios de aceite ──► GATE 1 (humano aprova)
                                                      │
         Tech Lead ◄──────────────────────────────────┘
              │  refina, questiona o PM, gera spec.md + plan.md + tasks.md
              ▼
          GATE 2 (humano aprova spec e plano técnico)
              │
              ▼
          Dev ─► implementa task a task (branch, TDD, commit por task)
              │
              ▼
          QA ─► valida implementação vs. critérios de aceite e spec
              │      └─ reprova ─► volta ao Dev (máx. 2-3 ciclos, depois escala ao humano)
              ▼
          GATE 3 (humano revisa o PR; opcional)
```

## O que cada agente faz

### 1. PM (Product Manager)
- **Papel:** decide *o que* o produto faz e *por quê*.
- **Entrada:** sua ideia / problema a resolver.
- **Saída:** `docs/stories/US-xxx.md` com história (Como / Quero / Para), critérios de aceite em Given/When/Then, fora de escopo e perguntas em aberto.
- **Ferramentas:** leitura, escrita apenas em `docs/stories/`, busca web.
- **Limites:** não escolhe tecnologia; lista dúvidas para o humano em vez de inventar respostas.

### 2. Tech Lead
- **Papel:** decide *como* construir; transforma histórias em especificação (SDD).
- **Entrada:** histórias com `status: approved` + código existente + `CLAUDE.md`.
- **Saída (em `docs/specs/<id>/`):**
  - `spec.md`: requisitos `REQ-n` rastreáveis às histórias;
  - `plan.md`: arquitetura, decisões (ADRs), trade-offs, riscos;
  - `tasks.md`: tasks pequenas, ordenadas, com dependências, arquivos afetados e como testar.
- **Ferramentas:** leitura do repositório, escrita apenas em `docs/specs/`.
- **Limites:** não escreve código de produção; devolve ambiguidades ao PM/humano antes de especificar; nunca marca `approved`.

### 3. Desenvolvedor
- **Papel:** implementa exatamente o que as tasks pedem.
- **Entrada:** `tasks.md` com `status: approved`.
- **Saída:** código, testes e um commit por task, em branch/worktree próprio.
- **Ferramentas:** edição de arquivos, bash, git.
- **Limites:** uma task por vez; não altera spec nem escopo; se a spec parecer errada, para e reporta.

### 4. QA
- **Papel:** verifica se o que foi implementado bate com o que PM e TL planejaram.
- **Entrada:** histórias + spec + diff (não o raciocínio do Dev).
- **Saída:** `qa-report.md` com resultado por critério de aceite (passou/falhou/evidência) e matriz de rastreabilidade `US → REQ → Task → Teste`.
- **Ferramentas:** leitura, bash para rodar testes, escrita apenas no relatório.
- **Limites:** não edita `src/`; escreve testes de aceite a partir dos critérios *antes* de olhar o código, para manter independência.

## Humano no loop

| Gate | Aprova | Como |
|---|---|---|
| 1 | Histórias do PM | muda `status: approved` no arquivo |
| 2 | Spec, plano e tasks do TL | idem |
| 3 | PR final (opcional) | revisão normal de PR |

Hooks bloqueiam edição em `src/` enquanto `tasks.md` não estiver `approved`.

## Estrutura de arquivos

```
.claude/
  agents/      pm.md  tech-lead.md  dev.md  qa.md
  commands/    story.md  spec.md  implement.md  qa.md
CLAUDE.md      # stack, convenções, comandos de teste, regras de qualidade
docs/
  stories/US-001-nome.md
  specs/001-nome/
    spec.md  plan.md  tasks.md  qa-report.md
```

## Boas práticas

1. IDs de rastreabilidade do início ao fim (`US → REQ → T → TEST`).
2. QA independente: só vê spec, critérios e diff.
3. Limite de ciclos Dev ⇄ QA; depois escala ao humano.
4. "Fora de escopo" explícito em cada história.
5. Modelo mais forte para PM e TL; mais barato para o Dev em tasks bem especificadas.
6. `CLAUDE.md` enxuto; detalhes de cada feature vivem nos artefatos.
7. Comece com uma feature pequena e ajuste o fluxo a partir do que travar.
