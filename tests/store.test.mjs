import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { stripTypeScriptTypes } from 'node:module';

const memorySource = readFileSync(
  new URL('../entry/src/main/ets/model/MemoryModel.ets', import.meta.url),
  'utf8'
).replace(/import\s+\{[^}]*\}\s+from\s+'\.\/ClinicCases';\r?\n/g, '');
const storySource = readFileSync(
  new URL('../entry/src/main/ets/model/ClinicStory.ets', import.meta.url),
  'utf8'
).replace(/import\s+\{[^}]*\}\s+from\s+'\.\/MemoryModel';\r?\n/g, '');
const storeSource = readFileSync(
  new URL('../entry/src/main/ets/storage/ClinicStore.ets', import.meta.url),
  'utf8'
);

const cleanStoreSource = storeSource
  .replace(/import\s+\{[^}]*\}\s+from\s+'@kit\.ArkData';\r?\n/g, '')
  .replace(/import\s+\{[^}]*\}\s+from\s+'@kit\.AbilityKit';\r?\n/g, '')
  .replace(/import\s+\{[^}]*\}\s+from\s+'\.\.\/model\/ClinicStory';\r?\n/g, '');

const combinedJs = stripTypeScriptTypes(`${memorySource}\n${storySource}\n${cleanStoreSource}`);
const { ClinicStory, ClinicStore } = await import(
  `data:text/javascript,${encodeURIComponent(combinedJs)}`
);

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
  state = ClinicStory.choose(state, 'correct');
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
