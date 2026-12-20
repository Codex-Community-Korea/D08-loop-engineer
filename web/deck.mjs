export const names = '바보 마법사 여사제 여황제 황제 교황 연인 전차 힘 은둔자 운명 정의 매달린이 죽음 절제 악마 탑 별 달 태양 심판 세계 문 실'.split(' ');
export const traits = ['관찰','절제','용기'];
export const need = id => (id + Math.floor(id / 3)) % 3;

export function draw() {
  const pool = names.map((_, i) => i);
  return Array.from({length: 3}, () => pool.splice(Math.floor(Math.random()*pool.length), 1)[0]);
}

export function imprint(cards, target) {
  return target == null || cards.includes(target) ? [...cards] : [...cards.slice(0,2),target];
}

export function read([a,b,c], courage, brooch) {
  const bag = [a%3];
  const assisted = brooch && need(b) === 1 && a%3 !== 1;
  if (a%3 === need(b) || assisted) bag.push(b%3);
  const index = bag.indexOf(need(c));
  const rescue = index < 0 && need(c) === 2 && courage >= 2;
  if (index >= 0) bag.splice(index,1);
  return {ok:index >= 0 || rescue, rescue, assisted, left:bag};
}
