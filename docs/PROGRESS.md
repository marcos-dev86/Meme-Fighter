# Progresso

Projeto: **porte e melhoria do Meme Fighter RPG (React Native/Expo) para a Godot 4.8.x.**

## Fases

| Fase | Situação | Evidência |
|---|---|---|
| 0. Auditoria e planejamento | **Aprovada** (tag `fase-00`) | `reports/FASE_00.md` |
| 1. Fundação sobre o protótipo | **Base entregue; interface PC em atualização** | `reports/FASE_01.md`, relatório de interface |
| 2. Interface PC, perfil e restauração de assets | **Em andamento** | `reports/FASE_02_INTERFACE_ASSETS.md`, `reports/FASE_02_REV03.md`, `reports/FASE_02_REV04.md` |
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
- Perfil: abas de informações, conquistas e personalização; 136 ícones, títulos/descrições PT-EN, traduções ES/FR/JA disponíveis no protótipo, raridade, recompensa, filtros, progresso e segredos ocultos; destaques dos quatro troféus de maior raridade na visão geral; avatar, fundo, moldura e apelido com persistência local.
- Loja de aparência do perfil: catálogo de avatares com preço individual, exigência de desbloqueio para retratos de lutadores, compra direta de NPCs/memes, 17 fundos (10 cores gratuitas + 7 efeitos pagos) e 8 molduras; validação de saldo, coleção de itens e equipar somente itens próprios. Os sete efeitos do fundo do perfil têm renderização própria e animação leve.
- Recompensas locais: as 136 conquistas receberam condições declarativas portadas do protótipo; alterações de contadores e coleções reavaliam condições automaticamente, com recompensa Diamond Meme apenas uma vez. Compra de avatar/fundo/moldura atualiza coleções e contadores; salvar apelido, criar mundo, pausar uma luta e trocar idioma atualizam apenas os eventos reais disponíveis. Nenhuma vitória ou evento de combate é simulado.
- Seleção de lutadores: grade com avatares, prévia usando os retratos originais, confirmação em duas etapas e navegação WASD/setas/Enter/Backspace; P1 e 2P só escolhem lutadores liberados, enquanto o lado CPU pode usar o elenco completo.
- Navegação PC: cada tela entrega foco inicial a um controle, botões exibem borda de foco e o cursor da seleção de lutadores mantém o foco sincronizado; menus podem ser percorridos por teclado/controle sem clique inicial.
- Configurações: hub de categorias inspirado no protótipo React Native e valores persistidos em `user://settings.cfg`; áudio inclui volume Master e vídeo agora oferece tela cheia, V-Sync e FPS, com aplicação imediata; mudança real de idioma contabiliza a conquista secreta correspondente.
- Perfil: migração de cores antigas também normaliza listas de itens adquiridos, o apelido respeita o limite de 14 caracteres, favoritos exigem lutadores liberados, e molduras neon/fogo/arco-íris têm efeitos próprios.
- Pausa da luta conta somente ao entrar no estado pausado; não contabiliza ao retomar nem ao pausar o mundo. Os contadores `level` e `level_max` foram reconciliados para manter as conquistas de nível ligadas ao mesmo valor, inclusive em perfis antigos.
- PC primeiro: os botões virtuais de movimento/combate foram retirados das telas de jogo; a UI de batalha mantém apenas pausa.

## Limitações conhecidas

- A versão Godot ainda não foi executada neste ambiente com a engine. É necessário abrir na Godot 4.8.x e validar cenas, layout e importação.
- As estatísticas de combate, chefes, ilhas, cosméticos e desbloqueios de história ainda dependem dos sistemas de gameplay/save das fases seguintes. Não são inventados resultados de partidas. Nesta revisão, apenas eventos que já existem na interface (salvar apelido, criar mundo e compras de personalização) atualizam seus respectivos dados/conquistas.
- Os 74 arquivos de áudio foram mantidos para revisão individual de procedência/licença. Não houve remoção em lote.

## Próximas atividades (após aprovação)

1. **Fase 2:** validar visualmente na Godot 4.8.x e conectar as demais estatísticas e coleções de conquista aos eventos reais do gameplay conforme os sistemas de luta, história, chefes, torre e mergulho forem implementados.
2. Assets visuais e autoria dos personagens já foram confirmados pelo desenvolvedor; não voltar a solicitar confirmação por sprite. As pendências restantes estão em `DECISIONS.md`.
3. Validar a nova loja do perfil na Godot 4.8.x: compra com saldo suficiente/insuficiente, avatar de lutador bloqueado/liberado, compra de NPC, equipamento e persistência após reiniciar.
4. Validar o foco de teclado/controle em cada tela e a navegação completa da seleção do VERSUS (P1, CPU e P2 humano).
