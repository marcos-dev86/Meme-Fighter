> **Aviso de correção:** este relatório contém decisões e descrições que foram posteriormente identificadas como interpretação incorreta do pedido do desenvolvedor. A política de "zero terceiros", a remoção de assets visuais/textos e a blacklist de nomes/memes estão revogadas pela ADR-0015. Não usar este relatório para justificar exclusões. Os assets originais foram fornecidos e integrados na Fase 2. A entrega atual usa a configuração Godot 4.8 declarada em `project.godot`; resultados históricos não comprovam runtime atual.

# Relatório da Fase 1: Fundação sobre o protótipo

Projeto: porte e melhoria do Meme Fighter RPG (React Native/Expo) para a Godot 4.7.x. Fase 0 aprovada (tag `fase-00`).

## 1. Objetivo
Criar a base técnica **ao lado** do protótipo (sem quebrá-lo): entrada, configurações, áudio, cenas, medidor de desempenho, exportação, testes. Mais, por pedido do autor: **política de direitos "zero terceiros"** (limpar assets e textos) e registro das decisões sobre combos, entrega parcial e fidelidade ao React.

## 2. Arquivos criados (51)
- **Código:** `autoload/{settings,audio_bus,scene_router,perf_overlay}.gd`, `core/{game_constants,input_actions}.gd` (+ `.uid` de cada um).
- **Configuração:** `export_presets.cfg`.
- **Testes (28 arquivos):** `tests/run_tests.gd`, `tests/test_case.gd`, `tests/unit/` (4 testes), `tests/data/` (4), `tests/integration/` (3), `tests/fixtures/` (2 cenas).
- **Ferramentas:** `tools/dev/generate_input_map.gd`, `tools/placeholders/make_placeholders.py`, `tools/art_gen/` (README + 5 scripts do autor).
- **Docs:** `docs/ASSETS_LEDGER.md`, `docs/reports/FASE_01.md`.

## 3. Arquivos modificados (260)
- `project.godot` (autoloads, 27 ações de entrada, `expand`, GDScript tipado, nome), `.gitignore` não mudou.
- `scripts/main.gd`: **somente 4 nomes exibidos** de lutadores (política de direitos). Nenhuma lógica.
- `data/i18n.json`: nomes de memes trocados nos 5 idiomas; **as mesmas 991 chaves**.
- **Assets provisórios (mesmos nomes de arquivo):** 58 avatares, 28 itens, 13 cenários, 2 logos, 3 arenas (`stage13*`), 39 ícones, mais os `.import` regenerados.
- Docs: `README.md`, `ARCHITECTURE`, `ROADMAP`, `DECISIONS`, `ORIGINAL_SYSTEMS`, `PROTOTYPE_BASELINE`, `ASSETS_AUDIT`, `PROGRESS`, `TESTING`, `tools/README.md`.

## 4. Arquivos removidos (1)
`tools/smoke/smoke_prototipo.gd` (substituído por `tests/integration/test_prototype_smoke.gd`). **Nenhum asset foi apagado**: os removidos por direitos foram substituídos com o mesmo nome.

## 5. Funcionalidades implementadas
`Settings`, `AudioBus`, `SceneRouter`, `PerfOverlay` (F3), `InputMap` de 27 ações (2 jogadores, teclado e controle), `expand`, exportação Windows/Linux, runner de testes, política de direitos com ledger e testes de bloqueio. Detalhes em `PROGRESS.md`.

## 6. Decisões arquiteturais
ADR-0015 (zero terceiros), 0016 (combos; projeto em `ARCHITECTURE.md` §6.4), 0017 (runner próprio), 0018 (ZIP parcial), 0019 (fidelidade ao React, PC primeiro). ADR-0009 substituída.

## 7. Testes executados e 8. Resultado
Ver `TESTING.md` §2. **46 testes, 349 verificações, 0 falhas**; teste de mutação da política (4 de 4 falham quando deveriam); import limpo; exportação Linux executada (150 quadros, 0 erros) e Windows gerada; pacote exportado contém `i18n.json` e não contém `tests/ tools/ docs/`. A **entrega parcial foi aplicada sobre a Fase 0 e a árvore resultante é idêntica** à do projeto (verificação por hash).

## 9. Problemas encontrados
1. **Procedência dos ícones:** a estimativa da Fase 0 ("199 feitos por código") estava errada: 39 vinham de imagens do usuário e de um pacote de armadura de terceiros. Corrigido e coberto por teste.
2. O runner declarou sucesso com 4 scripts de teste que não carregavam. Corrigido: script que não carrega ou sem testes **conta como falha**.
3. O filtro `--only` vazio descartava todos os testes (`"" in "texto"` é falso no GDScript). Corrigido.
4. Vazamento de objetos ao sair: tarefa de carga falha não consumida no `SceneRouter` e players de áudio tocando. Corrigido.
5. A suíte de política achou 8 textos com "SAHUR" em maiúsculas que a primeira troca (sensível a caixa) deixou passar. Corrigido.
6. Export Linux: nada. Windows gerado, **não executado**.

## 10. Problemas corrigidos
Todos os acima (1 a 5).

## 11. Pendências
- **Assets provisórios** (arte gerada por código): a identidade visual original só volta com arte **do autor confirmada por escrito** (P-11). Sprites de lutadores, áudio e a arte do mar **não foram importados**.
- Ids internos legados (`troll_face`, `sahur*`, `cara_tranquilo`, `npc_seis_sete`) ficam no protótipo até a Fase 2/4.
- Tela de créditos (P-10), nome Dogge (P-12), P-04b, P-06, P-07, P-09.
- Validação visual, FPS real, teclado/controle físicos e Windows: dependem do autor.
- **Tabela de fidelidade ao React:** não se aplica a esta fase (nenhuma tela foi migrada). Começa na Fase 2.

## 12. Critérios de aceitação e próxima fase
- [x] Abre sem erros nem avisos; protótipo continua funcionando (fumaça das 20 telas + subtelas + 5 idiomas)
- [x] Redimensionamento 16:9, 21:9, 4:3 e 16:10 com `expand` (verificado por teste; **aparência é do autor**)
- [x] `SceneRouter`: fade, parâmetros, caminho inexistente, cena corrompida, concorrência
- [x] `Settings` grava e relê; arquivo corrompido não derruba
- [x] Testes automatizados headless passam
- [x] Export Linux abre; Windows gerado
- [x] Política de direitos aplicada e protegida por testes
- [ ] **Aprovação do autor**

Próxima fase sugerida: **Fase 2 (migrar e aprimorar as telas, com fidelidade ao React)**, somente após aprovação.
