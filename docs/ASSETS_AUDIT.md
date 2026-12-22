# Auditoria de recursos reutilizáveis e direitos de uso (Fase 0)

> **Aviso:** isto é uma triagem técnica, não parecer jurídico. Nada aqui substitui confirmar os termos com cada autor.
> **Regra proposta para o projeto:** nenhum asset entra no projeto Godot sem estar registrado em `docs/ASSETS_LEDGER.md` (a criar na Fase 1) com origem, autor, licença e exigência de crédito.

## 0. ATUALIZAÇÃO (Fase 1): política "zero terceiros" aplicada

O autor decidiu (ADR-0015) que nada com direitos de terceiros fica no jogo, já que ele pode vir a ser comercializado. **A fonte de verdade agora é `ASSETS_LEDGER.md`**; as seções abaixo são a auditoria da Fase 0 (do projeto original) e valem como histórico.

Resultado da limpeza dos 335 assets que o protótipo trouxe do original (rastreados pelos scripts e pelo `AUDIT.md` do próprio original):

| Grupo | Antes | Procedência encontrada | Ação |
|---|---|---|---|
| `icons/` | 199 | 160 desenhados por código do autor; **39 não**: 17 "recortados das imagens do usuário", 20 de um pacote de armadura de terceiros, 2 derivados | 39 substituídos por arte própria provisória |
| `stages/` | 35 | 32 por código (`make_legacy_art.py`, `make_stages.py`); `stage13` (3) sem autor nem licença | 3 substituídos |
| `avatars/` | 58 | recortes de sprites vindos de pacotes de terceiros (EvilDog, TankDog), imagens avulsas e imagens de memes | 58 substituídos |
| `items/` | 28 | sem gerador; tamanhos de pacote pronto | 28 substituídos |
| `scenes/` | 13 | imagens enviadas, sem gerador | 13 substituídos |
| `images/` | 2 | logotipo sem origem registrada | 2 substituídos |

Correção importante: a primeira estimativa da Fase 0 dizia que os 199 ícones eram "feitos por código". A leitura de `make_icons.py` mostrou que **39 não eram**. Por isso a verificação virou teste automático.

## 1. Licença do código original

`LICENSE` do repositório original é a **licença MIT do template do Expo** ("Copyright (c) 2015-present 650 Industries, Inc."). Ela cobre o código do template e **não** diz nada sobre a arte, os sons ou os personagens do jogo. O código do original não será portado (a arquitetura é nova), então isso não bloqueia nada; o que importa são os assets.

## 2. Resumo por categoria

Legenda: **A** = pode reutilizar já; **B** = reutilizar só depois de confirmar licença/autoria; **C** = não reutilizar até haver resolução; **N** = não aplicável.

| Categoria | Qtde | Origem documentada | Situação | Classe |
|---|---|---|---|---|
| Música | 16 | Ver §3 | 7 Kevin MacLeod (CC BY 4.0) + **9 Tabletop Audio sem crédito no jogo** | **B** (MacLeod) / **C** (Tabletop) |
| Efeitos sonoros (SFX) | 48 | **nenhuma** | origem desconhecida | **B** |
| Ambientes | 10 | 7 sintetizados por `tools/make_ambient.py` (`birds, crickets, cave, volcano, casino, shop, home`); `rain, wind, waves` sem registro | 7 próprios | **A** (7) / **B** (3) |
| Sprites de lutadores (`sprites-v2`) | 385 PNG, 18 personagens | "folhas do dono" (`tools/art_src/sheets/`) | autoria a confirmar | **B** |
| Skins/âncoras (`skins-v2`) | 104 | derivados dos sprites-v2 por `make_wear_v2.py` | segue os sprites | **B** |
| Mar: tileset Atlantis | 1 pacote | Time Fantasy (finalbossblues) | termos incompletos (ver §4) | **B** |
| Mar: criaturas, Sea Beast, cenário `stage13`, efeitos de água, emojis | ~50 | "sem autor nem licença no pacote" (`assets/sea/CREDITS.md`) | origem desconhecida | **C** |
| Cenários (`scenes/` 13 + 7 mares) e arenas (`legacy-art/stages`) | ~60 | não documentada | a confirmar | **B** |
| NPCs, retratos, caminhadas (`npcs`, `npc-portraits`, `npc-walk`) | ~76 | não documentada | a confirmar | **B** |
| Prédios, móveis, itens, ícones, conquistas, avatares, efeitos, UI | ~500 | não documentada | a confirmar | **B** |
| Fontes | 0 arquivos | nenhum `.ttf`/`.otf` em `assets/` (extensões presentes: png, mp3, webp, json, jpg, svg, gif, md); o jogo parece usar fonte do sistema **[a verificar]** | japonês exigirá fonte CJK com licença livre (ex.: OFL) na versão Godot | N |
| Dados e textos (missões, diálogos, traduções) | 422 missões, 991 chaves x 5 idiomas | do autor | podem ser reaproveitados com a autorização do autor | **A** |

## 3. Música (verificada pelas tags ID3 dos arquivos: `tools/audit/audit_music_tags.py`)

| Arquivo | Título (tag) | Autor (tag) |
|---|---|---|
| breaktime | Breaktime | Kevin MacLeod |
| comic_hero | Comic Hero | Kevin MacLeod |
| goblin_king | The Path of the Goblin King | Kevin MacLeod |
| move_forward | Move Forward | Kevin MacLeod |
| retrofuture | RetroFuture Clean | Kevin MacLeod |
| spy_glass | Spy Glass | Kevin MacLeod |
| **trapalhoes** | **Monkeys Spinning Monkeys** (o nome do arquivo engana) | Kevin MacLeod |
| forest_day, forest_night, frozen_wastes, ice_cavern, medieval_library, mountain_pass, open_ocean, secret_garden, winter_woods | Forest: Day, Forest Night, Frozen Wastes, Ice Cavern, Medieval Library, Mountain Pass, Open Water, Secret Garden, Winter Woods | **Tabletop Audio** |

Achados:

1. **Falta de crédito.** A tela de créditos do original diz só "Músicas: Kevin MacLeod (incompetech.com), CC BY 4.0". As **9 faixas do Tabletop Audio não são creditadas em lugar nenhum** do código ou dos docs.
2. **Licença do Tabletop Audio.** Segundo a wiki do Roll20 (fonte secundária), o conteúdo do Tabletop Audio é **CC BY-NC-ND 4.0**: atribuição, **uso não comercial** e **sem obras derivadas** (editar/loopar pode contar). **[a verificar]** no site oficial do autor antes de qualquer decisão. Se for isso mesmo, é incompatível com publicar o jogo de forma comercial. Recomendação provisória: **não levar essas 9 faixas para o projeto Godot**; usar placeholder ou música com licença clara.
3. **Kevin MacLeod / CC BY 4.0.** Exige crédito com título, autor, link da licença e indicação de alterações. Os arquivos vêm de um re-upload ("EricArchive" na tag); confirmar cada faixa em incompetech.com (a licença é por faixa e algumas antigas usam CC BY 3.0). O crédito atual não lista os títulos.
4. Faixa de 300 s no formato mp3: na Godot preferir `.ogg` (loop sem estalo) ao converter; a conversão só deve ocorrer depois da confirmação de licença (sobretudo se "sem derivados" valer).

## 4. Mar (`assets/sea/CREDITS.md` do original)

- **Time Fantasy Atlantis (finalbossblues):** o `readme.txt` do pacote diz "FREE release for anybody to download", sem detalhar uso comercial nem atribuição. O próprio original manda "conferir o site do autor antes de publicar". Manter o crédito.
- **Sem autor nem licença no pacote:** criaturas marinhas, Sea Beast (Leviatã), cenário de mar aberto (`stage13`), Water Effects (Splash, Spike, Water Ball, Water Blast).
- **"Viral Emojis [assetpack] [sample]":** é uma **amostra** de um pacote maior, sem licença.
- Recomendação: tratar o conteúdo do mar (Fase 10, campanha do Poseidon e chefe Sea Beast) como **bloqueado até confirmação**. Não afeta as Fases 0 a 9.

## 5. Personagens e "memes"

- Troll Face, "Sahur" (tronco falante), "Sigma Boy", "Seis-Sete", Cara Tranquilo etc. são **memes da internet**. Memes não têm um dono único claro; alguns têm origem em obra de terceiros (ex.: "Sigma Boy" é também o nome de uma música). Para um jogo **gratuito/educacional**, o risco costuma ser baixo; para **venda**, merece avaliação. Decisão do autor: **P-05**.
- Os personagens centrais (Dogge, Gadigago, Orc, Soldier, Dogking, Tank, Ninja, Mystic, 3 dragões, Poseidon etc.) são arte do autor segundo `SPRITES_V2.md` ("folhas do dono"). **O autor deve confirmar** que a arte é própria (desenhada por ele ou encomendada com cessão de direitos). Se alguma folha foi gerada por IA ou obtida de terceiros, isso precisa estar registrado.
- As **folhas-fonte** (`tools/art_src/sheets/*.png`, 30 MB em `tools/`) são o melhor ponto de partida para a Fase 4: o importador recorta pose a pose e já registra a origem (`ORIGEM.json` por personagem).

## 6. Recursos ausentes no repositório original

`tools/audit/audit_missing_assets.py`: 1343 referências estáticas a arquivos de mídia; **64 ausentes** (todas em `assets/skins/{dogge,gadigago}/{floresta,gelo,ouro,sombra}/`, legado substituído por `skins-v2`). Nada crítico, mas o original **não é uma base 100% executável** sem tratar essas referências.

## 7. Estratégia para a Fase 1 em diante

1. Criar `docs/ASSETS_LEDGER.md` e só importar o que estiver na classe **A**, ou **B** com confirmação do autor por escrito.
2. Trabalhar com **placeholders próprios** (formas simples, tons gerados) nas Fases 1 a 3 para não travar o desenvolvimento por licença.
3. Na Fase 4, importar **apenas as folhas de sprites** (precisa de confirmação de autoria); manter `ORIGEM.json` como metadado.
4. Música/SFX: resolver antes da Fase 6 (polimento de áudio). Até lá, placeholders sintetizados.
5. A tela de créditos do novo projeto lê o ledger (um único lugar de verdade).
6. Reaproveitar do original as ferramentas de pipeline que forem úteis (importador de folhas, sintetizador de ambientes), **como ferramentas offline**, nunca como dependência do jogo.
