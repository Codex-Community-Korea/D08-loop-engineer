export const minigames = [
  { id:11, cost:2, name:'카드 기억', icon:'▥', trait:0 },
  { id:12, cost:2, name:'균형 저울', icon:'⚖', trait:1 }
];

export const marks = ['☾', '✦', '☀', '◇'];

function shuffled(values, random) {
  const result=[...values];
  for(let index=result.length-1;index>0;index--) {
    const target=Math.floor(random()*(index+1));
    [result[index],result[target]]=[result[target],result[index]];
  }
  return result;
}

export function newPuzzle(id, random = Math.random) {
  if(id===11) return {id, step:'memorize', solution:shuffled([0,1,2,3],random).slice(0,3), choices:[]};
  const options=shuffled([1,2,4,7],random);
  const pair=shuffled([0,1,2,3],random).slice(0,2);
  return {id,step:'answer',options,target:options[pair[0]]+options[pair[1]],choices:[]};
}

export function answerPuzzle(puzzle, index) {
  if(puzzle.step!=='answer'||index<0||index>3||!Number.isInteger(index)) return null;
  if(puzzle.id===12&&puzzle.choices.includes(index)) return null;
  puzzle.choices.push(index);
  if(puzzle.id===11) {
    if(puzzle.choices.length<3) return null;
    return puzzle.solution.every((value,position)=>puzzle.choices[position]===value);
  }
  if(puzzle.choices.length<2) return null;
  return puzzle.choices.reduce((sum,choice)=>sum+puzzle.options[choice],0)===puzzle.target;
}
