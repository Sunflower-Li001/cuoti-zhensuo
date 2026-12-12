import test from 'node:test';
import assert from 'node:assert/strict';
import { loadModels } from './load-models.mjs';

const { MemoryModel, ClinicStory } = await loadModels();

test('MemoryModel updates stability on streak and decays retention along Ebbinghaus curve', () => {
  const t0 = 1_700_000_000_000;
  let node = MemoryModel.emptyNode();
  assert.equal(MemoryModel.computeRetention(node, t0), 0);

  // First correct sets baseline stability 24h
  node = MemoryModel.recordReview(node, true, t0);
  assert.equal(node.stability, 24);
  assert.equal(node.streak, 1);
  assert.equal(MemoryModel.computeRetention(node, t0), 1);

  // After 24h elapsed, retention drops to ~e^-1 (~36.8%)
  const r24 = MemoryModel.computeRetention(node, t0 + 24 * MemoryModel.MS_PER_HOUR);
  assert.ok(r24 > 0.35 && r24 < 0.39);

  // Second consecutive correct boosts stability significantly
  const boosted = MemoryModel.recordReview(node, true, t0 + 12 * MemoryModel.MS_PER_HOUR);
  assert.ok(boosted.stability > node.stability);
  assert.equal(boosted.streak, 2);

  // Wrong answer resets streak, lowers stability, increases difficulty
  const dropped = MemoryModel.recordReview(boosted, false, t0 + 24 * MemoryModel.MS_PER_HOUR);
  assert.equal(dropped.streak, 0);
  assert.ok(dropped.stability < boosted.stability);
  assert.ok(dropped.difficulty > boosted.difficulty);
});

test('MemoryModel ranks practiced weak/decayed points ahead of strong points', () => {
  const t0 = 1_700_000_000_000;
  let progress = ClinicStory.initial();
  // Lin answered correctly twice (strong), Zhou answered wrong once (weak)
  progress = ClinicStory.recordDrill(progress, 'lin', true, t0);
  progress = ClinicStory.recordDrill(progress, 'lin', true, t0 + 1000);
  progress = ClinicStory.recordDrill(progress, 'zhou', false, t0 + 2000);

  const ranked = MemoryModel.rankWeakPoints(progress.memory, t0 + 3000);
  assert.equal(ranked[0].caseId, 'zhou');
  assert.equal(ranked[0].levelLabel, '高危易错');
  assert.equal(ranked[ranked.length - 1].caseId, 'lin');
  assert.equal(ranked[ranked.length - 1].levelLabel, '记忆稳固');

  // Simulated time offset persists and lowers lin's retention
  const aged = ClinicStory.setSimulatedOffset(progress, 72);
  assert.equal(aged.memory.simulatedOffsetHours, 72);
  const linAged = MemoryModel.evaluateNode(aged.memory, 'lin', t0 + 3000);
  assert.ok(linAged.retentionPercent < 60);
  assert.deepEqual(ClinicStory.restore(JSON.stringify(aged)), aged);
});

test('MemoryModel generates valid multi-template drill questions and varied random seeds', () => {
  for (const id of ['lin', 'zhou', 'chen', 'an']) {
    const seenPrompts = new Set();
    const seenCorrectPos = new Set();
    for (let seed = 1; seed <= 12; seed += 1) {
      const q = MemoryModel.generateDrill(id, seed);
      assert.equal(q.caseId, id);
      assert.equal(q.options.length, 3);
      const correctIdx = q.options.findIndex((o) => o.isCorrect);
      assert.ok(correctIdx >= 0);
      seenPrompts.add(q.prompt);
      seenCorrectPos.add(correctIdx);
    }
    assert.ok(seenPrompts.size >= 9);
    assert.equal(seenCorrectPos.size, 3);
  }

  let s = MemoryModel.nextRandomSeed(0);
  assert.ok(s >= 1 && s <= 999);
  for (let i = 0; i < 10; i += 1) {
    const next = MemoryModel.nextRandomSeed(s);
    assert.notEqual(next, s);
    s = next;
  }
});

test('retention matches the report for new, only-wrong and consecutive correct answers', () => {
  const now = 1_700_000_000_000;
  let node = MemoryModel.emptyNode();
  assert.equal(MemoryModel.computeRetention(node, now), 0);
  const missed = MemoryModel.recordReview(node, false, now);
  assert.equal(MemoryModel.computeRetention(missed, now, 72), 0.12);
  for (const expected of [24, 49, 114, 296]) {
    node = MemoryModel.recordReview(node, true, now);
    assert.equal(node.stability, expected);
  }
  assert.ok(Math.abs(MemoryModel.computeRetention(node, now, 72) - 0.78408077) < 1e-7);
});
