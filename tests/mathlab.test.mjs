import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { stripTypeScriptTypes } from 'node:module';

const source = readFileSync(
  new URL('../entry/src/main/ets/model/MathLabEngine.ets', import.meta.url),
  'utf8'
);
const { MathLabEngine } = await import(
  `data:text/javascript,${encodeURIComponent(stripTypeScriptTypes(source))}`
);

test('MathLabEngine computes constant area/numberline error gaps for lin and zhou', () => {
  for (let x = 1; x <= 6; x += 1) {
    const lin = MathLabEngine.evaluate('lin', x);
    assert.equal(lin.visualType, 'area');
    assert.equal(lin.correctValue, 2 * (x + 3));
    assert.equal(lin.wrongValue, 2 * x + 3);
    assert.equal(lin.diffValue, 3);
  }

  for (let x = -2; x <= 6; x += 1) {
    const zhou = MathLabEngine.evaluate('zhou', x);
    assert.equal(zhou.visualType, 'numberline');
    assert.equal(zhou.correctValue, 10 - x);
    assert.equal(zhou.wrongValue, 6 - x);
    assert.equal(zhou.diffValue, 4);
  }
});

test('MathLabEngine tilts balance scale on wrong transform and balances on fixed true root', () => {
  const chenWrong = MathLabEngine.evaluate('chen', 6, false);
  assert.equal(chenWrong.visualType, 'balance');
  assert.equal(chenWrong.leftBalance, 24);
  assert.equal(chenWrong.rightBalance, 2);
  assert.equal(chenWrong.isBalanced, false);

  const chenFixed = MathLabEngine.evaluate('chen', 6, true);
  assert.equal(chenFixed.leftBalance, 12);
  assert.equal(chenFixed.rightBalance, 12);
  assert.equal(chenFixed.isBalanced, true);

  const anWrong = MathLabEngine.evaluate('an', 3, false);
  assert.equal(anWrong.leftBalance, 5);
  assert.equal(anWrong.rightBalance, 6);
  assert.equal(anWrong.isBalanced, false);

  const anFixed = MathLabEngine.evaluate('an', 3, true);
  assert.equal(anFixed.leftBalance, 6);
  assert.equal(anFixed.rightBalance, 6);
  assert.equal(anFixed.isBalanced, true);
});

test('MathLabEngine clamps out-of-range and fractional slider values safely', () => {
  assert.equal(MathLabEngine.clampX('lin', -10), 1);
  assert.equal(MathLabEngine.clampX('lin', 99), 6);
  assert.equal(MathLabEngine.clampX('zhou', -5), -2);
  assert.equal(MathLabEngine.clampX('chen', 5.6), 6);
  assert.equal(MathLabEngine.evaluate('an', 100, true).xValue, 6);
});

test('An: balancing the wrong equation at x=4 is not a solution of the original', () => {
  const trap = MathLabEngine.evaluate('an', 4, false);
  assert.equal(trap.isBalanced, true);
  assert.match(trap.insight, /错式.*3\.5 ≠ 3/);
  assert.equal(MathLabEngine.evaluate('an', 4, true).isBalanced, false);
  assert.match(MathLabEngine.evaluate('an', 3, true).insight, /验算通过/);
});

test('An: the comparison follows both pans throughout the wrong-equation slider', () => {
  for (const x of [1, 2, 3, 5, 6]) {
    const snap = MathLabEngine.evaluate('an', x, false);
    assert.equal(snap.leftBalance, x + 2);
    assert.equal(snap.rightBalance, 6);
    assert.match(snap.insight, x < 4 ? /轻于/ : /重于/);
  }
});
