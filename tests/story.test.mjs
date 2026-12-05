import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { stripTypeScriptTypes } from 'node:module';

const source = readFileSync(new URL('../entry/src/main/ets/model/ClinicStory.ets', import.meta.url), 'utf8');
const javascript = stripTypeScriptTypes(source);
const { ClinicStory } = await import(`data:text/javascript,${encodeURIComponent(javascript)}`);

function reachReview(caseAction, pathAction) {
  let state = ClinicStory.initial();
  state = ClinicStory.choose(state, caseAction);
  state = ClinicStory.choose(state, 'inspect');
  state = ClinicStory.choose(state, pathAction);
  return ClinicStory.choose(state, 'continue');
}

test('two cases and two methods produce separate branches', () => {
  for (const caseAction of ['start_lin', 'start_zhou']) {
    const verify = ClinicStory.choose(reachReview(caseAction, 'verify'), 'correct');
    const visual = ClinicStory.choose(reachReview(caseAction, 'visual'), 'correct');
    assert.equal(verify.outcome, 'checked');
    assert.equal(visual.outcome, 'understood');
    assert.notEqual(verify.path, visual.path);
    assert.equal(verify.caseId, caseAction === 'start_lin' ? 'lin' : 'zhou');
  }
});

test('wrong review answer gives retry without a completion badge', () => {
  const retry = ClinicStory.choose(reachReview('start_zhou', 'visual'), 'incorrect');
  assert.deepEqual([retry.outcome, retry.completedZhou], ['retry', false]);
  const restarted = ClinicStory.choose(retry, 'restart');
  assert.deepEqual([restarted.caseId, restarted.step, restarted.path, restarted.outcome],
    ['zhou', 'case', '', '']);
});

test('completion badges survive returning home and another case', () => {
  const lin = ClinicStory.choose(reachReview('start_lin', 'visual'), 'correct');
  const home = ClinicStory.choose(lin, 'home');
  assert.deepEqual([home.completedLin, home.completedZhou, home.caseId], [true, false, '']);
  const zhou = ClinicStory.choose(
    reachReviewFrom(home, 'start_zhou', 'verify'), 'correct');
  assert.deepEqual([zhou.completedLin, zhou.completedZhou], [true, true]);
});

function reachReviewFrom(initial, caseAction, pathAction) {
  const guide = ClinicStory.choose(
    ClinicStory.choose(
      ClinicStory.choose(initial, caseAction), 'inspect'), pathAction
  );
  return ClinicStory.choose(guide, 'continue');
}

test('illegal and premature actions cannot skip a page', () => {
  const casePage = ClinicStory.choose(ClinicStory.initial(), 'start_lin');
  assert.equal(ClinicStory.choose(casePage, 'correct'), casePage);
  assert.equal(ClinicStory.choose(casePage, 'unknown'), casePage);
  assert.deepEqual(ClinicStory.choose(ClinicStory.initial(), 'restart'), ClinicStory.initial());
});

test('normal saved progress restores the exact page and branch', () => {
  const review = reachReview('start_zhou', 'visual');
  assert.deepEqual(ClinicStory.restore(JSON.stringify(review)), review);
});

test('boundary and damaged mock saves reset safely', () => {
  const initial = ClinicStory.initial();
  assert.deepEqual(ClinicStory.restore('{broken'), initial);
  assert.deepEqual(ClinicStory.restore('x'.repeat(2049)), initial);
  assert.deepEqual(ClinicStory.restore(JSON.stringify({ ...initial, version: 1 })), initial);
  assert.deepEqual(ClinicStory.restore(JSON.stringify({ ...initial, step: 'review' })), initial);
  assert.deepEqual(ClinicStory.restore(JSON.stringify({ ...initial, completedLin: 'yes' })), initial);
});
