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

### ADR-0009 · Entrega: ZIP completo a cada fase · **Substituída pela ADR-0018**
(Mantida só como histórico: a Fase 0 foi entregue como ZIP completo.)

### ADR-0010 · Assets só entram com registro em `ASSETS_LEDGER.md` · **Aceita** (reforçada pela ADR-0015)
Ver `ASSETS_AUDIT.md` §7. Vale também para os 335 assets que o protótipo já trouxe.

### ADR-0011 · Sem combos na primeira versão da luta · **Substituída pela ADR-0016**
O original não tem combos nem cancelamentos (`ORIGINAL_SYSTEMS.md` §3.2). O autor decidiu que o jogo terá combos (ADR-0016).

### ADR-0012 · O protótipo de interface recebido é a base do projeto; absorção por "estrangulamento" · Proposta
Em vez de recomeçar do zero, mantém-se o protótipo (visual, fluxos, 991x5 textos, assets) e desmonta-se o `main.gd` tela por tela, sem nunca deixar o projeto quebrado. Fase 1 = fundação ao lado dele; Fase 2 = migrar e aprimorar as telas. Diagnóstico completo em `PROTOTYPE_BASELINE.md`.

### ADR-0013 · Estrutura de pastas na raiz, sem wrapper `game/` · Proposta
Mantém `assets/` e `data/` onde estão (não move 335 imagens importadas nem quebra UIDs). `tools/`, `tests/`, `docs/` ficam fora do export.

### ADR-0014 · Este projeto é descrito, em toda a documentação, como porte e melhoria do original · **Aceita** (pedido do autor)
README, `ARCHITECTURE.md`, `ORIGINAL_SYSTEMS.md` e `ROADMAP.md` declaram que o jogo original está sendo reconstruído e melhorado na Godot, e não convertido linha por linha.

### ADR-0015 · Política de direitos "zero terceiros" · **Aceita** (decisão do autor)
O jogo hoje é gratuito, mas o autor pode vir a comercializá-lo; por isso nada com direitos de terceiros entra ou permanece. Só valem: arte **desenhada por código** pelo autor, arte provisória **gerada por este projeto (CC0)**, conteúdo do autor **confirmado por escrito** no ledger, e material **CC0/domínio público** verificado. **Não valem** CC BY, CC BY-NC, packs "grátis", memes, bibliotecas de som. Aplicado na Fase 1: ver `ASSETS_LEDGER.md`. Enforcement automático por `tests/data/test_assets_ledger.gd` (todo asset precisa de linha no ledger, com contagem exata) e `tests/data/test_ip_blocklist.gd` (textos do jogador sem marcas/memes). Nomes de personagens de terceiros foram trocados: Troll Face -> **Careta**, Cara Tranquilo -> **Mestre Sossego**, Sahur/Sahur God/Sahur Evil -> **Tocão/Tocão Divino/Tocão Sombrio** (o protótipo já usava "TOCÃO").

### ADR-0016 · O jogo terá sistema de combos · **Aceita** (decisão do autor; responde P-03)
Combos **não existem no original**: é conteúdo novo. Entra na Fase 5, sobre os golpes reais do original (leve, forte, ultimate). Projeto em `ARCHITECTURE.md` §6.4; todos os números são **tentativos** e serão afinados na Fase 6. Não há referência de paridade com o original para combos; os golpes isolados continuam com os números originais.

### ADR-0017 · Runner de testes próprio, sem addons · **Aceita** (resolve P-08; reversível)
O autor não indicou preferência; adotei o caminho sem dependência externa (a recomendação já dizia "runner próprio se GdUnit4/GUT não for verificado"). `tests/run_tests.gd` roda em `godot --headless`, descobre `tests/**/test_*.gd`, sai com código 1 se algo falhar **e conta script que não carrega como falha**. Se mais tarde quiser GdUnit4, os testes migram com poucas mudanças (usam só `check*`).

### ADR-0018 · Entrega: ZIP **parcial** (só arquivos novos ou alterados) · **Aceita** (pedido do autor; substitui ADR-0009)
Cada fase vem como `MemeFighter_Godot_Fase_NN.zip` com **apenas** os arquivos criados ou modificados desde a entrega anterior, na estrutura de pastas do projeto, mais:
- `LEIAME_FASE_NN.txt`: como aplicar (copiar por cima), arquivos a **remover** (um ZIP não apaga arquivos), e o aviso de apagar a pasta `.godot/` depois de aplicar;
- o relatório da fase.
Aplicar = extrair por cima da pasta do projeto, apagar o que está na lista de remoção e abrir na Godot. Como o risco de um ZIP parcial é um arquivo esquecido, o relatório lista **criados, modificados e removidos**, e a entrega traz uma verificação (hash) para cada um. O `git bundle` continua completo.

### ADR-0019 · Fidelidade visual ao projeto React (PC primeiro, sem botões de toque) · **Aceita** (pedido do autor)
As interfaces (luta, escolha de item, HUD etc.) devem ficar **idênticas ou o mais próximo possível** das do original React. Método: para cada tela migrada (Fase 2) e para o HUD de luta (Fase 5), o relatório traz uma tabela de fidelidade (elemento, valor no React com arquivo, valor na Godot, status) extraída do **código** do original (posições, cores, tamanhos, textos, animações). Limite honesto: o assistente não consegue renderizar o app React aqui, então a confirmação visual final é do autor; o código do original é a especificação. Os **botões virtuais de luta/D-pad ficam fora até a Fase 12**: no PC o HUD de luta mostra barras, tempo, energia, rounds, combo, item e dicas de teclado, e os botões de toque só aparecem em dispositivo com tela sensível ao toque.

## B. Decisões já respondidas

| ID | Pergunta | Resposta |
|---|---|---|
| **P-01** | Godot 4.7.2 ou 4.6.3? | **4.7.x** (o autor já usa 4.7; validado na 4.7.2) |
| **P-02** | Repositório novo ou branch no original? | **Nenhuma branch no original.** O original é só rascunho de referência; o projeto Godot é independente |
| **P-03** | Combos? | **Sim, o jogo terá combos** (ADR-0016) |
| **P-05** (parte) | Gratuito ou vendido? | Hoje gratuito, **pode virar comercial**: vale a política "zero terceiros" (ADR-0015) |
| **P-08** | Framework de testes | Runner próprio (ADR-0017) |
| **P-04** (parte) | Reaproveitar os textos do original? | Para a **interface**, o autor já extraiu 991 chaves x 5 idiomas (`data/i18n.json`). Fica pendente só o **conteúdo de jogo** (missões, diálogos, NPCs, itens), em P-04b |

## C. Decisões pendentes (preciso da sua resposta)

| ID | Pergunta | Recomendação | Bloqueia |
|---|---|---|---|
| **P-04b** | Posso **exportar por script os dados de conteúdo** do original (missões, itens, NPCs, diálogos) para JSON e usá-los na Godot? É só dado, não arquitetura (já provei que os módulos de dados rodam no Node: 422 missões lidas). | Sim, a cada fase que usa o dado | Fases 7, 9 |
| **P-05** | Memes (Troll Face, Sahur, Cara Tranquilo) ficam? | **Resolvido pela ADR-0015**: saíram (renomeados). Ver P-11 e P-12 para o que ainda precisa de você | Fase 4 |
| **P-06** | Cutscenes: posso converter os roteiros por código (`CodeBeat`) para JSON automaticamente? | Sim, sob revisão sua | Fase 9 |
| **P-07** | Saves do original (AsyncStorage no celular) **não** serão importados. De acordo? | Sim | Fase 3 |
| **P-09** | Conteúdo opcional (cassino, Torre real, rival/elites, conquistas/platina, mergulho/mar) depois da Fase 9 como **fases extras** com aprovação própria? | Sim | Fase 9 |
| **P-11** | **Quais folhas de sprites são suas?** Os assets de personagens/animações **não foram importados** (política ADR-0015). Para a Fase 4 preciso que você **confirme por escrito, por personagem**, quais sprites você mesmo criou (excluindo os que vieram de pacotes como EvilDog/TankDog, imagens avulsas ou memes). Os confirmados entram no ledger como `propria-confirmada`; os demais ganham personagens provisórios gerados por código | Fase 4 |
| **P-12** | O nome **Dogge** (protagonista) lembra o meme "Doge". O personagem é desenho seu? Se quiser máxima segurança comercial, trocamos o nome | qualquer momento |
| **P-10** | **Tela de créditos** (omitida no protótipo): posso recriá-la na Fase 2, lendo do `ASSETS_LEDGER`? Ela é necessária para cumprir atribuições (ex.: CC BY). | Sim | Fase 2 |

## D. Divergências entre o prompt do projeto e a realidade que precisei interpretar

1. **Combos e cancelamentos** (§5.2 do prompt): não existem no original; ver P-03.
2. **"Bloqueio, caso faça parte do sistema original"**: faz (escudo, gasta energia).
3. **Ações abstratas do input** (§5.2): o original tem mais ações (`block`, `charge`, `dash`, `use_item`); mapeamento em `ARCHITECTURE.md` §9.
4. **"Projeto Godot" na Fase 1** e **"telas" na Fase 2**: como já existe um protótipo, a Fase 1 vira "fundação sobre o protótipo" e a Fase 2 vira "migrar e aprimorar as telas" (ver `ROADMAP.md`).
5. **"Estrutura inicial do projeto" na Fase 0**: entregue como estrutura **atual + alvo + mapa de migração** (`ARCHITECTURE.md` §3), sem criar pastas vazias.
6. **Fase 0 só com documentação**: respeitado. O código do protótipo vai na entrega **sem nenhuma alteração** (hashes conferidos), porque o ZIP precisa abrir direto na Godot.
