# Progresso

Projeto: **porte e melhoria do Meme Fighter RPG (React Native/Expo) para a Godot 4.8.x.**

## Fases

| Fase | Situação | Evidência |
|---|---|---|
| 0. Auditoria e planejamento | **Aprovada** (tag `fase-00`) | `reports/FASE_00.md` |
| 1. Fundação sobre o protótipo | **Base entregue; interface PC em atualização** | `reports/FASE_01.md`, relatório de interface |
| 2. Interface PC e restauração de assets | **Em andamento** | `reports/FASE_02_INTERFACE_ASSETS.md` |
| 3 a 12 | Não iniciadas | |

## Funcionalidades da fundação

- `Settings`: ConfigFile em `user://settings.cfg`, validação, padrões, sinal `changed`.
- `AudioBus`: barramentos Master/Music/SFX/Ambient, volumes ligados às configurações, música com cross-fade, pool de 8 SFX.
- `SceneRouter`: fade, carregamento em thread, parâmetros, falhas sem travar.
- `PerfOverlay`: F3 mostra FPS, tempo de quadro, pior quadro, nós e memória.
- `InputMap` com 27 ações (2 jogadores: teclado e controle; compartilhadas: interact, pause, debug_perf).
- `project.godot`: `expand`, GDScript tipado obrigatório (exceto o protótipo), autoloads.
- Exportação Windows e Linux (`export_presets.cfg`), excluindo `tools/ tests/ docs/`.
- Runner de testes próprio; a suíte inclui verificações de perfil/assets/settings e precisa ser executada novamente no Godot.
- Registro de assets em `ASSETS_LEDGER.md`, com preservação de recursos visuais autorais e revisão individual de áudio.

## Interface PC e recursos

- Biblioteca recebida: 1.348 arquivos em 22 pastas, incluindo 385 sprites de personagens e 136 ícones de conquistas.
- Perfil: abas de informações, conquistas e personalização; 136 ícones, títulos/descrições PT-EN, 42 traduções ES/FR/JA adicionais, raridade, recompensa, filtros e segredos ocultos; avatar, fundo, moldura e apelido com persistência local.
- Seleção de lutadores: grade com avatares, prévia usando os retratos originais, confirmação em duas etapas e navegação WASD/setas/Enter/Backspace; a tela de batalha já apresenta as poses idle originais.
- Configurações: hub de categorias inspirado no protótipo React Native e valores persistidos em `user://settings.cfg`.
- PC primeiro: os botões virtuais de movimento/combate foram retirados das telas de jogo; a UI de batalha mantém apenas pausa.

## Limitações conhecidas

- A versão Godot ainda não foi executada neste ambiente com a engine. É necessário abrir na Godot 4.8.x e validar cenas, layout e importação.
- As estatísticas e desbloqueios do perfil possuem armazenamento local inicial, mas a integração com os eventos de gameplay/save ainda está pendente; por isso não são inventados resultados de partidas.
- Os 74 arquivos de áudio foram mantidos para revisão individual de procedência/licença. Não houve remoção em lote.

## Próximas atividades (após aprovação)

1. **Fase 2:** validar visualmente na Godot 4.8.x e conectar condições/progresso/desbloqueio automático das conquistas aos eventos reais do gameplay.
2. Assets visuais e autoria dos personagens já foram confirmados pelo desenvolvedor; não voltar a solicitar confirmação por sprite. As pendências restantes estão em `DECISIONS.md`.
