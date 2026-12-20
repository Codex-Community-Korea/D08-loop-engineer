const endpoint = 'https://api.openai.com/v1/images/edits';
const pngHeader = Buffer.from([137,80,78,71,13,10,26,10]);
const inputLimit = 4 * 1024 * 1024;
const outputLimit = 8 * 1024 * 1024;

export function photoType(bytes) {
  if (bytes.subarray(0,8).equals(pngHeader)) return 'image/png';
  if (bytes[0]===0xff && bytes[1]===0xd8 && bytes[2]===0xff) return 'image/jpeg';
  return null;
}

export async function makePortrait(bytes, {key,model,fetcher=fetch}) {
  const mime=photoType(bytes);
  if (!mime || bytes.length>inputLimit) throw new Error('invalid_photo');
  const form = new FormData();
  form.append('model',model||'gpt-image-2.6-flare');
  form.append('image',new Blob([bytes],{type:mime}),mime==='image/png'?'portrait.png':'portrait.jpg');
  form.append('prompt','Create one square sprite atlas with exactly 4 equal columns and 3 equal rows, 12 separated chest-up portraits of the SAME fictional character based on the submitted reference. Left to right by row: row one ages 0,1,2,3; row two 4,5,10,15; row three 20,25,30,35. At age 0 draw a fully clothed swaddled newborn. Make the four early ages visibly age-appropriate and distinct. Use modest age-appropriate clothing in every cell. Retain recognizable skin tone and expressive facial features while depicting believable gradual aging. Original softly painted visual novel style, same warm window light across the atlas. Each head centered in its own cell with transparent gutters and no overlap. True transparent background, no text, no age numbers, no frames, no extra people. Do not identify the person or infer their real age or personality.');
  form.append('size','1536x1536');
  form.append('quality','medium');
  form.append('background','transparent');
  form.append('output_format','png');
  const response=await fetcher(endpoint,{
    method:'POST',headers:{authorization:'Bearer '+key},body:form,signal:AbortSignal.timeout(105000)
  });
  if(!response.ok) throw new Error('image_service');
  const encoded=(await response.json()).data?.[0]?.b64_json;
  if(typeof encoded!=='string'||encoded.length>Math.ceil(outputLimit/3)*4) throw new Error('image_response');
  const result=Buffer.from(encoded,'base64');
  if(photoType(result)!=='image/png') throw new Error('image_response');
  return result;
}

export function portraitHandler({key,model}={}) {
  let busy=false;
  let recent=[];
  const fail=(response,status,error)=>response.writeHead(status,{'content-type':'application/json; charset=utf-8','cache-control':'no-store'}).end(JSON.stringify({error}));
  return async(request,response)=>{
    if(request.method!=='POST') return fail(response,405,'method_not_allowed');
    if(!key) return fail(response,503,'missing_api_key');
    const mime=request.headers['content-type'];
    if(!['image/png','image/jpeg'].includes(mime)) return fail(response,415,'invalid_photo');
    if(Number(request.headers['content-length'])>inputLimit) return fail(response,413,'photo_too_large');
    const parts=[];
    let size=0;
    let oversized=false;
    try {
      for await(const chunk of request){
        size+=chunk.length;
        if(size<=inputLimit) parts.push(chunk);
        else oversized=true;
      }
    } catch { return; }
    if(oversized) return fail(response,413,'photo_too_large');
    const bytes=Buffer.concat(parts);
    if(photoType(bytes)!==mime) return fail(response,415,'invalid_photo');
    const now=Date.now();
    recent=recent.filter(time=>time>now-60000);
    if(busy||recent.length>=2) return fail(response,429,'image_limit');
    recent.push(now);
    busy=true;
    try {
      const output=await makePortrait(bytes,{key,model});
      response.writeHead(200,{'content-type':'image/png','cache-control':'no-store'}).end(output);
    } catch {
      fail(response,502,'image_service');
    } finally {
      busy=false;
    }
  };
}
