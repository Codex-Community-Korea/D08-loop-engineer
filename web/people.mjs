export const people = [
  { id:'jiyun', name:'지윤', mark:'윤', color:'#ae686e', role:'오래된 친구', note:'푸른 문 아래 편지를 남긴 친구. 열쇠를 누구에게 건네느냐에 따라 지윤이 머무는 곳이 달라진다.' },
  { id:'owner', name:'한정우', mark:'한', color:'#9d794e', role:'집주인', note:'계약 만료일을 알려 준 집주인. 푸른 문의 열쇠를 맡기면 지금 사는 방을 지킬 수 있다.' },
  { id:'neighbor', name:'강미라', mark:'미', color:'#687b56', role:'옆집 이웃', note:'17세에 문을 두드리면 만난다. 밤에 돌아오는 사람을 위해 복도 불을 남겨 둔다.' },
  { id:'tea', name:'박다은', mark:'다', color:'#78698e', role:'찻집 주인', note:'18세에 지윤과 약속을 지키러 간 찻집의 주인. 비 오는 날 창가 자리를 내주었다.' },
  { id:'courier', name:'이서준', mark:'준', color:'#537d84', role:'동네 배달원', note:'20세에 문을 두드리면 만난다. 새 주소로 보낼 이삿짐을 챙겨 준다.' }
];

export const encounterByAction = {
  '17:2': ['neighbor', '옆집 강미라가 복도 불을 켜 주었다.'],
  '18:1': ['tea', '찻집 주인 박다은이 지윤과 나에게 창가 자리를 내주었다.'],
  '20:2': ['courier', '이서준이 보내야 할 짐을 문 앞에서 받아 갔다.']
};
