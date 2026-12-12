import { readFileSync } from 'node:fs';
import { stripTypeScriptTypes } from 'node:module';

const source = ['ClinicCases', 'MemoryModel', 'ClinicStory'].map(name =>
  readFileSync(new URL('../entry/src/main/ets/model/' + name + '.ets', import.meta.url), 'utf8')
    .replace(/^import .* from '\.\/(?:ClinicCases|MemoryModel)';\r?\n/gm, '')
).join('\n');

export async function loadModels(extra = '') {
  const js = stripTypeScriptTypes(source + '\n' + extra);
  return import('data:text/javascript,' + encodeURIComponent(js));
}
