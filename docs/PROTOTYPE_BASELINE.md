> **Nota histórica:** este diagnóstico registra o estado anterior à restauração dos assets e à revisão de direitos. As conclusões de remoção de conteúdo visual/textual foram revogadas pela ADR-0015. O projeto atual já inclui os assets autorais fornecidos pelo desenvolvedor e declara Godot 4.8 em `project.godot`.

# Protótipo de interface recebido: diagnóstico (Fase 0)

O autor enviou `Meme_Fighter_Godot.zip`: um primeiro protótipo da **camada de interface** do porte para a Godot, feito até a metade.
Ele passa a ser a **base de partida** do projeto (ADR-0012). A Fase 0 **não alterou nenhum arquivo do protótipo** (verificado por hash:
`main.gd`, `project.godot`, `Main.tscn`, `i18n.json` idênticos ao upload; os 670 arquivos de `assets/` também).

## 1. O que existe

| Item | Conteúdo |
|---|---|
| Cena | `Main.tscn`: **um único nó** `Control` com `scripts/main.gd` |
| Script | `main.gd`: **1316 linhas, 77 funções**, constantes, estado e desenho de todas as telas |
| Dados | `data/i18n.json` (285 KB): **991 chaves x 5 idiomas** (pt, en, es, fr, ja), sem chave faltando em nenhum idioma; mais `names` |
| Assets | 335 imagens importadas: `avatars` 58 (inclui os 17 retratos de lutadores), `icons` 199, `items` 28, `scenes` 13, `stages` 35, `images` 2 (logo) |
| Configuração | 1280x720, `canvas_items`, paisagem, renderer **GL Compatibility**, filtro de textura padrão *nearest*, `config/features = 4.7` |
| Não existe | áudio, fontes, sprites de personagem em poses, `InputMap`, teclado/controle, autoloads, `Resource` próprios, sinais, classes, persistência, testes |

### Rotas reconstruídas (21; a tela de créditos foi omitida de propósito)
Início, Jogar, slots/criação de mundo, mundo (HUD demonstrativo), tutorial (10 páginas), pausa, Versus (modo, dificuldade, lutadores, arena, itens), ranking, batalha (HUD demonstrativo), final, prévia de cutscene, perfil (informações, conquistas, visual), inventário, missões, progresso, status (personagem, habilidades, poder, visual), árvore de habilidades, Torre dos Desafios, opções (áudio, jogo, controles, idioma, cutscenes), informações de controles, editor visual de controles, confirmação de saída.

### Escopo declarado pelo próprio protótipo
Porta **só o visual e a navegação**. Slots, ranking, inventário, progresso e opções usam **estado local temporário** (não persiste, não lê saves). Mundo e batalha são HUDs demonstrativos sobre as artes originais (sem física, IA ou combate). Final e cutscene são prévias.

## 2. Testes executados nesta fase (Godot 4.7.2-stable oficial, modo headless, Linux)

| Teste | Resultado |
|---|---|
| Importar o projeto sem cache (`--import`): 335 imagens | **passou**, 0 erros, 0 avisos |
| Verificação de sintaxe de `main.gd` (`--check-only`) | **passou** |
| Executar `Main.tscn` por 90 quadros | **passou**, sem erros |
| Teste de fumaça (`tools/smoke/smoke_prototipo.gd`): abrir as 20 páginas principais, 5 subpáginas de opções, 4 de status, 5 etapas do Versus, trocar para os 4 outros idiomas | **passou**, 0 erros e 0 avisos |

Limites destes testes: o modo headless usa renderizador "dummy", então **não valida aparência** (cores, cortes, sobreposição) nem 60 FPS real, nem toque/teclado/mouse. A validação visual continua com o autor.

Medição (headless, indicativa): reconstruir uma tela leva 0,7 a 37 ms; a árvore de habilidades levou **118 ms** (provavelmente a soma de carregamento de imagens). Em hardware real, isso pode se tornar travada perceptível ao clicar.

## 3. Pontos fortes (manter)

1. **Os 991 textos x 5 idiomas já extraídos**: responde a P-04 para o texto de interface; economiza a exportação.
2. Fluxos de navegação e a ordem das telas estão mapeados e funcionam (pilha de navegação, voltar por etapas no Versus).
3. Assets importados com nomes organizados e a escolha dos 13 fundos e das cores de sombra por cenário (`SCENE_SCRIMS`).
4. Renderer Compatibility e resolução de referência 1280x720 já iguais à arquitetura proposta.
5. Idioma carregado de JSON com *fallback* para português e substituição de `{parâmetros}`.

## 4. Problemas a corrigir (por que ele não pode simplesmente crescer como está)

| # | Problema | Evidência | Regra do projeto violada | Tratamento |
|---|---|---|---|---|
| B1 | **Script monolítico**: 1316 linhas, 77 funções, 0 classes, 0 sinais | `main.gd` | "evitar scripts gigantes" (§4/§8) | Fase 2: cada tela vira uma cena com seu script (< 300 linhas) |
| B2 | **Estado, regra e UI misturados** (slots, opções, perfil, seleção em variáveis de `main.gd`) | 33 variáveis `var` no topo | "evitar lógica na UI" | Fase 3: `Settings`, `SaveService`, `Session`; telas só leem e escutam sinais |
| B3 | **`_render()` destrói e recria toda a UI** a cada mudança de estado | `_render()` faz `remove_child`+`queue_free` de tudo | desempenho e *game feel* | Cada tela atualiza só o que muda; transições animadas por `SceneRouter` |
| B4 | **Sem entrada além do mouse/toque**: nenhum `InputMap`, nenhum tratamento de teclado/controle; apenas 2 menções a foco | `Input.`=0, `focus`=2 | "camada de input abstrata" (§5.2) | Fase 1 (`InputMap`) e Fase 2 (foco por teclado/controle em todas as telas) |
| B5 | **Textos fixos fora do sistema de tradução**: nomes de lutadores, ações (`FLASH`, `INVENTÁRIO`), nomes de cenários, rótulos de cutscene | `main.gd` linhas 41-45, 50, 89, 603 | "internacionalização" | Fase 3: chaves em `names`/CSV; nomes via dados |
| B6 | **Idioma por `_t()` próprio** em vez de `TranslationServer` | `_t()` | uso de recursos nativos da Godot | Fase 3: migrar para `TranslationServer` mantendo as chaves |
| B7 | **Adaptação a telas largas incompleta**: `canvas_items` sem `stretch/aspect = expand` (o padrão é manter proporção, com barras) | `project.godot` sem `stretch/aspect` | "Interface adaptável" (§5.3) | Fase 1: `expand` + revisar âncoras; testar 16:9, 21:9, 4:3 |
| B8 | **Filtro *nearest* global**: retratos/cenários em alta resolução podem ficar serrilhados | `default_texture_filter=0` | qualidade visual | Verificar visualmente; filtro por textura/tela |
| B9 | **Versão mínima mentirosa**: README fala em Godot 4.3+, mas o projeto tem `.uid` (4.4+) e `features 4.7` | `project.godot` | documentação correta | Corrigido nesta documentação: 4.7.x |
| B10 | **Tela de créditos omitida** | README do protótipo | obrigações de atribuição (CC BY etc.) | Restaurar antes de qualquer áudio de terceiros entrar (Fase 2); lê do `ASSETS_LEDGER` |
| B11 | **Assets sem registro de origem**: 335 imagens do original (classe B em `ASSETS_AUDIT.md`) | sem ledger | direitos | Fase 1: `ASSETS_LEDGER.md` |
| B12 | `load()` espalhado por caminhos montados em string (6 pontos) | `main.gd` | "ResourceLoader" e tratamento de erros | Catálogo de recursos tipado na Fase 2 |
| B13 | Dados do jogo fixos no script (lista de lutadores, 13 arenas, itens de exemplo) | `FIGHTERS`, `STAGE_NAMES`, `SAMPLE_ITEMS` | "dados em Resources" | Fase 2/4: `FighterDef` e `StageDef` |
| B14 | Cinco telas de gameplay são **demonstrativas** (mundo, batalha, final, cutscene, pausa) | README do protótipo | "não substituir funcionalidades reais por simulações permanentes" | Marcadas como **temporárias** no `PROGRESS.md`; substituídas nas Fases 5, 8 e 9 |

## 5. Estratégia de absorção: "estrangular" o monólito, sem quebrar o que funciona

Princípio: o protótipo **continua abrindo e funcionando** durante todo o processo. A cada passo, uma tela sai do `main.gd` e vira uma cena própria; quando a última sair, `main.gd` é removido.

1. **Fase 1** não mexe nas telas: cria a infraestrutura (`SceneRouter`, `Settings`, `InputMap`, `AudioBus`, testes, ledger) **ao lado** do `main.gd`.
2. **Fase 2** migra tela por tela, na ordem do fluxo do jogador: início -> jogar -> opções -> slots -> Versus (etapas) -> perfil -> inventário -> missões -> progresso -> status -> habilidades -> Torre -> tutorial -> controles -> pausa/saída; cada migração deve passar no teste de fumaça (o mesmo script de `tools/smoke/`, adaptado) e no checklist visual do autor. Mantém-se o visual atual; melhora-se foco, animação e responsividade.
3. **Fase 3** troca o estado temporário por serviços reais (opções, saves, idioma).
4. Telas **demonstrativas** (mundo, batalha, final, cutscene) ficam congeladas e rotuladas até as fases que as substituem (5, 8, 9).

Mapa de migração (função do protótipo -> destino):

| Protótipo | Destino |
|---|---|
| `_draw_background`, `SCENE_SCRIMS`, `SCREEN_SCENES` | `ui/backgrounds/screen_background.tscn` + `data/ui/backgrounds.tres` |
| `_draw_home`, `_draw_play` | `screens/main_menu/`, `screens/mode_select/` |
| `_draw_options` (+ 5 subpáginas) | `screens/settings/` (abas) |
| `_draw_slots`, `_draw_new_world` | `screens/saves/` |
| `_draw_versus` (5 etapas), `_draw_ranking` | `screens/versus/` (uma cena por etapa), `screens/ranking/` |
| `_draw_profile`, `_draw_inventory`, `_draw_missions`, `_draw_progress` | `screens/profile/`, `inventory/`, `missions/`, `progress/` |
| `_draw_status`, `_draw_power_rows`, `_draw_skills`, `_draw_tower` | `screens/status/`, `skills/`, `tower/` |
| `_draw_tutorial`, `_draw_controls`, `_draw_controls_edit`, `_draw_exit` | `screens/tutorial/`, `controls/`, `controls_editor/`, `exit_confirm/` |
| `_draw_pause_overlay` | `ui/overlays/pause_overlay.tscn` |
| `_draw_world`, `_draw_battle` | **temporárias** até Fases 8 e 5 |
| `_draw_ending`, `_draw_cutscene` | **temporárias** até Fase 9 |
| `_t()` | `TranslationServer` (Fase 3) |
| variáveis de estado | `Settings`, `SaveService`, `Session` (Fase 3) |

## 6. Efeito nas fases (resumo; detalhes no `ROADMAP.md`)

- **Fase 1** deixa de ser "criar o projeto" (já existe) e passa a ser **"fundação sobre o protótipo"**.
- **Fase 2** deixa de ser "criar telas" e passa a ser **"migrar e aprimorar as telas existentes"** (menos trabalho visual, mais arquitetura, foco e animação).
- **Fases 3 a 12** continuam como planejado.

## 7. O que a Fase 1 alterou no protótipo (única fase que mexeu nele até agora)

| Arquivo | Alteração | Motivo |
|---|---|---|
| `project.godot` | `stretch/aspect = expand`; 4 autoloads; 27 ações de entrada; regras de aviso do GDScript (declaração sem tipo é erro, exceto em `res://scripts`); nome do projeto | B7, B4; fundação |
| `scripts/main.gd` | **4 nomes exibidos** de lutadores trocados (CARETA, MESTRE SOSSEGO, TOCÃO DIVINO, TOCÃO SOMBRIO). Nenhuma lógica foi tocada | ADR-0015 |
| `data/i18n.json` | Nomes de memes de terceiros trocados em 5 idiomas (20 a 22 textos por idioma); **mesmas 991 chaves** em cada idioma | ADR-0015 |
| `assets/` | 58 avatares, 28 itens, 13 cenários, 2 logos, 3 arenas e 39 ícones substituídos por arte provisória gerada por código (**mesmos nomes**, então `main.gd` funciona sem mudança) | ADR-0015 / B11 |

Itens do diagnóstico: **B7 resolvido** (`expand`); **B4 parcial** (ações existem; foco por teclado nas telas é Fase 2); **B11 resolvido** (ledger e testes); **B5 parcial** (nomes de terceiros saíram do texto; nomes fixos no script seguem para a Fase 3); **B10** (créditos) segue para a Fase 2.
