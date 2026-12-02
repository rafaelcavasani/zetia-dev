# Constituição do Projeto

Princípios que todo agente segue. Em conflito, **a constituição vence** qualquer spec ou task. Só se altera por ADR.

## 1. Arquitetura modular

1.1 O sistema é dividido em **módulos verticais** em `src/app/modules/<modulo>/`, cada um com uma responsabilidade de negócio clara.
1.2 Cada módulo tem camadas: `domain` (regras puras, sem I/O), `application` (casos de uso), `infrastructure` (banco, HTTP, filas, arquivos) e `api` (entrada: HTTP/CLI). Dependências apontam para dentro: `api`/`infrastructure` → `application` → `domain`.
1.3 A **API pública** de um módulo é somente o que seu `__init__.py` exporta. Um módulo nunca importa `domain`, `application` ou `infrastructure` de outro.
1.4 Módulos conversam por API pública (via `Protocol` injetado) ou por eventos de domínio. Nunca pelo banco de outro módulo.
1.5 `shared/` é um kernel mínimo (config, logging, erros base, tipos). Nunca importa `modules/`. Se virou gaveta de utilidades, há algo errado.
1.6 Existe um único *composition root* (`main.py`) que monta as dependências. Nenhuma outra camada instancia infraestrutura.
1.7 As regras são verificadas por `make arch` (import-linter). Novo módulo ⇒ atualizar `.importlinter` e `docs/ARCHITECTURE.md` na mesma feature.

## 2. SOLID em Python

- **S (responsabilidade única):** uma razão para mudar por classe/módulo/função. Função ≤ 20 linhas; classe coesa; arquivo ≤ 300 linhas.
- **O (aberto/fechado):** variação de comportamento por `Protocol`, estratégia ou registro, não por `if/elif` que cresce a cada caso.
- **L (substituição de Liskov):** uma implementação de `Protocol` ou subclasse honra o contrato (tipos, exceções, pré/pós-condições) sem surpresas.
- **I (segregação de interface):** `Protocol`s pequenos e focados no cliente. Nada de "interface Deus".
- **D (inversão de dependência):** `application` depende de abstrações (`Protocol`) definidas no `domain`/`application`; a infraestrutura as implementa. Dependências entram por construtor.

## 3. DRY

- Elimine duplicação de **conhecimento** (regra de negócio, constante, esquema, mensagem). Duplicação acidental de poucas linhas é tolerada até a 3ª ocorrência (regra dos três).
- Uma regra de negócio vive em um único lugar, no `domain`. Configuração e constantes são centralizadas (`shared/config.py` ou no módulo dono).
- Não crie abstração prematura para "evitar repetição" que ainda não existe. Abstração errada custa mais que duplicação.

## 4. Código limpo

- Nomes revelam intenção; sem abreviações obscuras. Funções fazem uma coisa, em um nível de abstração.
- **Type hints obrigatórios** em tudo que é público; `mypy --strict` verde; `Any` só com justificativa.
- Complexidade ciclomática ≤ 8; no máximo 5 parâmetros (agrupe em objeto/`dataclass`); retorno antecipado em vez de aninhamento profundo.
- Sem números ou strings mágicos. Sem código morto, sem `print`, sem comentário que repete o código. Comente o **porquê**, não o quê.
- Erros: exceções de domínio específicas; nunca `except Exception: pass`; erros inesperados são registrados e propagados. Falhe cedo, valide nas bordas (pydantic/dataclasses), não no meio.
- Efeitos colaterais explícitos e isolados na infraestrutura. Prefira funções puras e objetos imutáveis (`frozen=True`) no domínio.
- Logging estruturado via `logging`; nunca registrar dados sensíveis.

## 5. Testes

- Toda regra de aceite (AC) tem teste. Escreva o teste antes do código (red → green → refactor).
- Pirâmide: muitos unitários rápidos, poucos de integração, pouquíssimos E2E (só fluxos críticos).
- Testes determinísticos, independentes e sem rede nos unitários. Nome pelo comportamento: `test_<situacao>_<resultado>`. Estrutura Arrange-Act-Assert.
- Prefira *fakes* que implementam o `Protocol` a `mock` com `assert_called`. Teste comportamento, não implementação.
- Teste lento ou instável é defeito: corrija ou mova de nível, nunca ignore. Veja `docs/TESTING.md`.

## 6. Segurança e dados

- Entrada externa nunca é confiável: valide e normalize nas bordas. Consultas sempre parametrizadas.
- Segredos só por variável de ambiente/gerenciador de segredos; nunca no código, em logs ou em artefatos.
- Dependências novas exigem justificativa na spec (necessidade, alternativa na stdlib, manutenção) e versão fixada no lock.
- Migrações de dados são reversíveis ou têm plano de rollback descrito na spec.

## 7. Processo e Definition of Done

Uma feature só está **pronta** quando:
1. Todo AC tem teste e o `qa-report.md` mostra a rastreabilidade AC → REQ → Task → Teste.
2. `make full` verde e `make arch` sem violações.
3. `docs/ARCHITECTURE.md`, `.importlinter` e ADRs refletem qualquer mudança estrutural.
4. Um commit por task, na branch `feat/NNN-slug`; nada empurrado ou mergeado.
5. Decisões tomadas sem humano estão registradas em `spec.md` → "Decisões autônomas".

## 8. Autonomia: como decidir sem aprovação humana

Diante de ambiguidade, escolha nesta ordem: (1) o que segue o padrão já existente no código; (2) a opção mais simples que cumpre os ACs; (3) a mais reversível; (4) a que adiciona menos dependências. **Registre** a decisão e a alternativa descartada.
**Pare e marque `blocked`** apenas se: faltar credencial/conta externa; a decisão for financeira, legal ou de dados irreversível; ou a demanda for contraditória sem leitura segura. Bloquear uma demanda não bloqueia as outras.
