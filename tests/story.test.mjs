import test from 'node:test';
import assert from 'node:assert/strict';
import { loadModels } from './load-models.mjs';

const { ClinicStory, CLINIC_CASES, getCaseById } = await loadModels();

function finish(review, correct = true) {
  const idx = getCaseById(review.caseId).reviewOptions.findIndex(o => o.isCorrect === correct);
  return ClinicStory.choose(ClinicStory.choose(review, 'select_' + idx), 'summary');
}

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
    let state = finish(reachReview(`start_${id}`, 'verify'));
    assert.equal(state.outcome, 'checked');
    assert.equal(ClinicStory.isCaseMastered(state, id), true);
    assert.equal(ClinicStory.isCaseFullyExplored(state, id), false);

    state = ClinicStory.choose(state, 'restart');
    assert.equal(state.step, 'choose');
    state = ClinicStory.choose(state, 'visual');
    state = ClinicStory.choose(state, 'continue');
    state = finish(state);

    assert.equal(state.outcome, 'understood');
    assert.equal(ClinicStory.isCaseFullyExplored(state, id), true);
    assert.equal(ClinicStory.getStats(state, id).attempts, 2);
  }
});

test('wrong review answer enters retry without marking method done', () => {
  const retry = finish(reachReview('start_chen', 'visual'), false);
  assert.equal(retry.outcome, 'retry');
  assert.equal(retry.chen.visualDone, false);
  assert.equal(retry.chen.attempts, 1);

  const restarted = ClinicStory.choose(retry, 'restart');
  assert.deepEqual([restarted.caseId, restarted.step, restarted.path, restarted.outcome],
    ['chen', 'choose', '', '']);
  assert.equal(restarted.chen.attempts, 1);
});

test('multi-case progress survives returning home and reset_all clears only on home', () => {
  let state = finish(reachReview('start_lin', 'visual'));
  state = ClinicStory.choose(state, 'home');
  state = finish(reachReviewFrom(state, 'start_an', 'verify'));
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
  const next = finish(reviewAtCap);
  assert.equal(next.lin.attempts, 9999);
  assert.equal(next.lin.verifyDone, true);

  assert.deepEqual(ClinicStory.getStats(next, 'nonexistent'), {
    verifyDone: false,
    visualDone: false,
    attempts: 0
  });
});

test('review selection locks in state machine and mastered case stays mastered on retry', () => {
  const onReview = reachReview('start_lin', 'verify');
  assert.equal(onReview.selectedOption, -1);

  const locked = ClinicStory.choose(onReview, 'select_0');
  assert.equal(locked.step, 'review');
  assert.equal(locked.selectedOption, 0);
  // Once locked, choosing another option must be ignored
  assert.equal(ClinicStory.choose(locked, 'select_1'), locked);
  assert.deepEqual(ClinicStory.restore(JSON.stringify(locked)), locked);

  // Invalid selectedOption values are rejected by restore/isValid
  const initial = ClinicStory.initial();
  assert.deepEqual(ClinicStory.restore(JSON.stringify({ ...initial, selectedOption: 0 })), initial);
  assert.deepEqual(ClinicStory.restore(JSON.stringify({ ...onReview, selectedOption: 3 })), initial);

  // Master lin via verify, then retry on visual: lin must remain mastered
  let mastered = finish(reachReview('start_lin', 'verify'));
  assert.equal(ClinicStory.isCaseMastered(mastered, 'lin'), true);
  mastered = ClinicStory.choose(mastered, 'restart');
  mastered = ClinicStory.choose(mastered, 'visual');
  mastered = ClinicStory.choose(mastered, 'continue');
  const lockedWrong = ClinicStory.choose(mastered, 'select_0');
  const retryAfterMastered = ClinicStory.choose(lockedWrong, 'summary');
  assert.equal(retryAfterMastered.outcome, 'retry');
  assert.equal(retryAfterMastered.selectedOption, -1);
  assert.equal(ClinicStory.isCaseMastered(retryAfterMastered, 'lin'), true);
  assert.equal(retryAfterMastered.lin.verifyDone, true);
  assert.equal(retryAfterMastered.lin.visualDone, false);
});

test('back action navigates step-by-step while respecting locked review state', () => {
  const onReview = reachReview('start_chen', 'verify');
  const backToGuide = ClinicStory.choose(onReview, 'back');
  assert.equal(backToGuide.step, 'guide');
  assert.equal(backToGuide.path, 'verify');

  const backToChoose = ClinicStory.choose(backToGuide, 'back');
  assert.equal(backToChoose.step, 'choose');
  assert.equal(backToChoose.path, '');

  const backToSpot = ClinicStory.choose(backToChoose, 'back');
  assert.equal(backToSpot.step, 'spot');
  assert.equal(backToSpot.caseId, 'chen');

  const backToHome = ClinicStory.choose(backToSpot, 'back');
  assert.equal(backToHome.step, 'home');
  assert.equal(backToHome.caseId, '');
  assert.equal(ClinicStory.choose(backToHome, 'back'), backToHome);

  // Locked review must NOT allow back to bypass answer lock
  const locked = ClinicStory.choose(onReview, 'select_0');
  assert.equal(ClinicStory.choose(locked, 'back'), locked);

  // Result page back returns to choose for the same case
  const res = ClinicStory.choose(locked, 'summary');
  const backFromResult = ClinicStory.choose(res, 'back');
  assert.equal(backFromResult.step, 'choose');
  assert.equal(backFromResult.caseId, 'chen');
});

test('answering then going home records one attempt and the real outcome for every option', () => {
  for (const item of CLINIC_CASES) {
    for (const [i, option] of item.reviewOptions.entries()) {
      const review = reachReview('start_' + item.id, 'visual');
      const locked = ClinicStory.choose(review, 'select_' + i, 1700000000000);
      const home = ClinicStory.choose(locked, 'home');
      assert.equal(home.step, 'home');
      assert.equal(home[item.id].attempts, 1);
      assert.equal(home[item.id].visualDone, option.isCorrect);
      assert.equal(home.memory[item.id].wrongCount, Number(!option.isCorrect));
      assert.equal(home.memory[item.id].correctCount, Number(option.isCorrect));
      assert.deepEqual(ClinicStory.restore(JSON.stringify(home)), home);
    }
  }
});

test('summary cannot supply a grade, skip selection or count a locked answer twice', () => {
  const review = reachReview('start_lin', 'visual');
  for (const action of ['correct', 'incorrect', 'summary', 'select_3']) {
    assert.equal(ClinicStory.choose(review, action), review);
  }
  const locked = ClinicStory.choose(review, 'select_0', 1700000000000);
  assert.equal(ClinicStory.choose(locked, 'correct'), locked);
  assert.equal(ClinicStory.choose(locked, 'select_1'), locked);
  const result = ClinicStory.choose(ClinicStory.restore(JSON.stringify(locked)), 'summary');
  assert.equal(result.outcome, 'retry');
  assert.equal(result.lin.attempts, 1);
  assert.deepEqual(result.memory, locked.memory);
  assert.equal(ClinicStory.choose(result, 'summary'), result);
});
