// Conta sistemas do projeto original executando seus módulos de DADOS no Node.
// Uso: ORIGINAL=/caminho/Meme-Fighter-Game node tools/audit/audit_counts.cjs
// Requer: `typescript` resolvível a partir de $ORIGINAL/node_modules (npm i typescript@5 no original).
const path = require('node:path');
const ORIG = process.env.ORIGINAL;
if (!ORIG) { console.error('Defina ORIGINAL=/caminho/do/repo/original'); process.exit(1); }
require(path.join(ORIG, 'tests/_support/ts-register.cjs'));
const load = (p) => require(path.join(ORIG, 'src/game', p));
const run = (label, fn) => { try { console.log(label + ':', fn()); } catch (e) { console.log(label + ': ERRO', String(e.message).split('\n')[0]); } };

run('Missões (total)', () => load('story/allMissions.ts').MISSIONS_ALL.length);
run('Objetivos por tipo', () => { const by = {}; for (const m of load('story/allMissions.ts').MISSIONS_ALL) { const k = m.objective?.kind || m.objective?.type || '?'; by[k] = (by[k] || 0) + 1; } return JSON.stringify(by); });
run('Missões secretas/branch/final', () => { const a = load('story/allMissions.ts').MISSIONS_ALL; return [a.filter(x => x.secret).length, a.filter(x => x.branch).length, a.filter(x => x.final).length].join(' / '); });
run('Campanhas (personagens)', () => { const c = load('story/characters.ts').STORY_CHARACTERS; return Object.entries(c).map(([k, v]) => `${k}=${v.missions?.length}`).join(' '); });
run('NPCs', () => Object.keys(load('world/npcs.ts').NPCS).length);
run('Itens', () => Object.keys(load('items/itemDefs.ts').ITEMS).length);
run('Conquistas', () => load('account/achievementDefs.ts').ACHIEVEMENTS.length);
run('Árvores de habilidade', () => Object.keys(load('items/skills.ts').SKILL_TREES).length);
run('Idiomas / chaves', () => { const t = load('i18n/translations.ts'); return Object.keys(t.LANGUAGE_NAMES).join(',') + ' | ' + Object.entries(t.STRINGS).map(([k, v]) => k + '=' + Object.keys(v).length).join(' '); });
