const portraits = [
  [0, 'age-00.webp'],
  [7, 'age-07.webp'],
  [13, 'age-13.webp'],
  [17, '../room-character.webp'],
  [20, 'age-20.webp'],
  [28, 'age-28.webp'],
  [38, 'age-38.webp'],
  [48, 'age-48.webp'],
  [58, 'age-58.webp']
];
export const portraitAges = portraits.map(([age]) => age);

export function lifePortrait(age) {
  const [, filename] = portraits.findLast(([from]) => age >= from) ?? portraits[0];
  return new URL(`./assets/life/${filename}`, import.meta.url).href;
}
