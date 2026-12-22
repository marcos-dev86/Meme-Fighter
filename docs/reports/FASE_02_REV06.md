# Fase 2 — Revisão 06

## Alterações

- Adicionada uma seção de conquistas em destaque na visão geral do perfil. Ela exibe até quatro conquistas já desbloqueadas, priorizando raridades mais altas, usa os ícones PNG originais e leva à coleção completa ao ser selecionada.
- A tela de opções agora tem categoria de vídeo própria com tela cheia, V-Sync e indicador de FPS. Tela cheia e V-Sync são aplicados imediatamente; FPS permanece persistido.
- O áudio agora permite ajustar também o volume Master, além de música, ambiente e SFX. A alteração é aplicada pelo AudioBus via sinal de Settings.
- `level` e `level_max` passam a compartilhar o mesmo valor canônico, e saves antigos que só tinham `level` são migrados sem perder progresso. Isso conecta corretamente os marcos `lvl_10`, `lvl_25` e `lvl_50` quando sistemas de progressão atualizarem o nível.
- Incluídos testes GDScript para os destaques do perfil, opções PC e alias de nível.
- Atualizadas as traduções das novas opções e rótulos em PT, EN, ES, FR e JA.

## Preservação

- Os assets visuais e sonoros não foram modificados nesta revisão.
- A biblioteca original permanece preservada; nenhum arquivo de áudio foi removido.
- A interface de batalha continua sem botões virtuais de combate, mantendo apenas a pausa no PC.

## Validação

- JSON de traduções parseado localmente e novas chaves presentes nos cinco idiomas.
- O catálogo continua com 136 conquistas e os ícones correspondentes.
- Comparação SHA-256 com a base Rev02: 1.348 arquivos anteriores e 1.348 atuais; 0 adicionados, 0 removidos e 0 alterados. Os 74 arquivos de áudio também foram preservados.
- Validação estática: 23 arquivos JSON válidos; 1.012 chaves em cada um dos cinco idiomas; 136 conquistas únicas com condições e 136 ícones, sendo 11 conquistas secretas; 58 avatares com 58 preços; 136 poses-base verificadas para os 17 lutadores; 24 scripts cobertos pela regra de tamanho sem violações (o agregado `autoload/profile_data.gd` mantém exceção documentada de 540 linhas; atualmente tem 496); delimitadores equilibrados nos arquivos GDScript alterados.
- A engine Godot 4.8.x não está instalada neste ambiente; importação, parser GDScript, runner de testes e validação visual/runtime não foram executados.

## Commit recomendado

`feat: expandir opções PC e destacar conquistas no perfil`
