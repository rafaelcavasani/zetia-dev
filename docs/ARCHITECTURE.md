# ARCHITECTURE

> Template. Preencha na primeira feature e **mantenha atualizado**: o `product-engineer` atualiza este arquivo sempre que a estrutura muda; o `qa` confere. Agentes leem este arquivo em vez de explorar o repositório inteiro, então seja curto e preciso. Remova os comentários `<!-- -->` ao preencher.

_Última atualização: <data> (feature <NNN>)_

## 1. Visão geral

<!-- 3 a 5 linhas: o que o sistema faz, para quem, qual o fluxo de valor principal. -->

## 2. Contexto e integrações externas

<!-- Atores e sistemas externos. Um diagrama Mermaid ajuda. -->

```mermaid
flowchart LR
    Usuario --> App
    App --> BancoDeDados[(Banco)]
    App --> ServicoExterno[[Serviço externo]]
```

| Integração | Direção | Protocolo | Onde vive no código | Falha: o que acontece |
|---|---|---|---|---|
| <nome> | entrada/saída | HTTP/fila/arquivo | `modules/<m>/infrastructure/...` | <retry/fallback> |

## 3. Stack

- Python 3.12+, uv · ruff · mypy strict · pytest · import-linter
- <framework web/CLI> · <banco> · <fila/cache, se houver>

## 4. Estrutura de pastas

```
src/app/
  main.py                 # composition root: monta dependências
  shared/                 # kernel mínimo (config, logging, erros, tipos)
  modules/
    <modulo>/
      __init__.py         # API pública do módulo (único ponto de entrada)
      domain/             # entidades, value objects, regras, Protocols
      application/        # casos de uso (orquestram o domínio)
      infrastructure/     # repositórios, clientes HTTP, adaptadores
      api/                # rotas/CLI (opcional)
tests/
  unit/<modulo>/          # rápidos, sem I/O
  integration/<modulo>/   # banco/filas reais ou containers
  e2e/                    # só fluxos críticos
specs/NNN-slug/           # artefatos de cada feature
docs/                     # constituição, arquitetura, ADRs, pipeline, testes
```

## 5. Módulos

| Módulo | Responsabilidade | API pública (exports) | Depende de (via API) | Dono dos dados |
|---|---|---|---|---|
| `<modulo>` | <uma frase> | `<Classe/função>` | `<outro módulo>` | `<tabelas/coleções>` |

## 6. Regras de dependência

- `api`/`infrastructure` → `application` → `domain`. Domínio sem I/O nem frameworks.
- Entre módulos: só pela API pública (`__init__.py`). Verificado por `make arch`.
- `shared` nunca importa `modules`.
- Contratos ativos em `.importlinter`: <liste>.

## 7. Fluxos principais

<!-- Um subtítulo por fluxo crítico: passos entre módulos, tabelas tocadas, eventos emitidos. -->

### 7.1 <Nome do fluxo>
1. ...

## 8. Modelo de dados

<!-- Entidades principais, relacionamentos, invariantes. Link para migrações. -->

## 9. Configuração e segredos

| Variável | Uso | Obrigatória | Padrão |
|---|---|---|---|
| `<VAR>` | <para quê> | sim/não | <valor> |

## 10. Observabilidade e erros

<!-- Logging, métricas, correlação, política de retry/timeouts, erros de domínio principais. -->

## 11. Qualidade e testes

- Níveis e gatilhos: `docs/TESTING.md`. Fluxos marcados `critical`: <liste>.
- Meta de cobertura: <85%> nos módulos novos.

## 12. Decisões (ADRs)

| ADR | Título | Status |
|---|---|---|
| 0001 | <título> | aceita |

## 13. Como adicionar um módulo

1. Criar `src/app/modules/<m>/{domain,application,infrastructure}/` e `__init__.py` com a API pública.
2. Adicionar contratos do módulo em `.importlinter` (camadas e pureza do domínio).
3. Registrar o módulo na tabela da seção 5 e as dependências da seção 6.
4. Criar `tests/unit/<m>/` e `tests/integration/<m>/`.
5. Ligar no `main.py` (composition root).
6. ADR, se a escolha for estrutural.

## 14. Dívidas conhecidas

<!-- O que foi simplificado de propósito, com a feature que o gerou. -->
