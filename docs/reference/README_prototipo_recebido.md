# Meme Fighter RPG — Godot UI Port

Projeto Godot 4 com a camada de interface reconstruída a partir do projeto React Native/Expo enviado. A referência usa orientação horizontal e composição de 1280×720; o projeto usa âncoras e `canvas_items` para adaptar a interface a janelas e telas menores em paisagem.

## Abrir

1. Instale Godot 4.3 ou superior.
2. No Project Manager, importe a pasta deste projeto selecionando `project.godot`.
3. Execute `Main.tscn`.

## Rotas incluídas

Foram reconstruídas as 21 rotas do projeto de origem, exceto a tela de créditos:

- Início, Jogar e slots/criação de mundo.
- Mundo (HUD de demonstração), tutorial de 10 páginas e pausa.
- Versus, etapas de modo/dificuldade/lutadores/arena/itens e ranking.
- Batalha (HUD de demonstração), final e prévia de cutscene.
- Perfil (informações, conquistas e visual), inventário, missões e progresso.
- Status (personagem, habilidades, poder e visual), árvore de habilidades e Torre dos Desafios.
- Opções (áudio, jogo, controles, idioma e cutscenes), informações de controles e editor visual.
- Confirmação de saída.

A tela de créditos foi deliberadamente omitida.

## Idiomas

O seletor usa os cinco idiomas do projeto React Native: Português (BR), English, Español, Français e 日本語. O arquivo `data/i18n.json` contém as 991 chaves de interface para cada idioma. O idioma inicial é Português (BR). Parte do conteúdo narrativo da origem ainda não está traduzido integralmente; por isso, a presença de todos os idiomas no seletor não significa localização narrativa completa.

## Assets

Foram reutilizados os fundos originais de `assets/scenes`, os 17 retratos de lutadores e os demais avatares, o logotipo, ícones, itens e artes de arenas. As telas usam o catálogo de fundos e as cores de sombra associadas a cada cenário do projeto de origem.

## Escopo e limitações

Esta entrega porta a **camada visual e os fluxos de navegação**, não todos os sistemas do jogo. Slots, ranking, estatísticas, inventário, progresso e configurações funcionam com estado local temporário; esses dados não são compatíveis com os saves do Expo e não são persistidos. O mundo e a batalha apresentam HUDs e controles demonstrativos sobre as artes originais, sem executar a simulação de exploração, física, IA ou combate do React Native. As telas de final e cutscene são prévias visuais, não reproduções dos vídeos originais.

A validação desta entrega foi estática: conferência de referências de assets, estrutura de cenas, rotas e catálogo de traduções. O runtime do Godot não estava instalado no ambiente de geração, então o projeto ainda precisa ser aberto e executado no Godot 4.3+ para validação visual e de runtime.

A conversão completa de gameplay, salvamento, missões, física, IA, combate, economia, cutscenes e demais sistemas requer uma etapa separada de portabilidade.
