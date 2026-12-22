# Fase 2 — revisão 03: economia e persistência da personalização do perfil

## Escopo desta revisão

A continuidade desta revisão concentra-se no fluxo de aparência da tela de perfil, preservando a arquitetura e os assets recebidos. Não foram removidos sprites, ícones, cenários, personagens, diálogos ou áudios.

## Alterações

- Substituído o equipamento imediato de qualquer avatar por um fluxo de seleção, pré-visualização, compra e equipamento.
- Restaurados os preços do catálogo de avatares do protótipo React Native: Dogge/Gadigago gratuitos; lutadores compráveis somente depois de desbloqueados; NPCs e memes com compra direta.
- Adicionados 17 fundos de perfil: 10 cores gratuitas e 7 fundos com preço de 20, 35, 60 ou 100 Diamond Meme.
- Adicionadas 8 molduras: padrão gratuita e variantes pagas de 10, 20, 35, 60 e 100 Diamond Meme.
- Criada validação central no autoload `ProfileData`: coleção de itens, bloqueio de lutador, saldo, débito, equipamento somente de itens adquiridos e persistência.
- As compras atualizam os contadores e liberam `buy_avatar`, `buy_bg` ou `buy_frame`. A recompensa da conquista é creditada uma única vez conforme a raridade do catálogo.
- Ao salvar um apelido, a conquista `welcome` é liberada; ao criar um mundo, a conquista `first_world` é liberada. Nenhuma vitória ou resultado de luta é simulado.
- Adicionada migração dos valores hexadecimais antigos de fundo/moldura para os IDs do novo catálogo, preservando perfis existentes.
- Adicionados testes GDScript para compra válida, lutador bloqueado/liberado, saldo insuficiente, recompensas, migração e ausência de equipamento direto sem validação.

## Assets e conteúdo preservados

Os assets visuais permanecem inalterados. Os 136 ícones de conquistas, os retratos dos 17 lutadores, os avatares, cenários, itens e ícones continuam no projeto. Os 74 arquivos de áudio também permanecem intactos, pois a procedência/licença ainda requer revisão individual.

## Validação

Verificações estáticas realizadas nesta revisão:

- Catálogo `data/achievements.json` parseável e com 136 IDs únicos.
- 136 ícones de conquistas correspondentes aos IDs do catálogo.
- 17 lutadores presentes no registro e com as poses-base esperadas.
- 58 arquivos de avatar mantidos e disponíveis.
- Todos os IDs de fundos e molduras usados no código estão nos catálogos declarados.
- Nenhum caminho de compra da tela do perfil usa `set_value` direto para avatar/fundo/moldura.

**Pendente:** a Godot 4.8.x não está disponível no ambiente desta revisão. Não foi possível executar a importação, o runner de testes GDScript nem a validação visual/runtime. O projeto não deve ser considerado homologado até executar os comandos descritos em `docs/TESTING.md` e conferir a interface no PC.

## Commit recomendado

`feat: implementar loja e persistência de personalização do perfil`
