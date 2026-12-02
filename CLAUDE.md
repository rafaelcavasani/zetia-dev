# <NOME DO PROJETO>

<Uma frase: o que o sistema faz e para quem.>

## Stack

- Python 3.12+, gerenciado com **uv**. Layout `src/`, pacote `app` (renomeie em `pyproject.toml`, `.importlinter` e `Makefile`).
- Qualidade: ruff (format + lint), mypy (strict), import-linter (arquitetura), pytest (+ xdist, testmon, cov, socket).

## Leitura obrigatória

@docs/CONSTITUTION.md

Leia sob demanda (não carregue sem precisar):
- `docs/ARCHITECTURE.md`: mapa do sistema (módulos, dependências, decisões).
- `docs/TESTING.md`: quais testes rodar e quando.
- `docs/PIPELINE.md`: protocolo do time de agentes.

## Comandos

| Comando | Quando |
|---|---|
| `make fast` | Após cada task: format+lint, tipos, arquitetura, testes afetados |
| `make full` | Fim da feature: tudo + cobertura |
| `make unit` / `make integration` | Rodar um nível inteiro |
| `make e2e-critical` | Só fluxos críticos, quando a feature os toca |

Nunca rode a suite completa a cada edição. Veja `docs/TESTING.md`.

## Time de agentes (fluxo autônomo, sem aprovação humana)

`product-engineer` (Opus) → `qa` spec-review (Sonnet) → `developer` (Sonnet) ⇄ `qa` task-review → `qa` final-review.
Só a sessão principal (orquestrador) delega; subagentes não chamam subagentes.
Comandos: `/feature`, `/spec`, `/implement`, `/review`, `/fix`, `/situacao`.
Artefatos de cada feature em `specs/NNN-slug/`. Protocolo completo em `docs/PIPELINE.md`.

## Regras invioláveis

- Nunca `git push`, merge, deploy nem alteração de infraestrutura. A entrega é uma **branch pronta** (`feat/NNN-slug`) com commits por task.
- Nunca ler nem escrever `.env`, segredos ou credenciais. Não adicionar segredos ao código.
- Nunca desativar teste, regra de lint ou verificação de arquitetura para "fazer passar". Exceção só com justificativa escrita no código.
- Nunca fazer `git commit --no-verify`, `git reset --hard` ou apagar histórico.
- Uma task por vez; não expandir escopo. Achado fora do escopo vira observação no relatório, não código.

## Convenções

- Branch: `feat/NNN-slug`. Commits: Conventional Commits, um por task, `feat(T-003): descrição curta`.
- Decisões estruturais viram ADR em `docs/adr/NNNN-titulo.md`. Mudou a estrutura? Atualize `docs/ARCHITECTURE.md` e `.importlinter` na mesma feature.
- Idioma: código e identificadores em inglês; artefatos, commits e documentação em português.
