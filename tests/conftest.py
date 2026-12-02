"""Configuração global: markers por diretório e rede bloqueada nos testes unitários."""

from __future__ import annotations

import pytest

_LEVELS = ("unit", "integration", "e2e")


@pytest.hookimpl(tryfirst=True)
def pytest_collection_modifyitems(config: pytest.Config, items: list[pytest.Item]) -> None:
    """Aplica `unit`/`integration`/`e2e` conforme `tests/<nivel>/`, antes do filtro `-m`."""
    for item in items:
        parts = item.path.relative_to(config.rootpath).parts
        if len(parts) > 1 and parts[1] in _LEVELS:
            item.add_marker(getattr(pytest.mark, parts[1]))


@pytest.fixture(autouse=True)
def _block_network_in_unit_tests(request: pytest.FixtureRequest) -> None:
    """Testes unitários não podem abrir sockets (usa o fixture `socket_disabled`)."""
    if request.node.get_closest_marker("unit"):
        request.getfixturevalue("socket_disabled")
