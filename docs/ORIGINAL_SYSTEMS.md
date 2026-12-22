# Sistemas do projeto original (Fase 0: auditoria)

> **Contexto:** o Meme Fighter RPG original (React Native/Expo/TypeScript) está sendo **portado e melhorado para a Godot Engine**.
> Este documento lista **o que existe no original** e, portanto, **o que será reconstruído** (não copiado linha por linha).
> O repositório original é só referência e **não é modificado**. Os assets visuais e textos fornecidos pelo desenvolvedor são autorais e devem ser preservados (ADR-0015); áudios passam por revisão individual de licença. A coluna "Na Godot hoje" (§16) mostra o que o protótipo já cobre.

Fonte: https://github.com/marcos-dev86/Meme-Fighter-Game (branch `main`, commit `f31d987`, clonado em dezembro de 2026).
Os números abaixo vêm do código real: ou foram lidos no fonte, ou obtidos executando os módulos de dados do original no Node
(`tools/audit/audit_counts.cjs`). O que NÃO foi verificado está marcado como **[a verificar]**.

## 0. Cobertura desta auditoria (honestidade sobre o que foi lido)

| Fonte | Situação |
|---|---|
| `README.md`, `package.json`, `app.json`, `LICENSE` | lidos por inteiro |
| `docs/` (HISTORIA, CAMPANHAS, HABILIDADES, MUNDO_E_MOVIMENTO, MEMES, SPRITES_V2, FUNDOS_E_TELAS, CUTSCENES, APK_CHECKLIST) | lidos por inteiro |
| `docs/AUDIT.md` (137 KB, diário técnico), `EFEITOS.md`, `TESTES.md` | só consultados por busca (grep); **não lidos por inteiro** |
| Código de luta (`Fighter.ts`, `CpuController.ts`, `damageRoll.ts`, `difficulty.ts`, `stages.ts`) | lidos (parcialmente `Fighter.ts`: ~340 de 908 linhas) |
| `battleModes.ts`, `supremes.ts`, `saveState.ts`, `controlsLayout.ts`, `fighterRegistry.ts` | só o início (tipos e comentários) |
| `BattleScreen.tsx` (1801 linhas), `WorldScreen.tsx` (1882 linhas) | só constantes por busca; **não lidos** |
| Módulos de dados (missões, NPCs, itens, conquistas, árvores, i18n) | **executados** no Node para contagem; conteúdo não lido linha a linha |
| Testes | dos 66 arquivos de unidade, 39 rodaram e passaram (1142 verificações) antes do tempo limite de 200 s; 3 falharam só por falta de `npm install` (dependência React Native ausente neste ambiente). A suíte completa **não** terminou aqui |

Cada fase futura começa relendo, em profundidade, o trecho do original que ela reconstrói (passo 1 do fluxo obrigatório).

## 1. Visão geral

- **O que é:** RPG de ação 2D em visão de cima (mundo de ilhas) com lutas de arena 2D estilo "Mortal Kombat" (vista lateral). Modos: história (17 campanhas), Versus (CPU ou 2 jogadores), Torre de Desafios, Cassino, mergulho no mar.
- **Stack:** Expo SDK 58, React Native 0.88, React 19, expo-router, TypeScript, Reanimated. Roda em Android/iOS e no navegador. Orientação sempre paisagem.
- **Tamanho:** ~66 mil linhas de TypeScript em `src/`; 155 MB no repositório (assets 47 MB, `tools/` 30 MB, testes 1,4 MB).
- **Origem do motor de luta:** o próprio código diz que `Fighter.ts` é "port fiel" de um jogo web anterior (`legacy/battle-web`, canvas). Os números de combate foram afinados lá.
- **Natureza:** rascunho em evolução ("RASCUNHO DE JOGO MOBILE" na descrição do repositório). Créditos no jogo: "Direção e programação: Marcos Gabriel", projeto escolar (1º M-TEC Desenvolvimento de Sistemas).
- **Idiomas:** pt-BR, en, es, fr, ja; 991 chaves por idioma.

### Divergências entre a documentação do original e o código

1. Os documentos falam de "16 lutadores jogáveis"; o `ROSTER` do código tem **17** (Dogge, Gadigago e outros 15), mais o chefe `sea_beast` (18 chaves em `CharacterKey`). As campanhas são 17 (Dogge + 16), coerente com 17 jogáveis.
2. `MUNDO_E_MOVIMENTO.md` diz que o mapa vem de `mapa.webp`; o código usa dados RLE gerados (`world/mapData.ts`, 197 KB) a partir de `mapa.jpg`. Não existe `mapa.webp` no repositório.
3. `src/game/cosmetics/skinSources.ts` referencia 64 PNGs em `assets/skins/{dogge,gadigago}/{floresta,gelo,ouro,sombra}/` que **não existem** no repositório (os sprites novos estão em `assets/skins-v2/`). São legado, a não ser que o original tenha sido publicado incompleto.
4. `HABILIDADES.md` lista como pendentes: mostrar a habilidade na seleção/Status, feedback visual quando age, e árvore de habilidades própria por personagem. O código já tem 17 árvores (`SKILL_TREES`), então esse pendente está **parcialmente desatualizado** **[a verificar]**.
5. Falas de NPC e de missão das campanhas novas estão só em português (limitação declarada); cutscenes e finais têm os 5 idiomas. Traduções não passaram por revisão de falante nativo.

## 2. Telas e navegação (23 rotas em `src/app/`)

index (início), play (menu de jogar), world, battle, versus, versus-ranking, tower, cutscene, ending, inventory, missions, status, skills, progress, profile, slots (saves), options, controls, controls-edit, credits, tutorial, exit-confirm (obsoleta: "o botão e a tela de Sair não existem mais").
Estilos de fundo: RAIL (conteúdo à esquerda, arte à direita) e DIM (conteúdo na tela toda, arte escurecida); 13 cenários + 7 mares gerados; partículas procedurais por cenário.

## 3. Sistema de luta (a base do jogo; Fases 4 a 6)

### 3.1 Lutador (`battle/Fighter.ts`)
- Arena lógica **1280x720**, limites x de 50 a 1230, pés a y≈600 (varia por cenário: `STAGE_FEET`, 600 a 670). Fim de round: 1800 ms de pausa.
- Estados: `idle, walk, dash, flash, strong, shield, charge, hurt, ko`.
- Atributos base: velocidade 4, dash 16 (180 ms, recarga 260 ms), pulo 15, gravidade 0,8 (unidades "por quadro a 60 Hz"), vida 100, energia máxima 100, `drawWidth` 160.
- Danos base: flash 10, strong 15, ultimate 30.
- Ataques (ms): flash startup 90 / ativo 110 / recuperação 170, alcance 75, +8 energia; strong 210 / 140 / 380, alcance 95, +14 energia; ultimate 300 / 180 / 450, alcance 130, exige energia cheia e zera.
- Fases do ataque: `startup -> active -> recovery`, um acerto por ataque (`hasHit`). Hitbox calculada a partir da borda da hurtbox.
- Outras ações: **escudo** (bloqueio; gasta energia), **carregar aura** (`charge`; ganha energia, deixa vulnerável), **dash** (toque duplo na direção), **item** em luta, pulo.
- `canAct()`: nega ação em KO, escudo, carga, hitstun, ataque em curso, dash ou `stun`.
- **Status:** `burn` (4,5 de dano/s), `poison` (2,4/s), `freeze` (andar a 45%, sem dash), `stun`. Chance de aplicar por tipo de ataque (`StatusProc`), imunidades por habilidade.
- **Dano:** base x faixa aleatória (flash ±15%, strong ±10%, ultimate ±10%) x crítico (5% base, máx. 90%, multiplicador 1,75). Mesma conta para jogador e CPU (`damageRoll.ts`).
- Efeitos de "game feel" já existentes: flash de dano (130 ms), recuo visual (170 ms), hit-stop proporcional ao dano, câmera de nocaute que inclina, partículas por tipo de golpe, variação de tom nos sons, música reativa (commit mais recente).

### 3.2 O que o original NÃO tem (importante para a leitura do prompt do projeto)
> **Decisão do autor (ADR-0016): o jogo na Godot TERÁ combos.** É conteúdo novo, projetado em `ARCHITECTURE.md` §6.4.

O prompt da recriação menciona combos, cancelamentos e janelas de combo. O motor original **não tem sistema de combos nem cancelamentos**: tem ataque leve, forte, ultimate, escudo, dash e carga. "Combo" aparece só como **contador visual** (`juicy/comboManager.ts`, 12 estilos) e como habilidade suprema ("Troféu da Revanche", acertos seguidos). Ver decisão pendente **P-03** em `DECISIONS.md`.

### 3.3 IA da CPU (`CpuController.ts`, `state/difficulty.ts`)
- Decide e **mantém a decisão** por um intervalo (reação) em vez de reagir a todo quadro. Escudo reativo quando o oponente ataca a menos de 200 px; usa ultimate com energia cheia e distância < 200; ataca a < 150 px (64% flash / resto strong); dash a > 260 px; difíceis "farmam aura" quando o jogador está longe (> 420 px). Fase 2 de chefe (`enrage()`) e "diretores" externos (cérebro do Sea Beast).
- 5 dificuldades: iniciante, fácil, médio, difícil, hardcore. Parâmetros: reação min/max (800-1300 até 110-260 ms), chance de escudo (0,05-0,72), de ataque (0,35-0,95), de ultimate, farm de aura, multiplicadores de vida/dano da CPU (0,7/0,6 até 1,5/1,4).

### 3.3b Modos de luta (`battle/battleModes.ts`)
`free`, `quest`, `boss`, `tower`, `rival`; `BattleSetup` = oponente, cenário, multiplicadores de vida/dano, rounds para vencer, tempo de round, chefe, procs de status extras, cerco de orcs (ondas). Rival: 5 aparições. Elites: 6.
- **13 cenários** (`stage_1..13`), cada um com variantes dia/entardecer/noite (exceto cassino e caverna).
- **Habilidades por lutador** (`story/abilities.ts`): 16 documentadas no `HABILIDADES.md` do original (Poseidon não consta na tabela: **[a verificar]**); resumo no §6.
- **Supremas** (`battle/supremes.ts`, 836 linhas): último nó de cada árvore, ganchos antes/depois do golpe (crítico garantido, combo, energia). **[a verificar]** em detalhe na Fase 5/6.
- Chefe **Sea Beast**: cérebro próprio (`seaBeastBrain.ts`), sem sistema de energia.

### 3.4 Versus, Torre e treino
- **Versus** estilo MK: seleção de lutadores (grade, dois toques), tela VS, CPU ou 2 jogadores, ranking local (`versus/`), dica de dificuldade adaptativa. Elenco por regra de desbloqueio: `default`, `tower` (andar 10), `boss` (derrotar chefe); compra com diamantes.
- **Torre de Desafios:** andares infinitos de inimigos crescentes, 1 round por andar, checkpoint a cada 10 andares, vida parcialmente restaurada entre andares.
- **Treino/tutorial:** `training/` (tutorial de luta, replay buffer, log).

## 4. Personagens (17 jogáveis + 1 chefe)

dogge, gadigago, orc, soldier, dogking, tank, ninja, mystic, green_dragon, ice_dragon, shadow_dragon, troll_face, cara_tranquilo, sahur, sahur_god, sahur_evil, poseidon (Kuroshio) + `sea_beast` (chefe).
Desbloqueio: Dogge e Gadigago por padrão; Orc pela Torre (andar 10); os demais por chefe específico (`boss_camp`, `boss_dogisland`, `boss_vulcao`, `boss_main`, `boss_sea_beast`, `boss_misteriosa`, `boss_fragments`, `boss_gelo`, `boss_trevas`, `boss_troll`, `boss_chill`, `boss_sahur`, `boss_sahur_god`, `boss_sahur_evil`) ou compra.
Sprites: `assets/sprites-v2/<personagem>/` (385 PNGs; ~21 a 29 poses por lutador), animação **por poses** (idle, walk1-5, dash, flash, strong, guard, hurt, ko, charge, cast, ult, orb, burst, portrait...). Não há esqueleto nem sprite-sheet animado: cada pose é um PNG. Cada personagem tem um "aspecto de layout" (`LEGACY_ASPECTS`) para manter o tamanho em tela.
Cosméticos (skin, chapéu, capa, arma) são camadas sobre o corpo usando **âncoras medidas por quadro** (`cosmetics/wearV2.ts`, `tools/make_wear_v2.py`).

## 5. Mundo e exploração (visão de cima)

- **Mapa:** grade de tiles (código por tile: W água, G grama, T árvore, S areia, P caminho, R pedra, K muro de labirinto, N neve, L lava, A cinza, O piso). Base 1017x574 pixels de desenho x escala 2 = **2034x1148 tiles**, mais uma faixa inferior com as ilhas extras (Acampamento 71x71, Ilha dos Cães 151x165). Tile de 32 px (mundo ≈ 65 mil x 37 mil px). Renderizado em blocos (chunks) de 12x12 com *view culling*.
- Tipos de bloco: grass, path, water, tree, rock, wall, sand, flower, stone, dock, lava, ash, snow, cliff, shop, house, door.
- **Ilhas/regiões:** Principal (praça), Misteriosa, Fragmentos, Gelo, Trevas, Acampamento, dos Cães, Vulcão + mar/mundo submerso. Abertura por missão ou bandeira `isl_open_<ilha>`. Travessia por balsa (`FerryOverlay`, `seaRoute`) e cais (`FERRY_DOCKS`).
- **Prédios:** todo prédio com 4 ou mais blocos de largura tem porta (3 blocos) e interior; 15 principais + `casa_vila_1..7` + `casa_fragmentos`. Interiores com móveis (`assets/furniture`: 34 arquivos).
- **Colisão** (só em `collision/collision.ts`): `resolveMove` por eixo, uma direção por vez, obstáculos "finos" atravessáveis no pulo, pouso corrigido (`landFromJump`), corpos sólidos para NPC/inimigo/chefe. Pulo ~420 ms, velocidade 190, alcance ~80 px.
- **Dia/noite, clima (chuva etc.), minimapa, mission arrow, pickups/baús, escalada (`climbEvents`), rotinas de NPC (`npcRoutine`), loja diária por mapa (`shopCycle`).**
- **Mergulho (`dive/`):** mundo submerso espelhando o mar, fôlego, criaturas, eventos, NPCs, chefe Sea Beast.
- **Cassino** (`casino/`, `CasinoOverlay`): 5 jogos (caça-níquel, cara ou coroa, dados, roleta, cartas), 3 andares (térreo, mezanino VIP, subsolo secreto); retorno calibrado abaixo de 100% (testado).
- 9 "memes estáticos" decorativos distribuídos pelo mapa (máx. 3 aparições cada).

## 6. Progressão, história e conteúdo

- **Missões:** **422** no total (Dogge 124, as outras 16 campanhas de 14 a 20 cada). 65 secretas, 32 de caminho (`branch`), 19 finais (`final`). Objetivos: `chain` 228, `battle` 74, `flag` 56, `visit` 34, `talk` 9, `pickups` 9, `hasItem` 3, `buy` 2, `kills` 2, `enter` 2, `upgrade`, `lore`, `level` (1 cada). Missão = `id, title, hint, type, chapter, objective, reward` (+ `requires`, `branch`, `final`, `reward.flag`).
- **Dogge:** 46 missões principais, 21 de caminho, 10 secretas (segundo `HISTORIA.md`), + mar (`missionsMar`) e cassino (`missionsCassino`). 10 escolhas importantes (pontos de União, Glória ou Poder) e **3 finais** (A Ilha Inteira, O Verdadeiro Meme Fighter, O Rei das Sombras).
- **Outras 16 campanhas:** cada uma com missões, diálogos de NPC por override, cutscenes por código, escolha final com 2 a 4 finais, habilidade própria. O mundo é o mesmo; NPCs são trocados por campanha (`npcOverrides`).
- **NPCs:** 83 entradas (incluindo chefes-NPC, memes, primas do Doggo, mercadores secretos noturno/chuva).
- **Chefes:** 15 ids de chefe (`boss_*`), cada um com lore (`bossLore.ts`) e cena de entrada.
- **Cutscenes:** todas por código (listas de quadros `CodeBeat`: cenário, atores com trajeto/pose/fade, câmera, efeitos, sons, fala com digitação). 23 do Dogge + 16 curtas + flashback + as das 16 campanhas. Traduções por tabela (`[en, es, fr, ja]`); `{player}` substitui o apelido.
- **Habilidades exclusivas (1 por lutador):** Segundo Fôlego (Dogge), Soco Certeiro, Casca Grossa, Disciplina de Ferro, Uivo Real, Pele de Rocha, Mão Leve, Mente Aberta, Seiva Viva, Toque de Gelo, Sede de Sombra, Sorte Absurda, Preço Camarada, Batida Contagiante, Luz Restauradora, Brasa no Calor. Valem em todos os modos; efeito nunca é salvo (recalculado).
- **Árvores de habilidade:** 17 (`items/skills.ts`), cada uma com nó supremo.
- **Itens:** 83 (`ITEMS`), mais armaduras, mochilas, armas (`gear`), raridades (inclui "Secret"), melhorias (`upgrades`), lojas com estoque diário/ciclo, venda, perfis de loja. Moeda: moedas; **diamantes** como moeda de conta (compra de lutadores, slots).
- **Progresso e platina:** 18 categorias (soma 100%); platina com todas completas. **136 conquistas.**
- **Conta global:** perfil, apelido, avatar (58 imagens), conquistas, cosméticos, slots comprados (3 grátis, até 20).
- **Rival (Gadigago) e elites:** `rivalState`, 5 aparições; 6 elites sobre spawns existentes.
- **Morte:** avisos de causa de morte, checkpoint, vida persistente no modo história (`healthState`), armaduras.

## 7. Persistência

- `saveState.ts`: até **3 slots grátis** (a conta compra mais até 20), cada um um "mundo" (nome, dificuldade, personagem da campanha, posição, moedas/mochila, missões, lore, tempo de jogo, exploração). Chaves `meme_fighter_slot_N_v2`, formato versão 2, migração do formato v1.
- Extensões por sistema (`registerSaveExt`): cada sistema grava seu pedaço no slot.
- Opções (`settingsState.ts`) separadas; conta global separada.
- Armazenamento: AsyncStorage (sem criptografia, só no aparelho; sem rede, sem anúncios, sem conta online).
- **Os saves do original não são portáveis para a versão Godot** (AsyncStorage do aparelho). Ver decisão **P-07**.

## 8. Entrada (input)

Layout de toque configurável (`controlsLayout.ts`): D-pad (up/down/left/right) + ações `jump, flash, shield, strong, super, aura, item` + `pause`; escala (0,5x a 2,2x), posição, cor e visibilidade por botão. Dash por **toque duplo** (`tapDash.ts`). No navegador há teclado (setas/WASD) em `useDirectionalInput` e na seleção do Versus. A interação com NPC/baú/chefe/torre é por **botão contextual na tela** (aparece perto do alvo).

## 9. Áudio

16 músicas, 48 efeitos (`sfx`), 10 ambientes (7 sintetizados por `tools/make_ambient.py`). `audioManager`: música, SFX, ambientes com cross-fade por região/dia/noite/clima, pausa global. Opção de vibração (haptics). Procedência/licenças: ver `ASSETS_AUDIT.md`.

## 10. Game feel (`juicy/`, 24 arquivos)

Contador de combo (12 estilos), barra de vida suave, sequência de Level Up (7,6 s), vitória com estrelas/confete/fogos, ultimate com carga e impacto, cinemática de entrada de chefe, números de dano em escala RPG (até 999), feedback de compra, moedas. Só apresentação; **MODO LEVE** simplifica tudo; respeita "reduzir movimento".

## 11. Desempenho (`perf/`)

`PerfMeter` (FPS, pior quadro, quadros < 30 FPS), opções gráficas: MODO LEVE, partículas do clima, ondas animadas, escurecer à noite. Blocos de mapa 12x12 com culling.

## 12. Internacionalização

5 idiomas, 991 chaves cada, em ~38 arquivos `strings*.ts` mesclados por `extraStrings.ts`. Regras do projeto: nenhum travessão em texto do jogo; narrativa em português.

## 13. Testes do original

66 arquivos de unidade (Node, sem Expo) em 15 categorias + 24 arquivos de teste de navegador (Playwright). Úteis como **especificação executável**: faixas de dano, retorno do cassino < 100%, grafo de missões sem ciclos, cobertura de tradução, regras de desbloqueio. 4 arquivos já falhavam antes (documentado em `TESTES.md`).

## 14. O que reconstruir, em ordem de dependência

| # | Sistema | Fase Godot |
|---|---|---|
| 1 | Menus, seleção, opções, slots | 1 a 3 |
| 2 | Personagem por poses + estados | 4 |
| 3 | Luta (rounds, ataques, escudo, aura, status, crítico, hit-stop) | 5 |
| 4 | CPU com 5 dificuldades | 5.5 |
| 5 | Game feel da luta | 6 |
| 6 | Estado do jogador, inventário, loja, economia, NPC, diálogo, missões | 7 |
| 7 | Mapa, regiões, colisão, câmera, prédios, balsa, minimapa | 8 |
| 8 | Missões/chefes/eventos/escolhas/desbloqueios (Dogge) | 9 |
| 9 | 16 campanhas restantes + cutscenes + finais | 10 |
| 10 | Cassino, mergulho/mar, Torre, rival/elites, conquistas/platina | 9/10 (opcionais, sob aprovação) |

## 15. O que NÃO deve ser portado

Telas em React Native, `useGameLoop` (rAF), AsyncStorage, Reanimated, singletons mutáveis globais (ex.: `NPCS` mutado por `applyNpcOverrides`), geração de assets em Python como dependência do jogo, layout de toque do RN (será refeito na Fase 12 com `TouchScreenButton`/Control).

## 16. Cobertura atual na versão Godot (protótipo recebido; atualizado na Fase 0)

Legenda: **UI** = só interface visual com dados temporários; **demo** = tela demonstrativa sem lógica; **não** = inexistente.

| Sistema do original | Na Godot hoje | Fase que entrega de verdade |
|---|---|---|
| Menus: início, jogar, opções, créditos | UI (créditos **omitidos**) | 2 (migrar), 3 (opções reais) |
| Slots e criação de mundo (3 + até 20) | UI, estado temporário | 2 e 3 |
| Seleção de lutadores (17) e arenas (13), Versus, ranking | UI | 2 (UI), 5 (luta), versus real 5.F |
| Perfil, conquistas (136), cosméticos | UI | 2 e 7 |
| Inventário (83 itens), missões, progresso (18 categorias), status, habilidades (17 árvores), Torre | UI | 2 (UI), 7 e 9 (lógica) |
| Tutorial (10 páginas), controles, editor de controles | UI | 2 e 12 (toque) |
| Idiomas (5 x 991 chaves) | **dados completos** em `data/i18n.json`; seletor funcional | 3 (TranslationServer) |
| Luta (estados, ataques, escudo, aura, status, crítico) | **demo** (HUD) | 5 e 6 |
| IA da CPU (5 dificuldades) | **não** | 5.E |
| Personagens por poses (385 sprites) | só retratos | 4 |
| Mundo, mapa, colisão, balsa, minimapa, clima, dia/noite | **demo** (HUD) | 8 |
| NPCs (83), diálogos, missões (422), chefes, escolhas, finais | **não** (só tela de missões em UI) | 7, 9, 10 |
| Cutscenes (por código) | **demo** (prévia de 4 quadros) | 9 e 10 |
| Cassino, mergulho/mar, Torre real, rival/elites | **não** | fases extras (P-09) |
| Saves, conta global, persistência | **não** (memória) | 3 |
| Áudio (16 músicas, 48 SFX, 10 ambientes) | **não** | 1 (AudioBus), 6 (conteúdo), após licenças |
| Game feel (juicy), desempenho, MODO LEVE | **não** | 6 |
| Entrada por teclado/controle/toque | **não** (só mouse/toque implícito) | 1, 2, 12 |
