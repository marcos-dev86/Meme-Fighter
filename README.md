# Meme Fighter RPG — versão Godot

**Meme Fighter RPG** é um jogo de luta 2D com RPG de exploração, criado originalmente em React Native/Expo/TypeScript
(rascunho: https://github.com/marcos-dev86/Meme-Fighter-Game).

**Este projeto é o porte e a melhoria do jogo original para a Godot Engine.** O jogo não está sendo convertido linha por linha:
está sendo **reconstruído** com a arquitetura da Godot (cenas, nós, recursos e sinais), preservando a identidade, os personagens,
as mecânicas e o universo, e **melhorando** o que o original deixou como rascunho (organização, desempenho, entrada por teclado e
controle, persistência, testes e polimento de game feel).

Início no **PC** (Windows e Linux; macOS quando viável); a arquitetura já nasce preparada para **Android e iOS** (Fase 12).
O repositório original **não é modificado**: serve só de referência.

## Estado atual

| | |
|---|---|
| Engine | Godot **4.8.x** (a versão de projeto declarada em `project.godot`; runtime precisa ser validado localmente) |
| Linguagem | GDScript tipado |
| Fase | **Fase 2 (interface PC/assets) em andamento**; fundação Fase 1 integrada |
| Código | protótipo de interface (21 rotas, só visual) + fundação da Fase 1: configurações, áudio, cenas, entrada, testes, exportação |
| Direitos | assets visuais e textos autorais confirmados pelo desenvolvedor; áudio revisado individualmente (`docs/ASSETS_LEDGER.md`) |
| Combos | o jogo terá sistema de combos (Fase 5) |
| Próxima fase | validação visual/runtime da interface Godot |

Detalhes em `docs/PROGRESS.md`.

## Como abrir

1. Instale a **Godot 4.8.x** (confira a versão instalada antes de abrir o projeto).
2. Extraia o ZIP, abra o Project Manager da Godot, **Import** e escolha `project.godot`.
3. Na primeira abertura a Godot importa os assets do projeto (alguns segundos) e cria a pasta `.godot/` (não faz parte da entrega).
4. Pressione **F5** (cena principal: `Main.tscn`). **F3** liga o medidor de desempenho.
5. Testes: `godot --headless --import --path .` e depois `godot --headless --path . --script res://tests/run_tests.gd` (ver `docs/TESTING.md`).

A versão da engine declarada em `project.godot` é 4.8; confirme compatibilidade ao abrir.

## Documentação

| Documento | Conteúdo |
|---|---|
| `docs/ORIGINAL_SYSTEMS.md` | **Sistemas existentes** no jogo original (o que será reconstruído) e a cobertura atual |
| `docs/PROTOTYPE_BASELINE.md` | Diagnóstico do protótipo recebido e como ele será absorvido |
| `docs/ARCHITECTURE.md` | **Arquitetura**, estrutura de pastas (atual e alvo), convenções, mapa de migração |
| `docs/ROADMAP.md` | **Plano detalhado** por fase, critérios de conclusão e riscos |
| `docs/DECISIONS.md` | Decisões tomadas e perguntas pendentes |
| `docs/ASSETS_AUDIT.md` | Recursos reutilizáveis e direitos de uso |
| `docs/TESTING.md` | Estratégia e resultados de testes |
| `docs/ASSETS_LEDGER.md` | **Origem e licença de todo asset** (verificado por teste) |
| `docs/PROGRESS.md` | Progresso, problemas conhecidos, próximos passos |
| `docs/reports/FASE_00.md` | Relatório da Fase 0 |
| `tools/` | Scripts offline (auditoria do original, teste de fumaça do protótipo) |

## Regras do projeto

Desenvolvimento incremental, com validação e documentação por etapa. As entregas desta etapa são ZIPs completos do projeto Godot; não são gerados arquivos BUNDLE.

## Atualização de assets e interface

A pasta `assets/` foi restaurada a partir do pacote completo de recursos fornecido pelo desenvolvedor. Inclui sprites de luta, avatares, skins, NPCs, inimigos, conquistas, ícones, cenários, itens e recursos de exploração. Consulte `docs/reports/FASE_02_INTERFACE_ASSETS.md` para o registro desta atualização.

O perfil já apresenta o catálogo de 136 conquistas com ícones originais, nomes, descrições, raridade, progresso e recompensa, respeitando conquistas secretas; os sete fundos de efeito e as molduras animadas também foram portados. A navegação das telas possui foco visível por teclado/controle, e a seleção de lutadores respeita os desbloqueios do protótipo. A interface de batalha está em prioridade PC: os botões virtuais de combate e o editor visual de D-pad foram removidos. A batalha ainda é uma tela demonstrativa com poses `idle.png`; a lógica de combate por teclado será implementada nas fases de gameplay. Os controles mobile serão adicionados posteriormente.


### Opções PC

A tela de opções separa áudio, vídeo, jogo, controles, idioma e cutscenes. O áudio permite ajustar Master, música, ambiente e efeitos. A categoria de vídeo persiste tela cheia, V-Sync e exibição de FPS; tela cheia e V-Sync são aplicados assim que alterados.

### Perfil e conquistas

A visão geral do perfil mostra até quatro conquistas desbloqueadas, priorizando as raridades mais altas. Cada destaque usa o ícone original e abre a coleção completa ao ser selecionado. Os contadores `level` e `level_max` são sincronizados para preservar compatibilidade com saves antigos e com as condições das conquistas.
