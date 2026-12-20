import test from 'node:test';
import assert from 'node:assert/strict';
import {imprint,read,draw} from '../web/deck.mjs';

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
