const storyPeople = [
  { id:'jiyun', name:'지윤', mark:'윤', color:'#ae686e', role:'오래된 친구', note:'푸른 문 아래 편지를 남긴 친구. 열쇠를 누구에게 건네느냐에 따라 지윤이 머무는 곳이 달라진다.' },
  { id:'owner', name:'한정우', mark:'한', color:'#9d794e', role:'집주인', note:'계약 만료일을 알려 준 집주인. 푸른 문의 열쇠를 맡기면 지금 사는 방을 지킬 수 있다.' },
  { id:'neighbor', name:'강미라', mark:'미', color:'#687b56', role:'옆집 이웃', note:'17세에 문을 두드리면 만난다. 밤에 돌아오는 사람을 위해 복도 불을 남겨 둔다.' },
  { id:'tea', name:'박다은', mark:'다', color:'#78698e', role:'찻집 주인', note:'18세에 지윤과 약속을 지키러 간 찻집의 주인. 비 오는 날 창가 자리를 내주었다.' },
  { id:'courier', name:'이서준', mark:'준', color:'#537d84', role:'동네 배달원', note:'20세에 문을 두드리면 만난다. 새 주소로 보낼 이삿짐을 챙겨 준다.' }
];

const neighborhoods = [
  { action:0, location:'골목 우체국', reason:'주소가 흐려진 편지의 수신인을 찾고 있었다.', color:'#99745d',
    entries:'김소영:우체국 직원/유채린:편지지 작가/오인호:퇴직 우체부/임세나:펜팔 친구/권정훈:야간 집배원/장우빈:택배 접수원/문수진:그림엽서 수집가/백현주:손글씨 강사/진태오:문방구 주인/한하은:우표 모임 회원/서준희:옛 주소를 찾는 손님' },
  { action:1, location:'오래된 광장', reason:'광장 시계 아래에서 누군가를 기다리고 있었다.', color:'#95636f',
    entries:'정가영:광장 가게 직원/신강현:시계 수리공/노설아:동네 사진사/최연수:버스킹 기타리스트/전태민:꽃집 주인/주혜원:합창단원/배하람:모임 총무/차현서:산책 친구/김유담:광장 청소원/이도경:동네 라디오 진행자/송시우:버스 기사' },
  { action:2, location:'푸른 문 골목', reason:'문을 두드리자 복도에서 먼저 말을 걸었다.', color:'#697c65',
    entries:'최다현:아래층 이웃/강예준:관리소 직원/신지아:새로 이사 온 이웃/송현우:전기 수리 기사/남소은:집을 보러 온 손님/구민재:동네 목수/유다경:복도 화분을 돌보는 이웃/양은서:골목 안내원/이태희:새 열쇠를 맡은 입주자/조나윤:건너편 이웃/오재민:밤 순찰원' },
  { action:4, location:'동네 자료관', reason:'이름이 지워진 골목 지도를 펼쳐 놓고 있었다.', color:'#7e6c95',
    entries:'고서윤:동네 자료관 사서/김규리:지역사 연구원/하준우:지도 제작자/이연희:구술 기록가/조해원:기록물 복원가/박진욱:임대 상담원/진세영:건축 답사 모임 회원/홍가을:다큐멘터리 조연출/정문호:택지 도면 기사/서유림:마을신문 편집자/민한별:자료관 자원봉사자' },
  { action:5, location:'언덕 정원', reason:'조용히 호흡을 고르다가 벤치를 나누어 주었다.', color:'#527e79',
    entries:'권하린:정원 관리인/오소현:요가 강사/곽민수:바둑 모임 회원/노정인:아침 산책자/최인서:수필가/한도연:분재 가게 직원/박가원:명상 모임 진행자/성나경:식물 세밀화가/길우진:정원 사진가/문서율:벤치를 고치는 목수/강여운:산책 개를 돌보는 이웃' },
  { action:6, location:'주민 작업실', reason:'잠깐 손을 멈추고 어려운 부탁을 끝까지 들어 주었다.', color:'#886548',
    entries:'윤채원:작업실 운영자/배영준:나무 장난감 수리공/신솔지:공구 대여 담당자/권율:주민 모임 대표/이정하:동네 상담사/차아람:복지관 자원봉사자/장리원:자전거 수리공/전우경:공방 견습생/홍태욱:책장 조립 기사/김한결:열쇠 가게 직원' },
  { action:7, location:'냇가 산책로', reason:'다리 난간에 기대어 오늘 지나온 길을 이야기했다.', color:'#547d99',
    entries:'표시현:냇가 산책자/유가은:자전거 배달원/안정호:길 위의 화가/나해인:조류 관찰 모임 회원/민도은:작은 여행사 직원/강수완:다리 보수 기사/곽예찬:야간 달리기 모임 회원/이여정:수변 서점 주인/임유찬:산책로 안내원/최호윤:낚시 동호인' },
  { action:8, location:'골목 찻집', reason:'찻잔을 내려놓다가 잘 듣는 사람에게만 하는 이야기를 꺼냈다.', color:'#ae6e63',
    entries:'이한나:찻집 단골/송혜윤:제과점 제빵사/한성준:찻잔 도예가/허가람:시 낭독 모임 회원/조세진:원두 배달원/강연우:카운터 직원/손서연:차 도매상/류지훈:냅킨에 그림을 그리는 손님/강혜미:찻집 야간 청소원/장윤아:골목 메뉴 디자이너' },
  { action:9, location:'이삿짐 집하장', reason:'오래된 상자에 적힌 새 주소를 보며 나에게 일을 부탁했다.', color:'#8c7855',
    entries:'정도현:이삿짐 기사/백서진:포장 도우미/권주원:중고 가구점 직원/임현진:보관 창고 관리자/한시온:이사 날짜를 기다리는 이웃/강세은:정리 수납 전문가/이우주:사다리차 기사/박나현:헌책 수거 담당자/최준서:분실물 담당자/조도하:새 방을 찾는 대학생' }
];

const neighbors = neighborhoods.flatMap(({action,location,reason,color,entries},groupIndex) =>
  entries.split('/').map((entry,index) => {
    const [name,role] = entry.split(':');
    const difficulty = index<5?0:index<(groupIndex<3?9:8)?1:2;
    const school = action===4&&[0,1,6,10].includes(index);
    const encounterLocation=school?'학교 도서관':location;
    return {
      action:school?20:action, name, role, color, mark:name[1], difficulty,
      meeting:`${encounterLocation}에서 새 인연을 만났다. ${name} · ${role}.`,
      note:`${encounterLocation}에서 처음 만난 ${role}. ${reason}`
    };
  })
).map((entry,index) => ({...entry,id:`local-${index+1}`}));

export const people = [...storyPeople,...neighbors].map((person,index) => ({
  difficulty:0, ...person, portrait:`${String(index+1).padStart(2,'0')}.png`
}));

export function discoverFromAction(action, met, years = 0, endCount = 0) {
  const access = endCount>0 && years>=12?2:years>=4?1:0;
  return people.find(person => person.action===action && person.difficulty<=access && !met.includes(person.id));
}

export const encounterByAction = {
  '17:2': ['neighbor', '옆집 강미라가 복도 불을 켜 주었다.'],
  '18:1': ['tea', '찻집 주인 박다은이 지윤과 나에게 창가 자리를 내주었다.'],
  '20:2': ['courier', '이서준이 보내야 할 짐을 문 앞에서 받아 갔다.']
};
