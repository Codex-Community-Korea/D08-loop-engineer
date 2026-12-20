# 루프엔지니어

**Campus War: AI Game Build** · 2026년 12월 20일 · 서울대학교 39동

| 조 | 팀 번호 | 팀명 |
|---|---|---|
| D조 | D08 | 루프엔지니어 |

이 저장소에 팀의 게임 소스를 올려 주세요.

## 타로 인생기

1990년생 한 사람의 삶을 따라가며, 부모님과 지내는 유년기부터 진학·취업과 첫 독립을 준비합니다. 1998년 외환위기와 2008년 글로벌 금융위기는 가계와 진로 선택에 영향을 줍니다. [카드·업적·아이템 에셋](assets/)

- **Godot 시연** [프로젝트](godot/project.godot)를 Godot 4.5.1에서 열거나 저장소 루트에서 `godot --path godot`을 실행합니다.
- **기존 Android판** [빌드와 설치](docs/DEVELOPMENT.md#android)를 참고합니다.
- **기존 웹판** Node.js 20 이상에서 `npm start`를 실행한 뒤 [4년판](http://127.0.0.1:4173/hub.html) 또는 [압축 생애](http://127.0.0.1:4173/)를 엽니다.
- **테스트** 저장소 루트에서 `npm test`를 실행합니다.

## 문서

- [개발 및 검증 안내](docs/DEVELOPMENT.md)
- [생애 KPI와 랭킹 설계](docs/LIFE-KPI.md)
- [전체 기획과 마일스톤](docs/PLAN.md)
- [기존 4년판과 장비 설계](docs/HUB.md)
- [참가자 시연 및 기록표](docs/PLAYTEST.md)
- [심사 기준과 시연 순서](docs/JUDGING.md)
- [화면 개편과 나이별 초상](docs/DESIGN-REVIEW.md)
- [게임 템플릿 비교](docs/TEMPLATE-REVIEW.md)

## 타로 인생기 · 1990년에 태어난 생애

새 생애는 1990년, 0세의 신탁에서 시작하며 11·21·31세 이후에도 신탁이 열립니다. 신탁 덱은 라이더–웨이트–스미스 계열 메이저 아르카나 22장입니다. 카드의 금박 틀은 공통이고, 아래쪽 문장은 카드마다 다릅니다. [에셋 안내](assets/README.md)

### 실행

Godot 4.5.1에서 [project.godot](godot/project.godot)을 가져와 F5를 누르거나 저장소 루트에서 `godot --path godot`을 실행합니다.

상단의 **동네 지도**에서 2D 픽셀 동네를 엽니다. 학교, 운동장, 아파트, 보관실, 도서관을 누르면 그 장소가 바로 열립니다. 도서관 일기에서는 한 페이지에 한 번의 신탁을 읽고 이전·다음으로 넘깁니다.

**설정**에서 게임 버전과 음악을 확인합니다. **랭킹**에서는 나이·재산·체력·학업·관계를 타이틀별로 비교합니다. 생애 저장은 최대 10칸입니다. 한 창에서 칸을 바꾸면 각자의 나이, 선택, 일기와 아이템 도감으로 이어집니다. **초기화 · 처음부터 재시작**은 선택한 칸만 0세부터 다시 시작하며, 해당 칸의 직전 저장은 `.previous`로 남깁니다.

### 두 진로 비교

1. 8세에는 1998년 외환위기 이후 부모님의 지출 변화를 보고, 장보기 목록을 함께 쓰거나 도서관에서 책을 빌립니다.
2. 17세에 운동장에서 단련하고 학교 진로 상담 메모를 받습니다. 18세에는 2008년 금융위기 여파로 줄어든 채용 공고를 보고 **현장실습 신청**과 **전공·장학금 알아보기**를 해 봅니다.
3. 19세에는 두 경로 모두 부모님 집에서 지냅니다. 회사 취업을 고르면 20세에 면접을 보고, 대학 진학을 고르면 등록을 진행합니다.
4. 21세에 부모님이 이사합니다. 준비한 경로에 따라 회사 기숙사나 대학 기숙사로 가고, 준비가 부족하면 부모님과 새집에서 다음 기회를 알아봅니다. 반대 진로는 다른 저장 칸의 생애에서 플레이할 수 있습니다.

[역사적 배경과 시연 기록](docs/GODOT-DEMO.md) · [생애 KPI와 랭킹 설계](docs/LIFE-KPI.md)

### 매년 할 일

행동력 안에서 공부·운동·관계·일·모의 투자를 고릅니다. 운동 세 번을 누적하면 다음 해 행동력 한도가 늘어납니다. 용돈과 근로소득은 현금 장부에 남고, 모의 투자 성공 확률에는 누적 공부 횟수가 반영됩니다. [경제 규칙과 자료](docs/LIFE-KPI.md)

## 업적과 아이템

업적과 아이템은 각각 100개입니다. 난이도는 쉬움 50개, 보통 30개, 어려움 20개입니다. 달성하면 보상 아이템을 받으며, 신탁 때 전시할 수 있습니다. 아이템의 가장자리에는 다섯 가지 금속·에나멜 색을 사용했습니다. [아이템 원본](assets/items/) · [업적 문장](assets/achievements/)

### 첫 초상 설정

첫 생애의 0세에만 **본인 사진 사용하기**를 고를 수 있습니다. 그냥 진행하면 기본 초상을 씁니다. 사진으로 만든 초상은 이후 모든 생애에서 공유됩니다.

1. 저장소 루트의 로컬 `.env`에 `OPENAI_API_KEY`를 설정하고 `npm run godot:api`를 실행합니다. [환경 변수 예시](.env.example)
2. **사진 고르기**에서 파일을 골라 미리 봅니다. Windows에서는 **사진 찍기**로 카메라 앱을 열고 돌아와 촬영한 파일을 선택할 수 있습니다.
3. **본인 사진으로 진행**을 누르면 사진을 한 번 전송해 나이별 초상 시트를 만듭니다. 게임은 생성된 결과를 로컬에 보관합니다.

개인 초상 생성과 별개로 신탁과 생애 시연은 오프라인에서 진행됩니다. 현재 Godot판과 기존 웹·Android판은 서로 다른 실행판과 저장을 사용합니다.

### 테스트

~~~powershell
npm test
$env:TAROT_TEST = '1'
godot --headless --path godot --script res://tests/smoke.gd
godot --headless --fixed-fps 60 --path godot --script res://tests/pixel_smoke.gd
Remove-Item Env:TAROT_TEST
~~~

### 출처

- 유년기 초상과 타로·아이템 삽화는 내장 이미지 생성 도구로 제작했습니다. [에셋 제작 안내](assets/README.md)
- 픽셀 학교의 이동·출입구·대화·인벤토리는 [Pixel Borough Starter](https://github.com/jameswilliamhoward3-wq/godot4-cozy-rpg-starter-template)의 `74070fe`를 사용합니다. [MIT 원문](godot/vendor/pixel-borough/LICENSE)
- 픽셀 맵 타일은 Kenney RPG Urban Pack과 Roguelike RPG Pack을 사용합니다. [에셋 출처](https://github.com/blopa/top-down-react-phaser-game-template#assets-by-kenneynl)
- 지윤의 초상은 [DiceBear Pixel Art](https://www.dicebear.com/styles/pixel-art/)를 사용했습니다. 배경음은 Teknopazzo가 연주한 사티의 〈짐노페디 1번〉입니다. [CC0 녹음](https://commons.wikimedia.org/wiki/File:Gymnopedie_No._1..ogg)
