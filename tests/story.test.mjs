import assert from 'node:assert/strict';
import test from 'node:test';
import { advance, commitFate, endingFor, newLife, prophecy, readFate, sceneFor } from '../web/story.mjs';

function arrangements([a, b, c]) {
  return [[a, b, c], [a, c, b], [b, a, c], [b, c, a], [c, a, b], [c, b, a]];
}

function playLife(keyHand) {
  let state = advance(newLife());
  const draws = [];
  for (let turn = 0; turn < 6; turn++) {
    assert.equal(state.phase, 'draw');
    const scene = sceneFor(state);
    draws.push(scene);
    const hand = scene.age === 19 ? keyHand : scene.hand;
    state = advance(commitFate({ ...state, hand }));
  }
  return { state, draws };
}

test('the birth prophecy precedes the first draw or stat gain', () => {
  const birth = newLife();
  assert.equal(birth.phase, 'birth');
  assert.match(prophecy, /예순.*열쇠/);
  assert.deepEqual(birth.history, []);
  assert.equal(Object.values(birth.stats).reduce((sum, value) => sum + value, 0), 0);
  assert.deepEqual(commitFate(birth), birth);

  const first = advance(birth);
  assert.equal(first.phase, 'draw');
  assert.equal(sceneFor(first).age, 7);
  assert.deepEqual(first.history, []);
});

test('accepting and defying the age-19 oracle both work and produce different endings', () => {
  const accepted = playLife(['tower', 'death', 'devil']);
  const defied = playLife(['devil', 'tower', 'death']);

  for (const { state, draws } of [accepted, defied]) {
    assert.equal(state.phase, 'ending');
    assert.deepEqual(state.history.map(entry => entry.age), [7, 13, 19, 28, 42, 59]);
    assert.equal(state.history.find(entry => entry.age === 19).pass, true);
    assert.deepEqual(state.endings, [state.route]);
    assert.match(endingFor(state.route).story, /예순.*열쇠/);
    assert.equal(draws.length, state.history.length);
  }

  assert.equal(accepted.state.route, 'friend');
  assert.equal(defied.state.route, 'house');
  assert.notDeepEqual(accepted.draws.at(4), defied.draws.at(4));
  assert.notEqual(endingFor('friend').title, endingFor('house').title);
  assert.notEqual(endingFor('friend').echo, endingFor('house').echo);
});

test('a failed age-19 decision is recorded and can still reach an ending', () => {
  const { state, draws } = playLife(['tower', 'devil', 'death']);
  const successful = playLife(['devil', 'tower', 'death']);
  assert.equal(state.phase, 'ending');
  assert.equal(state.history.find(entry => entry.age === 19).pass, false);
  assert.notEqual(draws[3].title, successful.draws[3].title);
  assert.notEqual(endingFor(state.route, state.history).echo, endingFor(state.route).echo);
  assert.ok(state.endings.includes(state.route));
});

test('a committed draw records one year and duplicate actions cannot change it', () => {
  const draw = advance(newLife());
  const scene = sceneFor(draw);
  const preview = readFate(scene, draw.hand);
  const result = commitFate(draw);

  assert.deepEqual(advance(draw), draw);
  assert.equal(result.phase, 'result');
  assert.deepEqual(result.history, [{ age: scene.age, text: preview.text, pass: preview.pass }]);
  assert.deepEqual(commitFate(result), result);
  assert.equal(Object.values(result.stats).reduce((sum, value) => sum + value, 0), preview.remaining ? 2 : 1);
  assert.deepEqual(draw.history, []);

  const next = advance(result);
  assert.equal(next.phase, 'draw');
  assert.ok(sceneFor(next).age > scene.age);
  assert.deepEqual(next.history, result.history);
});

test('every scene can be resolved and all six arrangements produce coherent previews', () => {
  const keyHands = [
    ['tower', 'death', 'devil'],
    ['devil', 'tower', 'death'],
    ['tower', 'devil', 'death'],
  ];
  for (const keyHand of keyHands) {
    const { state, draws } = playLife(keyHand);
    const route = state.route;
    for (const scene of draws) {
      const hands = arrangements(scene.hand);
      assert.equal(new Set(hands.map(hand => hand.join(','))).size, 6);
      const previews = hands.map(hand => readFate(scene, hand));
      assert.ok(previews.some(preview => preview.pass), `${route} ${scene.age}: no viable arrangement`);
      for (const preview of previews) {
        assert.ok(preview.text?.trim(), `${route} ${scene.age}: missing result text`);
        assert.ok(preview.trade?.trim(), `${route} ${scene.age}: missing preview text`);
        assert.ok(!preview.wish || preview.pass, `${route} ${scene.age}: failed arrangement granted a wish`);
      }
    }
  }
});
