import test from 'node:test';
import assert from 'node:assert/strict';
import { loadModels } from './load-models.mjs';
import { readFileSync } from 'node:fs';

const storeSource = readFileSync(
  new URL('../entry/src/main/ets/storage/ClinicStore.ets', import.meta.url),
  'utf8'
);

const cleanStoreSource = storeSource
  .replace(/import\s+\{[^}]*\}\s+from\s+'@kit\.ArkData';\r?\n/g, '')
  .replace(/import\s+\{[^}]*\}\s+from\s+'@kit\.AbilityKit';\r?\n/g, '')
  .replace(/import\s+\{[^}]*\}\s+from\s+'\.\.\/model\/ClinicStory';\r?\n/g, '');

const { ClinicStory, ClinicStore } = await loadModels(cleanStoreSource);

function createMemoryMockPrefs(initialData = {}) {
  const map = new Map(Object.entries(initialData));
  return {
    flushCount: 0,
    putCalls: 0,
    getSync(key, defValue) {
      return map.has(key) ? map.get(key) : defValue;
    },
    putSync(key, value) {
      this.putCalls += 1;
      map.set(key, value);
    },
    async flush() {
      this.flushCount += 1;
    }
  };
}

test('ClinicStore saves valid progress and reloads exact state via mock preferences', async () => {
  const mockPrefs = createMemoryMockPrefs();
  let state = ClinicStory.choose(ClinicStory.initial(), 'start_chen');
  state = ClinicStory.choose(state, 'spot_found');
  state = ClinicStory.choose(state, 'visual');

  const ok = await ClinicStore.saveToPreferences(mockPrefs, state);
  assert.equal(ok, true);
  assert.equal(mockPrefs.putCalls, 1);
  assert.equal(mockPrefs.flushCount, 1);

  const restored = ClinicStore.loadFromPreferences(mockPrefs);
  assert.deepEqual(restored, state);
});

test('ClinicStore falls back safely on empty, non-string, or corrupted mock values', () => {
  assert.deepEqual(ClinicStore.loadFromPreferences(createMemoryMockPrefs()), ClinicStory.initial());
  assert.deepEqual(
    ClinicStore.loadFromPreferences(createMemoryMockPrefs({ current: 12345 })),
    ClinicStory.initial()
  );
  assert.deepEqual(
    ClinicStore.loadFromPreferences(createMemoryMockPrefs({ current: '{bad-json' })),
    ClinicStory.initial()
  );
});

test('ClinicStore handles storage read/write exceptions and invalid payloads gracefully', async () => {
  const throwingReader = {
    getSync() { throw new Error('disk read failure'); },
    putSync() {},
    async flush() {}
  };
  assert.deepEqual(ClinicStore.loadFromPreferences(throwingReader), ClinicStory.initial());

  const mockPrefs = createMemoryMockPrefs();
  const invalidState = { ...ClinicStory.initial(), version: 99 };
  assert.equal(await ClinicStore.saveToPreferences(mockPrefs, invalidState), false);
  assert.equal(mockPrefs.putCalls, 0);

  const throwingWriter = {
    getSync(_k, d) { return d; },
    putSync() { throw new Error('quota exceeded'); },
    async flush() {}
  };
  assert.equal(await ClinicStore.saveToPreferences(throwingWriter, ClinicStory.initial()), false);

  const failingFlush = {
    getSync(_k, d) { return d; },
    putSync() {},
    async flush() { throw new Error('flush failed'); }
  };
  assert.equal(await ClinicStore.saveToPreferences(failingFlush, ClinicStory.initial()), false);
});

test('ClinicStore rejects null/array payloads and supports overwrite + reset cycle', async () => {
  const mockPrefs = createMemoryMockPrefs();
  assert.equal(await ClinicStore.saveToPreferences(mockPrefs, null), false);
  assert.equal(await ClinicStore.saveToPreferences(mockPrefs, []), false);
  assert.equal(mockPrefs.putCalls, 0);

  let state = ClinicStory.choose(ClinicStory.initial(), 'start_an');
  state = ClinicStory.choose(state, 'spot_found');
  state = ClinicStory.choose(state, 'verify');
  state = ClinicStory.choose(state, 'continue');
  state = ClinicStory.choose(state, 'select_1');
  state = ClinicStory.choose(state, 'summary');
  assert.equal(await ClinicStore.saveToPreferences(mockPrefs, state), true);
  assert.equal(ClinicStory.masteredCount(ClinicStore.loadFromPreferences(mockPrefs)), 1);

  assert.equal(await ClinicStore.saveToPreferences(mockPrefs, ClinicStory.initial()), true);
  assert.deepEqual(ClinicStore.loadFromPreferences(mockPrefs), ClinicStory.initial());
});

test('ClinicStore preserves locked review selection across simulated force-stop restart', async () => {
  const mockPrefs = createMemoryMockPrefs();
  let state = ClinicStory.choose(ClinicStory.initial(), 'start_zhou');
  state = ClinicStory.choose(state, 'spot_found');
  state = ClinicStory.choose(state, 'verify');
  state = ClinicStory.choose(state, 'continue');
  state = ClinicStory.choose(state, 'select_0');
  assert.equal(state.selectedOption, 0);

  assert.equal(await ClinicStore.saveToPreferences(mockPrefs, state), true);

  // Simulated restart loads persisted locked selection and prevents switching
  const reloaded = ClinicStore.loadFromPreferences(mockPrefs);
  assert.equal(reloaded.step, 'review');
  assert.equal(reloaded.caseId, 'zhou');
  assert.equal(reloaded.selectedOption, 0);
  assert.equal(ClinicStory.choose(reloaded, 'select_2'), reloaded);
});

test('v5 locked answer migrates once and keeps previous records after save and reload', async () => {
  const legacy = ClinicStory.initial();
  legacy.version = 5;
  legacy.chen.attempts = 3;
  legacy.chen.visualDone = true;
  const completed = { ...legacy, step: 'result', caseId: 'chen', path: 'visual', outcome: 'understood' };
  assert.equal(ClinicStory.restore(JSON.stringify(completed)).chen.attempts, 3);
  const locked = { ...legacy, step: 'review', caseId: 'lin', path: 'verify', selectedOption: 0 };
  const prefs = createMemoryMockPrefs({ current: JSON.stringify(locked) });
  const next = ClinicStore.loadFromPreferences(prefs);
  assert.equal(next.version, 6);
  assert.deepEqual(next.chen, legacy.chen);
  assert.equal(next.lin.attempts, 1);
  assert.equal(next.memory.lin.wrongCount, 1);
  assert.equal(next.selectedOption, 0);
  assert.equal(await ClinicStore.saveToPreferences(prefs, next), true);
  const restored = ClinicStore.loadFromPreferences(prefs);
  assert.deepEqual(restored, next);
  assert.equal(ClinicStory.choose(restored, 'summary').lin.attempts, 1);
  assert.deepEqual(ClinicStory.restore(JSON.stringify({ ...locked, selectedOption: 3 })), ClinicStory.initial());
});
