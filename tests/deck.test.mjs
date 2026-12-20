import test from 'node:test';
import assert from 'node:assert/strict';
import {imprint,read,draw,odds,omen} from '../web/deck.mjs';
import {equipment} from '../web/relics.mjs';
import {activities,freshDay,restoreDay,spendEnergy,train,nextCapacity} from '../web/dailies.mjs';
import {people,discoverFromAction} from '../web/people.mjs';
import {newPuzzle,answerPuzzle} from '../web/minigames.mjs';
import {lifePortrait} from '../web/life-portraits.mjs';

test('나침반은 원본을 보존하고 지정한 카드가 없을 때만 교체한다',()=>{
  const hand=draw();
  assert.equal(new Set(hand).size,3);
  const original=[...hand];
  for(let i=0;i<24;i++){
    const result=imprint(hand,i);
    assert.equal(new Set(result).size,3);
    assert.ok(result.includes(i));
    if(hand.includes(i)) assert.deepEqual(result,original);
  }
  assert.deepEqual(hand,original);
});

test('용기 보완과 약속의 브로치는 각 조건에서만 발동한다',()=>{
  assert.equal(read([0,1,2],1,false).ok,false);
  assert.equal(read([0,1,2],2,false).rescue,true);
  assert.equal(read([0,1,3],0,false).ok,false);
  assert.equal(read([0,1,3],0,true).ok,true);
});

test('카드 조건과 유품은 성공률을 바꾸고 결과를 보장하지 않는다',()=>{
  const unassisted=read([0,1,3],0,false);
  const supported=read([0,1,3],0,false,{middle:1});
  assert.equal(unassisted.ok,false);
  assert.equal(supported.ok,true);
  assert.ok(odds(unassisted)>0);
  assert.ok(odds(supported)>odds(unassisted));
  assert.ok(odds(supported,true)<1);
  assert.doesNotMatch(omen(odds(supported)),/\d|성공|실패/);
});

test('유품 100종은 저장 호환 ID와 서로 다른 이름을 사용한다',()=>{
  assert.equal(equipment.length,100);
  assert.deepEqual(equipment.map(({id})=>id),Array.from({length:100},(_,i)=>i));
  assert.equal(new Set(equipment.map(({name})=>name)).size,100);
  assert.equal(equipment[3].name,'전설 · 별의 나침반');
  assert.ok(equipment.slice(6).every(({age,trait,kind})=>age>=17&&age<=20&&trait>=0&&trait<=2&&kind));
});

test('행동력은 중복 선택과 비용 초과를 막고 구버전 신탁 진행을 복구한다',()=>{
  const day=freshDay();
  assert.equal(activities.length,9);
  assert.ok(spendEnergy(day,activities[3]));
  assert.equal(day.remaining,1);
  assert.equal(spendEnergy(day,activities[4]),false);
  assert.ok(spendEnergy(day,activities[0]));
  assert.equal(day.remaining,0);
  assert.equal(spendEnergy({...day, remaining:2},activities[0]),false);
  assert.deepEqual(restoreDay({phase:'ready',previous:1,daily:'기록'}),{remaining:0,actions:[1],notes:['기록']});
});

test('체력 단련은 다음 해 행동력만 올리고 최대치는 6점이다',()=>{
  const day=freshDay(5);
  assert.ok(spendEnergy(day,train));
  assert.equal(day.remaining,3);
  assert.equal(nextCapacity(5,day),6);
  assert.equal(nextCapacity(6,day),6);
  assert.equal(nextCapacity(5,freshDay(5)),5);
});

test('인연 100명은 모두 고유하고 다시 방문할 때 새 인연을 만난다',()=>{
  assert.equal(people.length,100);
  for(const field of ['id','name','portrait']) assert.equal(new Set(people.map(person=>person[field])).size,100);
  for(const activity of activities) {
    const first=discoverFromAction(activity.id,[]);
    assert.ok(first);
    assert.notEqual(discoverFromAction(activity.id,[first.id]).id,first.id);
    assert.equal(discoverFromAction(activity.id,people.map(person=>person.id)),undefined);
  }
});

test('두 도감은 난이도 50/30/20이며 인연 발견에는 진행 조건이 있다',()=>{
  const distribution=(rows)=>[0,1,2].map(level=>rows.filter(item=>item.difficulty===level).length);
  assert.deepEqual(distribution(people),[50,30,20]);
  assert.deepEqual(distribution(equipment),[50,30,20]);
  const easy=people.filter(person=>person.difficulty===0).map(person=>person.id);
  const regular=people.filter(person=>person.difficulty<2).map(person=>person.id);
  assert.equal(discoverFromAction(0,easy,3,0),undefined);
  assert.equal(discoverFromAction(0,easy,4,0).difficulty,1);
  assert.equal(discoverFromAction(0,regular,12,0),undefined);
  assert.equal(discoverFromAction(0,regular,12,1).difficulty,2);
});

test('카드 기억과 균형 저울은 저장된 문제로 판정한다',()=>{
  const memory=newPuzzle(11,()=>0);
  assert.equal(answerPuzzle(memory,memory.solution[0]),null);
  assert.equal(memory.choices.length,0);
  memory.step='answer';
  assert.deepEqual(memory.solution.map(index=>answerPuzzle(memory,index)),[null,null,true]);
  const scale=newPuzzle(12,()=>0);
  const first=scale.options.findIndex((weight,index)=>
    scale.options.some((second,other)=>other!==index&&weight+second===scale.target));
  const second=scale.options.findIndex((weight,index)=>index!==first&&weight+scale.options[first]===scale.target);
  assert.equal(answerPuzzle(scale,first),null);
  assert.equal(answerPuzzle(scale,first),null);
  assert.equal(answerPuzzle(scale,second),true);
});

test('생애 초상은 4년판의 성인 전환과 압축 생애의 연령대에 맞춰 바뀐다',()=>{
  assert.match(lifePortrait(0), /age-00\.webp$/);
  assert.match(lifePortrait(7), /age-07\.webp$/);
  assert.match(lifePortrait(13), /age-13\.webp$/);
  assert.equal(lifePortrait(17),lifePortrait(19));
  assert.match(lifePortrait(20), /age-20\.webp$/);
  assert.match(lifePortrait(42), /age-38\.webp$/);
  assert.match(lifePortrait(60), /age-58\.webp$/);
});
