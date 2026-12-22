> **Aviso de atualização:** este relatório é um registro histórico. As conclusões iniciais sobre direitos/remoção de assets foram substituídas pela ADR-0015 revisada. Todos os assets visuais e textos enviados pelo desenvolvedor são autorais e devem ser preservados. A versão atual da engine está declarada em `project.godot` (4.8); as referências históricas a Godot 4.7 não validam a revisão atual.

# Relatório da Fase 0: Auditoria e planejamento

Projeto: porte e melhoria do Meme Fighter RPG (React Native/Expo) para a Godot Engine 4.7.x.

## 1. Objetivo
Analisar o jogo original e o protótipo de interface recebido; definir arquitetura, estrutura, roadmap, riscos e critérios; atualizar a documentação. **Sem implementar jogo.**

## 2. Arquivos criados
`README.md` (novo, substitui o do protótipo), `.gitignore`, `docs/ORIGINAL_SYSTEMS.md`, `docs/PROTOTYPE_BASELINE.md`, `docs/ARCHITECTURE.md`, `docs/ROADMAP.md`, `docs/DECISIONS.md`, `docs/ASSETS_AUDIT.md`, `docs/TESTING.md`, `docs/PROGRESS.md`, `docs/reports/FASE_00.md`, `docs/reference/README_prototipo_recebido.md` (cópia do README original do protótipo), `tools/README.md`, `tools/audit/` (3 scripts), `tools/smoke/smoke_prototipo.gd`.

## 3. Arquivos modificados
Nenhum arquivo do protótipo. Único substituído: `README.md` (o original foi preservado em `docs/reference/`).

## 4. Arquivos removidos
Somente a pasta `.godot/` (cache regenerável; não entra no ZIP). Nenhum arquivo do projeto foi apagado.

## 5. Funcionalidades implementadas
Nenhuma (fase de documentação). Documentos entregues: sistemas existentes, arquitetura, estrutura atual/alvo/migração, plano detalhado, riscos, decisões, auditoria de assets e diagnóstico do protótipo.

## 6. Decisões arquiteturais
ADR-0001 a ADR-0014 em `DECISIONS.md`. Destaques: Godot 4.7.x; projeto independente do original (nada é alterado lá); protótipo como base com migração tela a tela; pastas na raiz; luta em passo fixo de 60 Hz; dados em Resources/JSON; ZIP completo por fase.

## 7. Testes executados e 8. Resultado
Ver `TESTING.md` §2. Resumo: Godot 4.7.2 oficial (headless) importou o protótipo (335 imagens), executou `Main.tscn` e abriu todas as telas e subtelas sem erros nem avisos; auditoria do original por scripts; integridade do protótipo por hash.

## 9. Problemas encontrados
Protótipo: 14 pontos (B1 a B14). Original: licenças de áudio (Tabletop Audio provavelmente não comercial e sem crédito), origem desconhecida de SFX e arte do mar, 64 assets referenciados ausentes, documentação parcialmente desatualizada, ausência de combos no motor de luta apesar de o prompt os pedir.

## 10. Problemas corrigidos
Correções **de documentação**: versão mínima da Godot (4.3+ -> 4.7.x), contagem de lutadores (16 -> 17), origem do mapa (`mapa.webp` inexistente). **Nenhum problema de código foi corrigido**, por escopo (cabe às Fases 1 e 2).

## 11. Pendências
- Respostas: P-03, P-04b, P-05 a P-10 (nenhuma bloqueia a Fase 1; P-08 influencia).
- Validação visual do protótipo pelo autor (o ambiente do assistente é headless).
- Leitura aprofundada do original ainda parcial (`ORIGINAL_SYSTEMS.md` §0); cada fase relê o que reconstrói.

## 12. Critérios de aceitação da Fase 0 e próxima fase
- [x] Original analisado com base no código real
- [x] Sistemas existentes documentados
- [x] Arquitetura Godot definida (versão, resolução, estrutura, convenções, autoloads, input)
- [x] Estrutura de pastas atual e alvo + mapa de migração
- [x] Roadmap detalhado com critérios por fase e riscos
- [x] Recursos reutilizáveis e direitos avaliados
- [x] Documentação declara o projeto como porte e melhoria
- [x] Original não modificado; nenhum código do protótipo alterado
- [ ] **Aprovação do autor**

Próxima fase sugerida: **Fase 1 (Fundação sobre o protótipo)**, somente após aprovação.
