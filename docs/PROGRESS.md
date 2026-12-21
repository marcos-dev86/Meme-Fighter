# Progresso

Projeto: **porte e melhoria do Meme Fighter RPG (React Native/Expo) para a Godot 4.7.x.**

## Fases

| Fase | Situação | Evidência |
|---|---|---|
| 0. Auditoria e planejamento | **Entregue, aguardando aprovação** | `docs/reports/FASE_00.md`, `MemeFighter_Godot_Fase_00.zip` |
| 1. Fundação sobre o protótipo | Não iniciada | |
| 2 a 12 | Não iniciadas | |

## Funcionalidades implementadas (código)

Nenhuma nesta entrega: o código é o **protótipo de interface recebido, sem alterações**.
Já existe no protótipo (UI, dados temporários, validado por teste de fumaça na Fase 0): 21 rotas de interface, seletor de 5 idiomas com 991 chaves, fundos/retratos/ícones/itens/arenas.

## Telas e dados TEMPORÁRIOS do protótipo (a substituir)

| Item | Situação | Substituído em |
|---|---|---|
| Slots, ranking, perfil, inventário, progresso, opções (estado em variáveis de `main.gd`) | temporário, não persiste | Fase 3 |
| Mundo (HUD demonstrativo) | demo | Fase 8 |
| Batalha (HUD demonstrativo), pausa de batalha | demo | Fase 5 |
| Final e cutscene (prévias) | demo | Fase 9 |
| Listas fixas: `FIGHTERS`, `STAGE_NAMES`, `SAMPLE_ITEMS`, nomes em português no script | temporário | Fases 2/3/4 |

## Problemas conhecidos

Ver `PROTOTYPE_BASELINE.md` §4 (B1 a B14). Principais: script monolítico, UI reconstruída a cada clique, sem teclado/controle, sem `stretch/aspect = expand`, créditos omitidos, assets sem registro de origem.
Do original: 9 músicas possivelmente CC BY-NC-ND e sem crédito; origem desconhecida de SFX e arte do mar (`ASSETS_AUDIT.md`).

## Testes realizados

Ver `TESTING.md` §2.

## Próximas atividades (após aprovação)

1. Autor responde P-08 (e, se quiser, P-03, P-04b, P-05 a P-10).
2. **Fase 1**: fundação sobre o protótipo (ver `ROADMAP.md`).
