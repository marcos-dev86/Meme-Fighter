# Registro de assets (ASSETS_LEDGER)

**Fonte única de verdade** sobre a origem e a licença de tudo que está em `assets/`. Um teste automático
(`tests/data/test_assets_ledger.gd`) **falha** se existir pasta de assets sem linha aqui, se a contagem de arquivos não bater,
ou se o status não for permitido.

## Política de direitos (ADR-0015): "zero direitos de terceiros"

Decisão do autor: o jogo não é comercializado hoje, mas **pode vir a ser**; portanto nada com direitos de terceiros entra ou permanece.
Só são permitidos:

| Status | Significado | Exige |
|---|---|---|
| `propria-codigo` | arte **desenhada por código** pelo autor, sem nenhuma imagem de terceiros | script de origem em `tools/art_gen/` |
| `placeholder-cc0` | arte provisória **gerada por código** por este projeto, dedicada ao domínio público (CC0) | `tools/placeholders/make_placeholders.py` |
| `propria-confirmada` | arte/som/texto criado pelo autor, **confirmado por escrito** neste ledger (nome do arquivo, data, declaração) | declaração do autor |
| `cc0` | terceiros, mas dedicados ao **domínio público (CC0)** | link e data de verificação |

**Não são permitidos** (sem exceção silenciosa): CC BY, CC BY-NC, CC BY-SA, "grátis para uso", packs sem licença escrita, imagens de memes ou
personagens de terceiros, músicas/sons de bibliotecas, arte gerada a partir de material de terceiros. Se algum dia valer a pena abrir exceção
(ex.: fonte OFL para japonês), vira decisão explícita do autor em `DECISIONS.md`, com linha própria aqui.
Obrigação de engine (não é asset): o aviso de licença da Godot (MIT) e dos componentes de terceiros da engine deve acompanhar o jogo (tela de créditos, Fase 2).

## Tabela (o teste lê as linhas que começam com `| \`assets/`)

| Caminho | Arquivos | Status | Origem |
|---|---|---|---|
| `assets/avatars/` | 58 | placeholder-cc0 | Retratos provisórios (busto genérico, cor por id). Substituem os recortes de sprites do original, que vinham de pacotes de terceiros e imagens avulsas |
| `assets/icons/` | 199 | propria-codigo + placeholder-cc0 | 160 desenhados por código: `ab_*` 66 (`make_ability_icons.py`), `it_*`/`ar_*`/`bg_*` 40 (`make_shop_icons.py`), 54 ícones base (`make_icons.py`, grades 16x16). 39 provisórios (lista abaixo) |
| `assets/items/` | 28 | placeholder-cc0 | Ícones provisórios de itens. Os originais não tinham gerador (tamanhos de pacote pronto) |
| `assets/scenes/` | 13 | placeholder-cc0 | Fundos provisórios por código. Os originais eram imagens enviadas, sem gerador nem autoria |
| `assets/stages/` | 35 | propria-codigo + placeholder-cc0 | `stage1` a `stage12` (32 arquivos com variações): `make_legacy_art.py` e `make_stages.py`. `stage13` (3) provisório: o original não tinha autor nem licença |
| `assets/images/` | 2 | placeholder-cc0 | Logotipo e brilho provisórios (emblema por código). O logotipo original não tinha origem registrada |

## Ícones substituídos (39), agora `placeholder-cc0`

- 17 que o gerador original "recortava das imagens do usuário": `fire snow poison star skull dice card roulette coin lock tower arrow crate orb shadowstar slime ingot`
- 20 de um pacote de armadura de terceiros ("Black_Outline"): `hat_iron hat_leather hat_gold hat_knight hat_fur hat_hood hat_leaf hat_wizard cape_brown cape_red cape_green cape_blue gem ring_green ring_gold ring_blue amulet_pink amulet_red amulet_green amulet_gold`
- 2 derivados por troca de tonalidade dos anteriores: `cape_violet cape_gold`

## Removidos e NÃO substituídos (ficaram fora do projeto)

| Item do original | Motivo |
|---|---|
| 385 sprites de lutadores (`sprites-v2`, "folhas do dono") | Autoria não comprovada; os de Troll Face, Cara Tranquilo e Sahur retratam memes de terceiros; avatares de Dogking/Tank/Footman vieram de pacotes de terceiros; Ninja/Mystic de imagens avulsas |
| 16 músicas | 9 do Tabletop Audio (provável CC BY-NC-ND, sem crédito) e 7 de Kevin MacLeod (CC BY: exige crédito) |
| 48 efeitos sonoros, 10 ambientes | Sem origem registrada (7 dos ambientes eram sintetizados pelo autor, mas ainda não foram revisados um a um) |
| Conteúdo do mar (Time Fantasy Atlantis, criaturas, Sea Beast, efeitos de água, emojis) | Pacote de terceiros ou sem licença |
| Personagens/nomes de memes (Troll Face, Sahur, Sahur God/Evil, Cara Tranquilo) | Renomeados nos textos (ver `DECISIONS.md` ADR-0015). Ids internos (`troll_face`, `sahur*`, `cara_tranquilo`, `npc_seis_sete`) permanecem no protótipo até a Fase 2/4, quando viram `FighterDef` |

## Áudio e fontes

Nenhum arquivo de áudio ou fonte no projeto. O jogo usa a fonte padrão da Godot. Quando o áudio entrar (Fase 6), só será aceito o que for criado
por este projeto (sintetizado) ou CC0 verificado, registrado aqui.
