# Fase 2 — restauração de assets e ajustes de interface

## Alterações realizadas

- Restaurada a pasta `assets/` integralmente a partir do pacote original fornecido pelo desenvolvedor (`assets.zip`).
- Reintegrados os 385 sprites em `assets/sprites-v2/`, além de avatares, skins, NPCs, inimigos, cenários, arenas, itens, ícones, conquistas, efeitos, barcos, construções, móveis, texturas e recursos do mar.
- A tela de perfil passou a apresentar os ícones originais de estatísticas e a galeria com os 136 ícones de conquistas disponíveis.
- A seleção de lutadores passou a mostrar os dois jogadores em painéis separados, com retrato, nome e grade selecionável com rolagem.
- A tela de configurações passou a usar navegação lateral por categoria e painel de conteúdo em largura ampliada.
- Removidos os botões virtuais de combate do HUD da batalha. O botão de pausa foi mantido; controles de combate por teclado ainda dependem da implementação do sistema de combate.

## Limitações conhecidas

- A tela de conquistas exibe os ícones e nomes dos recursos disponíveis. O estado desbloqueado/bloqueado ainda não está conectado a um sistema de progresso persistente.
- As estatísticas do perfil continuam com valores demonstrativos até a integração com os dados de save.
- A correspondência visual exata com o protótipo React Native não pode ser garantida sem o código ou capturas de referência dessas telas. Os ajustes atuais seguem a identidade visual e os recursos já presentes no projeto Godot.
- Os arquivos de áudio foram preservados. A procedência/licença de cada faixa não pode ser determinada apenas pelo nome do arquivo; nenhuma faixa foi removida sem identificação confirmada.
- O projeto ainda precisa ser aberto no Godot para reimportação dos recursos e validação visual/runtime.
