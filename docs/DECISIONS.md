# Registro de decisões

Status: **Proposta** (aguardando aprovação), **Aceita**, **Substituída**.

## A. Decisões técnicas (ADR)

### ADR-0001 · Godot 4.7.x e GDScript tipado · **Aceita**
O protótipo do autor já foi salvo pela Godot 4.7 (`config/features = 4.7`). Validado na prática: a **4.7.2-stable** (18/08/2026, a mais recente que a pesquisa encontrou) importou e executou o protótipo sem erros. Fixar a série 4.7; subir de patch só com teste. A versão "4.3+" do README do protótipo é descartada (usa `.uid`, 4.4+).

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

### ADR-0009 · Entrega: ZIP **completo** a cada fase · **Aceita** ("se obrigatoriamente tiver que ser completo, pode ser também")
Em Godot um ZIP parcial só funciona se for copiado por cima do projeto anterior sem nada removido/renomeado; qualquer arquivo movido ou dependência esquecida quebra o projeto sem aviso. Cada entrega é o projeto completo (sem `.godot/`, builds e caches). O relatório lista criados, modificados e removidos, então o delta continua visível.

### ADR-0010 · Assets só entram com registro em `ASSETS_LEDGER.md` · Proposta
Ver `ASSETS_AUDIT.md` §7. Vale também para os 335 assets que o protótipo já trouxe.

### ADR-0011 · Sem combos na primeira versão da luta · Proposta
O original não tem combos nem cancelamentos (`ORIGINAL_SYSTEMS.md` §3.2). Ver P-03.

### ADR-0012 · O protótipo de interface recebido é a base do projeto; absorção por "estrangulamento" · Proposta
Em vez de recomeçar do zero, mantém-se o protótipo (visual, fluxos, 991x5 textos, assets) e desmonta-se o `main.gd` tela por tela, sem nunca deixar o projeto quebrado. Fase 1 = fundação ao lado dele; Fase 2 = migrar e aprimorar as telas. Diagnóstico completo em `PROTOTYPE_BASELINE.md`.

### ADR-0013 · Estrutura de pastas na raiz, sem wrapper `game/` · Proposta
Mantém `assets/` e `data/` onde estão (não move 335 imagens importadas nem quebra UIDs). `tools/`, `tests/`, `docs/` ficam fora do export.

### ADR-0014 · Este projeto é descrito, em toda a documentação, como porte e melhoria do original · **Aceita** (pedido do autor)
README, `ARCHITECTURE.md`, `ORIGINAL_SYSTEMS.md` e `ROADMAP.md` declaram que o jogo original está sendo reconstruído e melhorado na Godot, e não convertido linha por linha.

## B. Decisões já respondidas

| ID | Pergunta | Resposta |
|---|---|---|
| **P-01** | Godot 4.7.2 ou 4.6.3? | **4.7.x** (o autor já usa 4.7; validado na 4.7.2) |
| **P-02** | Repositório novo ou branch no original? | **Nenhuma branch no original.** O original é só rascunho de referência; o projeto Godot é independente |
| **P-04** (parte) | Reaproveitar os textos do original? | Para a **interface**, o autor já extraiu 991 chaves x 5 idiomas (`data/i18n.json`). Fica pendente só o **conteúdo de jogo** (missões, diálogos, NPCs, itens), em P-04b |

## C. Decisões pendentes (preciso da sua resposta; nenhuma bloqueia a Fase 1)

| ID | Pergunta | Recomendação | Bloqueia |
|---|---|---|---|
| **P-03** | O original **não tem combos/cancelamentos**. Reproduzir o sistema real (leve, forte, ultimate, escudo, dash, carga) ou **acrescentar** combos como conteúdo novo? | Reproduzir o real; combos só depois da Fase 6, se quiser | Fase 5 |
| **P-04b** | Posso **exportar por script os dados de conteúdo** do original (missões, itens, NPCs, diálogos) para JSON e usá-los na Godot? É só dado, não arquitetura (já provei que os módulos de dados rodam no Node: 422 missões lidas). | Sim, a cada fase que usa o dado | Fases 7, 9 |
| **P-05** | **Direitos:** você confirma que as folhas de sprites (`tools/art_src/sheets` do original) e as imagens já usadas no protótipo (avatares, ícones, itens, cenários, arenas) são de sua autoria ou licenciadas? Memes (Troll Face, Sahur, Sigma Boy...) ficam? O jogo será gratuito ou vendido? | você responde | Fase 4 (sprites), antes de áudio |
| **P-06** | Cutscenes: posso converter os roteiros por código (`CodeBeat`) para JSON automaticamente? | Sim, sob revisão sua | Fase 9 |
| **P-07** | Saves do original (AsyncStorage no celular) **não** serão importados. De acordo? | Sim | Fase 3 |
| **P-08** | Framework de testes: **GdUnit4**, **GUT** ou runner próprio em GDScript? Verifico compatibilidade com 4.7 na Fase 1. | GdUnit4 se compatível; senão runner próprio | Fase 1 |
| **P-09** | Conteúdo opcional (cassino, Torre real, rival/elites, conquistas/platina, mergulho/mar) depois da Fase 9 como **fases extras** com aprovação própria? | Sim | Fase 9 |
| **P-10** | **Tela de créditos** (omitida no protótipo): posso recriá-la na Fase 2, lendo do `ASSETS_LEDGER`? Ela é necessária para cumprir atribuições (ex.: CC BY). | Sim | Fase 2 |

## D. Divergências entre o prompt do projeto e a realidade que precisei interpretar

1. **Combos e cancelamentos** (§5.2 do prompt): não existem no original; ver P-03.
2. **"Bloqueio, caso faça parte do sistema original"**: faz (escudo, gasta energia).
3. **Ações abstratas do input** (§5.2): o original tem mais ações (`block`, `charge`, `dash`, `use_item`); mapeamento em `ARCHITECTURE.md` §9.
4. **"Projeto Godot" na Fase 1** e **"telas" na Fase 2**: como já existe um protótipo, a Fase 1 vira "fundação sobre o protótipo" e a Fase 2 vira "migrar e aprimorar as telas" (ver `ROADMAP.md`).
5. **"Estrutura inicial do projeto" na Fase 0**: entregue como estrutura **atual + alvo + mapa de migração** (`ARCHITECTURE.md` §3), sem criar pastas vazias.
6. **Fase 0 só com documentação**: respeitado. O código do protótipo vai na entrega **sem nenhuma alteração** (hashes conferidos), porque o ZIP precisa abrir direto na Godot.
