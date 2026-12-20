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

export const places = [
  {id:'school', name:'학교', label:'수업과 동아리', x:25,y:20, pool:20},
  {id:'archive', name:'자료관', label:'기록과 공부', x:75,y:20, pool:4},
  {id:'lane', name:'골목', label:'편지와 이웃', x:25,y:49, pool:2},
  {id:'tea', name:'찻집', label:'약속과 사람', x:75,y:49, pool:8},
  {id:'garden', name:'정원', label:'쉼과 단련', x:25,y:79, pool:7},
  {id:'workshop', name:'작업실', label:'일손과 수리', x:75,y:79, pool:9}
];
const activityPlaces=['lane','tea','lane','archive','garden','workshop','garden','tea','workshop'];
const placeActions = {
  school:[
    ['수업 정리',1,[0],'수업에서 놓친 부분을 공책에 정리했다.'],
    ['급식 함께 먹기',1,[1],'빈자리를 비워 두고 늦게 온 친구를 기다렸다.'],
    ['동아리 나가기',1,[2],'처음 보는 동아리 모임에 들어가 이름을 밝혔다.'],
    ['과제 같이 풀기',2,[0,0,1],'도서관에서 친구와 다른 풀이를 비교했다.'],
    ['발표 맡기',2,[2,2,1],'발표 순서를 먼저 받아 준비한 내용을 말했다.'],
    ['운동장 한 바퀴',1,[2],'수업이 끝난 운동장을 끝까지 걸었다.']
  ],
  archive:[
    ['옛 신문 보기',1,[0],'낡은 가게 이름을 기사에서 찾았다.'],
    ['책 제자리에 두기',1,[1],'반납대에 쌓인 책을 분류해 꽂았다.'],
    ['동네 지도 베끼기',2,[0,0,1],'주소가 바뀐 집들을 지도 위에 표시했다.'],
    ['인터뷰 부탁하기',2,[2,2,0],'자료관에서 오래된 골목에 대해 물었다.']
  ],
  lane:[
    ['우체통 살피기',1,[0],'우체통에서 잘못 들어온 편지를 찾아냈다.'],
    ['분리수거 돕기',1,[1],'이웃과 박스를 접고 종이를 묶었다.'],
    ['길 잃은 손님 안내',2,[2,2,0],'낯선 방문객과 주소를 다시 찾아 걸었다.'],
    ['벽보 붙이기',2,[2,1,1],'동네 모임 안내문을 잘 보이는 곳에 붙였다.']
  ],
  tea:[
    ['메뉴판 읽기',1,[0],'찻집 벽에 붙은 오래된 메뉴를 읽었다.'],
    ['창가 자리 양보',1,[1],'창밖을 오래 보는 손님에게 자리를 내주었다.'],
    ['처음 보는 손님과 대화',2,[2,2,1],'혼자 앉은 손님에게 먼저 인사했다.'],
    ['단골의 이야기 듣기',2,[0,0,1],'같은 자리에 오는 손님에게 이 동네의 옛 이야기를 들었다.']
  ],
  garden:[
    ['화단 관찰',1,[0],'어제 없던 꽃봉오리를 기록했다.'],
    ['화분 물 주기',1,[1],'마른 화분부터 골라 물을 주었다.'],
    ['연못 둘레 달리기',2,[2,2,1],'마지막 한 바퀴까지 속도를 유지했다.'],
    ['씨앗 옮겨 심기',2,[1,1,0],'햇빛이 드는 자리에 어린 모종을 옮겼다.']
  ],
  workshop:[
    ['공구 이름 익히기',1,[0],'작업대에서 처음 보는 공구의 쓰임을 배웠다.'],
    ['나무 표면 다듬기',1,[1],'나뭇결을 따라 모서리를 천천히 다듬었다.'],
    ['부러진 손잡이 고치기',2,[1,1,2],'낡은 상자의 손잡이를 다시 달았다.'],
    ['가게 문 수리 돕기',2,[2,2,0],'작업실 사람과 함께 헐거운 경첩을 조였다.'],
    ['작업 장갑 건네기',1,[1],'일하는 사람에게 마른 장갑을 건넸다.']
  ]
};

const makeAction = (id, cost, [name, icon, gains, note]) => ({ id, cost, name, icon, gains, note });
const original = [
  ...ordinary.map((data, id) => makeAction(id, 1, data)),
  ...focused.map((data, index) => makeAction(index+4, 2, data))
].map((action,index)=>({...action,place:activityPlaces[index], encounterAction:action.id}));
const expansion=places.flatMap(place=>placeActions[place.id].map(([name,cost,gains,note])=>({
  name,cost,gains,note,place:place.id,encounterAction:place.pool
}))).map((action,index)=>({...action,id:index+20}));
export const activities = [...original,...expansion];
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
