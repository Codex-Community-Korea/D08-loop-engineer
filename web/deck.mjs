export const names = '바보 마법사 여사제 여황제 황제 교황 연인 전차 힘 은둔자 운명 정의 매달린이 죽음 절제 악마 탑 별 달 태양 심판 세계'.split(' ');
export const traits = ['관찰','절제','용기'];
export const need = id => (id + Math.floor(id / 3)) % 3;

export function draw() {
  const pool = names.map((_, i) => i);
  return Array.from({length: 3}, () => pool.splice(Math.floor(Math.random()*pool.length), 1)[0]);
}

const inDeck = card => Number.isInteger(card) && card >= 0 && card < names.length;

export function restoreHands(...hands) {
  const occupied = new Set(hands.flatMap(hand => (hand ?? []).filter(inDeck)));
  const replacement = new Map();
  return hands.map(hand => hand?.map(card => {
    if (inDeck(card)) return card;
    if (!replacement.has(card)) {
      const next = names.findIndex((_, index) => !occupied.has(index));
      occupied.add(next);
      replacement.set(card, next);
    }
    return replacement.get(card);
  }));
}

export function imprint(cards, target) {
  return !inDeck(target) || cards.includes(target) ? [...cards] : [...cards.slice(0,2),target];
}

export function read([a,b,c], courage, brooch, support = {}) {
  const bag = [a%3];
  const assisted = a%3 !== need(b) && ((brooch && need(b) === 1) || support.middle === need(b));
  if (a%3 === need(b) || assisted) bag.push(b%3);
  const index = bag.indexOf(need(c));
  const ward = index < 0 && support.ward === need(c);
  const rescue = index < 0 && need(c) === 2 && courage >= 2 && !ward;
  if (index >= 0) bag.splice(index,1);
  return {ok:index >= 0 || rescue || ward, rescue, ward, assisted, left:bag};
}

export function odds(reading, boost = false) {
  return (reading.ok ? 0.76 : 0.31) + (boost ? 0.12 : 0);
}

export function omen(chance) {
  if (chance >= 0.78) return '카드 사이로 따뜻한 기운이 돈다.';
  if (chance >= 0.6) return '촛불이 잔잔하다. 한 줄기 빛이 보인다.';
  if (chance >= 0.4) return '촛불이 흔들린다. 흐름을 가늠하기 어렵다.';
  return '방 안이 서늘하다. 느낌이 썩 좋지 않다.';
}
