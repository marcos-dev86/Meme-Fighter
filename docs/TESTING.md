# Testes

## 1. Estratégia (a partir da Fase 1)

| Camada | O que cobre | Como |
|---|---|---|
| Unidade (lógica pura) | dano, dificuldade, fórmula de crítico, grafo de missões, save/migração, remapeamento de input | GDScript sem cena; framework definido em P-08 (GdUnit4/GUT ou runner próprio) |
| Dados | ids únicos, referências existentes, `requires` sem ciclo, final alcançável, tradução completa (5 idiomas x todas as chaves) | validador em `tests/data/` |
| Integração / fumaça | cada cena carrega e roda alguns quadros sem erro; todas as telas abrem | `godot --headless` (como `tools/smoke/`) |
| Camadas | nenhum arquivo importa uma camada acima da sua (`ARCHITECTURE.md` §4) | script de verificação |
| Paridade com o original | valores numéricos de golpes, tempos e faixas de dano batem com o original | valores de referência extraídos do original (`ORIGINAL_SYSTEMS.md` §3) |
| Manual (autor) | aparência, game feel, 60 FPS reais, toque, teclado, controle | checklist por fase |

Comandos (Godot 4.7.2, Linux; ajuste o caminho do executável):

```
godot --headless --import --path .                       # importa e valida assets
godot --headless --path . --check-only --script res://scripts/main.gd
godot --headless --path . --script res://tools/smoke/smoke_prototipo.gd   # fumaça do protótipo
```

Limite conhecido: o modo headless usa renderizador "dummy": **não valida aparência nem FPS real**.

## 2. Resultados

### Fase 0 (executados de verdade, Godot 4.7.2-stable oficial, Linux, headless)

| Teste | Resultado |
|---|---|
| Importar o protótipo sem cache (335 imagens) | passou, 0 erros/avisos |
| `--check-only` em `main.gd` | passou |
| Executar `Main.tscn` por 90 quadros | passou |
| Fumaça: 20 páginas + 5 opções + 4 status + 5 etapas do Versus + 4 trocas de idioma | passou, 0 erros/avisos |
| Auditoria do original: dados lidos por script (`tools/audit/audit_counts.cjs`): 422 missões, 83 NPCs, 83 itens, 136 conquistas, 17 árvores, 5 x 991 chaves | executado |
| Auditoria de assets ausentes do original (`audit_missing_assets.py`): 1343 referências, 64 ausentes | executado |
| Testes de unidade do original (Node): 39 dos 66 arquivos rodaram antes do limite de tempo, todos passaram (1142 verificações); 3 falharam só por falta de `npm install` | parcial (suíte completa não terminou neste ambiente) |
| Integridade do protótipo: hashes de `main.gd`, `project.godot`, `Main.tscn`, `i18n.json` e contagem de `assets/` iguais ao upload | passou |

Não testado: aparência, desempenho real, mouse/toque/teclado, export.
