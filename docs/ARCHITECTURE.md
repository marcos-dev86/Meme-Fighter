# Arquitetura da versão Godot (proposta da Fase 0)

Contexto: este projeto é o **porte e a melhoria do Meme Fighter RPG (React Native/Expo) para a Godot**. Não é conversão linha por linha: é uma reconstrução com a arquitetura da Godot, preservando identidade, personagens, mecânicas e universo, e melhorando organização, desempenho, entrada, persistência, testes e game feel.

Status: **arquitetura-alvo proposta, aguardando aprovação**. Já existe um **protótipo de interface** (21 rotas, só visual) que serve de base (ver `PROTOTYPE_BASELINE.md`); a arquitetura abaixo descreve para onde ele evolui, e a seção 3.2 mostra a estrutura **atual** e o caminho de migração.
Cada decisão relevante tem um registro em `DECISIONS.md`. Itens marcados **[tentativo]** serão confirmados por medição na fase indicada.

## 1. Princípios

1. **Um único projeto Godot** para PC e, depois, mobile. Diferenças de plataforma isoladas em uma camada fina.
2. **Dados fora do código:** atributos, ataques, missões, itens e diálogos são `Resource` tipados (`.tres`) ou JSON validado, nunca números espalhados em scripts.
3. **Lógica separada de apresentação:** regras (dano, missões, economia) não conhecem nós de UI. A UI escuta sinais e chama serviços.
4. **Dependências em uma direção** (ver §4). Sem dependência circular; comunicação para "cima" só por sinais.
5. **Nada de abstração sem uso:** só se cria um componente quando a fase corrente o consome.
6. **Reaproveitar o que a Godot já faz:** `AnimationPlayer`, `Tween`, `TileMapLayer`, `InputMap`, `TranslationServer`, `ResourceLoader`, `ConfigFile`, `FileAccess`.
7. **Porte com melhoria:** o original é a referência de **o quê** (sistemas, números, conteúdo), nunca de **como** (a arquitetura React Native não é copiada). Onde o original era rascunho, a versão Godot corrige.
8. **Migração sem quebrar:** o protótipo continua abrindo durante todo o processo; o monólito `main.gd` é desmontado tela a tela (ver `PROTOTYPE_BASELINE.md` §5).
9. **Fidelidade ao original na interface (ADR-0019):** telas de luta, escolha de item, HUD etc. devem ficar idênticas ou o mais próximo possível das do projeto React; a especificação é o código do original, conferida por tabela de fidelidade em cada relatório.
10. **Preservação de conteúdo autoral (ADR-0015):** assets visuais e textos enviados pelo desenvolvedor devem ser preservados; nunca substituir por placeholders por causa de nomes, memes ou referências. Áudios são revisados individualmente quanto à origem e licença.
11. **PC primeiro:** o HUD de luta não mostra botões virtuais nem D-pad até a Fase 12; no PC mostra dicas de teclado/controle.

## 2. Versão, linguagem e configuração base

| Item | Decisão | Observação |
|---|---|---|
| Engine | **Godot 4.8.x** (versão declarada no `project.godot`; execução e importação pendentes de validação local) | não usar resultados de engine anteriores como prova de compatibilidade do estado atual; confirmar no computador do desenvolvedor |
| Linguagem | **GDScript tipado** (`var x: int`, retorno `-> void`, `class_name`) | warnings de tipo tratados como erro no `project.godot` a partir da Fase 1 |
| Renderer | **Compatibility** (já configurado no protótipo) **[tentativo]** | jogo 2D; maior alcance em PC/mobile/web. Medir na Fase 1 contra *Mobile*; trocar só com evidência |
| Resolução de referência | **1280 x 720** (16:9), a mesma arena lógica do original (1280x720) | |
| Stretch | `mode = canvas_items`, `aspect = expand` | configurado no projeto atual; as telas devem ancorar-se às bordas e responder à largura disponível |
| Orientação | paisagem | |
| Filtro de textura | o protótipo usa *nearest* global; proposta: linear para retratos, cenários e sprites HD, *nearest* só para tiles **[tentativo]** | decidir vendo as telas rodando (headless não mostra aparência) |
| Física | 2D padrão; luta usa **passo fixo de 60 Hz** (`_physics_process`) | ver §6 |
| Plataforma inicial | Windows e Linux; macOS quando houver máquina para testar | |

## 3. Estrutura de pastas

### 3.1 Estrutura-alvo (as pastas nascem com o primeiro arquivo real; nenhuma é criada vazia)

Decisão: as pastas ficam **na raiz do projeto** (sem um wrapper `game/`), mantendo `assets/` e `data/` onde o protótipo já os tem. Isso evita mover 335 imagens importadas (e quebrar UIDs e referências). `tools/`, `tests/` e `docs/` ficam fora do export por filtro.

```
Meme_Fighter_Godot/            (raiz do projeto Godot)
├── project.godot
├── Main.tscn                  protótipo (será removido quando a última tela migrar)
├── export_presets.cfg         (Fase 1)
├── README.md
├── docs/                      ARCHITECTURE, ROADMAP, PROGRESS, DECISIONS, TESTING, ORIGINAL_SYSTEMS,
│                              PROTOTYPE_BASELINE, ASSETS_AUDIT, ASSETS_LEDGER (Fase 1), reports/
├── tools/                     scripts OFFLINE: audit/, smoke/, import/ (Fase 4+). Fora do export
├── tests/                     (Fase 1+) unit/, integration/, data/
├── addons/                    só o framework de testes, se aprovado (P-08)
├── core/                      tipos base, constantes, utilidades puras (sem Node de cena)
├── autoload/                  serviços globais (§5)
├── systems/                   input, áudio, save, i18n, scene_router
├── data/                      i18n.json (existe), fighters/, attacks/, stages/, items/, missions/, npcs/ ...
├── fighting/                  fighter/, components/, ai/, arena/, hud/, fx/, modes/
├── characters/                definições e cenas de personagens (luta e mundo)
├── world/                     mapa, regiões, câmera, exploração, prédios, balsa, minimapa
├── story/                     missões, diálogos, escolhas, finais, cutscenes
├── economy/                   inventário, itens, lojas, moedas
├── ui/                        tema, componentes, fundos, overlays, transições
├── screens/                   telas completas (main_menu, mode_select, settings, saves, versus...)
├── scripts/                   main.gd do protótipo (será removido junto com Main.tscn)
└── assets/                    avatars/, icons/, items/, scenes/, legacy-art/, sprites-v2/, achievements/ e demais recursos recebidos
```

### 3.2 Estrutura atual (fim da Fase 1)

```
Meme_Fighter_Godot/
├── project.godot   export_presets.cfg   Main.tscn (protótipo)   scripts/main.gd (protótipo, 1316 linhas)
├── autoload/   settings.gd  audio_bus.gd  scene_router.gd  perf_overlay.gd
├── core/       game_constants.gd  input_actions.gd
├── data/       i18n.json (1.004 chaves x 5 idiomas: 991 originais + 13 novas strings localizadas)
├── assets/     avatars  icons  items  scenes  stages  images   (ver ASSETS_LEDGER.md)
├── tests/      run_tests.gd  test_case.gd  unit/  integration/  data/  fixtures/
├── tools/      audit/  art_gen/  placeholders/  dev/
└── docs/
```

### 3.3 Mapa de migração
Cada função `_draw_*` do `main.gd` tem destino definido em `PROTOTYPE_BASELINE.md` §5. Regra: **uma tela por vez**, cada migração passa no teste de fumaça antes de a próxima começar.

Nota: `tools/`, `tests/` e `docs/` ficam fora do export (filtro em `export_presets.cfg`).

## 4. Camadas e regras de dependência

```
screens  ──►  ui, fighting, world, story, economy
fighting / world / story / economy  ──►  systems, data, characters, core
systems  ──►  core
data     ──►  core
core     ──►  (nada)
```

- Uma camada **nunca** importa (`preload`/`class_name` direto) uma camada acima.
- Dependência "para cima" acontece por **sinais** ou por **serviços em autoload** consultados pela interface pública deles.
- `fighting` e `world` não conhecem `story`: a história monta um `BattleSetup` e escuta o resultado.
- Uma verificação automática (script em `tests/`) falha o teste se um arquivo violar a tabela (Fase 3).

## 5. Autoloads (mínimo necessário; cada um nasce na fase que o usa)

| Autoload | Responsabilidade | Fase (✔ = feito) |
|---|---|---|
| ✔ `SceneRouter` | troca de cena, fade, carregamento em *thread* (`ResourceLoader.load_threaded_request`), parâmetros entre cenas, tratamento de falha | 1 |
| ✔ `AudioBus` | volumes por barramento (Master/Música/SFX/Ambiente), música com cross-fade, pool de players de SFX | 1 |
| ✔ `Settings` | `ConfigFile` em `user://settings.cfg`: vídeo, áudio, idioma, controles, acessibilidade | 1 |
| `SaveService` | slots em `user://saves/`, versão do formato, migração, escrita atômica | 3 |
| `Session` | estado do jogo em memória (slot atual, personagem da campanha, bandeiras) | 3/7 |
| `Account` | perfil global, conquistas, diamantes, cosméticos | 7+ |

Também existe `PerfOverlay` (medidor F3, Fase 1). Fora de autoload: IA, hitboxes, missões etc. são nós/recursos instanciados pelas cenas que os usam.

## 6. Luta (fundação para as Fases 4 a 6)

### 6.1 Por que preservar as unidades do original
Os números de combate do original foram afinados à mão ("port fiel" de um jogo web). Para preservar o **feel**, os dados de luta guardam os valores **na unidade original** e uma única função converte:

- Velocidades/impulsos: "px por quadro a 60 Hz" -> px/s = valor x 60 (ex.: velocidade 4 -> 240 px/s; pulo 15 -> 900 px/s; dash 16 -> 960 px/s).
- Gravidade: 0,8 px/quadro² -> 0,8 x 60 x 60 = **2880 px/s²**.
- Tempos de ataque: já em ms (startup/active/recovery).
- Passo fixo de 60 Hz no combate: elimina a variação por `dt` e torna o comportamento reproduzível (base para testes e replay).

### 6.2 Componentes (nasce o que a Fase 5 precisa)
- `FighterDef` (Resource): vida, energia, velocidade, dano base por golpe, dados de sprite, âncoras.
- `AttackDef` (Resource): startup/active/recovery, alcance, dano, ganho de energia, hitstun, knockback, efeitos. **Nenhum número de golpe em script.**
- `FighterBody` (cena): máquina de estados (`idle, walk, dash, light, heavy, special, block, charge, hurt, ko`), sprite por poses, `HurtboxComponent`, `HitboxComponent` (Area2D), `StatusEffects`, `EnergyComponent`.
- `BattleSetup` (Resource): oponente, cenário, multiplicadores de vida/dano, rounds, tempo, tipo (livre/missão/chefe/torre/rival). **É o contrato que o modo história reutiliza.**
- `BattleManager`: rounds, cronômetro, vitória/derrota. `BattleHud`: só escuta sinais.
- `CpuBrain` (Resource de parâmetros por dificuldade) + `CpuController` (decisão mantida por intervalo, como no original; sem escolha aleatória pura).
- `HitStop`, `ScreenShake`, `ImpactFx`: efeitos em nós separados que escutam `hit_landed`.

### 6.3 Hitbox e hurtbox
Hitbox ativa só na janela `active` do golpe, posicionada a partir da borda da hurtbox (como no original). Um acerto por golpe (`has_hit`). Hitboxes visíveis em modo de depuração.

### 6.4 Sistema de combos (novo; ADR-0016. Números tentativos, afinados na Fase 6)

O original não tem combos; este sistema é **acréscimo**. Golpes isolados mantêm os números originais. Tudo é dado, nada fixo em script.

- **Golpes encadeáveis.** `AttackDef` ganha `cancel_windows: Array[CancelWindow]`. Cada janela: início e fim em ms (dentro de `active`+`recovery`), `requires_hit` (só encadeia se acertou), e `allows` (ids dos golpes permitidos em seguida).
- **Rotas por personagem.** `ComboDef` (Resource por lutador) lista rotas de `ComboStep` (entrada + golpe). Rotas mínimas por personagem: **leve > leve > forte** e **leve > forte > especial**. Cada personagem pode ter rotas próprias (afina identidade).
- **Buffer de entrada.** O `InputRouter` (Fase 3) guarda pressionamentos por uma janela curta (padrão **120 ms**, tentativo) para o encadeamento não exigir timing de quadro.
- **Estado do combo.** Componente `ComboState` por atacante: `hits`, `total_damage`, `ends_at`. Sinais `combo_updated(hits, damage)` e `combo_ended`. O combo termina quando o alvo sai do atordoamento, o ataque falha, ou o atacante é atingido.
- **Escala de dano.** Multiplicador por acerto sucessivo: `[1.0, 0.9, 0.8, 0.7, 0.6]`, piso `0.5` (tentativo). Crítico e status (queimar, envenenar...) continuam valendo por acerto.
- **Sem combo infinito.** O atordoamento diminui a cada acerto (`hitstun_decay`) e há teto de acertos (`max_hits`, padrão 8); depois disso o alvo ganha invulnerabilidade curta.
- **Especial no fim do combo.** Segue a regra original: exige energia cheia. Energia por acerto segue o original (+8 leve, +14 forte), reduzida se necessário na Fase 6.
- **Contador na tela.** Reaproveita o desenho do original (`juicy/comboManager`, 12 estilos), em fidelidade com o React (ADR-0019).
- **CPU.** `CpuBrain.combo_skill` (0 a 1 por dificuldade) define se e quanto a CPU encadeia.
- **Critérios de aceitação (Fase 5, marco 5.C2):** teste determinístico: entradas L,L,F acertam 3 golpes com a escala de dano esperada; entrada atrasada derruba o combo; janela de cancelamento respeitada; contador sobe; nenhum combo passa de `max_hits`; golpe isolado causa exatamente o dano original.

## 7. Animação de personagem

O original anima por **poses** (um PNG por pose, 21 a 29 por personagem), sem esqueleto. Na Godot:
- Um importador offline (`tools/import/`) lê `ORIGEM.json` + PNGs e gera um `SpriteFrames` por personagem (animações: `idle`, `walk`, `dash`, `light`, `heavy`, `hurt`, `ko`, `charge`, `cast`, `ult`...). A máquina de estados escolhe a animação; `AnimationPlayer` fica para efeitos e eventos (hitbox ligada em quadros específicos) quando um estado precisar.
- Pose ausente cai em alternativa (regra `resolvePose` do original: `cast -> dash`, `hurt/ko/charge -> idle`), implementada em um único lugar.
- Cosméticos (chapéu/capa/arma) usam âncoras por pose guardadas em Resource.
- `AnimationTree` **não** entra até haver necessidade comprovada (sem mistura de animações no original).

## 8. Mundo (Fases 8 e 9)

- `CharacterBody2D` para o jogador/NPCs; colisão por `TileMapLayer` + corpos.
- O mapa do original tem **2034x1148 tiles** (~2,3 milhões) mais ilhas extras. Não se cria um `TileMapLayer` único com tudo: o dado do mapa vira um recurso binário compacto (tipo por tile) e os **blocos 12x12 (ou maiores) são instanciados sob demanda** ao redor da câmera (como o `viewCull` do original).
- Regiões/ilhas carregáveis por cena; começa-se com **uma região** funcional (Fase 8).

## 9. Entrada (InputMap)

Ações lógicas (o gameplay só conhece estas; teclado, controle e toque as disparam):

`move_left, move_right, move_up, move_down, jump, attack_light, attack_heavy, special, block, charge, dash, use_item, interact, pause` + `ui_*` padrão.

Mapeamento com os nomes do prompt: Move Left/Right = `move_*`; Attack = `attack_light`/`attack_heavy`; Special = `special` (o "super"/ultimate do original); Interact = `interact`; Pause = `pause`. `block`, `charge`, `dash`, `use_item` existem porque o original as tem.

Teclado padrão (**proposta**, editável em Opções; Jogador 2 só em Versus local):

| Ação | J1 | J2 |
|---|---|---|
| mover | A/D (W/S no mundo) | setas |
| jump | W ou Espaço | seta cima |
| attack_light / attack_heavy | J / K | Numpad 1 / 2 |
| special | L | Numpad 3 |
| block / charge | U / I | Numpad 4 / 5 |
| dash | duplo toque na direção ou Shift | duplo toque |
| interact / pause | E / Esc | |

Controle (gamepad): padrão do SDL (X/A/B/Y, gatilhos). Toque (Fase 12): `TouchScreenButton` emitindo as **mesmas** ações; layout configurável como no original (escala, posição, cor, ocultar).
`InputRouter` (em `systems/input`) traduz entrada bruta em um *snapshot* por quadro (ações pressionadas/solta/buffer), de modo que a luta funciona igual para jogador, CPU e replay.

## 10. Interface: fidelidade ao React e adaptação

**Fidelidade (ADR-0019):** a referência é o código do React (posições, cores, tamanhos, textos, animações). Cada tela migrada traz uma tabela de fidelidade no relatório. **PC primeiro:** sem botões virtuais de luta até a Fase 12; o HUD de luta mostra barras de vida e energia, tempo, rounds, contador de combo, item e dicas de teclado/controle.

**Adaptação:**

`Control` + `Container` + âncoras; nenhuma posição absoluta em pixels para texto/botões. Um `Theme` único. Margens de área segura (`DisplayServer.get_display_safe_area`) aplicadas por um nó de cabeçalho comum. Testar em 16:9, 16:10, 21:9 e 4:3 desde a Fase 2.

## 11. Persistência (Fase 3)

- **Configurações:** `ConfigFile` -> `user://settings.cfg`.
- **Saves:** JSON versionado em `user://saves/slot_NN.json` (até 20 slots, 3 liberados como no original); escrita atômica (arquivo temporário + renomear) com cópia `.bak`; campo `version` + migrações encadeadas; erros viram sinal `save_failed(reason)` mostrado na UI.
- **Conta global:** `user://account.json`.
- Estrutura do slot: segue o conceito do original (mundo por personagem de campanha: posição, moedas, mochila, missões, bandeiras, exploração, tempo), mas **definida na Fase 3** depois de ler `saveState.ts` por inteiro.
- Saves do app original não são importados (ver P-07).

## 12. Internacionalização (Fase 3)

`TranslationServer` com tabelas CSV/PO; idioma-fonte pt-BR; en, es, fr, ja. **As 1.004 chaves x 5 idiomas estão em `data/i18n.json`** (991 originais do protótipo + 13 strings de interface adicionadas no porte) e são a fonte inicial; a Fase 3 as converte para o formato do `TranslationServer` sem renomear chaves. Pendências herdadas: nomes de lutadores/ações/cenários ainda fixos em português no script (B5). Japonês exige fonte com glifos CJK de licença livre. Texto nunca é concatenado: sempre chave + parâmetros.

## 13. Dados e conteúdo

Formato-alvo: `Resource` tipado para o que o editor da Godot ajuda a editar (lutadores, golpes, itens) e **JSON validado** para conteúdo em massa (422 missões, diálogos, cutscenes). Um validador de dados (em `tests/data/`) confere: ids únicos, referências existentes, grafo de `requires` sem ciclos e com final alcançável (o original já exige isso nos testes das campanhas).

Cutscenes: dado `CutsceneDef` (lista de quadros: cenário, atores com trajeto/pose/fade, câmera, efeitos, sons, fala) tocado por um `CutscenePlayer` que usa `Tween`. Um único player, nunca uma cena escrita à mão por cutscene.

## 14. Gerenciamento de cenas

`SceneRouter.go_to(path, params := {})`: fade-out, carregamento em *thread* com indicador, `change_scene_to_packed`, fade-in; falha de carga volta para a tela anterior com mensagem. Telas sobrepostas (pausa, inventário) são `CanvasLayer` empilhadas pelo roteador e liberadas ao fechar. Cenas grandes (mundo) liberam recursos ao sair.

## 15. Desempenho (orçamentos iniciais, a medir)

| Item | Orçamento |
|---|---|
| Quadros | 60 FPS em PC médio; alvo mobile 30-60 FPS |
| Nós por cena de luta | < 300 |
| Partículas simultâneas | < 200 (MODO LEVE reduz) |
| Texturas | atlas por personagem quando o importador gerar; compressão a decidir por plataforma |
| Carregamento | tela de luta < 2 s em SSD |

Medidor de desempenho em tela (`F3`), equivalente ao `PerfMeter` do original, na Fase 1. Otimizar só com medição.

## 16. Convenções

- Arquivos e pastas: `snake_case`. Cenas `.tscn` e scripts com o mesmo nome base (`fighter_body.tscn` / `fighter_body.gd`).
- `class_name` em `PascalCase`; constantes `UPPER_SNAKE`; variáveis/funções `snake_case`; privado com `_prefixo`.
- Sinais no passado (`hit_landed`, `round_finished`); callbacks `_on_<origem>_<sinal>`.
- Um script, uma responsabilidade; alvo: **< 300 linhas** por script (exceção justificada em `DECISIONS.md`).
- Sem números mágicos: constantes nomeadas ou Resources.
- Comentários só onde o "porquê" não é óbvio. Textos do jogo sempre por chave de tradução.
- Commits pequenos em português, prefixo `fase-NN:` (ex.: `fase-05: adiciona hurtbox e hitbox`).

## 17. Estratégia de testes (resumo; detalhes em `TESTING.md`)

Lógica pura testada sem cena (dano, dificuldade, grafo de missões, retorno do cassino); cenas por *smoke test* (carrega e roda alguns quadros em modo *headless*); dados por validador; conferência manual por checklist de cada fase.
