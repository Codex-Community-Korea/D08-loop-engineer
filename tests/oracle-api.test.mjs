import test from 'node:test';
import assert from 'node:assert/strict';
import {generateOracleNote,oracleInput} from '../oracle-api.mjs';
import {makePortrait,photoType} from '../portrait-api.mjs';

const event={
  age:11,topic:'bonds',cards:['달','별','태양'],route:'',success:true,
  previous:{age:1,cards:['탑','힘','연인'],note:'가족과의 관계가 첫 기억을 만든다.'}
};

test('같은 운의 이전 카드와 해설을 새 카드와 함께 보내고 외부 데이터를 버린다',async()=>{
  assert.deepEqual(oracleInput({...event,face:'ignored'}),event);
  assert.equal(oracleInput({...event,previous:{...event.previous,age:21}}),null);
  assert.equal(oracleInput({...event,age:2}),null);
  let request;
  const response=await generateOracleNote(event,{
    key:'test-only', fetcher:async(url,options)=>{
      request={url,body:JSON.parse(options.body)};
      return Response.json({status:'completed',output:[{type:'message',content:[{type:'output_text',text:'기억했던 약속을 오늘도 지킨다.'}]}]});
    }
  });
  assert.equal(request.url,'https://api.openai.com/v1/responses');
  assert.equal(request.body.store,false);
  const [words,image]=request.body.input[0].content;
  assert.deepEqual(JSON.parse(words.text),event);
  assert.match(image.image_url,/^data:image\/webp;base64,/);
  assert.equal(response.source,'openai');
  assert.equal((await generateOracleNote(event)).source,'local');
});

test('개인 초상은 사진 한 장으로 하나의 연령 아틀라스를 요청한다',async()=>{
  const photo=Buffer.from([0xff,0xd8,0xff,0,1,2]);
  const atlas=Buffer.from([137,80,78,71,13,10,26,10,0]);
  assert.equal(photoType(photo),'image/jpeg');
  const output=await makePortrait(photo,{key:'test-only',fetcher:async(url,options)=>{
    assert.equal(url,'https://api.openai.com/v1/images/edits');
    assert.equal(options.body.getAll('image').length,1);
    assert.match(options.body.get('prompt'),/0,1,2,3.*4,5,10,15/);
    return Response.json({data:[{b64_json:atlas.toString('base64')}]});
  }});
  assert.deepEqual(output,atlas);
  await assert.rejects(makePortrait(Buffer.from('not an image'),{key:'test-only'}),/invalid_photo/);
});
