# Auditoria de assets — estado atualizado

## Declaração de autoria

O desenvolvedor confirmou que os elementos do jogo — identidade visual, logo, nomes, personagens, sprites, animações, cenários, itens, ícones, memes, diálogos e demais conteúdos visuais/textuais — foram criados por ele manualmente ou por scripts próprios. Esses recursos foram restaurados a partir de `assets.zip` e devem ser preservados.

As conclusões da auditoria inicial que classificavam sprites, personagens, memes, avatares e cenários como recursos de terceiros estão **revogadas**. Não utilizar a blacklist de nomes/memes nem a antiga política automática de substituição por placeholders.

## Áudios e músicas

O pacote possui 74 arquivos de áudio, divididos entre música, SFX e ambientes. O desenvolvedor informou que esta é a única categoria que não foi criada por ele. A licença/origem precisa ser avaliada individualmente, arquivo por arquivo. Até a conclusão dessa revisão:

- Não remover em lote os arquivos de áudio.
- Não presumir que todos são permitidos nem que todos são proibidos.
- Não distribuir faixas com licença incompatível ou não confirmada.
- Registrar a fonte, licença, atribuição necessária e decisão de manter/remover em `ASSETS_LEDGER.md`.

## Biblioteca atual

A biblioteca atual possui 1.348 arquivos em 22 pastas, incluindo 385 sprites de lutadores, 136 ícones de conquistas, 58 avatares, 199 ícones, 28 itens, 20 cenas e 74 arquivos de áudio. O inventário por pasta e sua contagem estão em `ASSETS_LEDGER.md`.

## Regra operacional

Ao receber ZIPs parciais, considerar a ausência de um asset no ZIP como ausência de atualização, nunca como autorização para excluir o arquivo do projeto. A restauração deve vir do pacote original ou do histórico do Git. Se a origem de algum asset estiver incerta, preservar e pedir confirmação em vez de substituir.
