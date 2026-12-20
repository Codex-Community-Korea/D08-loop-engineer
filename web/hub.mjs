import Events from './vendor/lifeRestart/src/modules/event.js';
import Achievements from './vendor/lifeRestart/src/modules/achievement.js';
import {checkCondition} from './vendor/lifeRestart/src/functions/condition.js';
import {draw, restoreHands, imprint, read, names, traits, need, odds, omen} from './deck.mjs';
import {equipment, slots, difficulties} from './relics.mjs';
import {people, encounterByAction, discoverFromAction} from './people.mjs';
import {activities, places, repay, train, startingEnergy, maxEnergy, freshDay, nextCapacity, restoreDay, canSpend, spendEnergy} from './dailies.mjs';
import {minigames, cards, directions, newPuzzle, flipCard, concealPair, mazeTarget, moveInMaze} from './minigames.mjs';
import {lifePortrait} from './life-portraits.mjs';

const key = 'tarot-room-v1';
const fresh = () => ({age:17, stats:[0,0,0], log:[], phase:'home', raw:draw(), day:freshDay()});
function readSave() {
  try {
    return JSON.parse(localStorage.getItem(key));
  } catch (error) {
    if (!(error instanceof SyntaxError)) throw error;
    return null;
  }
}
const state = readSave() ?? {
  life:fresh(), unlocked:[], owned:[], slots:[null,null,null], target:18, endings:[]
};
state.met ??= ['jiyun'];
state.years ??= state.life.log.length;
state.actions ??= [0, 0, 0];
const tabs = ['room', 'people', 'equipment', 'achievements'];
const currentTab = () => Math.max(0, tabs.indexOf(location.hash.slice(1)));
let l = state.life, tab=currentTab(), selected=null;
[l.raw, l.original, l.hand] = restoreHands(l.raw, l.original, l.hand);
if (!names[state.target]) state.target = 18;
l.energyCapacity ??= startingEnergy;
l.day = restoreDay(l);
if(l.phase==='mini'&&l.puzzle&&!l.puzzle.status) l.puzzle=newPuzzle(l.puzzle.id);
let gearSlot = 'all', gearStatus = 'all', gearDifficulty = 'all';
let wardrobeSlot = 0, wardrobeStatus = 'owned';
let personId = null, peopleFilter = 'met', peopleDifficulty = 'all';
const worn = i => state.slots.includes(i);
const active = kind => state.slots.map(id => equipment[id]).find(item => item?.kind === kind && item.age === l.age);
const meet = id => { if (!state.met.includes(id)) state.met.push(id); };
const discoverYear = () => { if (l.age >= 18) meet('owner'); };
discoverYear();
const system = {
  clone:value=>structuredClone(value), Module:{PROPERTY:'properties'},
  request:()=>({TYPES:{ACHV:'ACHV'},get:()=>state.unlocked.map(id=>[id])}),
  check:condition=>checkCondition({get:k=>({
    AGE:l.age, WHO:l.who||0, PROMISE:+!!l.promise, LETTER:+!!l.letter,
    FIX:+!!l.fixed, MAIL:+!!l.mail, OBS:l.stats[0], END:state.endings.length,
    FAIL:+!!l.failed, YEARS:state.years,
    ACT0:state.actions[0], ACT1:state.actions[1], ACT2:state.actions[2]
  })[k]},condition)
};
const events = new Events(system);
events.initial({events:{
  17:{include:'AGE=17',event:'지윤이 보낸 편지가 푸른 문 아래 놓여 있다. “나도 잠시 머물 방이 필요해.”'},
  18:{include:'AGE=18',event:'집주인이 계약서를 내민다.',branch:['LETTER=1:31']},
  19:{include:'AGE=19',event:'반달 흠집이 난 열쇠를 누구에게 건넬까?',branch:['PROMISE=1:32']},
  20:{include:'AGE=20',event:'이삿짐 속에서 옛 사진이 나왔다.',branch:['WHO=1:33','WHO=2:34']},
  31:{event:'편지의 날짜를 대조하니 지윤의 퇴거일이 바로 내 계약 만료일이다.'},
  32:{event:'어제의 약속을 기억한 지윤이 문 앞에서 기다린다.'},
  33:{event:'지윤이 내 짐을 챙겨 두었다. 내가 떠난 방에 이제 친구의 온기가 돈다.'},
  34:{event:'나는 방에 남았다. 지윤의 새 주소로 짐을 부치며 빈 옆자리를 바라본다.'}
}});
const achievements = new Achievements(system);
achievements.initial({achievements:equipment.map(({id,name,goal,condition})=>({id,name,description:goal,condition}))});
function unlock() {
  for(const {id,isAchieved} of achievements.list())
    if(!isAchieved && achievements.check(id)) state.unlocked.push(id);
}
function story() {
  const id=[17,18,19,20].find(i=>events.check(i));
  const {description,next}=events.do(id);
  return description+(next?' '+events.do(next).description:'');
}
const btn=(action,label,cls='')=>`<button data-action="${action}" class="${cls}">${label}</button>`;
const row=content=>`<div class="row">${content}</div>`;
const price=()=>l.who===1?'지윤이 방을 얻고 나는 오늘 떠난다.':'내 방을 지키고 지윤은 다른 곳을 찾는다.';
const judge=cards=>read(cards,l.stats[2],worn(5), {middle:active('middle')?.trait, ward:active('ward')?.trait});
const chance = cards => odds(judge(cards), active('risk')?.trait === cards[0]%3);
const signal = cards => omen(chance(cards) + (l.sign - 0.5) * 0.5);
function canSwap() {
  const item = active('swap');
  const enabled = worn(0) || (item && l.original.some(card => need(card) === item.trait));
  return Boolean(enabled && !l.swapped);
}
const verdict=r=>r.ok?'위기 통과 · 남은 기질 '+(r.left.map(i=>traits[i]).join(', ')||'없음'):'위기 실패 · 짐 보관료 발생';
function portrait(person) {
  return `<span aria-hidden="true" class="portrait" style="--portrait:${person.color}"><img alt="" loading="lazy" src="./assets/portraits/${person.portrait}"></span>`;
}
function difficultyBadge(level) {
  return `<span class="difficulty difficulty-${level}">${difficulties[level]}</span>`;
}
const difficultyOptions = [['all','모든 난이도'],...difficulties.map((label,index)=>[index,label])];
function roomScene() {
  const contacts = state.met.slice(-3).map(id => {
    const person = people.find(entry => entry.id === id);
    return btn('person-'+id, `${portrait(person)}<small>${person.name}</small>`, 'contact');
  }).join('');
  const wornCount = state.slots.filter(id => id != null).length;
  return `<section class="life-summary" aria-label="현재 생애">
    <img class="scene-character" src="${lifePortrait(l.age)}" alt="" decoding="async">
    <div><small>${l.age-16}년 차</small><h1>${l.age}세</h1>
    <p>“예순에 열쇠가 네 손으로 돌아온다.”</p></div>
  </section><p class="scene-event">${story()}</p>
  <div class="room-links"><div class="scene-contacts" aria-label="최근 만난 인연">${contacts}</div>
  ${btn('tab2', `장착 아이템 <small>${wornCount}/${slots.length}</small>`, 'loadout-link')}</div>`;
}
function neighborhoodMap(energy) {
  const selected=l.place??'school';
  return `<section class="places-section"><div class="section-title"><h2>우리 동네</h2>${energy}</div>
    <div class="place-map" aria-label="동네 지도">${places.map(place=>
      `<button class="map-pin" data-action="place-${place.id}" type="button" aria-pressed="${selected===place.id}" style="--x:${place.x}%;--y:${place.y}%">
        ${place.name}</button>`).join('')}</div></section>`;
}
const canEditEquipment = () => l.age === 17 && l.phase === 'home' && l.day.actions.length === 0;
const allDailyActions = [...activities, train, repay, ...minigames];
const dailyActions = () => [
  ...activities.filter(action=>action.place===(l.place??'school')),
  ...((l.place??'school')==='garden' && l.age<20 && l.energyCapacity<maxEnergy ? [train] : []),
  ...((l.place??'school')==='workshop' && (l.debt || l.day.actions.includes(repay.id)) ? [repay] : [])
];
function dailyGains(action) {
  const gains = [...action.gains];
  if (action.id === repay.id) {
    if (worn(4)) gains.push(1);
    const recovery = active('recovery');
    if (recovery) gains.push(recovery.trait);
  } else {
    const bonus = active('daily')?.trait;
    if (gains.includes(bonus)) gains.push(bonus);
  }
  return gains;
}
function gainsSummary(gains) {
  return traits.flatMap((trait,index) => {
    const amount = gains.filter(value => value === index).length;
    return amount ? [`${trait} +${amount}`] : [];
  }).join(' · ');
}
function summarizeDay() {
  l.daily=l.day.actions.map(id=>allDailyActions.find(item=>item.id===id).name).join(' · ');
}
function miniChoices() {
  return minigames.map(item => {
    const done=l.day.actions.includes(item.id);
    return `<button type="button" class="mini-option" data-action="mini-start${item.id}" ${canSpend(l.day,item)?'':'disabled'}>
      <span><strong>${item.name}</strong><small>${item.hint}</small></span><small class="action-cost">${done?'완료':'2점'}</small></button>`;
  }).join('');
}
function matchBoard(puzzle) {
  const waiting=puzzle.open.length===2;
  const tiles=puzzle.deck.map((value,index)=>{
    const matched=puzzle.matched.includes(index);
    const opened=puzzle.open.includes(index);
    const [symbol,name]=cards[value];
    const label=matched?`${index+1}번 카드, ${name} 짝 완성`:opened?`${index+1}번 카드, ${name}`:`${index+1}번 카드 뒤집기`;
    return `<button type="button" data-action="mini-flip${index}" class="match-tile ${matched?'matched':opened?'opened':''}"
      aria-label="${label}" ${waiting||matched||opened?'disabled':''}>
      <span aria-hidden="true">${matched||opened?symbol:'✦'}</span></button>`;
  }).join('');
  return `<p>두 장씩 뒤집어 같은 그림의 짝을 전부 찾으세요.</p>
    <div class="mini-score" role="status"><span>완성한 짝 <strong>${puzzle.matched.length/2}/6</strong></span>
    <span>남은 시도 <strong>${puzzle.attempts}</strong></span></div>
    <div class="match-board" aria-label="아르카나 카드 12장">${tiles}</div>
    ${waiting?btn('mini-cover',puzzle.attempts?'카드 다시 덮기':'결과 보기','go'):''}`;
}
function mazeBoard(puzzle) {
  const symbols={'.':'','S':'','L':'✦','E':'⌑','#':''};
  const labels={'.':'길','S':'출발점','L':'등불','E':'출구','#':'벽'};
  const tiles=[...puzzle.board].map((type,index)=>{
    const here=index===puzzle.position;
    const collected=puzzle.lamps.includes(index);
    const style=type==='#'?'wall':type==='E'?'exit':type==='L'&&!collected?'lamp':'path';
    const symbol=here?'●':collected?'':symbols[type];
    const label=here?`현재 위치 · ${labels[type]}`:collected?'수집한 등불':labels[type];
    const move=directions.findIndex((_,direction)=>mazeTarget(puzzle,direction)===index);
    return move>=0
      ? `<button data-action="mini-move${move}" class="maze-tile ${style}" aria-label="${directions[move].name}으로 이동, ${label}">${symbol}</button>`
      : `<span class="maze-tile ${style} ${here?'current':''}" aria-label="${label}">${symbol}</span>`;
  }).join('');
  return `<p>등불 세 개를 모아 출구로 가세요. 벽은 통과할 수 없어요.</p>
    <div class="mini-score" role="status"><span>등불 <strong>${puzzle.lamps.length}/3</strong></span>
    <span>남은 걸음 <strong>${puzzle.moves}</strong></span></div>
    <div class="maze-board" aria-label="등불 미로 7행 7열">${tiles}</div>
    <div class="maze-controls" aria-label="방향 조작">${directions.map(({name,symbol},index)=>
      `<button data-action="mini-move${index}" aria-label="${name}으로 이동" ${mazeTarget(puzzle,index)===null?'disabled':''}>${symbol}</button>`).join('')}</div>`;
}
function puzzleScreen() {
  const puzzle=l.puzzle;
  const title=minigames.find(item=>item.id===puzzle.id).name;
  return `<section class="mini-play"><h1 id="mini-title" tabindex="-1">${title}</h1>
    ${puzzle.id===11?matchBoard(puzzle):mazeBoard(puzzle)}</section>`;
}
function puzzleResult() {
  const { won, name, trait, reward }=l.miniResult;
  return `<section class="mini-play"><h1 id="mini-title" tabindex="-1">${won?'완주':'연습을 마쳤어요'}</h1>
    <article><p>${name}</p><strong>${traits[trait]} +${reward}</strong></article>
    ${btn('mini-continue','일상으로 돌아가기','go')}</section>`;
}
function dailyScreen() {
  const day = l.day;
  const place=places.find(entry=>entry.id===(l.place??'school'));
  const picked = day.actions.length > 0;
  const meter = Array.from({length:l.energyCapacity}, (_, i) =>
    `<span class="${i < day.remaining ? 'filled' : ''}"></span>`).join('');
  const energy = `<div class="energy" role="meter" aria-label="행동력" aria-valuemin="0" aria-valuemax="${l.energyCapacity}" aria-valuenow="${day.remaining}">
    <small>남은 행동력 <strong>${day.remaining}/${l.energyCapacity}</strong></small><span class="energy-pips" aria-hidden="true">${meter}</span></div>`;
  const tile = action => {
    const done = day.actions.includes(action.id);
    const available = canSpend(day, action);
    return `<button type="button" class="daily ${done?'daily-done':''}" data-action="day${action.id}" ${available?'':'disabled'}>
      <strong>${action.name}</strong>
      <small>${action.id===train.id?'다음 해 최대치 +1':gainsSummary(dailyGains(action))}</small>
      <span class="action-cost">${done?'완료':`${action.cost}점`}</span>
    </button>`;
  };
  const actions=dailyActions();
  const group=(items, label) => items.length?`<h3 class="action-group-label">${label}</h3><div class="daily-grid">${items.map(tile).join('')}</div>`:'';
  return neighborhoodMap(energy)+`<section class="daily-panel" aria-label="올해의 일상">
    <div class="daily-heading"><div><h2 class="place-title" tabindex="-1">${place.name}</h2><small>${place.label}</small></div></div>
    ${worn(2)||active('hint')?.trait===need(l.raw[2])?'<small>위기 조건 · '+traits[need(l.raw[2])]+'</small>':''}
    ${group(actions.filter(action=>action.cost===1),'가벼운 행동')}
    ${group(actions.filter(action=>action.cost===2),'집중 행동')}
    <h3 class="action-group-label">미니게임</h3>
    <div class="mini-grid" aria-label="미니게임">${miniChoices()}</div>
    <p class="daily-feedback" role="status">${day.notes.at(-1) ?? '행동을 고른 뒤 올해의 신탁을 읽을 수 있어요.'}</p>
    <button class="go oracle-cta" data-action="prepare-oracle" ${picked?'':'disabled'}>신탁 펼치기
    ${picked && day.remaining ? `<small>남은 행동력 ${day.remaining}점은 소멸해요</small>` : ''}</button>
  </section>`;
}
function room(){
  if(l.phase==='mini') return puzzleScreen();
  if(l.phase==='mini-result') return puzzleResult();
  if(l.phase==='result') return `<h1>${l.age===20?'네 해의 기록':'올해의 기록'}</h1>`+
    (l.age===20?l.log:l.log.slice(-1)).map(x=>`<article>${x}</article>`).join('')+
    btn('next',l.age===20?'새 인생 준비':'다음 해로','go');
  if(l.phase==='cards') {
    const swapping = canSwap();
    return `<h1>올해의 신탁</h1><p>${l.age===19?price():story()}</p>
    <article><small>${swapping ? '장착 효과 · 두 장을 골라 한 번 교환할 수 있어요.' : l.swapped ? '올해의 교환을 사용했어요.' : '카드는 뽑힌 순서로 읽어요. 교환은 아이템을 장착하면 열려요.'}</small></article>
    ${worn(3)?'<small>별의 나침반 · '+names[state.target]+' 보장</small>':''}`+
    row(l.hand.map((id,i)=>{
      const label = `${['시작','갈림길','위기'][i]}<b>${['✧','☽','☀'][id%3]}</b>${names[id]}<small>${i?'필요 '+traits[need(id)]:'자유'}<br>${i===2?'지불':'획득 '+traits[id%3]}</small>`;
      return swapping ? btn('card'+i,label,'arc '+(selected===i?'on':'')) : `<div class="arc locked">${label}</div>`;
    }).join(''))+
    `<article class="omen"><small>수정구의 징조</small><strong>${signal(l.hand)}</strong>
    ${worn(0)&&l.swapped ? '<small>처음 배열 · '+signal(l.original)+'</small>' : ''}</article>`+btn('commit','운명 확정','go');
  }
  const intro=roomScene();
  if(l.phase==='ready') return intro+`<article>${l.daily}</article>`+
    (l.age===19?btn('friend','지윤에게 · 나는 방을 떠난다','go')+btn('owner','집주인에게 · 지윤은 다른 방을 찾는다')+ '<small>상대를 고르면 신탁이 열려요.</small>':btn('open','신탁 펼치기','go'));
  return intro+dailyScreen();
}
const game=document.querySelector('#game');
function peopleBook() {
  const discovered = people.filter(person => state.met.includes(person.id));
  const profile = discovered.find(person => person.id === personId);
  if (profile) return `<h1>${profile.name}</h1><article class="person-profile">
    ${portrait(profile)}${difficultyBadge(profile.difficulty)}<small>${profile.role}</small><p>${profile.note}</p>
    </article>${btn('people-list','인연 도감으로')}`;
  const visiblePeople = (peopleFilter==='met'?discovered:people).filter(person =>
    peopleDifficulty==='all'||String(person.difficulty)===peopleDifficulty);
  return `<h1>인연 도감 <small>${discovered.length} / ${people.length}</small></h1>
    <div class="collection-filters">
    <select data-filter="people" aria-label="인연 보기">${collectionOptions([['met','만난 인연'],['all','전체 인연']],peopleFilter)}</select>
    <select data-filter="peopleDifficulty" aria-label="인연 난이도">${collectionOptions(difficultyOptions,peopleDifficulty)}</select></div>
    ${visiblePeople.length?'':'<article>이 조건에 맞는 인연이 없어요.</article>'}<div class="people-grid">`+
    visiblePeople.map(person => state.met.includes(person.id)
      ? btn('person-'+person.id,`${portrait(person)}<strong>${person.name}</strong><small>${person.role}</small>${difficultyBadge(person.difficulty)}`,'person-tile')
      : `<article class="person-tile undiscovered"><span class="portrait" aria-hidden="true">?</span>${difficultyBadge(person.difficulty)}<small>아직 만나지 못한 인연</small></article>`
    ).join('')+'</div>';
}
function collectionOptions(options, current) {
  return options.map(([value,label]) => `<option value="${value}" ${String(value)===current ? 'selected' : ''}>${label}</option>`).join('');
}
function wardrobeSlots() {
  return `<div class="wardrobe-slots" role="group" aria-label="장착 부위">
    ${slots.map((slot,index)=>{
      const item=equipment[state.slots[index]];
      return `<button type="button" data-action="wardrobe-slot${index}" aria-pressed="${index===wardrobeSlot}">
        <strong>${slot}</strong><small>${item?.name ?? '비어 있음'}</small></button>`;
    }).join('')}
  </div>`;
}
function collection(gear){
  const editable=canEditEquipment();
  const status = item => state.owned.includes(item.id) ? 'owned' : state.unlocked.includes(item.id) ? 'ready' : 'locked';
  const slotFilter=gear?String(wardrobeSlot):gearSlot;
  const statusFilter=gear?wardrobeStatus:gearStatus;
  const filtered = equipment.filter(item =>
    (slotFilter==='all' || String(item.slot)===slotFilter) && (statusFilter==='all' || status(item)===statusFilter) &&
    (gearDifficulty==='all'||String(item.difficulty)===gearDifficulty));
  const equipped=equipment[state.slots[wardrobeSlot]];
  const empty=gear&&statusFilter==='owned'
    ? `<article class="collection-empty"><p>이 부위의 보유 아이템이 없어요.</p>${btn('tab3','업적에서 아이템 찾기')}</article>`
    : '<article class="collection-empty"><p>선택한 조건에 맞는 아이템이 없어요.</p></article>';
  return `<h1>${gear?'아이템함':'업적 도감'} <small>${(gear?state.owned:state.unlocked).length} / ${equipment.length}</small></h1>
    ${gear ? wardrobeSlots()+`<div class="wardrobe-current"><strong>${slots[wardrobeSlot]} · ${equipped?.name ?? '장착한 아이템 없음'}</strong>
      <small>${editable?'새 생애의 첫 행동 전에 장착할 수 있어요.':'장착 변경은 다음 생애 첫 행동 전까지 기다려 주세요.'}</small></div>`
      : '<p>달성한 업적에서 아이템을 수령하세요.</p>'}
    <div class="collection-filters ${gear?'':'relic-filters'}">
      ${gear?'':`<select data-filter="slot" aria-label="아이템 부위">${collectionOptions([['all','모든 부위'],...slots.map((slot,index)=>[index,slot])],gearSlot)}</select>`}
      <select data-filter="${gear?'wardrobeStatus':'status'}" aria-label="아이템 획득 상태">${collectionOptions([['all','전체 아이템'],['owned','보유 아이템'],['ready','수령 가능'],['locked','미달성']],statusFilter)}</select>
      <select data-filter="gearDifficulty" aria-label="아이템 난이도">${collectionOptions(difficultyOptions,gearDifficulty)}</select>
    </div>`+
    (filtered.length?'':empty)+
    filtered.map(({id:i,name,goal,effect,slot,icon,difficulty})=>{
      const owned=state.owned.includes(i);
      let control=owned?'수령 완료':state.unlocked.includes(i)?btn('take'+i,'수령'):'미달성';
      if(gear) control=!owned?'업적에서 획득':editable?btn('wear'+i,worn(i)?'장착 해제':'장착'):worn(i)?'착용 중':'보유';
      if(gear&&i===3&&worn(i)&&editable) control+='<select data-target="card" aria-label="나침반 카드">'+names.map((n,j)=>`<option value="${j}" ${j===state.target?'selected':''}>${n}</option>`).join('')+'</select>';
      return `<article class="gear">
        <img class="${i>=6?'pixel':''}" src="./assets/${icon}" alt="" width="64" height="64" loading="lazy">
        <div>${difficultyBadge(difficulty)} <strong>${slots[slot]} · ${name}</strong>
        <p>${gear?effect:goal}</p><small>${control}</small></div>
      </article>`;
    }).join('');
}
function render(){
  l.energyCapacity ??= startingEnergy;
  l.roll ??= Math.random();
  l.sign ??= Math.random();
  localStorage.setItem(key,JSON.stringify(state));
  document.querySelector('#progress').textContent=(l.age-16)+' / 4년';
  const pending=state.unlocked.some(id=>!state.owned.includes(id));
  const stats = traits.map((trait,index) => `<span><small>${trait}</small><strong>${l.stats[index]}</strong></span>`).join('');
  game.innerHTML=(tab===0&&!l.phase.startsWith('mini')?`<div class="trait-grid" aria-label="기질">${stats}<span><small>인연</small><strong>${state.met.length}/${people.length}</strong></span></div>`:'')+
    (tab===0?room():tab===1?peopleBook():collection(tab===2))+
    '<nav aria-label="게임 메뉴">'+['내 방','인연','아이템함','업적'].map((name, index) =>
      `<button data-action="tab${index}" ${tab === index ? 'class="on" aria-current="page"' : ''}>${name}${index===3&&pending?'<span class="nav-unread" aria-label="수령할 아이템 있음"></span>':''}</button>`
    ).join('')+'</nav>';
}
function restoreTab() {
  tab = currentTab();
  render();
  window.scrollTo(0, 0);
}
window.addEventListener('popstate', restoreTab);
window.tarotAndroidBack = () => {
  if (tab === 0) return false;
  if (history.length > 1) {
    history.back();
  } else {
    history.replaceState(null, '', '#room');
    restoreTab();
  }
  return true;
};
function daily(i){
  if(l.phase !== 'home') return;
  const action = dailyActions().find(item => item.id === i);
  if(!action || !spendEnergy(l.day,action)) return;
  const gains = dailyGains(action);
  if(i!==repay.id) {
    for(const trait of new Set(action.gains)) state.actions[trait]++;
  } else l.debt=false;
  for(const trait of gains) l.stats[trait]++;
  let note = action.note;
  const encounter=encounterByAction[l.age+':'+i];
  if(encounter && !state.met.includes(encounter[0])) {
    meet(encounter[0]);
    note=encounter[1];
  } else {
    const person=discoverFromAction(action.encounterAction ?? i,state.met,state.years,state.endings.length);
    if(person) {
      meet(person.id);
      note+=' '+person.meeting;
    }
  }
  if(l.age===17&&i===0) meet('jiyun');
  if(i===0&&worn(1)) note+=' 다음 인연 · '+(['집주인','지윤과 집주인','지윤','생애 마무리'][l.age-17]);
  if(i===0&&l.previous===0) l.mail=true;
  if(l.age===17&&i===0) l.letter=true;
  if(l.age===18&&i===1) l.promise=true;
  const reward=gainsSummary(gains);
  l.day.notes.push(reward ? note+' '+reward : note);
  summarizeDay();
}
function startMini(id) {
  if(l.phase!=='home') return;
  const specification=minigames.find(item=>item.id===id);
  if(!specification||!spendEnergy(l.day,specification)) return;
  l.puzzle=newPuzzle(id);
  l.phase='mini';
}
function playMini(action,index) {
  if(l.phase!=='mini') return;
  const puzzle=l.puzzle;
  if(puzzle.id===11&&action==='flip') flipCard(puzzle,index);
  if(puzzle.id===11&&action==='cover') concealPair(puzzle);
  if(puzzle.id===12&&action==='move') moveInMaze(puzzle,index);
  if(puzzle.status==='playing') return;
  const {name,trait}=minigames.find(item=>item.id===puzzle.id);
  const won=puzzle.status==='won';
  const reward=won?3:1;
  l.stats[trait]+=reward;
  state.actions[trait]++;
  l.day.notes.push(`${name} ${won?'완주':'연습 완료'} · ${traits[trait]} +${reward}`);
  summarizeDay();
  l.miniResult={won,name,trait,reward};
  delete l.puzzle;
  l.phase='mini-result';
}
function prepareOracle() {
  if(l.phase!=='home'||!l.day.actions.length) return;
  l.original=imprint(l.raw,worn(3)?state.target:null);
  l.hand=[...l.original];
  l.day.remaining=0;
  l.phase=l.age===19?'ready':'cards';
}
function commit(){
  const reading=judge(l.hand);
  const success=l.roll < chance(l.hand);
  const r={...reading, ok:success};
  l.failed=!r.ok;
  l.previous=l.day.actions.includes(0)?0:null;
  state.years++;
  if(!r.ok) l.debt=true;
  const growth=[l.hand[0]%3,...(r.ok?r.left:[])];
  const reward=active('growth')?.trait;
  if(growth.includes(reward)) growth.push(reward);
  growth.forEach(i=>l.stats[i]++);
  let note=l.age===19?price():'';
  if(l.age===19&&l.promise&&l.who===2){
    l.apology=l.stats[1]>=2;
    note+=l.apology?' 절제로 사과 편지를 보냈다.':' 약속을 지키지 못했다.';
  }
  if(l.age===20){
    if(!state.endings.includes(l.who)) state.endings.push(l.who);
    if(l.apology) note+=' 지윤의 답장이 왔다. “편지는 잘 받았어.”';
    if(l.debt) note+=' 보관료가 미납으로 남았다.';
  }
  l.log.push(`<strong>${l.age}세 · ${l.daily}</strong><p>${story()} ${note}</p><small>${verdict(r)} · 성장 ${growth.map(i=>traits[i]+' +1').join(', ')}</small>`);
  l.phase='result';
}
game.onchange=e=>{
  const field = e.target;
  if(field.dataset.filter==='slot') gearSlot=field.value;
  else if(field.dataset.filter==='status') gearStatus=field.value;
  else if(field.dataset.filter==='wardrobeStatus') wardrobeStatus=field.value;
  else if(field.dataset.filter==='gearDifficulty') gearDifficulty=field.value;
  else if(field.dataset.filter==='people') peopleFilter=field.value;
  else if(field.dataset.filter==='peopleDifficulty') peopleDifficulty=field.value;
  else if(field.dataset.target==='card') state.target=Number(field.value);
  else return;
  render();
  const attribute = field.dataset.filter ? 'filter' : 'target';
  game.querySelector(`select[data-${attribute}="${field.dataset[attribute]}"]`)?.focus();
};
function openTab(index) {
  if(tab!==index) history.pushState(null,'','#'+tabs[index]);
  tab=index;
}
game.onclick=e=>{
  const a=e.target.closest('button')?.dataset.action;
  if(!a)return;
  const i=Number(a.match(/\d+$/)?.[0]);
  if(a.startsWith('tab')){
    if(i===1) personId=null;
    openTab(i);
  }
  else if(a.startsWith('person-')){
    personId=a.slice(7);
    openTab(1);
  }
  else if(a==='people-list') personId=null;
  else if(a.startsWith('place-')&&l.phase==='home') {
    const place=places.find(item=>item.id===a.slice(6));
    if(place) l.place=place.id;
  }
  else if(a.startsWith('wardrobe-slot')) {
    wardrobeSlot=i;
    gearDifficulty='all';
  }
  else if(a.startsWith('day')) daily(i);
  else if(a.startsWith('mini-start')) startMini(i);
  else if(a.startsWith('mini-flip')) playMini('flip',i);
  else if(a==='mini-cover') playMini('cover');
  else if(a.startsWith('mini-move')) playMini('move',i);
  else if(a==='mini-continue'&&l.phase==='mini-result') {
    delete l.miniResult;
    l.phase='home';
  }
  else if(a==='prepare-oracle') prepareOracle();
  else if(['friend','owner','open'].includes(a)){
    if(a!=='open') l.who=a==='friend'?1:2;
    l.phase='cards';
  }else if(a.startsWith('card')&&canSwap()){
    if(selected===null) selected=i;
    else if(selected===i) selected=null;
    else {
      [l.hand[selected],l.hand[i]]=[l.hand[i],l.hand[selected]];
      l.swapped=true;
      selected=null;
    }
  }else if(a==='commit'){selected=null;commit()}
  else if(a==='next'){
    if(l.age===20) l=state.life=fresh();
    else {
      l.age++;
      l.raw=draw();
      l.phase='home';
      l.energyCapacity=nextCapacity(l.energyCapacity,l.day);
      l.day=freshDay(l.energyCapacity);
      l.mail=false;
      l.swapped=false;
      l.roll=Math.random();
      l.sign=Math.random();
      discoverYear();
    }
  }else if(a.startsWith('take')&&state.unlocked.includes(i)&&!state.owned.includes(i)) state.owned.push(i);
  else if(a.startsWith('wear')&&canEditEquipment()&&state.owned.includes(i)) {
    state.slots[equipment[i].slot]=worn(i)?null:i;
  }
  unlock();
  render();
  if(a.startsWith('mini-start')||l.phase==='mini-result') game.querySelector('#mini-title')?.focus();
  else if(a==='mini-continue') game.querySelector('.daily-feedback')?.scrollIntoView({block:'center'});
  else if(a.startsWith('mini-flip')||a==='mini-cover') {
    game.querySelector('[data-action="mini-cover"], .match-board button:not(:disabled)')?.focus({preventScroll:true});
  } else if(a.startsWith('mini-move')) {
    game.querySelector(`.maze-controls [data-action="${a}"]:not(:disabled), .maze-controls button:not(:disabled)`)?.focus({preventScroll:true});
  } else if(a.startsWith('place-')) {
    const title=game.querySelector('.place-title');
    title?.focus({preventScroll:true});
    title?.scrollIntoView({block:'nearest'});
  } else if(!/^(wear|take|card|day)/.test(a)) window.scrollTo(0,0);
};
window.addEventListener('keydown',event=>{
  if(tab!==0||l.phase!=='mini'||l.puzzle.id!==12) return;
  const direction=directions.findIndex(({key})=>key===event.key);
  if(direction<0) return;
  event.preventDefault();
  playMini('move',direction);
  unlock();
  render();
  if(l.phase==='mini-result') game.querySelector('#mini-title')?.focus();
});
unlock();
render();
