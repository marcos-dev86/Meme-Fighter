# Fase 2 — revisão 05: navegação PC, segurança do perfil e eventos de conquistas

## Escopo

Continuação incremental da interface PC e do perfil, mantendo o React Native como referência de comportamento e o projeto Godot como implementação independente. Nenhum asset foi removido, substituído ou modificado.

## Alterações

- Todas as telas passam a entregar foco inicial ao primeiro controle interativo; botões comuns, botão voltar, tiles do perfil e seleção de lutadores apresentam um contorno de foco visível para teclado/controle.
- A seleção do VERSUS mantém o foco alinhado ao lutador que o cursor selecionou. Ao trocar para P2, o cursor é movido para um lutador válido caso o anterior esteja bloqueado.
- Regras de elenco alinhadas ao protótipo: P1 e modo 2 jogadores só escolhem lutadores desbloqueados; o lado CPU pode escolher o elenco completo.
- Migração do perfil agora normaliza cores antigas não apenas nos campos equipados, mas também nas coleções adquiridas e no índice de coleções. A migração é persistida no mesmo `profile.cfg` após o carregamento.
- Favorito inválido é reconciliado para Dogge; seleção de favorito só aceita lutador liberado. Apelidos passam a respeitar o limite original de 14 caracteres, inclusive na camada de persistência.
- Molduras neon/fogo têm brilho pulsante e moldura arco-íris percorre a paleta original. Molduras double/pixel mantêm a linha interna.
- Eventos reais conectados ao sistema de conquistas: abrir a pausa durante uma luta incrementa `pauses` uma única vez por entrada no estado pausado; mudar para outro idioma incrementa `lang_changes`. Retomar a luta e selecionar novamente o idioma atual não contam.
- Testes adicionados para migração de coleções antigas, persistência da migração, apelido/favorito, efeitos das molduras, foco PC, regras do VERSUS e eventos de pausa/idioma.

## Preservação de assets

Auditoria por SHA-256 contra `MemeFighter_Godot_PC_Fase_02_Rev02`: 1.348 arquivos na pasta `assets/`; nenhum arquivo novo, removido ou alterado. Os 74 arquivos de áudio permanecem intactos e aguardam revisão individual de procedência/licença. Não foi gerado BUNDLE.

## Verificações estáticas

- 136 conquistas, 136 IDs únicos, 136 condições declarativas, 11 secretas e 136 ícones.
- 58 retratos de avatar e 58 entradas na tabela de preços.
- 17 lutadores com as oito poses-base necessárias (136 arquivos de pose).
- Cinco idiomas com 1.004 chaves cada.
- Nenhum botão virtual de combate introduzido.

## Validação pendente

A Godot 4.8.x não está instalada no ambiente de edição; por isso o import, o parser GDScript, o runner de testes e a validação visual/runtime ainda não foram executados. Esta revisão não é declarada validada na engine. Testar na Godot 4.8.x usando os comandos em `docs/TESTING.md` antes de aceitar a etapa.

## Commit recomendado

`feat: aprimorar navegação PC e validação do perfil`
