# tools/

Scripts **offline** (não fazem parte do jogo nem do export).

| Pasta | Uso |
|---|---|
| `audit/` | Auditoria do projeto **original** (React Native): contagem de sistemas, assets ausentes, tags das músicas. Ver cabeçalho de cada script |
| `smoke/smoke_prototipo.gd` | Teste de fumaça do protótipo Godot: `godot --headless --path . --script res://tools/smoke/smoke_prototipo.gd` (deve terminar com `SMOKE_DONE` e sem erros) |
