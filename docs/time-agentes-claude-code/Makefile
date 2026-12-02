# Alvos de qualidade e testes. Veja docs/TESTING.md para saber quando usar cada um.
# Usa .RECIPEPREFIX para que as receitas comecem com ">" em vez de TAB.
.RECIPEPREFIX := >
.DEFAULT_GOAL := fast

RUN := uv run
COV_MIN ?= 85

.PHONY: fmt lint types arch test-affected unit integration e2e e2e-critical fast full slowest

# Formata e corrige o que o ruff corrige sozinho.
fmt:
> $(RUN) ruff format .
> $(RUN) ruff check --fix .

# Apenas verifica (usado no `full` e na CI; não altera arquivos).
lint:
> $(RUN) ruff format --check .
> $(RUN) ruff check .

types:
> $(RUN) mypy

arch:
> $(RUN) lint-imports

# Só os testes impactados pelo código alterado (primeira execução roda tudo e monta o cache).
test-affected:
> $(RUN) pytest --testmon -m "unit or integration" -x -q --durations=5

unit:
> $(RUN) pytest tests/unit -n auto -q --durations=10

integration:
> $(RUN) pytest tests/integration -n auto -q --durations=10

e2e:
> $(RUN) pytest tests/e2e -q --durations=10

e2e-critical:
> $(RUN) pytest tests/e2e -m "e2e and critical" -q --durations=10

# Ciclo do Dev: após cada task.
fast: fmt types arch test-affected

# Entrega: fim da feature / CI. Unit + integration em paralelo, com cobertura.
full: lint types arch
> $(RUN) pytest tests/unit tests/integration -n auto -q --durations=10 --cov=src --cov-branch --cov-report=term-missing:skip-covered --cov-fail-under=$(COV_MIN)

# Onde está o tempo? Rode quando a suite piorar.
slowest:
> $(RUN) pytest tests/unit tests/integration -q --durations=25
