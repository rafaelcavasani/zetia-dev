# Tasks — <título>

Regras: pequenas (≤ ~5 arquivos, ≤ ~1 h), ordenadas por dependência, sistema verde a cada commit.
`status`: todo | doing | review | done | blocked. `complexity`: mechanical | standard | complex.

## T-001 — <título imperativo>
- status: todo
- complexity: standard
- covers: AC-1, REQ-1
- depends_on: —
- files: `src/app/modules/<m>/domain/<arquivo>.py`; `tests/unit/<m>/test_<arquivo>.py`
- tests: unit
- done_when: <condição objetiva e verificável; ex.: "test_x passa e `make fast` verde">
- fix_loops: 0

## T-002 — <título>
- status: todo
- complexity: mechanical
- covers: AC-2, REQ-2
- depends_on: T-001
- files: ...
- tests: integration
- done_when: ...
- fix_loops: 0
