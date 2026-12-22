# Fase 2 — continuidade da interface PC e integração dos assets

## Alterações desta revisão

- Comparação visual orientada pelo protótipo React Native `marcos-dev86/Meme-Fighter-Game`.
- Configurações reestruturadas em um hub de categorias (som, jogo, controles, idioma e cutscenes), com valores salvos no autoload `Settings`.
- Seleção de lutadores refeita para fluxo P1 → P2/CPU, prévia com `portrait.png` original, grade com avatares, confirmação em duas etapas e navegação WASD/setas/Enter/Backspace.
- Perfil refeito com coluna de identidade, apelido editável e persistente, avatar com fundo e moldura, abas Info/Conquistas/Visual, seleção de favorito, estatísticas, filtro e cartões de conquistas com título, descrição, raridade, recompensa e ícone original.
- Adicionado `ProfileData` para persistir apelido, avatar, favorito, cores, diamantes, estatísticas iniciais e desbloqueios em `user://profile.cfg`.
- Ajustado o caminho das imagens de arena para `assets/legacy-art/stages/`.
- Removidos os controles virtuais de mundo/combate e o editor visual de D-pad da versão PC; o pause continua disponível. A tela de batalha agora usa os sprites `idle.png` reais em vez dos avatares.
- Corrigida a lista de nomes de lutadores para corresponder ao protótipo React Native.
- Revogada a antiga política que bloqueava nomes/memes e tratava os recursos visuais do autor como conteúdo de terceiros. `ASSETS_LEDGER.md` e testes foram atualizados.

## Situação dos recursos

- Biblioteca integrada: 1.348 arquivos em 22 pastas, incluindo 385 arquivos de sprites de personagens, 136 ícones de conquistas, 58 avatares, 199 ícones, 28 itens e 20 cenas. Todos os 17 lutadores jogáveis possuem as oito poses-base verificadas: `idle`, `portrait`, `walk1`, `walk2`, `flash`, `strong`, `hurt` e `ult`.
- Nenhum asset visual/textual foi removido nesta revisão.
- Os 74 arquivos de áudio continuam presentes. Como a licença precisa ser confirmada arquivo a arquivo, esta revisão não removeu nenhum deles automaticamente.

## Limitações e validação pendente

- O sistema local `ProfileData` guarda dados e fornece APIs para contadores e desbloqueios, mas os eventos de gameplay ainda não atualizam todas as estatísticas/conquistas. Os números iniciais são valores locais zerados/padrão, não resultados simulados.
- A interface foi localizada para 1.004 chaves em cada um dos cinco idiomas (991 chaves importadas do protótipo + 13 novas strings do porte).
- O catálogo `data/achievements.json` contém as 136 conquistas com títulos e descrições em português/inglês, raridade e sinalização de segredo; 42 entradas também têm traduções em espanhol, francês e japonês, e as demais seguem o fallback em inglês do protótipo. O perfil exibe a raridade, recompensa por raridade e ícone. Condições, progresso dinâmico e desbloqueio automático ainda não foram ligados aos eventos do gameplay.
- A aba de informações do perfil agora usa rolagem interna para evitar corte das estatísticas em resoluções menores.
- Foi acrescentado `tests/data/test_achievements_catalog.gd` para verificar os 136 IDs, metadados PT/EN e os ícones correspondentes; `test_pc_interface.gd` também confere oito poses de luta para cada um dos 17 lutadores.
- A engine Godot não está disponível neste ambiente. Não foi possível executar `--headless --editor`, a suíte de testes nem confirmar visualmente as telas. Os arquivos precisam ser importados e testados na Godot 4.8.x. Foi acrescentado `tests/data/test_pc_interface.gd` para validar os sprites de lutadores, os 136 ícones e a ausência de controles virtuais.
