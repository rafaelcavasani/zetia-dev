# Testes: o que rodar e quando

Objetivo: **feedback em segundos no ciclo do Dev** e confiança total só nos pontos de entrega. Nunca rode a suite completa a cada edição.

## Níveis

| Nível | Pasta | Marker | O que testa | Regras |
|---|---|---|---|---|
| Unitário | `tests/unit/` | `unit` | Regras de domínio e casos de uso com *fakes* | Sem I/O nem rede (bloqueada por `pytest-socket`). Alvo: < 50 ms por teste |
| Integração | `tests/integration/` | `integration` | Adaptadores reais (banco, HTTP local, arquivos) | Isolado por worker do xdist; banco por teste via transação com rollback |
| E2E | `tests/e2e/` | `e2e` (+ `critical`) | Fluxos completos de ponta a ponta | Só fluxos críticos; poucos; lentos por natureza |

O marker é aplicado **pelo diretório** (`tests/conftest.py`): não escreva `@pytest.mark.unit` à mão. Use `@pytest.mark.critical` apenas em E2E de fluxos que não podem quebrar.

## Gatilhos: quem roda o quê

| Momento | Quem | Comando | Alvo |
|---|---|---|---|
| Após cada edição de arquivo `.py` | hook | `ruff format <arquivo>` | < 1 s |
| Escrever o teste (red) | Dev | `uv run pytest <arquivo_do_teste> -x -q` | segundos |
| Fim de cada task | Dev | `make fast` | < 15 s |
| Revisão da task | QA | `make fast` + testes dos ACs da task | < 30 s |
| Fim da feature | QA | `make full` | < 3 min |
| Feature toca fluxo `critical` | QA | `make e2e-critical` (em background) | conforme o fluxo |
| Noturno / CI | CI | `make full` + `make e2e` | sem limite |

`make fast` = `fmt` (ruff format + `check --fix`) → `types` (mypy) → `arch` (import-linter) → `test-affected`.
`test-affected` roda `pytest --testmon`, que só executa os testes impactados pelo código alterado desde a última execução, com `-x` (para no primeiro erro).

## Como manter a suite rápida

1. **Meça sempre.** Todos os alvos de `make` mostram `--durations`. Rode `make slowest` quando o tempo piorar.
2. **Paralelize.** `unit` e `integration` usam `pytest-xdist` (`-n auto`). Integração precisa de recurso isolado por worker (use `worker_id` para nome de banco/porta/diretório).
3. **Banco barato.** Crie o schema uma vez por sessão (`scope="session"`) e isole cada teste com transação + rollback. Evite recriar tabelas por teste.
4. **Sem rede.** Unitários bloqueiam sockets. Chamadas externas são *fakes* do `Protocol`; em integração, use um servidor local ou *recorded responses*.
5. **Sem `sleep`.** Injete relógio/temporizador no código (`Clock` como `Protocol`) e use um fake nos testes.
6. **Fixtures baratas.** Escopo mais amplo possível sem vazar estado; fábricas leves em vez de cargas de dados enormes.
7. **Nível mais baixo que dê confiança.** Se um comportamento se prova em unitário, não crie E2E para ele.
8. **Teste lento é defeito.** Unitário > 200 ms ou integração > 2 s: investigue, otimize ou mova de nível. Não ignore nem marque `skip`.
9. **Rodar longo em background.** O orquestrador e o QA usam execução em background para `integration`/`e2e` e seguem com a análise estática e a revisão de código enquanto a suite roda.
10. **Cache de CI.** Cacheie `uv` e `.mypy_cache`; divida `integration` em shards (`--splits` com `pytest-split`) quando passar de ~3 min.

## Regras para o QA decidir o escopo

- Mudança só em `domain/`/`application/` → `make fast` na task; `make full` no fim.
- Mudou `infrastructure/` ou esquema de dados → inclua `make integration` completo antes do veredito da task.
- Mudou contrato público de módulo ou fluxo `critical` → `make full` **e** `make e2e-critical`.
- Mudou só documentação/artefatos → não rode testes.
- Falha intermitente (*flaky*) = BLOQUEANTE: reporte o teste e a causa provável; não repita até passar.

## Cobertura

`make full` exige 85% de cobertura de linhas e ramos no total (`--cov-fail-under`). O QA também confere se **os arquivos alterados pela feature** têm cobertura equivalente, para que a média não esconda código novo sem teste.
