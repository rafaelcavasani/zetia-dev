# Spec — <título>

## Resumo técnico

<3 a 5 linhas: abordagem escolhida e por quê.>

## Requisitos

- **REQ-1** (cobre AC-1): <requisito objetivo, verificável>
- **REQ-2** (cobre AC-1, AC-2): ...

## Design

### Módulos afetados
| Módulo | Camada | Mudança |
|---|---|---|
| `<m>` | domain/application/infrastructure/api | <o que muda> |

### Contratos e modelos
<Tipos, `Protocol`s, esquemas, endpoints/CLI, eventos. Assinaturas, não implementação.>

### Fluxo principal, alternativos e erros
1. <passo> ...
- Erro `<ExcecaoDeDominio>` quando <condição> → <comportamento>.

## Estratégia de testes (AC → teste)

| AC | REQ | Nível | Teste (arquivo::nome) | Crítico? |
|---|---|---|---|---|
| AC-1 | REQ-1 | unit | `tests/unit/<m>/test_x.py::test_<situacao>_<resultado>` | não |

## Decisões autônomas

| ID | Decisão | Motivo | Alternativa descartada | Reversível? |
|---|---|---|---|---|
| D-1 | <decisão> | <motivo> | <alternativa> | sim/não |

## Riscos e pontos de atenção

- <risco> → <mitigação>

## Histórico de emendas

- <data> — <o que mudou e por quê (achado do QA / SPEC_ISSUE)>
