import {
  advance, cards, commitFate, endingFor, newLife, prophecy, readFate, sceneFor, skills,
} from './story.mjs';

const game = document.querySelector('#game');
const progress = document.querySelector('#progress');
import {lifePortrait, portraitAges} from './life-portraits.mjs';

const storageKey = 'tarot-life:blue-door:v1';
let state = loadLife();
let selected = null;

function loadLife() {
  try {
    const saved = JSON.parse(localStorage.getItem(storageKey));
    if (saved && ['birth', 'draw', 'result', 'ending'].includes(saved.phase)
      && Number.isInteger(saved.year) && saved.year >= 0 && saved.year <= 5
      && [null, 'friend', 'house'].includes(saved.route)
      && Array.isArray(saved.hand) && saved.hand.length === 3
      && saved.hand.every(id => Object.hasOwn(cards, id))
      && new Set(saved.hand).size === 3
      && Array.isArray(saved.history) && Array.isArray(saved.endings)
      && skills.every(skill => Number.isInteger(saved.stats?.[skill]))
      && (saved.phase !== 'ending' || saved.route)) {
      return saved;
    }
  } catch {
    // The game remains playable when storage is unavailable.
  }
  return newLife();
}

function saveLife() {
  try {
    localStorage.setItem(storageKey, JSON.stringify(state));
  } catch {
    // The current life remains in memory.
  }
}

function escapeText(value) {
  return String(value).replace(/[&<>"']/g, character => ({
    '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;',
  })[character]);
}

function renderBirth() {
  return `
    <section class="ceremony" aria-labelledby="screen-title">
      ${lifeImage(0)}
      <p class="chapter">출생 · 0세</p>
      <h1 id="screen-title" tabindex="-1">첫 신탁</h1>
      <blockquote>${escapeText(prophecy)}</blockquote>
      <button class="action primary" type="button" data-action="advance">신탁을 안고 태어나기 <span aria-hidden="true">→</span></button>
      ${state.endings.length ? `<p class="record-count">발견한 결말 ${state.endings.length} / 2</p>` : ''}
    </section>`;
}

function lifeImage(age, compact = false) {
  return `<img class="life-portrait${compact?' life-portrait-small':''}" src="${lifePortrait(age)}" alt="${age}세의 주인공" decoding="async">`;
}

function renderStats() {
  return `<dl class="stats">${skills.map(skill => `<div><dt>${skill}</dt><dd>${state.stats[skill]}</dd></div>`).join('')}</dl>`;
}

function renderCards(hand, interactive) {
  const positions = ['첫 사건', '갈림길', '마지막 사건'];
  return `<div class="spread">${hand.map((id, index) => {
    const card = cards[id];
    const detail = [
      `<strong>${card.gift}</strong> 획득`,
      `${card.gate}이(가) 있으면 <strong>${card.gift}</strong> 추가`,
      `<strong>${card.need}</strong> 필요`,
    ][index];
    const content = `
      <span class="position">${positions[index]}</span>
      <span class="card-mark" aria-hidden="true">${card.mark}</span>
      <strong class="card-name">${card.name}</strong>
      <span class="card-detail">${detail}</span>`;
    return interactive
      ? `<button class="tarot-card" type="button" data-slot="${index}" aria-pressed="${selected === index}">${content}</button>`
      : `<div class="tarot-card">${content}</div>`;
  }).join('')}</div>`;
}

function renderDraw(scene) {
  const fate = readFate(scene, state.hand);
  const changed = state.hand.some((id, index) => id !== scene.hand[index]);
  const original = changed ? readFate(scene, scene.hand) : fate;
  return `
    <section class="reading" aria-labelledby="screen-title">
      <div class="scene-heading scene-heading-with-portrait">
        ${lifeImage(scene.age, true)}
        <div><p class="chapter">올해의 신탁 · ${scene.age}세</p><h1 id="screen-title" tabindex="-1">${escapeText(scene.title)}</h1></div>
        ${renderStats()}
      </div>
      <p class="scene-copy">${escapeText(scene.story)}</p>
      <blockquote class="scene-omen">${escapeText(scene.oracle)}</blockquote>
      ${renderCards(state.hand, true)}
      <p class="instructions">두 카드를 차례로 눌러 순서를 바꿉니다.</p>
      <div class="preview ${fate.pass ? '' : 'warning'}" role="status">
        <span class="preview-label">${changed ? '바꾼 배열' : '뽑힌 배열'}</span>
        <span>${escapeText(fate.trade)}</span>
      </div>
      <div class="actions">
        <button class="action ${changed ? 'secondary' : 'primary'}" type="button" data-action="accept" ${changed ? 'aria-describedby="original-preview"' : ''}>신탁을 받아들인다 <span aria-hidden="true">→</span></button>
        ${changed ? '<button class="action primary" type="button" data-action="defy">이 순서로 거스른다 <span aria-hidden="true">→</span></button>' : ''}
      </div>
      ${changed ? `<p class="original-preview" id="original-preview">원래 신탁 · ${escapeText(original.trade)}</p>` : ''}
    </section>`;
}

function renderResult(scene) {
  const record = state.history.at(-1);
  return `
    <section class="reading result" aria-labelledby="screen-title">
      <div class="scene-heading scene-heading-with-portrait">
        ${lifeImage(scene.age, true)}
        <div><p class="chapter">${scene.age}세의 기록 · ${record.pass ? '성장' : '실패'}</p><h1 id="screen-title" tabindex="-1">${escapeText(scene.title)}</h1></div>
        ${renderStats()}
      </div>
      <p class="result-text">${escapeText(record.text)}</p>
      ${renderCards(state.hand, false)}
      <div class="actions">
        <button class="action primary" type="button" data-action="advance">${state.year === 5 ? '예순, 푸른 문으로' : '다음 신탁 뽑기'} <span aria-hidden="true">→</span></button>
      </div>
    </section>`;
}

function renderEnding() {
  const ending = endingFor(state.route, state.history);
  return `
    <section class="ceremony ending" aria-labelledby="screen-title">
      ${lifeImage(60)}
      <p class="chapter">60세 · 푸른 문 앞</p>
      <h1 id="screen-title" tabindex="-1">${escapeText(ending.title)}</h1>
      <p class="ending-story">${escapeText(ending.story)}</p>
      <blockquote>${escapeText(ending.echo)}</blockquote>
      <p class="ending-story">${escapeText(ending.end)}</p>
      <details class="chronicle">
        <summary>지나온 신탁 · 발견한 결말 ${state.endings.length} / 2</summary>
        <ol>${state.history.map(record => `<li><strong>${record.age}세</strong> ${escapeText(record.text)}</li>`).join('')}</ol>
      </details>
      <details class="chronicle">
        <summary>생애 초상</summary>
        <div class="life-album">${portraitAges.map(age => `<figure>
          <img src="${lifePortrait(age)}" alt="${age}세의 주인공" loading="lazy" decoding="async">
          <figcaption>${age}세</figcaption>
        </figure>`).join('')}</div>
      </details>
      <button class="action primary" type="button" data-action="restart">다른 생을 시작하기 <span aria-hidden="true">→</span></button>
    </section>`;
}

function render(focus) {
  const scene = sceneFor(state);
  progress.textContent = state.phase === 'birth' ? '푸른 문의 열쇠'
    : state.phase === 'ending' ? '60세 · 생의 끝' : `${scene.age}세 · ${state.year + 1} / 6`;
  game.dataset.phase = state.phase;
  if (state.phase === 'birth') game.innerHTML = renderBirth();
  if (state.phase === 'draw') game.innerHTML = renderDraw(scene);
  if (state.phase === 'result') game.innerHTML = renderResult(scene);
  if (state.phase === 'ending') game.innerHTML = renderEnding();
  if (typeof focus === 'number') game.querySelector(`[data-slot="${focus}"]`)?.focus({ preventScroll: true });
  if (focus === 'heading') game.querySelector('#screen-title').focus();
}

game.addEventListener('click', event => {
  const button = event.target.closest('button');
  if (!button) return;
  if (button.dataset.slot !== undefined && state.phase === 'draw') {
    const slot = Number(button.dataset.slot);
    if (selected !== null && selected !== slot) {
      const hand = [...state.hand];
      [hand[selected], hand[slot]] = [hand[slot], hand[selected]];
      state = { ...state, hand };
      selected = null;
      saveLife();
    } else {
      selected = selected === slot ? null : slot;
    }
    render(slot);
    return;
  }
  const action = button.dataset.action;
  if (action === 'advance') state = advance(state);
  if (action === 'accept' && state.phase === 'draw') state = commitFate({ ...state, hand: [...sceneFor(state).hand] });
  if (action === 'defy' && state.phase === 'draw') state = commitFate(state);
  if (action === 'restart' && state.phase === 'ending') state = { ...newLife(), endings: state.endings };
  selected = null;
  saveLife();
  render('heading');
});

render();
