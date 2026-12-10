import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { stripTypeScriptTypes } from 'node:module';

const cloudSource = readFileSync(
  new URL('../entry/src/main/ets/network/CloudCaseSync.ets', import.meta.url),
  'utf8'
)
  .replace(/import\s+\{[^}]*\}\s+from\s+'@kit\.NetworkKit';\r?\n/g, '')
  .replace(/import\s+\{[^}]*\}\s+from\s+'@kit\.ArkData';\r?\n/g, '')
  .replace(/import\s+\{[^}]*\}\s+from\s+'@kit\.AbilityKit';\r?\n/g, '')
  .replace(/import\s+\{[^}]*\}\s+from\s+'\.\.\/model\/ClinicCases';\r?\n/g, '')
  .replace(/import\s+\{[^}]*\}\s+from\s+'\.\.\/storage\/ClinicStore';\r?\n/g, '');

const { CloudCaseSync } = await import(
  `data:text/javascript,${encodeURIComponent(stripTypeScriptTypes(cloudSource))}`
);

const realJson = readFileSync(
  new URL('../cloud/extra-cases.json', import.meta.url),
  'utf8'
);

function createMockPrefs() {
  const map = new Map();
  return {
    flushCount: 0,
    getSync(key, defValue) {
      return map.has(key) ? map.get(key) : defValue;
    },
    putSync(key, value) {
      map.set(key, value);
    },
    async flush() {
      this.flushCount += 1;
    }
  };
}

test('cloud/extra-cases.json passes CloudCaseSync schema validation', () => {
  const pack = CloudCaseSync.parsePack(realJson);
  assert.ok(pack !== null);
  assert.equal(pack.version, 1);
  assert.equal(pack.cases.length, 2);
  for (const c of pack.cases) {
    assert.equal(c.options.length, 3);
    assert.equal(c.options.filter((o) => o.isCorrect).length, 1);
  }
});

test('CloudCaseSync falls back to secondary endpoint and caches fetched pack', async () => {
  const prefs = createMockPrefs();
  const calledUrls = [];
  const mockFetcher = {
    async get(url) {
      calledUrls.push(url);
      if (calledUrls.length === 1) {
        return { ok: false, statusCode: 503, body: '' };
      }
      return { ok: true, statusCode: 200, body: realJson };
    }
  };

  const outcome = await CloudCaseSync.syncWith(mockFetcher, prefs, ['https://cdn.mock/a', 'https://raw.mock/b']);
  assert.equal(outcome.source, 'cloud');
  assert.equal(outcome.pack.cases.length, 2);
  assert.equal(calledUrls.length, 2);
  assert.equal(prefs.flushCount, 1);

  const cached = CloudCaseSync.loadCachedFromPreferences(prefs);
  assert.equal(cached.cases.length, 2);
});

test('CloudCaseSync handles offline/corrupted responses by falling back to cache or none', async () => {
  const prefs = createMockPrefs();
  const badFetcher = {
    async get() {
      return { ok: true, statusCode: 200, body: '{broken-json' };
    }
  };

  const emptyOutcome = await CloudCaseSync.syncWith(badFetcher, prefs, ['https://cdn.mock/a']);
  assert.equal(emptyOutcome.source, 'none');
  assert.equal(emptyOutcome.pack.cases.length, 0);

  // Seed valid cache and verify offline fallback returns cached pack
  await CloudCaseSync.saveCacheToPreferences(prefs, CloudCaseSync.parsePack(realJson));
  const offlineFetcher = {
    async get() {
      return { ok: false, statusCode: 0, body: '' };
    }
  };
  const cacheOutcome = await CloudCaseSync.syncWith(offlineFetcher, prefs, ['https://cdn.mock/a']);
  assert.equal(cacheOutcome.source, 'cache');
  assert.equal(cacheOutcome.pack.cases.length, 2);
});
