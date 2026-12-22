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
| Engine | Godot **4.7.x** (validado com 4.7.2-stable) |
| Linguagem | GDScript tipado |
| Fase | **Fase 1 (fundação) entregue, aguardando aprovação** (Fase 0 aprovada) |
| Código | protótipo de interface (21 rotas, só visual) + fundação da Fase 1: configurações, áudio, cenas, entrada, testes, exportação |
| Direitos | política **zero terceiros**: só arte própria por código ou CC0 (`docs/ASSETS_LEDGER.md`) |
| Combos | o jogo terá sistema de combos (Fase 5) |
| Próxima fase | Fase 2 (telas com fidelidade ao React), só após aprovação |

Detalhes em `docs/PROGRESS.md`.

## Como abrir

1. Instale a **Godot 4.7.x** (a mesma versão ou mais nova da série 4.7; o projeto foi salvo pela 4.7).
2. Extraia o ZIP, abra o Project Manager da Godot, **Import** e escolha `project.godot`.
3. Na primeira abertura a Godot importa as ~335 imagens (alguns segundos) e cria a pasta `.godot/` (não faz parte da entrega).
4. Pressione **F5** (cena principal: `Main.tscn`). **F3** liga o medidor de desempenho.
5. Testes: `godot --headless --import --path .` e depois `godot --headless --path . --script res://tests/run_tests.gd` (ver `docs/TESTING.md`).

Importante: a versão 4.3 citada no README do protótipo não é suficiente na prática (o projeto usa arquivos `.uid`, da 4.4+, e foi salvo pela 4.7).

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

Desenvolvimento **incremental**: uma fase por vez, cada uma testada e documentada, sem avançar sem aprovação.
Cada entrega é um ZIP **parcial** (`MemeFighter_Godot_Fase_NN.zip`) com só os arquivos novos ou alterados, mais `LEIAME_FASE_NN.txt` (como aplicar e o que remover).

## Atualização de assets e interface

A pasta `assets/` foi restaurada a partir do pacote completo de recursos fornecido pelo desenvolvedor. Inclui sprites de luta, avatares, skins, NPCs, inimigos, conquistas, ícones, cenários, itens e recursos de exploração. Consulte `docs/reports/FASE_02_INTERFACE_ASSETS.md` para o registro desta atualização.

A interface de batalha está em prioridade PC: os botões virtuais de combate foram removidos do HUD. A implementação dos comandos de combate por teclado faz parte da etapa de gameplay; os controles mobile serão adicionados posteriormente.
