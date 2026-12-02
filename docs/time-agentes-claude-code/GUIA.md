# Guia: time de agentes autônomo no Claude Code (Python)

Time de 3 agentes (Product Engineer, Developer, QA) que entrega features **sem aprovação humana**: o fluxo é contínuo e os "gates" viram verificações automáticas (revisão da spec, QA por task, QA final, testes e checagem de arquitetura). A saída de cada demanda é uma **branch pronta** (`feat/NNN-slug`) com commits por task e um `qa-report.md`. Merge e deploy continuam com você.

## 1. O que vem no kit

```
CLAUDE.md                      regras e comandos do projeto (carregado sempre)
Makefile  pyproject.toml  .importlinter  .gitignore
.claude/
  settings.json                permissões (allow/deny) e hook de formatação
  hooks/format.sh              ruff format só no arquivo editado
  agents/                      product-engineer (opus) · developer (sonnet) · qa (sonnet)
  commands/                    /feature /spec /implement /review /fix /situacao
docs/
  CONSTITUTION.md              Python, modular, SOLID, DRY, clean code
  ARCHITECTURE.md              template do mapa do sistema
  PIPELINE.md                  protocolo do orquestrador (etapas, estados, limites)
  TESTING.md                   quais testes rodar e quando
specs/
  INDEX.md                     painel das features
  _templates/                  status, story, spec, plan, tasks, qa-report
  NNN-slug/                    (gerado) artefatos de cada feature
backlog/inbox/                 fila de demandas (.md por demanda)
scripts/run-backlog.sh         fluxo contínuo: uma sessão limpa por demanda
src/app/  tests/conftest.py    esqueleto mínimo
```

## 2. Instalação (15 minutos)

1. Copie o conteúdo do kit para a raiz do seu repositório (ou de um repositório novo com `git init`).
2. **Renomeie o pacote** `app` se quiser: `pyproject.toml` (`name`, `packages`), `.importlinter` (`root_package`, módulos) e a pasta `src/app/`.
3. Instale as dependências:
   ```bash
   uv sync            # lê [dependency-groups].dev do pyproject.toml
   ```
4. Dê permissão aos scripts: `chmod +x .claude/hooks/format.sh scripts/run-backlog.sh`.
5. Preencha o `CLAUDE.md` (nome e uma frase do projeto) e o início do `docs/ARCHITECTURE.md`. Pode ser curto: o Product Engineer completa na primeira feature.
6. Teste o ferramental antes dos agentes. Os alvos têm testes ainda vazios, então só confira se rodam:
   ```bash
   make lint types arch       # deve passar no esqueleto
   ```
   (`make unit` só passa depois de existir ao menos um teste. Isso é esperado.)
7. Commit inicial na branch principal (`git add -A && git commit -m "chore: kit do time de agentes"`). Os agentes criam branches a partir dela.
8. Abra o Claude Code na raiz e confirme que os agentes e comandos aparecem (`/agents`, digite `/` para ver os comandos). Se algum comando não aparecer, reinicie a sessão.

## 3. Quem faz o quê

| Agente | Modelo | Faz | Não faz |
|---|---|---|---|
| **Product Engineer** | Opus | Demanda → story (ACs), spec (REQs, design, testes), plan, tasks. Decide produto e técnica; atualiza ARCHITECTURE, `.importlinter`, ADRs. Registra "Decisões autônomas". | Não escreve código |
| **Developer** | Sonnet (Haiku opcional em tasks `mechanical`) | Uma task por vez, TDD, `make fast`, um commit por task. Corrige achados do QA. | Não muda spec nem arquitetura; se a spec falha, devolve `SPEC_ISSUE` |
| **QA** | Sonnet | `spec-review` (antes de codar), `task-review` (após cada task), `final-review` (`make full`, rastreabilidade, `qa-report.md`). | Não edita código nem spec |

**Por que o modelo forte só no Product Engineer:** é onde um erro custa mais (spec ruim vira retrabalho em tudo) e onde a saída é curta. O Developer executa tasks pequenas e bem especificadas, e o QA roda comandos e compara com a spec, então Sonnet atende bem aos dois.

Modelos por apelido (`opus`, `sonnet`) no frontmatter usam a versão mais recente disponível. Para fixar uma versão, troque pelo ID completo.

## 4. O fluxo contínuo

```
demanda ─► [0 preparar branch + status]
           └► [1 product-engineer] story/spec/plan/tasks
              └► [2 qa spec-review] ── reprova ──► product-engineer (amend), máx. 2x
                 └► [3 para cada task]
                       developer ──► qa task-review ── reprova ──► developer (fix), máx. 2x
                       (SPEC_ISSUE ──► product-engineer amend, máx. 2x)
                    └► [4 qa final-review] make full (+ e2e-critical) + qa-report.md
                       └► [5 encerrar] branch pronta, INDEX atualizado, resumo
```

Sem humano no meio, o que protege a qualidade é:
- **spec-review automática** antes de qualquer código (barata: não roda testes);
- **QA independente**, que julga pela spec e pelo diff, e não pela explicação do Dev;
- **rastreabilidade** AC → REQ → Task → Teste obrigatória no relatório final;
- **arquitetura verificada por máquina** (`make arch`, import-linter);
- **limites anti-loop** e estado `blocked`: quando o time não consegue, ele para essa demanda, registra o motivo e segue para a próxima.

### Comandos

| Comando | Uso |
|---|---|
| `/feature <demanda>` | Pipeline completo, de ponta a ponta |
| `/spec <demanda>` | Só especifica e valida a spec |
| `/implement <id>` | Implementa/retoma uma feature já especificada |
| `/review <id>` | Só o QA final |
| `/fix <bug>` | Faixa rápida: Dev + QA, sem Product Engineer |
| `/situacao` | Painel de estado das features (somente leitura) |

Exemplo de primeira demanda: `/feature Cadastro de clientes com nome, e-mail único e telefone; listagem paginada.`

## 5. Fluxo contínuo em fila (sem sentar na frente)

1. Crie um `.md` por demanda em `backlog/inbox/` (`01-cadastro.md`, `02-relatorio.md`...).
2. Rode `./scripts/run-backlog.sh`. Cada demanda roda em **sessão nova** (`claude -p`), o que mantém o contexto limpo e o custo previsível.
3. Resultado: `backlog/done/` (entregue) ou `backlog/blocked/` (veja `specs/NNN/status.md`).

Se a sua versão do Claude Code pedir flags diferentes para o modo não interativo, ajuste a linha do `claude -p` no script. Rode isso **em ambiente isolado** (container, VM ou worktree sem credenciais): como não há aprovação humana, o isolamento é a sua rede de segurança. As permissões em `.claude/settings.json` já bloqueiam push, merge, `rm -rf`, `sudo`, `curl`/`wget` e leitura de `.env`, mas confira a sintaxe das regras na documentação da sua versão.

## 6. Testes: o que roda e quando (resumo)

| Quando | Comando | Meta |
|---|---|---|
| A cada edição | hook `ruff format` | < 1 s |
| Fim de cada task (Dev) | `make fast` = format+lint → tipos → arquitetura → testes afetados (`--testmon`) | < 15 s |
| Revisão da task (QA) | `make fast` (+ `make integration` se tocou infra/dados) | < 30 s |
| Fim da feature (QA) | `make full` (unit+integração em paralelo + cobertura) | < 3 min |
| Feature toca fluxo crítico | `make e2e-critical` em background | conforme o fluxo |
| Noturno / CI | `make full` + `make e2e` | sem limite |

Detalhes, regras de velocidade e escopo por tipo de mudança: `docs/TESTING.md`. Se a suite ficar lenta, rode `make slowest`: costuma haver 2 ou 3 testes (banco recriado, rede real, `sleep`) responsáveis pela maior parte do tempo.

## 7. Paralelizar vários sistemas

- **Um repositório por sistema**, cada um com este kit (ou um template de repositório com o kit já dentro). Você só muda `CLAUDE.md` e `ARCHITECTURE.md`.
- **Várias features do mesmo sistema ao mesmo tempo:** um `git worktree` por feature (`git worktree add ../wt-004 -b feat/004-x`) e uma sessão do Claude Code em cada. Dentro de uma feature, as tasks rodam em sequência.
- **Vários sistemas:** um `scripts/run-backlog.sh` por repositório, cada um num terminal/container. Isso paraleliza a espera de spec e de testes.
- Atenção aos **limites de uso do plano** e ao custo por token ao paralelizar. Comece com 2 sistemas e meça (`/cost` ou o painel de uso).

## 8. Seus pontos de controle (depois, não antes)

Como o time não pede aprovação, você audita **na entrega**:
1. `specs/INDEX.md` e `/situacao`: o que está pronto e o que está bloqueado.
2. `specs/NNN/qa-report.md` → "Decisões autônomas a revisar" e "Riscos".
3. O diff da branch (`git diff main...feat/NNN-slug`). Faça o merge só quando estiver satisfeito.

Para exigir aprovação em algum ponto no futuro (por exemplo, só para mudanças de dados), adicione uma regra em `docs/PIPELINE.md` ("se `spec.md` tocar migração, pare em `stage: spec-review` e responda `RESULT: NEEDS-REVIEW`").

## 9. Ajustes e solução de problemas

| Sintoma | Causa provável | Ação |
|---|---|---|
| Specs boas mas tasks grandes demais | Template não está sendo seguido | Reforce "≤ 5 arquivos, ≤ 1 h" em `product-engineer.md` e exija `done_when` objetivo |
| Muitas voltas Dev ⇄ QA | QA reprovando por estilo | Reduza o escopo do `task-review`; só BLOQUEANTE volta |
| Custo alto | Contexto grande ou specs longas | Mantenha `CLAUDE.md` curto; use `mechanical` + Haiku; uma sessão por demanda |
| `make fast` demora | Primeira execução do testmon, ou mypy frio | Normal na 1ª vez; depois use `dmypy run -- src` se o mypy for o gargalo |
| `make arch` falha em módulo novo | `.importlinter` desatualizado | O Product Engineer deve adicionar os contratos do módulo (seção "Como adicionar um módulo") |
| Hook não formata | `uv` ou `ruff` ausentes no PATH | `uv sync`; confira `which uv` |
| Comando `/feature` não aparece | Sessão iniciada antes de copiar os arquivos | Reinicie a sessão do Claude Code |

## 10. Limites desta entrega (honestidade)

- Os arquivos foram **validados sintaticamente** (JSON, TOML, frontmatter, shell, Makefile) e o esqueleto passou em `ruff format --check`, `ruff check` e `mypy`. **Não** foram executados `import-linter`, `pytest` com os plugins, nem uma sessão real do Claude Code. Rode a primeira feature pequena e ajuste os prompts com o que observar.
- A independência do QA é garantida por **prompt e por permissões do projeto**, não por restrição de pasta por agente. Se quiser trava dura, rode o QA com um usuário/worktree de só leitura para `src/` e `tests/`.
- Escolher o modelo por chamada (Haiku em tasks `mechanical`) depende da sua versão do Claude Code; se não houver, todas as tasks usam Sonnet.
- A sintaxe de permissões (`Bash(make:*)`) e de hooks pode variar entre versões; confira na documentação.
