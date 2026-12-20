export const startingEnergy = 3;
export const maxEnergy = 6;

const ordinary = [
  ['편지 읽기', '✉', [0], '지윤의 편지에서 마음에 걸리는 문장을 찾았다.'],
  ['약속 지키기', '☾', [1], '시간에 맞춰 나가 상대를 기다렸다.'],
  ['문 두드리기', '⚿', [2], '망설이다가 먼저 문을 두드렸다.']
];

const focused = [
  ['마을 조사', '⌕', [0, 0, 0], '동네를 한 바퀴 돌며 방을 구할 단서를 모았다.'],
  ['조용한 수련', '♧', [1, 1, 1], '창가에 앉아 급한 마음을 가라앉혔다.'],
  ['먼저 부탁하기', '⚑', [2, 2, 2], '혼자 해내려던 일을 누군가에게 부탁했다.'],
  ['동네 산책', '◇', [0, 0, 1], '낯선 골목으로 들어가 새 소식을 들었다.'],
  ['찻집 돕기', '♨', [1, 1, 0], '찻잔을 정리하면서 손님들의 이야기를 들었다.'],
  ['이삿짐 돕기', '▣', [2, 2, 1], '이웃의 짐을 나르며 어려운 부탁부터 맡았다.']
];

const makeAction = (id, cost, [name, icon, gains, note]) => ({ id, cost, name, icon, gains, note });
export const activities = [
  ...ordinary.map((data, id) => makeAction(id, 1, data)),
  ...focused.map((data, index) => makeAction(index+4, 2, data))
];
export const repay = makeAction(3, 1, ['보관료 갚기', '◈', [1], '밀린 보관료를 정리했다.']);
export const train = makeAction(10, 2, ['체력 단련', '↑', [], '체력을 단련했다. 다음 해부터 행동력 최대치가 1 늘어난다.']);

export const freshDay = (capacity = startingEnergy) => ({ remaining: capacity, actions: [], notes: [] });
export function nextCapacity(capacity, day) {
  return Math.min(maxEnergy, capacity + Number(day.actions.includes(train.id)));
}

export function restoreDay(life) {
  if (life.day) return life.day;
  if (life.phase === 'home') return freshDay(life.energyCapacity);
  // Older saves could complete only one activity before the oracle.
  return { remaining: 0, actions: [life.previous], notes: life.daily ? [life.daily] : [] };
}

export function canSpend(day, activity) {
  return day.remaining >= activity.cost && !day.actions.includes(activity.id);
}

export function spendEnergy(day, activity) {
  if (!canSpend(day, activity)) return false;
  day.remaining -= activity.cost;
  day.actions.push(activity.id);
  return true;
}
