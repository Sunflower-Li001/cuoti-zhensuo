import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { stripTypeScriptTypes } from 'node:module';

function loadEts(relPath) {
  const source = readFileSync(new URL(relPath, import.meta.url), 'utf8');
  const js = stripTypeScriptTypes(source);
  return import(`data:text/javascript,${encodeURIComponent(js)}`);
}

const { ClinicStory } = await loadEts('../entry/src/main/ets/model/ClinicStory.ets');
const { CLINIC_CASES, getCaseById } = await loadEts('../entry/src/main/ets/model/ClinicCases.ets');

function reachReviewFrom(initial, caseAction, pathAction) {
  let state = ClinicStory.choose(initial, caseAction);
  state = ClinicStory.choose(state, 'spot_found');
  state = ClinicStory.choose(state, pathAction);
  return ClinicStory.choose(state, 'continue');
}

function reachReview(caseAction, pathAction) {
  return reachReviewFrom(ClinicStory.initial(), caseAction, pathAction);
}

test('case bank has 4 cases with varied option positions and valid steps', () => {
  assert.equal(CLINIC_CASES.length, 4);
  const correctIndices = [];
  for (const c of CLINIC_CASES) {
    assert.equal(getCaseById(c.id).id, c.id);
    assert.equal(c.steps.filter((s) => s.isErrorStep).length, 1);
    assert.equal(c.reviewOptions.length, 3);
    const idx = c.reviewOptions.findIndex((o) => o.isCorrect);
    assert.ok(idx >= 0);
    correctIndices.push(idx);
  }
  assert.ok(new Set(correctIndices).size >= 2);
});

test('all 4 cases and 2 methods produce distinct outcomes and accumulate exploration stats', () => {
  for (const id of ['lin', 'zhou', 'chen', 'an']) {
    let state = ClinicStory.choose(reachReview(`start_${id}`, 'verify'), 'correct');
    assert.equal(state.outcome, 'checked');
    assert.equal(ClinicStory.isCaseMastered(state, id), true);
    assert.equal(ClinicStory.isCaseFullyExplored(state, id), false);

    state = ClinicStory.choose(state, 'restart');
    assert.equal(state.step, 'choose');
    state = ClinicStory.choose(state, 'visual');
    state = ClinicStory.choose(state, 'continue');
    state = ClinicStory.choose(state, 'correct');

    assert.equal(state.outcome, 'understood');
    assert.equal(ClinicStory.isCaseFullyExplored(state, id), true);
    assert.equal(ClinicStory.getStats(state, id).attempts, 2);
  }
});

test('wrong review answer enters retry without marking method done', () => {
  const retry = ClinicStory.choose(reachReview('start_chen', 'visual'), 'incorrect');
  assert.equal(retry.outcome, 'retry');
  assert.equal(retry.chen.visualDone, false);
  assert.equal(retry.chen.attempts, 1);

  const restarted = ClinicStory.choose(retry, 'restart');
  assert.deepEqual([restarted.caseId, restarted.step, restarted.path, restarted.outcome],
    ['chen', 'choose', '', '']);
  assert.equal(restarted.chen.attempts, 1);
});

test('multi-case progress survives returning home and reset_all clears only on home', () => {
  let state = ClinicStory.choose(reachReview('start_lin', 'visual'), 'correct');
  state = ClinicStory.choose(state, 'home');
  state = ClinicStory.choose(reachReviewFrom(state, 'start_an', 'verify'), 'correct');
  assert.equal(ClinicStory.masteredCount(state), 2);
  assert.equal(ClinicStory.exploredMethodCount(state), 2);
  assert.equal(ClinicStory.totalAttempts(state), 2);

  // reset_all must be ignored outside home
  assert.equal(ClinicStory.choose(state, 'reset_all'), state);

  state = ClinicStory.choose(state, 'home');
  const cleared = ClinicStory.choose(state, 'reset_all');
  assert.deepEqual(cleared, ClinicStory.initial());
});

test('illegal and premature actions cannot skip steps', () => {
  const spotPage = ClinicStory.choose(ClinicStory.initial(), 'start_lin');
  assert.equal(ClinicStory.choose(spotPage, 'verify'), spotPage);
  assert.equal(ClinicStory.choose(spotPage, 'correct'), spotPage);
  assert.equal(ClinicStory.choose(spotPage, 'unknown'), spotPage);
  assert.deepEqual(ClinicStory.choose(ClinicStory.initial(), 'restart'), ClinicStory.initial());

  const broken = { ...ClinicStory.initial(), step: 'hacked' };
  assert.deepEqual(ClinicStory.choose(broken, 'home'), ClinicStory.initial());
});

test('restore handles normal, boundary, and malformed payloads safely', () => {
  const review = reachReview('start_zhou', 'visual');
  assert.deepEqual(ClinicStory.restore(JSON.stringify(review)), review);

  const initial = ClinicStory.initial();
  assert.deepEqual(ClinicStory.restore(''), initial);
  assert.deepEqual(ClinicStory.restore('{broken'), initial);
  assert.deepEqual(ClinicStory.restore('x'.repeat(4097)), initial);
  assert.deepEqual(ClinicStory.restore(JSON.stringify({ ...initial, version: 2 })), initial);
  assert.deepEqual(ClinicStory.restore(JSON.stringify({ ...initial, step: 'review' })), initial);
  assert.deepEqual(ClinicStory.restore(JSON.stringify({ ...initial, caseId: 'lin' })), initial);
  assert.deepEqual(ClinicStory.restore(JSON.stringify({
    ...initial,
    lin: { verifyDone: true, visualDone: false, attempts: -1 }
  })), initial);
  assert.deepEqual(ClinicStory.restore(JSON.stringify({
    ...initial,
    an: { verifyDone: 'yes', visualDone: false, attempts: 1 }
  })), initial);
  assert.deepEqual(ClinicStory.restore('null'), initial);
  assert.deepEqual(ClinicStory.restore('[]'), initial);
  assert.deepEqual(ClinicStory.restore(JSON.stringify({
    ...initial,
    lin: { verifyDone: true, visualDone: false, attempts: 1.5 }
  })), initial);
});

test('attempts cap saturates at 9999 and unknown caseId returns empty stats', () => {
  const reviewAtCap = {
    ...reachReview('start_lin', 'verify'),
    lin: { verifyDone: false, visualDone: false, attempts: 9999 }
  };
  assert.equal(ClinicStory.isValid(reviewAtCap), true);
  const next = ClinicStory.choose(reviewAtCap, 'correct');
  assert.equal(next.lin.attempts, 9999);
  assert.equal(next.lin.verifyDone, true);

  assert.deepEqual(ClinicStory.getStats(next, 'nonexistent'), {
    verifyDone: false,
    visualDone: false,
    attempts: 0
  });
});
