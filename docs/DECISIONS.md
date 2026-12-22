# Registro de decisões

Status: **Proposta** (aguardando aprovação), **Aceita**, **Substituída**.

## A. Decisões técnicas (ADR)

### ADR-0001 · Godot 4.8.x e GDScript tipado · **Substituída**
A decisão histórica de Godot 4.7.x foi substituída pelo projeto atual, que declara `config/features = 4.8` em `project.godot`. A compatibilidade precisa ser validada na instalação do desenvolvedor; nenhuma execução desta revisão foi feita na engine. A versão "4.3+" do README antigo do protótipo é descartada (o projeto usa `.uid`).

### ADR-0002 · Projeto Godot independente; o repositório original **não é tocado** · **Aceita** (resposta do autor)
O repositório React Native é só um **rascunho de referência** para o porte. Nenhuma branch, commit ou alteração é feita nele. O projeto Godot é separado; seu controle de versão (Git) é do próprio projeto Godot, com a branch de desenvolvimento `develop` e `main` para marcos aprovados.

### ADR-0003 · Resolução 1280x720, `canvas_items`, `expand` · Proposta
Coincide com a arena do original e com o protótipo (que ainda não define `expand`: item B7).

### ADR-0004 · Renderer Compatibility · Proposta (tentativa)
Já adotado no protótipo. Medir contra *Mobile* na Fase 1.

### ADR-0005 · Luta em passo fixo de 60 Hz e unidades originais nos dados · Proposta
Preserva o feel afinado no original e dá reprodutibilidade (testes, replay, IA). Conversão única: valor x 60 (velocidades) e x 3600 (gravidade).

### ADR-0006 · Dados em `Resource` e JSON validado, nunca números em scripts · Proposta

### ADR-0007 · Camadas com dependência em uma direção, verificadas por teste · Proposta
Ver `ARCHITECTURE.md` §4.

### ADR-0008 · Saves em JSON versionado com escrita atômica; settings em `ConfigFile` · Proposta

### ADR-0009 · Entrega: ZIP completo a cada fase · **Substituída pela ADR-0018**
(Mantida só como histórico: a Fase 0 foi entregue como ZIP completo.)

### ADR-0010 · Assets só entram com registro em `ASSETS_LEDGER.md` · **Aceita** (reforçada pela ADR-0015)
Ver `ASSETS_AUDIT.md` §7. Vale também para os 335 assets que o protótipo já trouxe.

### ADR-0011 · Sem combos na primeira versão da luta · **Substituída pela ADR-0016**
O original não tem combos nem cancelamentos (`ORIGINAL_SYSTEMS.md` §3.2). O autor decidiu que o jogo terá combos (ADR-0016).

### ADR-0012 · O protótipo de interface recebido é a base do projeto; absorção por "estrangulamento" · Proposta
Em vez de recomeçar do zero, mantém-se o protótipo (visual, fluxos, 991x5 textos, assets) e desmonta-se o `main.gd` tela por tela, sem nunca deixar o projeto quebrado. Fase 1 = fundação ao lado dele; Fase 2 = migrar e aprimorar as telas com referência direta ao projeto React Native. Diagnóstico completo em `PROTOTYPE_BASELINE.md`.

### ADR-0013 · Estrutura de pastas na raiz, sem wrapper `game/` · Proposta
Mantém `assets/` e `data/` onde estão (não move 335 imagens importadas nem quebra UIDs). `tools/`, `tests/`, `docs/` ficam fora do export.

### ADR-0014 · Este projeto é descrito, em toda a documentação, como porte e melhoria do original · **Aceita** (pedido do autor)
README, `ARCHITECTURE.md`, `ORIGINAL_SYSTEMS.md` e `ROADMAP.md` declaram que o jogo original está sendo reconstruído e melhorado na Godot, e não convertido linha por linha.

### ADR-0015 · Preservação de conteúdo autoral e revisão isolada de áudio · **Revisada**
O desenvolvedor esclareceu que todos os recursos visuais e textuais do jogo — logo, nome, estrutura, personagens, sprites, animações, cenários, itens, ícones, memes e diálogos — foram criados por ele manualmente ou por scripts próprios. Esses conteúdos devem ser preservados e não podem ser removidos, renomeados ou substituídos por placeholders sem pedido explícito. Apenas músicas e áudios de terceiros exigem revisão de origem/licença; a avaliação deve ser feita arquivo por arquivo. A antiga política de “zero terceiros”, a remoção automática de conteúdo visual e a blacklist de nomes/memes foram revogadas. Inventário atualizado em `ASSETS_LEDGER.md`.

### ADR-0016 · O jogo terá sistema de combos · **Aceita** (decisão do autor; responde P-03)
Combos **não existem no original**: é conteúdo novo. Entra na Fase 5, sobre os golpes reais do original (leve, forte, ultimate). Projeto em `ARCHITECTURE.md` §6.4; todos os números são **tentativos** e serão afinados na Fase 6. Não há referência de paridade com o original para combos; os golpes isolados continuam com os números originais.

### ADR-0017 · Runner de testes próprio, sem addons · **Aceita** (resolve P-08; reversível)
O autor não indicou preferência; adotei o caminho sem dependência externa (a recomendação já dizia "runner próprio se GdUnit4/GUT não for verificado"). `tests/run_tests.gd` roda em `godot --headless`, descobre `tests/**/test_*.gd`, sai com código 1 se algo falhar **e conta script que não carrega como falha**. Se mais tarde quiser GdUnit4, os testes migram com poucas mudanças (usam só `check*`).

### ADR-0018 · Entrega: ZIP completo do projeto Godot · **Revisada**
Cada entrega deve incluir o projeto completo atualizado em ZIP, acompanhado de relatório e commit recomendado. Não gerar nem enviar arquivo BUNDLE. O repositório Git é independente do protótipo React Native.

### ADR-0019 · Fidelidade visual ao projeto React (PC primeiro, sem botões de toque) · **Aceita** (pedido do autor)
As interfaces (luta, escolha de item, HUD etc.) devem ficar **idênticas ou o mais próximo possível** das do original React. Método: para cada tela migrada (Fase 2) e para o HUD de luta (Fase 5), o relatório traz uma tabela de fidelidade (elemento, valor no React com arquivo, valor na Godot, status) extraída do **código** do original (posições, cores, tamanhos, textos, animações). Limite honesto: o assistente não consegue renderizar o app React aqui, então a confirmação visual final é do autor; o código do original é a especificação. Os **botões virtuais de luta/D-pad ficam fora da versão PC**. A interface mobile será implementada depois, em fase própria, sem misturar controles touch ao HUD de PC.

## B. Decisões já respondidas

| ID | Pergunta | Resposta |
|---|---|---|
| **P-01** | Godot 4.7.2 ou 4.6.3? | O arquivo atual declara compatibilidade com Godot 4.8; validar na instalação do desenvolvedor. |
| **P-02** | Repositório novo ou branch no original? | **Nenhuma branch no original.** O original é só rascunho de referência; o projeto Godot é independente |
| **P-03** | Combos? | **Sim, o jogo terá combos** (ADR-0016) |
| **P-05** (parte) | Gratuito ou vendido? | Hoje gratuito; conteúdos autorais são preservados e áudio é revisado individualmente (ADR-0015) |
| **P-08** | Framework de testes | Runner próprio (ADR-0017) |
| **P-04** (parte) | Reaproveitar os textos do original? | Para a **interface**, o autor já extraiu 1.004 chaves x 5 idiomas (991 originais + 13 novas strings localizadas da interface Godot) (`data/i18n.json`). Fica pendente só o **conteúdo de jogo** (missões, diálogos, NPCs, itens), em P-04b |

## C. Decisões pendentes (preciso da sua resposta)

| ID | Pergunta | Recomendação | Bloqueia |
|---|---|---|---|
| **P-04b** | Posso **exportar por script os dados de conteúdo** do original (missões, itens, NPCs, diálogos) para JSON e usá-los na Godot? É só dado, não arquitetura (já provei que os módulos de dados rodam no Node: 422 missões lidas). | Sim, a cada fase que usa o dado | Fases 7, 9 |
| **P-05** | Memes (Troll Face, Sahur, Cara Tranquilo) ficam? | **Revogado**: os nomes e memes autorais permanecem. | Resolvido |
| **P-06** | Cutscenes: posso converter os roteiros por código (`CodeBeat`) para JSON automaticamente? | Sim, sob revisão sua | Fase 9 |
| **P-07** | Saves do original (AsyncStorage no celular) **não** serão importados. De acordo? | Sim | Fase 3 |
| **P-09** | Conteúdo opcional (cassino, Torre real, rival/elites, conquistas/platina, mergulho/mar) depois da Fase 9 como **fases extras** com aprovação própria? | Sim | Fase 9 |
| **P-11** | Quais folhas de sprites são suas? | **Resolvido**: os sprites e demais assets visuais do pacote são autorais; preservar e utilizar os recursos fornecidos | — |
| **P-12** | O nome **Dogge** (protagonista) lembra o meme "Doge". | **Resolvido**: o nome e o personagem são conteúdo autoral; não renomear | — |
| **P-10** | **Tela de créditos** (omitida no protótipo): posso recriá-la na Fase 2, lendo do `ASSETS_LEDGER`? Ela é necessária para cumprir atribuições (ex.: CC BY). | Sim | Fase 2 |

## D. Divergências entre o prompt do projeto e a realidade que precisei interpretar

1. **Combos e cancelamentos** (§5.2 do prompt): não existem no original; ver P-03.
2. **"Bloqueio, caso faça parte do sistema original"**: faz (escudo, gasta energia).
3. **Ações abstratas do input** (§5.2): o original tem mais ações (`block`, `charge`, `dash`, `use_item`); mapeamento em `ARCHITECTURE.md` §9.
4. **"Projeto Godot" na Fase 1** e **"telas" na Fase 2**: como já existe um protótipo, a Fase 1 vira "fundação sobre o protótipo" e a Fase 2 vira "migrar e aprimorar as telas" (ver `ROADMAP.md`).
5. **"Estrutura inicial do projeto" na Fase 0**: entregue como estrutura **atual + alvo + mapa de migração** (`ARCHITECTURE.md` §3), sem criar pastas vazias.
6. **Fase 0 só com documentação**: respeitado. O código do protótipo vai na entrega **sem nenhuma alteração** (hashes conferidos), porque o ZIP precisa abrir direto na Godot.
