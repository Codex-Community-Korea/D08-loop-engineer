export const minigames = [
  { id:11, cost:2, name:'아르카나 짝맞추기', hint:'카드 12장 · 관찰', trait:0 },
  { id:12, cost:2, name:'등불 미로', hint:'등불 3개 · 절제', trait:1 }
];

export const cards = [
  ['☾','달'], ['✦','별'], ['☀','태양'], ['◇','수정'], ['⊕','세계'], ['⌂','탑']
];
const boards = [
  ['S..#..E','.#...#.','...L...','##.#.#.','L..#...','.#...#L','.......'],
  ['S..#...','##.#.#L','L....#.','.#.#...','...##.#','.L....#','..#...E']
];
export const directions = [
  { name:'위', key:'ArrowUp', symbol:'↑', row:-1, col:0 },
  { name:'왼쪽', key:'ArrowLeft', symbol:'←', row:0, col:-1 },
  { name:'아래', key:'ArrowDown', symbol:'↓', row:1, col:0 },
  { name:'오른쪽', key:'ArrowRight', symbol:'→', row:0, col:1 }
];
export const mazeSize = 7;

function shuffled(values, random) {
  const result=[...values];
  for(let index=result.length-1;index>0;index--) {
    const target=Math.floor(random()*(index+1));
    [result[index],result[target]]=[result[target],result[index]];
  }
  return result;
}

function mazeBoard(random) {
  const source=boards[Math.floor(random()*boards.length)];
  const flipRows=random()<.5;
  const flipCols=random()<.5;
  const rows=flipRows?[...source].reverse():source;
  return rows.map(row=>flipCols?[...row].reverse().join(''):row).join('');
}

export function newPuzzle(id, random = Math.random) {
  if(id===11) {
    const values=cards.map((_,index)=>index);
    return {id, deck:shuffled([...values,...values],random), open:[], matched:[], attempts:11, status:'playing'};
  }
  const board=mazeBoard(random);
  return {id, board, position:board.indexOf('S'), lamps:[], moves:30, status:'playing'};
}

export function flipCard(game, index) {
  if(game.status!=='playing'||!Number.isInteger(index)||index<0||index>=game.deck.length||
    game.open.length===2||game.open.includes(index)||game.matched.includes(index)) return false;
  game.open.push(index);
  if(game.open.length<2) return true;

  game.attempts--;
  const [first,second]=game.open;
  if(game.deck[first]===game.deck[second]) {
    game.matched.push(first,second);
    game.open=[];
    if(game.matched.length===game.deck.length) game.status='won';
    else if(game.attempts===0) game.status='lost';
  }
  return true;
}

export function concealPair(game) {
  if(game.status!=='playing'||game.open.length!==2) return false;
  game.open=[];
  if(game.attempts===0) game.status='lost';
  return true;
}

export function mazeTarget(game, index) {
  const direction=directions[index];
  if(!direction||game.status!=='playing') return null;
  const row=Math.floor(game.position/mazeSize)+direction.row;
  const col=game.position%mazeSize+direction.col;
  if(row<0||row>=mazeSize||col<0||col>=mazeSize) return null;
  const destination=row*mazeSize+col;
  return game.board[destination]==='#'?null:destination;
}

export function moveInMaze(game, index) {
  const target=mazeTarget(game,index);
  if(target===null) return false;
  game.position=target;
  game.moves--;
  if(game.board[target]==='L'&&!game.lamps.includes(target)) game.lamps.push(target);
  if(game.board[target]==='E'&&game.lamps.length===3) game.status='won';
  else if(game.moves===0) game.status='lost';
  return true;
}
