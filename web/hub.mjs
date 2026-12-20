import Events from './vendor/lifeRestart/src/modules/event.js';
import Achievements from './vendor/lifeRestart/src/modules/achievement.js';
import {checkCondition} from './vendor/lifeRestart/src/functions/condition.js';
import {draw, imprint, read, names, traits, need} from './deck.mjs';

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
const tabs = ['room', 'people', 'equipment', 'achievements'];
const currentTab = () => Math.max(0, tabs.indexOf(location.hash.slice(1)));
let l = state.life, tab=currentTab(), selected=null;
const worn = i => state.slots.includes(i);
const equipment = [
  ['기워 붙인 외투','실패할 배열을 바꿔 성공','처음 배열의 결과도 표시','FIX=1'],
  ['우편배달부 코트','두 해 연속 편지 읽기','편지를 읽으면 다음 인물 공개','MAIL=1'],
  ['수정 펜던트','관찰 3 달성','일상 전에 마지막 카드 조건 공개','OBS>=3'],
  ['전설 · 별의 나침반','두 사람의 후일담 모두 보기','지정한 카드가 매년 등장','END>=2'],
  ['액땜 부적','첫 신탁 실패','수습 일상 보상 두 배','FAIL=1'],
  ['약속의 브로치','18세에 약속하고 지윤에게 열쇠 전달','가운데 절제 조건 자동 충족','PROMISE=1&WHO=1']
];
const system = {
  clone:value=>structuredClone(value), Module:{PROPERTY:'properties'},
  request:()=>({TYPES:{ACHV:'ACHV'},get:()=>state.unlocked.map(id=>[id])}),
  check:condition=>checkCondition({get:k=>({
    AGE:l.age, WHO:l.who||0, PROMISE:+!!l.promise, LETTER:+!!l.letter,
    FIX:+!!l.fixed, MAIL:+!!l.mail, OBS:l.stats[0], END:state.endings.length,
    FAIL:+!!l.failed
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
achievements.initial({achievements:equipment.map(([name,description,,condition],id)=>({id,name,description,condition}))});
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
const judge=cards=>read(cards,l.stats[2],worn(5));
const verdict=r=>r.ok?'위기 통과 · 남은 기질 '+(r.left.map(i=>traits[i]).join(', ')||'없음'):'위기 실패 · 짐 보관료 발생';
function room(){
  if(l.phase==='result') return `<h1>${l.age===20?'네 해의 기록':'올해의 기록'}</h1>`+
    (l.age===20?l.log:l.log.slice(-1)).map(x=>`<article>${x}</article>`).join('')+
    btn('next',l.age===20?'새 인생 준비':'다음 해로','go');
  if(l.phase==='cards') {
    const r=judge(l.hand);
    return `<h1>올해의 신탁</h1><p>${l.age===19?price():story()}</p>
    <article><small>첫 장의 기질을 얻고 가운데 조건이 맞으면 하나 더 얻어요. 마지막 조건을 지불하세요. 두 장을 눌러 순서를 바꿔요.</small></article>
    ${worn(3)?'<small>별의 나침반 · '+names[state.target]+' 보장</small>':''}`+
    row(l.hand.map((id,i)=>btn('card'+i,`${['시작','갈림길','위기'][i]}<b>${['✧','☽','☀'][id%3]}</b>${names[id]}<small>${i?'필요 '+traits[need(id)]:'자유'}<br>${i===2?'지불':'획득 '+traits[id%3]}</small>`,'arc '+(selected===i?'on':''))).join(''))+
    `<article>${worn(0)?'<small>첫 배열 · '+verdict(judge(l.original))+'</small>':''}
    <strong>${verdict(r)}</strong><small>${r.rescue?'용기 2로 보완 ':''}${r.assisted?'브로치 발동':''}
    ${l.stats[0]>=2&&!r.ok?'관찰 · '+(l.age===20?'미납으로 남아요':'다음 해 수습하려면 일상 1회 필요'):''}</small></article>`+btn('commit','운명 확정','go');
  }
  const intro=`<article class="sky"><p>“예순에 열쇠가 네 손으로 돌아온다.”</p></article><p>${story()}</p>`;
  if(l.phase==='ready') return intro+`<article>${l.daily}</article>`+
    (l.age===19?btn('friend','지윤에게 · 나는 방을 떠난다','go')+btn('owner','집주인에게 · 지윤은 다른 방을 찾는다')+ '<small>상대를 고르면 신탁이 열려요.</small>':btn('open','✦ 올해의 신탁 펼치기','go'));
  return intro+'<h1>올해의 일상</h1><small>한 가지를 고르면 올해의 신탁이 열려요.</small>'+
    (worn(2)?'<strong>수정 펜던트 · 위기 조건 '+traits[need(l.raw[2])]+'</strong>':'')+
    row(actions.map((a,i)=>btn('day'+i,`<b>${['✉','☾','⚿'][i]}</b>${a}<small>${traits[i]} +1</small>`,'daily')).join(''))+
    (l.debt?btn('day3','보관료 갚기 · 절제 +'+(worn(4)?2:1)):'');
}
const game=document.querySelector('#game');
function collection(gear){
  const editable=l.age===17&&l.phase==='home';
  return '<h1>'+(gear?'유품함':'업적 도감')+'</h1><p>첫 일상 전에 부위별 하나씩 장착할 수 있어요.</p>'+
    equipment.map(([name,goal,effect],i)=>{
      const owned=state.owned.includes(i);
      let control=owned?'수령 완료':state.unlocked.includes(i)?btn('take'+i,'수령'):'미달성';
      if(gear) control=!owned?'업적에서 획득':editable?btn('wear'+i,worn(i)?'장착 해제':'장착'):worn(i)?'착용 중':'보유';
      if(gear&&i===3&&worn(i)&&editable) control+='<select aria-label="나침반 카드">'+names.map((n,j)=>`<option value="${j}" ${j===state.target?'selected':''}>${n}</option>`).join('')+'</select>';
      return `<article class="gear">
        <img src="./assets/gear-${i}.webp" alt="" width="64" height="64" loading="lazy">
        <div><strong>${['옷','목걸이','부적'][i>>1]} · ${name}</strong>
        <p>${gear?effect:goal}</p><small>${control}</small></div>
      </article>`;
    }).join('');
}
function render(){
  localStorage.setItem(key,JSON.stringify(state));
  document.querySelector('#progress').textContent=l.age+'세 · '+(l.age-16)+' / 4년';
  const pending=state.unlocked.some(id=>!state.owned.includes(id));
  const history='<h1>인연의 기록</h1>'+[...l.log,story()].map(x=>'<article>'+x+'</article>').join('');
  game.innerHTML=row(traits.map((t,i)=>`<span>${t} <strong>${l.stats[i]}</strong></span>`).join(''))+
    (tab===0?room():tab===1?history:collection(tab===2))+
    '<nav aria-label="게임 메뉴">'+['내 방','인연','유품함',pending?'업적 ●':'업적'].map((name, index) =>
      `<button data-action="tab${index}" ${tab === index ? 'class="on" aria-current="page"' : ''}>${name}</button>`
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
  const t=i===3?1:i, amount=i===3&&worn(4)?2:1;
  l.stats[t]+=amount;
  l.daily=(actions[i]||'보관료 갚기')+' · '+traits[t]+' +'+amount;
  if(i===3) l.debt=false;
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
  const r=judge(l.hand);
  l.fixed=!judge(l.original).ok&&r.ok;
  l.failed=!r.ok;
  if(!r.ok) l.debt=true;
  const growth=[l.hand[0]%3,...(r.ok?r.left:[])];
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
game.onchange=e=>{state.target=Number(e.target.value); render()};
game.onclick=e=>{
  const a=e.target.closest('button')?.dataset.action;
  if(!a)return;
  const i=Number(a.at(-1));
  if(a.startsWith('tab')){
    if (tab !== i) history.pushState(null, '', '#' + tabs[i]);
    tab = i;
  }
  else if(a.startsWith('day')) daily(i);
  else if(['friend','owner','open'].includes(a)){
    if(a!=='open') l.who=a==='friend'?1:2;
    l.phase='cards';
  }else if(a.startsWith('card')){
    if(selected===null) selected=i;
    else {
      [l.hand[selected],l.hand[i]]=[l.hand[i],l.hand[selected]];
      selected=null;
    }
  }else if(a==='commit'){selected=null;commit()}
  else if(a==='next'){
    if(l.age===20) l=state.life=fresh();
    else {l.age++;l.raw=draw();l.phase='home'}
  }else if(a.startsWith('take')) state.owned.push(i);
  else if(a.startsWith('wear')) state.slots[i>>1]=worn(i)?null:i;
  unlock();
  render();
  if(!/^(wear|take|card)/.test(a)) window.scrollTo(0,0);
};
render();
