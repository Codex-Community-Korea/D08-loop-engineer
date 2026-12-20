import Events from './vendor/lifeRestart/src/modules/event.js';
import Achievements from './vendor/lifeRestart/src/modules/achievement.js';
import {checkCondition} from './vendor/lifeRestart/src/functions/condition.js';
import {draw, imprint, read, names, traits, need, odds, omen} from './deck.mjs';
import {equipment, slots} from './relics.mjs';
import {people, encounterByAction} from './people.mjs';

const key = 'tarot-room-v1';
const fresh = () => ({age:17, stats:[0,0,0], log:[], phase:'home', raw:draw()});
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
let gearSlot = 'all', gearStatus = 'all', personId = null;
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
const actions=['편지 읽기','약속 지키기','문 두드리기'];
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
  return `<span aria-hidden="true" class="portrait" style="--portrait:${person.color}">${person.mark}</span>`;
}
function roomScene() {
  const contacts = state.met.slice(-4).map(id => {
    const person = people.find(entry => entry.id === id);
    return btn('person-'+id, `${portrait(person)}<small>${person.name}</small>`, 'contact');
  }).join('');
  const loadout = state.slots.map((id, index) => {
    const item = equipment[id];
    const label = !item ? slots[index]+' · 빈 슬롯' : item.name;
    const icon = item ? `<img alt="" src="./assets/${item.icon}" width="21" height="21">` : '<span aria-hidden="true">◇</span>';
    return btn('tab2', `${icon}<span>${label}</span>`, 'slot-chip');
  }).join('');
  return `<section class="sky" aria-label="푸른 문의 방">
    <div class="scene-age">${l.age}세 <span>· ${l.age-16}년 차</span></div>
    <div class="scene-contacts" aria-label="만난 인연">${contacts}</div>
    <div class="scene-slots" aria-label="장착 유품">${loadout}</div>
    <p>“예순에 열쇠가 네 손으로 돌아온다.”</p>
  </section><p class="scene-event">${story()}</p>`;
}
function room(){
  if(l.phase==='result') return `<h1>${l.age===20?'네 해의 기록':'올해의 기록'}</h1>`+
    (l.age===20?l.log:l.log.slice(-1)).map(x=>`<article>${x}</article>`).join('')+
    btn('next',l.age===20?'새 인생 준비':'다음 해로','go');
  if(l.phase==='cards') {
    const swapping = canSwap();
    return `<h1>올해의 신탁</h1><p>${l.age===19?price():story()}</p>
    <article><small>${swapping ? '장착 효과 · 두 장을 골라 한 번 교환할 수 있어요.' : l.swapped ? '올해의 교환을 사용했어요.' : '카드는 뽑힌 순서로 읽어요. 교환은 유품을 장착하면 열려요.'}</small></article>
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
    (l.age===19?btn('friend','지윤에게 · 나는 방을 떠난다','go')+btn('owner','집주인에게 · 지윤은 다른 방을 찾는다')+ '<small>상대를 고르면 신탁이 열려요.</small>':btn('open','✦ 올해의 신탁 펼치기','go'));
  return intro+'<div class="daily-heading"><h1>올해의 일상</h1><small>행동 1 / 1</small></div>'+
    (worn(2)||active('hint')?.trait===need(l.raw[2])?'<small>위기 조건 · '+traits[need(l.raw[2])]+'</small>':'')+
    '<div class="daily-grid">'+actions.map((a,i)=>btn('day'+i,`<b>${['✉','☾','⚿'][i]}</b>${a}<small>${traits[i]} +${active('daily')?.trait===i ? 2 : 1}</small>`,'daily')).join('')+'</div>'+
    (l.debt?btn('day3','보관료 갚기 · 절제 +'+(worn(4)?2:1)):'');
}
const game=document.querySelector('#game');
function peopleBook() {
  const discovered = people.filter(person => state.met.includes(person.id));
  const profile = discovered.find(person => person.id === personId);
  if (profile) return `<h1>${profile.name}</h1><article class="person-profile">
    ${portrait(profile)}<small>${profile.role}</small><p>${profile.note}</p>
    </article>${btn('people-list','인연 도감으로')}`;
  return `<h1>인연 도감 <small>${discovered.length} / ${people.length}</small></h1><div class="people-grid">`+
    people.map(person => state.met.includes(person.id)
      ? btn('person-'+person.id,`${portrait(person)}<strong>${person.name}</strong><small>${person.role}</small>`,'person-tile')
      : '<article class="person-tile undiscovered"><span class="portrait" aria-hidden="true">?</span><small>아직 만나지 못한 인연</small></article>'
    ).join('')+'</div>';
}
function collectionOptions(options, current) {
  return options.map(([value,label]) => `<option value="${value}" ${String(value)===current ? 'selected' : ''}>${label}</option>`).join('');
}
function collection(gear){
  const editable=l.age===17&&l.phase==='home';
  const status = item => state.owned.includes(item.id) ? 'owned' : state.unlocked.includes(item.id) ? 'ready' : 'locked';
  const filtered = equipment.filter(item =>
    (gearSlot==='all' || String(item.slot)===gearSlot) && (gearStatus==='all' || status(item)===gearStatus));
  return `<h1>${gear?'유품함':'업적 도감'} <small>${(gear?state.owned:state.unlocked).length} / ${equipment.length}</small></h1>
    <p>${gear?'첫 일상 전에 부위별로 하나씩 장착할 수 있어요.':'달성한 업적에서 유품을 수령하세요.'}</p>
    <div class="collection-filters">
      <select data-filter="slot" aria-label="유품 부위">${collectionOptions([['all','모든 부위'],...slots.map((slot,index)=>[index,slot])],gearSlot)}</select>
      <select data-filter="status" aria-label="유품 획득 상태">${collectionOptions([['all','모든 상태'],['owned','보유'],['ready','수령 가능'],['locked','미달성']],gearStatus)}</select>
    </div>`+
    (filtered.length?'':'<article>이 조건에 맞는 유품이 없어요.</article>')+
    filtered.map(({id:i,name,goal,effect,slot,icon})=>{
      const owned=state.owned.includes(i);
      let control=owned?'수령 완료':state.unlocked.includes(i)?btn('take'+i,'수령'):'미달성';
      if(gear) control=!owned?'업적에서 획득':editable?btn('wear'+i,worn(i)?'장착 해제':'장착'):worn(i)?'착용 중':'보유';
      if(gear&&i===3&&worn(i)&&editable) control+='<select data-target="card" aria-label="나침반 카드">'+names.map((n,j)=>`<option value="${j}" ${j===state.target?'selected':''}>${n}</option>`).join('')+'</select>';
      return `<article class="gear">
        <img class="${i>=6?'pixel':''}" src="./assets/${icon}" alt="" width="64" height="64" loading="lazy">
        <div><strong>${slots[slot]} · ${name}</strong>
        <p>${gear?effect:goal}</p><small>${control}</small></div>
      </article>`;
    }).join('');
}
function render(){
  l.roll ??= Math.random();
  l.sign ??= Math.random();
  localStorage.setItem(key,JSON.stringify(state));
  document.querySelector('#progress').textContent=(l.age-16)+' / 4년';
  const pending=state.unlocked.some(id=>!state.owned.includes(id));
  const stats = traits.map((trait,index) => `<span><small>${trait}</small><strong>${l.stats[index]}</strong></span>`).join('');
  game.innerHTML=`<div class="trait-grid" aria-label="기질">${stats}<span><small>인연</small><strong>${state.met.length}/${people.length}</strong></span></div>`+
    (tab===0?room():tab===1?peopleBook():collection(tab===2))+
    '<nav aria-label="게임 메뉴">'+['내 방','인연','유품함',pending?'업적 ●':'업적'].map((name, index) =>
      `<button data-action="tab${index}" ${tab === index ? 'class="on" aria-current="page"' : ''}><b aria-hidden="true">${['⌂','♧','◇','✦'][index]}</b>${name}</button>`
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
  const t=i===3?1:i;
  const amount=1 + Number(i===3 ? worn(4) : active('daily')?.trait===i);
  if (i<3) state.actions[i]++;
  l.stats[t]+=amount;
  l.daily=(actions[i]||'보관료 갚기')+' · '+traits[t]+' +'+amount;
  if(i===3) l.debt=false;
  if(i===3 && active('recovery')) {
    const {trait} = active('recovery');
    l.stats[trait]++;
    l.daily+=' · '+traits[trait]+' +1';
  }
  const encounter=encounterByAction[l.age+':'+i];
  if(encounter) {
    meet(encounter[0]);
    l.daily+=' · '+encounter[1];
  }
  if(l.age===17&&i===0) meet('jiyun');
  if(i===0&&worn(1)) l.daily+=' · 다음 인연 '+(['집주인','지윤과 집주인','지윤','생애 마무리'][l.age-17]);
  l.mail=i===0&&l.previous===0;
  l.previous=i;
  if(l.age===17) l.letter=i===0;
  if(l.age===18) l.promise=i===1;
  l.original=imprint(l.raw,worn(3)?state.target:null);
  l.hand=[...l.original];
  l.phase='ready';
}
function commit(){
  const reading=judge(l.hand);
  const success=l.roll < chance(l.hand);
  const r={...reading, ok:success};
  l.failed=!r.ok;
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
  else if(a.startsWith('day')) daily(i);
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
      l.swapped=false;
      l.roll=Math.random();
      l.sign=Math.random();
      discoverYear();
    }
  }else if(a.startsWith('take')&&state.unlocked.includes(i)&&!state.owned.includes(i)) state.owned.push(i);
  else if(a.startsWith('wear')&&l.age===17&&l.phase==='home'&&state.owned.includes(i)) {
    state.slots[equipment[i].slot]=worn(i)?null:i;
  }
  unlock();
  render();
  if(!/^(wear|take|card)/.test(a)) window.scrollTo(0,0);
};
unlock();
render();
