# Fase 2 — revisão 04: condições automáticas de conquistas e fundos animados do perfil

## Escopo

Esta revisão continua a interface PC e o perfil do jogador com referência direta ao protótipo React Native `Meme-Fighter-Game`. Nenhum asset autoral foi removido, substituído ou editado nesta revisão.

## Alterações

- Portadas para `data/achievements.json` as condições declarativas das 136 conquistas originais: estatística mínima, membro de coleção, quantidade de coleção e conjunto completo. Também foi preservada a informação `needs_story` para as 16 conquistas de campanha que a utilizam no protótipo.
- `ProfileData` agora reavalia o catálogo após alterações de estatísticas e coleções; a concessão é idempotente e credita a recompensa em Diamond Meme uma única vez. A avaliação repete as passagens necessárias quando uma recompensa de conquista contribui para outra condição de diamantes.
- Implementados métodos para registrar coleções, avaliar condição, consultar progresso e sincronizar os desbloqueios de lutadores com a coleção do elenco.
- A lista de personagens favoritos do perfil agora só permite escolher lutadores desbloqueados. A grade principal do VERSUS continua exibindo o elenco completo, sem ser filtrada pela personalização do perfil.
- Conectados os eventos já presentes na interface: salvar apelido atualiza `nick_set`; criar mundo atualiza `worlds_created`; compras de aparência atualizam os contadores e coleções. Não foram inventadas vitórias, chefes derrotados ou conclusões de campanha.
- Portadas as sete variantes animadas de fundo do perfil (gradiente, estrelas, chuva, aurora, pulso e arco-íris, além das cores sólidas) com desenho procedural leve em GDScript, usando as paletas do protótipo.
- A tela de conquistas exibe progresso atual/meta para condições de contador e coleção; conquistas secretas ainda não desbloqueadas continuam ocultas.
- Corrigida a seleção de personagens do VERSUS: os lutadores não são mais filtrados pelo estado da personalização do perfil.

## Conteúdo e assets

Os 1.348 arquivos da pasta `assets/` foram comparados por SHA-256 com a revisão anterior: devem permanecer byte a byte idênticos. Os 74 arquivos de áudio não foram removidos, pois sua procedência/licença ainda não foi verificada individualmente.

## Validação

- Catálogo JSON: 136 conquistas, 136 IDs únicos e 136 condições válidas.
- Cada ID do catálogo continua tendo o respectivo ícone de `assets/achievements/`.
- Catálogo de avatares: 58 IDs associados aos 58 retratos originais.
- Catálogo de fundos: 17 variantes; molduras: 8 variantes.
- Lutadores: 18 diretórios de sprites (17 lutadores do elenco + Sea Beast), com as oito poses-base esperadas.
- Assets visuais: hashes comparados com a revisão anterior.
- **Pendente:** a Godot 4.8.x não está instalada neste ambiente. O import, parser, runner GDScript e verificação visual/runtime não foram executados.

## Commit recomendado

`feat: automatizar conquistas e animar fundos do perfil`
