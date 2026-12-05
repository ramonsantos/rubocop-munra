# AGENTS.md — rubocop-munra

Gem de cops RuboCop (departamento `Munra`) consumida por apps Rails via Bundler (`path:` / `git:` / RubyGems).

## Layout

| Peça | Onde |
| --- | --- |
| Cop | `lib/rubocop/cop/munra/<snake_case>.rb` |
| Defaults / opções | `config/default.yml` (`Munra/<CopName>`) |
| Teste | `test/rubocop/cop/munra/<snake_case>_test.rb` (Minitest) |

Carregamento: `lib/rubocop/cop/munra.rb` faz `require` de todos os arquivos em `munra/`.

## Nova cop

1. Implementar em `lib/rubocop/cop/munra/`.
2. Registrar defaults em `config/default.yml`.
3. Portar/escrever teste Minitest com `inspect_cop` (`test/test_helper.rb`).
4. No app consumidor: só `Include`/`Exclude`/overrides em `.rubocop.yml` — **não** copiar a cop para o app.

Constantes de domínio (atributos, superclasses, etc.) → chaves em `default.yml` via `cop_config`. Convenções genéricas de estilo/RSpec podem ficar fixas no código.

## Comandos

```bash
bundle install
bundle exec rake test
```

## Workspace

Tarefas que tocam cops + app consumidor devem usar workspace multi-root (app + esta gem).
