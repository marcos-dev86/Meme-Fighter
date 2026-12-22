# Testes

## 1. Estratégia

Runner próprio (ADR-0017), sem addons: `tests/run_tests.gd` descobre `tests/{unit,data,integration}/test_*.gd`, executa cada método `test_*` (pode usar `await`), imprime o resultado e **sai com código 1 se algo falhar ou se um script de teste não carregar**.

| Camada | Pasta | O que cobre |
|---|---|---|
| Unidade | `tests/unit/` | `Settings` (valores, validação, persistência, arquivo corrompido), `InputMap` (27 ações, sem teclas disputadas entre jogadores, controle por jogador), `AudioBus`, `PerfOverlay` |
| Dados / política | `tests/data/` | `project.godot` (1280x720, `canvas_items`, `expand`, renderer, autoloads, GDScript tipado), **ledger de assets** (pastas e contagens conferidas, statuses autorizados), preservação de nomes/conteúdo autoral, catálogo de 136 conquistas e arte correspondente, perfil local e migração de cosméticos antigos, loja de personalização (preço, saldo, bloqueio e persistência), catálogo/arte de conquistas e garantias da interface PC (sprites de lutadores, foco de teclado/controle, regras de seleção e ausência de HUD touch) |
| Integração | `tests/integration/` | `SceneRouter` (troca, parâmetros, cena inexistente, arquivo que não é cena, cena corrompida, chamada concorrente, fade, ordem dos sinais), **protótipo** (todas as telas e subtelas, 5 idiomas), **redimensionamento** (16:9, 21:9, 4:3, 16:10) |
| Manual (autor) | | aparência, FPS real, mouse/teclado/controle, fidelidade ao React (tabela por tela) |

Comandos (use o executável Godot compatível com `config/features = 4.8`):

```
godot --headless --import --path .                                             # 1ª vez: importa e gera o cache de classes
godot --headless --path . --script res://tests/run_tests.gd                    # toda a suíte
godot --headless --path . --script res://tests/run_tests.gd -- --only=settings # um arquivo
godot --headless --path . --script res://tests/run_tests.gd -- --only=audio_bus::test_play_sfx   # um método
godot --headless --path . --export-debug "Linux" builds/linux/MemeFighterRPG.x86_64              # exporta
```

Observações: (1) o import precisa rodar antes dos testes (cria o cache de `class_name`); (2) `test_scene_router::test_broken_scene...` provoca de propósito um erro de parse da engine no log (cena corrompida criada em `user://`): é esperado; (3) o modo headless não renderiza: **aparência e FPS reais não são validados aqui**.

## 2. Resultados

### Fase 1 (registro histórico da entrega anterior; não valida as alterações atuais da Fase 2)

| Teste | Resultado |
|---|---|
| Importar o projeto sem cache | passou, 0 erros/avisos |
| Suíte completa | **46 testes, 349 verificações, 0 falhas**, sem objetos vazados |
| Teste de mutação da política (áudio fora do ledger; arquivo extra numa pasta; "Troll Face" num texto; GDScript sem tipo) | os 4 **falharam como deveriam**; o estado limpo voltou a passar |
| Export de debug Linux (executável de 78 MB) | gerado; **abriu e rodou 150 quadros sem erros** |
| Export de debug Windows (`.exe` de 106 MB) | gerado; **não executado** (sem Windows aqui) |
| Conteúdo do pacote exportado (`.pck` aberto pela engine) | `i18n.json` presente (991 chaves pt), avatar carrega; **`tests/`, `tools/`, `docs/` ausentes** |
| Entrega parcial aplicada sobre a entrega da Fase 0 (simulação do que você fará) | ver `reports/FASE_01.md` |

Não testado: aparência, FPS real, teclado/mouse/controle físicos, Windows em execução, macOS.

### Fase 0 (histórico)

Importação do protótipo, `--check-only`, execução e fumaça de todas as telas: passaram (0 erros). Auditoria do original por scripts (`tools/audit/`): 422 missões, 83 NPCs, 83 itens, 136 conquistas, 17 árvores, 991 chaves x 5 idiomas.

### Fase 2 — revisão atual

A Godot 4.8.x não está instalada neste ambiente de edição. Portanto, a importação do projeto, a execução do runner e a validação visual/runtime permanecem pendentes. Foram adicionados testes para compra de aparência, bloqueio de lutadores, saldo insuficiente, recompensa de conquistas, migração de cores antigas, consistência de favoritos/apelidos/níveis, destaques do perfil, opções PC de áudio/vídeo, eventos reais de pausa/idioma e foco por teclado/controle. Verificações estáticas locais confirmaram: JSON válido; 136 IDs únicos, cada um com condição e ícone; 11 conquistas secretas; 58 avatares com 58 entradas no catálogo de preços; cinco idiomas com 1.012 chaves cada; oito poses-base presentes para os 17 lutadores; ausência de controles virtuais de combate; e 74 áudios mantidos para revisão individual. Os 1.348 assets foram comparados por SHA-256 com a revisão 02 anterior: nenhum arquivo visual ou sonoro foi acrescentado, removido ou alterado. Os testes GDScript novos ainda precisam ser executados na Godot 4.8.x; verificações estáticas não substituem o parser nem a execução da engine. O teste de limite de tamanho mantém exceção explícita para o agregado `autoload/profile_data.gd` (máximo 540 linhas), que segue com 496 linhas.
