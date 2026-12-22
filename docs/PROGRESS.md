# Progresso

Projeto: **porte e melhoria do Meme Fighter RPG (React Native/Expo) para a Godot 4.7.x.**

## Fases

| Fase | Situação | Evidência |
|---|---|---|
| 0. Auditoria e planejamento | **Aprovada** (tag `fase-00`) | `reports/FASE_00.md` |
| 1. Fundação sobre o protótipo | **Entregue, aguardando aprovação** | `reports/FASE_01.md`, `MemeFighter_Godot_Fase_01.zip` |
| 2 a 12 | Não iniciadas | |

## Funcionalidades implementadas (Fase 1)

- `Settings`: ConfigFile em `user://settings.cfg`, validação, padrões, sinal `changed`.
- `AudioBus`: barramentos Master/Music/SFX/Ambient, volumes ligados às configurações, música com cross-fade, pool de 8 SFX.
- `SceneRouter`: fade, carregamento em thread, parâmetros, falhas sem travar.
- `PerfOverlay`: F3 mostra FPS, tempo de quadro, pior quadro, nós e memória.
- `InputMap` com 27 ações (2 jogadores: teclado e controle; compartilhadas: interact, pause, debug_perf).
- `project.godot`: `expand`, GDScript tipado obrigatório (exceto o protótipo), autoloads.
- Exportação Windows e Linux (`export_presets.cfg`), excluindo `tools/ tests/ docs/`.
- Runner de testes próprio e 46 testes.
- **Política de direitos "zero terceiros"** (pedido do autor): limpeza de assets e textos, `ASSETS_LEDGER.md`, testes que a impõem.

## Provisório (a substituir)

| Item | Situação | Substituído em |
|---|---|---|
| 58 avatares, 28 itens, 13 cenários, 2 logos, 3 arenas, 39 ícones: **arte provisória gerada por código (CC0)** | provisório | arte própria confirmada pelo autor (P-11) |
| Slots, ranking, perfil, inventário, progresso, opções (variáveis de `main.gd`) | temporário | Fase 3 |
| Mundo, batalha, final, cutscene (HUD/prévias) | demo | Fases 8, 5, 9 |
| Listas fixas em `main.gd`; ids internos legados (`troll_face`, `sahur*`, `cara_tranquilo`, `npc_seis_sete`) | dívida | Fases 2 a 4 |

## Problemas conhecidos

- `PROTOTYPE_BASELINE.md` §4 (B1 a B14); B7 e B11 resolvidos, B4 e B5 parciais.
- Sem áudio, sem sprites de lutadores e sem a tela de créditos (a política de direitos tirou o que não era comprovadamente do autor).
- Windows e macOS não executados; aparência e FPS reais dependem do autor.

## Próximas atividades (após aprovação)

1. **Fase 2:** migrar e aprimorar as telas com fidelidade ao React (tabela por tela), sem botões de toque; recriar créditos (P-10).
2. Autor responde P-11 (quais sprites são dele), P-12 (nome Dogge), P-04b, P-06, P-07, P-09, P-10.
