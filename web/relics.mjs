import { traits } from './deck.mjs';

const original = [
  ['기워 붙인 외투', '첫 신탁 실패 또는 신탁 4회 확정', '매년 카드 두 장을 한 번 교환하고 처음 배열의 징조를 볼 수 있어요.', 'FAIL=1|YEARS>=4'],
  ['우편배달부 코트', '두 해 연속 편지 읽기', '편지를 읽으면 다음 인물을 공개해요.', 'MAIL=1'],
  ['수정 펜던트', '관찰 3 달성', '일상 전에 마지막 카드 조건을 공개해요.', 'OBS>=3'],
  ['전설 · 별의 나침반', '두 사람의 후일담 모두 보기', '지정한 카드가 매년 등장해요.', 'END>=2'],
  ['액땜 부적', '첫 신탁 실패', '수습 일상 보상이 두 배가 돼요.', 'FAIL=1'],
  ['약속의 브로치', '18세에 약속하고 지윤에게 열쇠 전달', '가운데 절제 조건을 자동으로 충족해요.', 'PROMISE=1&WHO=1']
].map(([name, goal, effect, condition], id) => ({
  id, name, goal, effect, condition, slot: id >> 1, icon: `gear-${id}.webp`,
  effort:[2,5,4,42,1,7][id]
}));

const families = [
  { kind:'daily', slot:0, name:'겹옷', icon:'chest-armor', text:trait=>`${trait} 일상의 보상이 1 늘어요.` },
  { kind:'swap', slot:0, name:'여행 장화', icon:'boots', text:trait=>`처음 손패에 ${trait} 조건이 있으면 두 장을 한 번 교환할 수 있어요.` },
  { kind:'growth', slot:0, name:'모자', icon:'helmet', text:trait=>`신탁에서 ${trait}이 성장하면 1을 더 얻어요.` },
  { kind:'hint', slot:1, name:'렌즈 목걸이', icon:'amulet', text:trait=>`마지막 카드가 ${trait}을 요구하면 일상 전에 알려 줘요.` },
  { kind:'middle', slot:1, name:'매듭 반지', icon:'ring', text:trait=>`가운데 카드의 ${trait} 조건을 채워 줘요.` },
  { kind:'risk', slot:2, name:'별점 일지', icon:'spell-book', text:trait=>`첫 카드에서 ${trait}을 얻으면 신탁에 도움이 돼요.` },
  { kind:'recovery', slot:2, name:'수습 두루마리', icon:'spell-scroll', text:trait=>`보관료를 갚을 때 ${trait}을 1 더 얻어요.` },
  { kind:'ward', slot:2, name:'별 가지', icon:'magic-staff', text:trait=>`마지막 카드에서 ${trait}이 부족하면 대신 채워 줘요.` }
];

const ageNames = ['새벽의', '낮의', '노을의', '밤의'];
const additional = families.flatMap((family, familyIndex) =>
  ageNames.flatMap((title, year) => traits.map((trait, traitIndex) => {
    const age = year + 17;
    const count = year + 1 + familyIndex;
    return {
      name: `${title} ${trait} ${family.name}`,
      goal: `${trait} 일상 누적 ${count}회 · 신탁 누적 ${familyIndex * 4 + year + 1}회`,
      effect: `${age}세에 ${family.text(trait)}`,
      condition: `ACT${traitIndex}>=${count}&YEARS>=${familyIndex * 4 + year + 1}`,
      icon:`relics/optional/rltile-${familyIndex}-${year*3+traitIndex}.png`,
      fallbackIcon:`relics/${family.icon}.png`, slot:family.slot, kind:family.kind, age, trait:traitIndex,
      effort:familyIndex*4+year+1+count*2
    };
  }))
).slice(0, 94).map((item, index) => ({ ...item, id:index+original.length }));

const all = [...original, ...additional];
const ranked = [...all].sort((a,b) => a.effort-b.effort || a.id-b.id);
const grades = new Map(ranked.map(({id},index) => [id, index<50?0:index<80?1:2]));
export const equipment = all.map(({effort,...item}) => ({...item, difficulty:grades.get(item.id)}));
export const slots = ['옷', '장신구', '부적'];
export const difficulties = ['쉬움', '보통', '어려움'];
