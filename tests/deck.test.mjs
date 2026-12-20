import test from 'node:test';
import assert from 'node:assert/strict';
import {imprint,read,draw,odds,omen} from '../web/deck.mjs';
import {equipment} from '../web/relics.mjs';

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
