# Registro de assets — Meme Fighter RPG

Este documento registra os arquivos recebidos no pacote `assets.zip` enviado pelo desenvolvedor. A declaração do desenvolvedor é que os assets do jogo, exceto áudios e músicas, foram criados por ele manualmente ou por scripts próprios.

## Política atualizada

- **Preservar** personagens, sprites, animações, avatares, logo, cenários, itens, ícones, memes, textos e demais recursos autorais enviados pelo desenvolvedor.
- Não substituir assets por placeholders por causa de nomes, memes ou referências visuais sem autorização explícita.
- Áudios e músicas são uma categoria separada: a procedência e a licença devem ser avaliadas arquivo por arquivo. Arquivos cuja licença não esteja confirmada devem ficar sinalizados para revisão e não ser distribuídos até a validação. Não excluir sons ou músicas em lote apenas pela extensão.
- A política anterior de “zero terceiros” e a blacklist de nomes/memes foram revogadas por interpretação incorreta do pedido original.

## Inventário

O teste `tests/data/test_assets_ledger.gd` confere que todas as pastas de assets estejam inventariadas e que as contagens correspondam ao pacote atualmente presente.

| Caminho | Arquivos | Status | Origem / observação |
|---|---:|---|---|
| `assets/achievements/` | 136 | autoral-confirmado | Conteúdo visual/sonoro de interface informado pelo desenvolvedor como criado por ele manualmente ou por scripts e enviado no pacote assets.zip. |
| `assets/audio/` | 74 | audio-a-revisar | Áudios recebidos no pacote; origem/licença individual ainda precisa ser validada antes da distribuição. |
| `assets/avatars/` | 58 | autoral-confirmado | Conteúdo visual/sonoro de interface informado pelo desenvolvedor como criado por ele manualmente ou por scripts e enviado no pacote assets.zip. |
| `assets/boats/` | 12 | autoral-confirmado | Conteúdo visual/sonoro de interface informado pelo desenvolvedor como criado por ele manualmente ou por scripts e enviado no pacote assets.zip. |
| `assets/buildings/` | 26 | autoral-confirmado | Conteúdo visual/sonoro de interface informado pelo desenvolvedor como criado por ele manualmente ou por scripts e enviado no pacote assets.zip. |
| `assets/effects/` | 10 | autoral-confirmado | Conteúdo visual/sonoro de interface informado pelo desenvolvedor como criado por ele manualmente ou por scripts e enviado no pacote assets.zip. |
| `assets/enemies/` | 29 | autoral-confirmado | Conteúdo visual/sonoro de interface informado pelo desenvolvedor como criado por ele manualmente ou por scripts e enviado no pacote assets.zip. |
| `assets/expo.icon/` | 3 | autoral-confirmado | Conteúdo visual/sonoro de interface informado pelo desenvolvedor como criado por ele manualmente ou por scripts e enviado no pacote assets.zip. |
| `assets/furniture/` | 34 | autoral-confirmado | Conteúdo visual/sonoro de interface informado pelo desenvolvedor como criado por ele manualmente ou por scripts e enviado no pacote assets.zip. |
| `assets/icons/` | 199 | autoral-confirmado | Conteúdo visual/sonoro de interface informado pelo desenvolvedor como criado por ele manualmente ou por scripts e enviado no pacote assets.zip. |
| `assets/images/` | 28 | autoral-confirmado | Conteúdo visual/sonoro de interface informado pelo desenvolvedor como criado por ele manualmente ou por scripts e enviado no pacote assets.zip. |
| `assets/items/` | 28 | autoral-confirmado | Conteúdo visual/sonoro de interface informado pelo desenvolvedor como criado por ele manualmente ou por scripts e enviado no pacote assets.zip. |
| `assets/legacy-art/` | 42 | autoral-confirmado | Conteúdo visual/sonoro de interface informado pelo desenvolvedor como criado por ele manualmente ou por scripts e enviado no pacote assets.zip. |
| `assets/npc-portraits/` | 10 | autoral-confirmado | Conteúdo visual/sonoro de interface informado pelo desenvolvedor como criado por ele manualmente ou por scripts e enviado no pacote assets.zip. |
| `assets/npc-walk/` | 33 | autoral-confirmado | Conteúdo visual/sonoro de interface informado pelo desenvolvedor como criado por ele manualmente ou por scripts e enviado no pacote assets.zip. |
| `assets/npcs/` | 33 | autoral-confirmado | Conteúdo visual/sonoro de interface informado pelo desenvolvedor como criado por ele manualmente ou por scripts e enviado no pacote assets.zip. |
| `assets/scenes/` | 20 | autoral-confirmado | Conteúdo visual/sonoro de interface informado pelo desenvolvedor como criado por ele manualmente ou por scripts e enviado no pacote assets.zip. |
| `assets/sea/` | 52 | autoral-confirmado | Conteúdo visual/sonoro de interface informado pelo desenvolvedor como criado por ele manualmente ou por scripts e enviado no pacote assets.zip. |
| `assets/skins-v2/` | 104 | autoral-confirmado | Conteúdo visual/sonoro de interface informado pelo desenvolvedor como criado por ele manualmente ou por scripts e enviado no pacote assets.zip. |
| `assets/sprites-v2/` | 385 | autoral-confirmado | Conteúdo visual/sonoro de interface informado pelo desenvolvedor como criado por ele manualmente ou por scripts e enviado no pacote assets.zip. |
| `assets/sprites-v2-extra/` | 294 | autoral-confirmado | TESTE aguardando aprovação: quadros extras, gancho e pulo de Dogge, Gadigago, Orc, Soldado, Ninja e Mystic (`tools/art/extra_frames.py`) e andar refeito de Dogge, Gadigago, Soldado e Ninja (`tools/art/stride.py`), a partir de `sprites-v2/` (os originais não mudam). A aura em seis quadros (`tools/art/aura.py`) parte, no Orc e no Soldado, de duas artes enviadas pelo autor (reduzidas em `tools/art/aura/`) e, no Ninja e no Mystic, do próprio `charge.png`. Apagar a pasta desfaz o teste. |
| `assets/stages/` | 35 | autoral-confirmado | Cenários das arenas (com variações de entardecer e noite), mesmos arquivos do protótipo, gerados por script do autor. Usados pelo combate. |
| `assets/textures/` | 23 | autoral-confirmado | Conteúdo visual/sonoro de interface informado pelo desenvolvedor como criado por ele manualmente ou por scripts e enviado no pacote assets.zip. |
| `assets/ui/` | 9 | autoral-confirmado | Conteúdo visual/sonoro de interface informado pelo desenvolvedor como criado por ele manualmente ou por scripts e enviado no pacote assets.zip. |

## Observação sobre áudio

O pacote contém 74 arquivos em `assets/audio/`. Eles foram mantidos nesta etapa, pois não há evidência suficiente neste ambiente para determinar individualmente quais têm licença autorizada ou não. A revisão e eventual remoção devem considerar cada arquivo, sua fonte e os termos de uso aplicáveis.

### Verificação de metadados (fase do combate, dez/2026)

Nenhum áudio foi removido nem substituído.

- **Kevin MacLeod** (breaktime, comic_hero, goblin_king, move_forward, retrofuture, spy_glass, trapalhoes): os metadados indicam licença Creative Commons Attribution; o crédito já aparece na tela de Créditos.
- **Tabletop Audio** (forest_day, forest_night, frozen_wastes, ice_cavern, medieval_library, mountain_pass, open_ocean, secret_garden, winter_woods): o site publica as faixas sob CC BY-NC-ND 4.0 (https://tabletopaudio.com/about.html). Permite apenas uso não comercial, com crédito e sem obras derivadas. **Sinalizado para decisão do autor**: hoje não há crédito na tela de Créditos.
- **Efeitos sonoros** (`assets/audio/sfx/`): sem metadados de origem. **Procedência a confirmar.**
- **Ambientes** (`assets/audio/ambient/`): o protótipo documenta que foram sintetizados por script próprio (`tools/make_ambient.py`).

O combate usa somente os efeitos sonoros do pacote e, como música, as faixas de Kevin MacLeod.
