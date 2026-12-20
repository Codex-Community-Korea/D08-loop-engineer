export const prophecy = '예순에, 네가 넘긴 푸른 문의 열쇠가 네 손으로 돌아온다.';
export const skills = ['관찰', '절제', '용기'];
export const cards = {
  tower: { name: '탑', mark: '♜', gift: '관찰', gate: '용기', need: '절제' },
  death: { name: '죽음', mark: '☾', gift: '절제', gate: '관찰', need: '용기' },
  devil: { name: '악마', mark: '✦', gift: '용기', gate: '절제', need: '관찰' },
  sun: { name: '태양', mark: '☉', gift: '용기', gate: '관찰', need: '절제' },
  moon: { name: '달', mark: '◐', gift: '관찰', gate: '용기', need: '절제' },
  chariot: { name: '전차', mark: '➶', gift: '용기', gate: '절제', need: '관찰' },
  star: { name: '별', mark: '✷', gift: '관찰', gate: '절제', need: '용기' },
  emperor: { name: '황제', mark: '♔', gift: '절제', gate: '용기', need: '관찰' },
  wheel: { name: '수레바퀴', mark: '✺', gift: '절제', gate: '용기', need: '관찰' },
};

const childhood = {
  age: 7, title: '푸른 문을 보았다',
  story: '정전이 난 골목에서 지윤이 네 손을 잡는다. 그 애가 서 있는 푸른 문에 오래된 황동 열쇠가 꽂혀 있다. 손잡이 아래에 반달 모양 흠집이 있다.',
  hand: ['sun', 'moon', 'chariot'],
  oracle: '두려워도 살피면, 어둠 속에서 나갈 길이 보인다.',
  want: '용기',
  good: '지윤과 같이 골목을 빠져나왔다.',
  wish: '네가 먼저 문을 열었다. 그날부터 지윤은 겁이 날 때 네 이름을 불렀다.',
  bad: '바퀴 소리에 놀라 손을 놓쳤다. 지윤은 집에 돌아간 뒤에도 한참 네 이름을 불렀다.',
};
const adolescence = {
  age: 13, title: '열쇠의 흠집',
  story: '지윤이 방 정리를 하다 반달 흠집이 난 열쇠를 발견한다. 예전 문짝을 떼어냈는데도 열쇠는 아직 작은 서랍에 있었다.',
  hand: ['moon', 'star', 'death'],
  oracle: '버린 것과 남겨 둔 것을 구별할 때, 작은 약속 하나가 살아난다.',
  want: '절제',
  good: '둘은 열쇠를 서랍에 다시 넣었다.',
  wish: '둘은 열쇠를 서로에게 맡길 일이 생기면 돌려받을 때까지 기다리기로 했다.',
  bad: '지윤이 서랍을 닫았다. 너는 그 열쇠가 왜 낯익은지 말하지 못했다.',
};
const key = {
  age: 19, title: '누구에게 열쇠를 넘길 것인가',
  story: '지윤의 짐이 골목에 나와 있다. 네가 가진 푸른 문의 작은 방은 한 사람 몫이다. 집주인은 열쇠를 담보로 받으면 네 계약을 연장해 주겠다고 한다.',
  hand: ['tower', 'death', 'devil'],
  oracle: '친구에게 열쇠를 건네리라. 네가 떠난 자리에 그 아이가 살리라.',
  want: '절제',
};
const paths = {
  friend: [
    {
      age: 28, title: '발신인이 없는 영수증',
      story: '몇 해 만에 지윤에게서 빈 봉투가 왔다. 안에는 낡은 영수증 한 장이 있다. 방세를 마지막으로 낸 날이 적혀 있다.',
      hand: ['star', 'death', 'devil'],
      oracle: '지나간 값을 셈하면, 그동안 미뤘던 말을 꺼낼 때가 온다.',
      want: '절제',
      good: '영수증을 돌려주며 오랫동안 못 한 안부를 물었다.',
      wish: '봉투를 보관했다. 언젠가 직접 묻겠다고 마음먹었다.',
      bad: '네 답장이 반송됐다. 봉투에 남은 주소를 연대기에 적었다.',
    },
    {
      age: 42, title: '지윤의 계약서',
      story: '지윤이 오래된 계약서를 펼친다. “내가 이 방을 비우는 날, 열쇠를 네 손에 돌려주러 갈게.” 열아홉 살에 처음 들었던 말이 계약서 뒷면에 적혀 있다.',
      hand: ['death', 'devil', 'tower'],
      oracle: '약속을 재촉하지 않으면, 그 사람이 제 발로 찾아올 길이 남는다.',
      want: '용기',
      good: '계약서를 지윤에게 돌려주었다. 떠나는 날은 지윤이 고르기로 했다.',
      wish: '네가 사는 곳을 적어 주었다. 지윤은 언젠가 그 주소로 오겠다고 했다.',
      bad: '둘은 방을 언제 비울지 다퉜다. 지윤은 계약서에 네 주소를 적고 돌아갔다.',
    },
    {
      age: 59, title: '골목 끝에서',
      story: '푸른 문 앞의 종 달린 외등이 고장 났다. 지윤은 내일 아침이면 오래 맡았던 물건을 직접 돌려주겠다고 했다.',
      hand: ['sun', 'moon', 'chariot'],
      oracle: '돌아오는 이를 위해 불을 켜면, 네가 먼저 문을 열 힘이 남는다.',
      want: '용기',
      good: '전구를 갈고 기다리기로 했다.',
      wish: '안쪽에 의자를 두 개 놓았다.',
      bad: '외등은 끝내 켜지지 않았다. 문턱에 촛불을 놓았다.',
    },
  ],
  house: [
    {
      age: 28, title: '담보 칸의 흠집',
      story: '집주인이 장부를 새로 정리한다. 네 열쇠는 처분할 물건이 아니라 계약이 끝날 때 돌려줄 담보라고 적는다. 그 옆에 반달을 그려 넣는다.',
      hand: ['emperor', 'tower', 'death'],
      oracle: '잃어버린 물건의 이름을 적어 두면, 훗날 누군가 그 이름을 읽으리라.',
      want: '관찰',
      good: '반환 조건이 적힌 장부 사본을 받았다.',
      wish: '사본에 네가 돌아갈 주소를 남겼다.',
      bad: '사본은 받지 못했다. 네가 쓴 이름은 원본 장부에 남았다.',
    },
    {
      age: 42, title: '상속인이 읽은 이름',
      story: '집주인의 상속인이 장부를 가지고 찾아온다. “예순이 되는 해, 계약 당사자에게 직접 반환.” 예언을 피하려고 길게 잡았던 계약의 종료 조건이다.',
      hand: ['wheel', 'devil', 'star'],
      oracle: '서명해 둔 조건을 읽으리라. 그 조건은 이제 다른 사람의 약속이 된다.',
      want: '절제',
      good: '상속인에게 장부의 반달 표시가 무엇인지 알려 주었다.',
      wish: '봉인된 봉투에 들어갈 이름을 네 손으로 확인했다.',
      bad: '계약이 끝나기 전에는 돌려받지 못한다. 상속인은 네 주소를 확인했다.',
    },
    {
      age: 59, title: '마지막 계약일',
      story: '내일이면 오래된 임대 계약이 끝난다. 지윤이 기다리던 방을 지켰지만, 그 애가 떠난 뒤 방에는 의자가 하나뿐이었다.',
      hand: ['moon', 'devil', 'emperor'],
      oracle: '문은 살아남았으나, 문을 열 사람은 아직 정해지지 않았다.',
      want: '용기',
      good: '비워 뒀던 방의 창을 열었다.',
      wish: '오늘 묵을 곳이 없는 이웃에게 와도 좋다고 전했다.',
      bad: '방을 비우는 데 하루가 다 갔다. 그래도 내일은 문을 열겠다고 정했다.',
    },
  ],
};

export function sceneFor(state) {
  const scene = [childhood, adolescence, key, ...paths[state.route ?? 'friend']][state.year];
  const missedContract = state.history.some(entry => entry.age === 19 && !entry.pass);
  if (!missedContract || scene?.age !== 28) return scene;
  return {
    ...scene,
    title: '미루어 둔 계약',
    story: '집주인이 아홉 해 전 거둬 간 열쇠를 꺼낸다. 방을 비울 사람이 생겨, 이제 네게도 계약서를 내밀 수 있게 됐다고 한다. 장부의 반환일은 예순 살의 생일이다.',
    good: '장부를 함께 읽고 계약을 되찾았다. 네 이름이 반달 표시 옆에 남았다.',
    wish: '계약을 되찾고, 장부에 열쇠를 돌려받을 주소를 직접 적어 넣었다.',
    bad: '방을 되찾을 기회는 놓쳤다. 담보를 맡겼던 기록과 반환일은 장부에 남았다.',
  };
}

export function newLife() {
  return {
    phase: 'birth', year: 0, route: null, hand: [...childhood.hand],
    history: [], stats: Object.fromEntries(skills.map(skill => [skill, 0])), endings: [],
  };
}

export function readFate(scene, hand) {
  const [first, middle, last] = hand.map(id => cards[id]);
  const links = first.gift === middle.gate;
  const ready = new Set([first.gift]);
  if (links) ready.add(middle.gift);
  const pass = ready.delete(last.need);
  const remaining = pass ? [...ready][0] : undefined;
  const wish = remaining !== undefined && remaining === scene.want;
  const route = pass && hand[2] === 'devil' ? 'friend' : 'house';
  let text = pass ? (wish ? scene.wish : scene.good) : scene.bad;
  let trade = pass ? `${last.need}으로 마지막 사건을 넘깁니다.` : `마지막에 ${last.need}이 필요합니다.`;
  if (scene.age === 19) {
    if (pass && route === 'friend') {
      trade = '지윤은 방에 남습니다. 너는 방을 떠납니다.';
      text = '지윤에게 푸른 문의 열쇠를 건넸다. 지윤이 말했다. “내가 이 방을 비우는 날, 열쇠를 네 손에 돌려주러 갈게.”';
    } else if (pass) {
      trade = '너는 방에 남습니다. 지윤에게 약속한 방은 줄 수 없습니다.';
      text = '집주인에게 열쇠를 담보로 넘겼다. 예언을 피하려고 계약이 끝날 때까지는 아무도 열쇠를 꺼내지 않기로 했다. 종료일을 예순 살의 생일로 적었다.';
    } else {
      trade = `마지막에 ${last.need}이 부족합니다. 집주인이 열쇠를 걷습니다.`;
      text = '지윤과 다투다 계약할 때를 놓쳤다. 집주인이 열쇠를 맡고 장부에 예순 살의 생일을 임시 반환일로 적었다. 언젠가 계약을 되찾기로 했다.';
    }
  }
  return { text, trade, pass, links, wish, remaining, route };
}

export function commitFate(state) {
  if (state.phase !== 'draw') return state;
  const scene = sceneFor(state);
  const fate = readFate(scene, state.hand);
  const stats = { ...state.stats };
  stats[cards[state.hand[0]].gift]++;
  if (fate.remaining) stats[fate.remaining]++;
  return {
    ...state, phase: 'result', stats,
    route: scene.age === 19 ? fate.route : state.route,
    history: [...state.history, { age: scene.age, text: fate.text, pass: fate.pass }],
  };
}

export function advance(state) {
  if (state.phase === 'birth') return { ...state, phase: 'draw' };
  if (state.phase !== 'result') return state;
  if (state.year === 5) {
    return { ...state, phase: 'ending', endings: [...new Set([...state.endings, state.route])] };
  }
  const next = { ...state, year: state.year + 1, phase: 'draw' };
  return { ...next, hand: [...sceneFor(next).hand] };
}

export function endingFor(route, history = []) {
  const missedContract = history.some(entry => entry.age === 19 && !entry.pass);
  return route === 'friend' ? {
    title: '함께 들어간 사람',
    story: '예순이 되는 아침, 지윤이 찾아왔다. 네 손바닥 위의 열쇠에는 반달 모양 흠집이 있었다.',
    echo: '“내가 이 방을 비우는 날, 열쇠를 네 손에 돌려주러 갈게.”',
    end: '지윤은 예언을 들은 적이 없었다. 너는 그 사람이 약속을 지킬 때까지 살았고, 이번에는 함께 문을 열었다.',
  } : {
    title: '다른 이를 들인 사람',
    story: '예순이 되는 아침, 상속인이 봉인된 봉투를 가져왔다. 네 손바닥 위의 열쇠에는 반달 모양 흠집이 있었다.',
    echo: missedContract
      ? '“집주인이 열쇠를 맡고 장부에 예순 살의 생일을 임시 반환일로 적었다.”'
      : '“계약이 끝날 때까지는 아무도 열쇠를 꺼내지 않기로 했다. 종료일을 예순 살의 생일로 적었다.”',
    end: missedContract
      ? '상속인은 예언을 들은 적이 없었다. 장부에 남은 날짜를 지켰을 뿐이다. 너는 오늘 묵을 곳이 없는 사람에게 이웃의 빈방을 알려 주었다.'
      : '상속인은 예언을 들은 적이 없었다. 네가 직접 적은 날짜를 지켰을 뿐이다. 너는 그 방에 오늘 묵을 곳 없는 사람을 들였다.',
  };
}
