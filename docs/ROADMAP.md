# Roadmap técnico

> Este roadmap descreve o **porte e a melhoria do Meme Fighter RPG (original em React Native/Expo) para a Godot**.
> O original é referência do **quê** reconstruir; a Godot define o **como**. Já existe um protótipo de interface (`PROTOTYPE_BASELINE.md`) que entra como base.

Ordem **obrigatória**. Nenhuma fase começa sem aprovação escrita da anterior. Tamanho: **P** (pequena), **M**, **G**, **GG** (relativo, não é prazo).
Todo critério abaixo precisa ser **demonstrado** (teste executado ou checklist manual com resultado) antes de a fase ser declarada concluída.

## Entrega de cada fase

`MemeFighter_Godot_PC_Fase_NN.zip` **completo** (ADR-0018): projeto Godot inteiro, com assets, scripts, cenas, dados, documentação e testes. Excluir apenas caches gerados (`.godot/`), builds locais e arquivos temporários. A entrega acompanha relatório e commit recomendado. Não gerar `.BUNDLE`/`git bundle`. O repositório React Native é somente referência e nunca é alterado.

---

## FASE 0: Auditoria e planejamento (M) · **aprovada**
**Entregas:** `ORIGINAL_SYSTEMS.md` (sistemas existentes), `ARCHITECTURE.md` (arquitetura + estrutura atual/alvo), `ROADMAP.md` (plano), `PROTOTYPE_BASELINE.md` (diagnóstico do protótipo), `ASSETS_AUDIT.md`, `DECISIONS.md`, `TESTING.md`, `PROGRESS.md`, relatório `reports/FASE_00.md`, scripts `tools/`. **Nenhum código de jogo alterado.**
**Critério:** documentos revisados e decisões pendentes (P-03, P-04b, P-05 a P-10) respondidas ou adiadas conscientemente.

## FASE 1: Fundação do projeto, **sobre o protótipo** (M) · **entregue, aguardando aprovação**
O projeto Godot já existe (protótipo). A fase cria a infraestrutura **ao lado** do `main.gd`, sem quebrá-lo.
**Escopo:** corrigir `project.godot` (`stretch/aspect = expand`, ações do `InputMap`, `config/features` e nome do projeto), autoloads `SceneRouter`/`AudioBus`/`Settings`, estrutura de pastas usada (só as que ganham arquivo), medidor de desempenho (F3), `export_presets.cfg` (Windows/Linux, filtro excluindo `tools/ tests/ docs/`), `ASSETS_LEDGER.md` (inclui os 335 assets do protótipo), framework/runner de testes (P-08) e o **teste de fumaça do protótipo automatizado** (`tools/smoke/` -> `tests/`).
**Registro histórico corrigido:** a política "zero terceiros" foi aplicada incorretamente e está revogada pela ADR-0015. Os recursos visuais e textos autorais foram restaurados a partir do pacote enviado pelo desenvolvedor. **Fora do escopo original da Fase 1:** migrar telas, luta, saves.
**Critérios de conclusão:**
1. O projeto declara Godot 4.8.x; a importação e execução precisam ser validadas na instalação do desenvolvedor. Resultados históricos de 4.7.x não comprovam o estado atual.
2. Janela redimensionada em 16:9, 21:9 e 4:3 mantém UI ancorada, sem barras indesejadas (verificação visual do autor).
3. `SceneRouter` troca entre duas cenas de teste com fade e trata caminho inexistente sem travar.
4. `Settings` grava e relê `user://settings.cfg`.
5. A suíte automatizada deve ser executada novamente na versão Godot compatível com o projeto.
6. Export de debug para Linux (rodável aqui) gera executável que abre; Windows validado pelo autor.

## FASE 2: Migrar e aprimorar as telas existentes (G)
O visual e os fluxos já existem; a fase os **transforma em cenas** e os melhora.
**Escopo (uma tela por vez, na ordem do mapa em `PROTOTYPE_BASELINE.md` §5):** início, jogar, opções (hub + categorias), slots/novo mundo, Versus, ranking, perfil, inventário, missões, progresso, status/habilidades, Torre, tutorial, controles PC (teclado/controle), pausa/saída; **recriar a tela de créditos** (P-10). Telas demonstrativas (mundo, batalha, final, cutscene) ficam congeladas e rotuladas.
**Fidelidade (ADR-0019):** cada tela entrega uma **tabela de fidelidade** com o React (elemento, valor no original com arquivo, valor na Godot, status), principalmente luta, escolha de item e HUD; sem botões virtuais de luta nem editor de D-pad na versão PC; adaptação mobile fica para a Fase 12. **Critérios:** cada tela migrada sai do `main.gd`, vira `screens/<nome>/` com script < 300 linhas, passa no teste de fumaça e no checklist visual do autor; navegação por **teclado e controle** com foco visível em todas; animação de entrada e feedback de botão; funciona nas 4 proporções; nenhum texto fixo novo; `main.gd` e `Main.tscn` removidos ao final.

## FASE 3: Sistemas fundamentais (G)
**Escopo:** `SaveService` (criar/ler/atualizar/excluir, migração, escrita atômica, `.bak`), `Session`, i18n (5 idiomas, estrutura + as chaves já existentes das telas), identificadores, validador de dados, tratamento de erros padronizado, verificação de camadas (§4 da arquitetura), refino do `InputRouter` (buffer de entrada de ~120 ms para combos, remapeamento, 2 jogadores, gamepad).
**Critérios:** salvar -> fechar -> reabrir devolve o mesmo estado; arquivo corrompido não derruba o jogo (usa `.bak` ou avisa); trocar idioma em tempo real; remapear tecla persiste; testes unitários cobrem save, migração e remapeamento; telas da Fase 2 passam a usar os serviços reais.

## FASE 4: Personagens e animações (G)
**Pré-requisito (ADR-0015):** as folhas de sprites recebidas em `assets/sprites-v2/` foram confirmadas pelo desenvolvedor como autorais e já estão incluídas no projeto. Usar os sprites fornecidos; não criar placeholders nem solicitar confirmação personagem por personagem. As animações devem ser montadas a partir dos arquivos de pose e dos metadados disponíveis.
**Escopo:** `FighterDef`, importador de folhas -> `SpriteFrames`, `FighterBody` com máquina de estados (movimento, pulo, gravidade), colisão, fallback de pose; cena de teste com **3 a 4 personagens** de estilos diferentes (sugestão: `dogge` e `gadigago` [padrão], `orc` [layout especial], `green_dragon` [voo]).
**Critérios:** cada personagem carrega e anima todos os estados disponíveis; pose ausente cai no alternativo sem erro; tamanho em tela consistente com o original; nenhum script > 300 linhas.

## FASE 5: Modo de luta 2D (GG). Dividida em marcos verificáveis
- **5.A Arena e dois lutadores:** limites, gravidade, pulo, dash, orientação (`facing`).
- **5.B Golpes e dano:** `AttackDef`, startup/active/recovery, hitbox/hurtbox, vida, hitstun, knockback, fórmula de dano do original (faixa aleatória + crítico).
- **5.C Escudo, aura/energia, ultimate, status** (queimadura, veneno, congelamento, atordoamento).
- **5.C2 Combos (ADR-0016):** `CancelWindow`, `ComboDef`, `ComboState`, escala de dano, teto de acertos, contador na tela; critérios em `ARCHITECTURE.md` §6.4. Depende do buffer de entrada da Fase 3.
- **5.D Rounds e fluxo:** rounds para vencer, cronômetro, fim de round, vitória/derrota, reiniciar, voltar ao menu; HUD (vida, nome, tempo, rounds, mensagens).
- **5.E CPU:** `CpuBrain` com as 5 dificuldades do original.
- **5.F Integração:** seleção de personagens -> `BattleSetup` -> luta; elenco crescente (mínimo 4, até validar a arquitetura).
**Critérios (do prompt):** selecionar, lutar, mover, atacar, receber dano, concluir rounds, vencer/perder, reiniciar, voltar ao menu; **estável** (60 FPS, sem erros em 30 lutas seguidas contra a CPU em modo automático); paridade numérica com os valores do original (testes de dano e de tempos de golpe); nenhum valor de golpe em script.
**Decisão tomada:** o jogo terá combos (P-03 respondida).

## FASE 6: Polimento do modo de luta (G)
Hit-stop proporcional ao dano, screen shake, partículas por golpe, variação de tom nos sons, câmera de nocaute, transições de round, barra de vida suave, números de dano, MODO LEVE, ajuste fino de hitboxes/hurtboxes, balanceamento. **Critério:** checklist de game feel assinado pelo autor; medição de desempenho antes/depois; MODO LEVE mantém 60 FPS em máquina fraca. **Não avança para a história com a luta instável.**

## FASE 7: Fundação do modo história (G)
Estado do jogador, progressão (XP/nível), inventário, equipamentos, economia, NPCs, interação, diálogos, sistema de missões (`MissionDef` com os 13 tipos de objetivo reais do original), recompensas, save da campanha, gerenciamento de regiões. Reaproveita `BattleSetup` e `BattleManager` (**sem segundo sistema de combate**).
**Critério:** missão de teste completa (falar -> lutar -> recompensa) salva e recarrega; inventário e loja básicos funcionam.

## FASE 8: Mundo e exploração (GG)
**Uma região** primeiro (sugestão: Ilha Principal/praça), com mapa por blocos, colisão (pulo sobre obstáculos finos), câmera, NPCs, portas e interiores, pontos de interesse, minimapa. Depois, uma região por vez: balsa, Acampamento, Ilha dos Cães, Fragmentos, Gelo, Vulcão, Trevas, Misteriosa; mar/mergulho por último.
**Critério por região:** 60 FPS em PC médio; memória estável ao entrar/sair (sem vazamento); colisão testada nas bordas, portas e água.

## FASE 9: Missões e conteúdo (GG)
Campanha do Dogge (124 missões em 3 grupos: história, mar, cassino) em lotes por capítulo: principais, secundárias/de caminho, secretas, escolhas (10) e 3 finais, chefes (15 ids), desbloqueios. **Critério:** validador de dados limpo (ids únicos, `requires` sem ciclo, final alcançável); campanha jogável do início ao fim sem bloqueio em teste automatizado de "caminho dourado".
Opcionais, **sob aprovação separada**: cassino, Torre, rival/elites, conquistas/platina.

## FASE 10: Campanhas e história completa (GG)
**Uma campanha por vez**, na ordem do original: (1) gadigago+orc, (2) soldier+dogking, (3) tank+ninja, (4) mystic+green_dragon, (5) ice_dragon+shadow_dragon, (6) troll_face+cara_tranquilo, (7) sahur+sahur_god, (8) sahur_evil, (9) poseidon (utilizar os assets de mar fornecidos pelo desenvolvedor; preservar o conteúdo autoral). Cada campanha entrega: missões, diálogos, cutscenes, escolha final e finais, árvore de habilidades, habilidade exclusiva, validador e teste de caminho completo.

## FASE 11: Integração final (G)
Regressão completa (todos os modos, todos os saves), correção de inconsistências, auditoria de performance e de memória, revisão de créditos/licenças contra o `ASSETS_LEDGER`, empacotamento desktop.

## FASE 12: Adaptação mobile (G)
Controles virtuais (as mesmas ações do `InputMap`), layout e escala, otimização de memória e renderização, pausa/retomada, exportação Android, testes em aparelhos reais. Sem duplicar gameplay.

---

## Riscos técnicos

| ID | Risco | Prob. | Impacto | Mitigação |
|---|---|---|---|---|
| R1 | **Licença de áudio**: 74 arquivos de áudio recebidos; origem e licença ainda precisam ser avaliadas individualmente. Os assets visuais/textuais foram confirmados como autorais pelo desenvolvedor. | Alta | Alto | Preservar todos os assets visuais; auditar cada áudio com fonte/licença antes da distribuição. Não remover em lote. |
| R2 | **Escopo enorme**: ~66 mil linhas, 422 missões, 83 itens, 83 NPCs, 136 conquistas, 5 idiomas | Alta | Alto | Fases estreitas; dados em massa por validador; opcionais isolados (cassino, Torre, conquistas) |
| R3 | **Feel da luta** diferente do original (números afinados à mão, sem testes de feel) | Média | Alto | Passo fixo de 60 Hz; unidades originais nos dados; testes de paridade numérica; checklist de feel na Fase 6 |
| R4 | **Mundo gigante** (~2,3 milhões de tiles) | Média | Alto | Blocos sob demanda; dado compacto; uma região por vez; medir memória a cada região |
| R5 | **Animação por poses** e cosméticos por âncora exigem pipeline próprio | Média | Médio | Importador offline; `ORIGEM.json` como contrato; fallback de pose único |
| R6 | **Dados acoplados ao código do original** (singletons mutáveis, `NPCS` alterado em execução por campanha) | Média | Médio | Modelar overrides por campanha como dados imutáveis + camada de resolução |
| R7 | **Original não é base estável** (rascunho; 4 testes antigos falham; 64 assets referenciados ausentes; docs parcialmente desatualizados) | Média | Médio | Cada fase relê o código da parte que reconstrói; divergências registradas |
| R8 | **Cutscenes por código** são muitas (23 + 16 + 16 campanhas) | Média | Médio | `CutsceneDef` + um player só; conversão dos roteiros em lote, se P-06 aprovar |
| R9 | **i18n**: traduções sem revisão nativa; falas de campanhas só em pt; japonês pede fonte CJK | Média | Médio | Estrutura completa na Fase 3; revisão nativa listada como pendência |
| R10 | **Validação visual**: o modo headless da Godot (usado nos testes do assistente) não renderiza; aparência, 60 FPS reais, toque e GPU dependem do autor | Alta | Médio | A engine não estava disponível no ambiente desta revisão. Aparência, desempenho e input reais exigem checklist visual do autor; cada relatório deve declarar exatamente quais testes foram executados. |
| R14 | **Perda de arte por política de direitos**: sprites, músicas, SFX e arte do mar não podem ser importados sem confirmação do autor | Certa | Alto | Personagens e sons provisórios por código; autor confirma o que é seu (P-11); áudio sintetizado na Fase 6 |
| R15 | **Combos são conteúdo novo**: sem referência de paridade, risco de desbalanceamento ou combo infinito | Média | Médio | Números em dados; teto de acertos e decaimento do atordoamento; testes determinísticos; afinação na Fase 6 |
| R13 | **Protótipo monolítico** (1316 linhas, estado e UI misturados, reconstrói tudo a cada clique) | Certa | Médio | Absorção tela a tela (ADR-0012) com teste de fumaça a cada passo |
| R11 | Saves do original não migram | Certa | Baixo | Aceito (P-07) |
| R12 | Perfil mobile: toque customizável, áreas seguras, memória | Média | Médio | Camada de input e UI adaptável desde a Fase 1/2; Fase 12 só liga o toque |

## Decisões que preciso de você antes da Fase 1

Ver `DECISIONS.md`. P-01 e P-02 já foram respondidas. Para a Fase 1, só **P-08** (framework de testes) influencia; as demais podem esperar a fase que as usa.
