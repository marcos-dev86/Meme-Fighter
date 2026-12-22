# tools/art_gen/original/: scripts do autor que desenham a arte que permaneceu

Cópia **sem alterações** (do projeto original, commit `f31d987`) dos scripts que geram, **por código**, a arte mantida:

| Script | Gera | Mantidos no projeto |
|---|---|---|
| `make_ability_icons.py` | ícones `ab_*` | 66 |
| `make_shop_icons.py` | ícones `it_*`, `ar_*`, `bg_*` | 40 |
| `make_icons.py` | ícones base (grades 16x16 desenhadas em código) | 54 (ver aviso) |
| `make_legacy_art.py` | arenas `stage1`, `stage2`, `stage3` | 3 (+ variações dia/entardecer/noite) |
| `make_stages.py` | arenas `stage4` a `stage12` | 9 (+ variações) |

Eles são a **prova de autoria** (arte original por código, sem imagem de terceiros) e a forma de regenerar a arte.

## AVISO: não rode `make_icons.py` inteiro

Ele tem dois blocos que **importam imagens externas** (`ícones recortados das imagens do usuário` e `ícones do pacote de armadura (Black_Outline)`).
Os 39 ícones dessas origens foram **removidos** do projeto por política de direitos e substituídos por arte própria provisória
(`tools/placeholders/make_placeholders.py`). Não reintroduza esses blocos. Ver `docs/ASSETS_LEDGER.md`.
