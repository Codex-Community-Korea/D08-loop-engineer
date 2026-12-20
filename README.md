# 루프엔지니어

**Campus War: AI Game Build** · 2026년 12월 20일 · 서울대학교 39동

| 조 | 팀 번호 | 팀명 |
|---|---|---|
| D조 | D08 | 루프엔지니어 |

이 저장소에 팀의 게임 소스를 올려 주세요.

## 타로 인생기

[카드와 수집품 에셋](assets/)

루프엔지니어 · Campus War: AI Game Build · D조 D08 · 2026년 12월 20일 · 서울대학교 39동

17세부터 20세까지 매년 일상을 하나 골라 기질을 키우고, 아르카나 24장 중 세 장으로 신탁을 풉니다. 19세에 열쇠를 건넨 상대에 따라 후일담이 달라집니다. 두 후일담을 보면 업적 탭에서 별의 나침반을 수령하고, 새 인생의 첫 일상 전에 유품함에서 장착할 수 있습니다.

### 실행

- **Godot 시연** — [푸른 문의 생애](godot/README.md). 0세부터 매년 진행하고, 1·11·21·31세에 신탁을 봅니다. 픽셀 학교와 개인 사진 기반 초상은 각각 선택 기능입니다.

- **Android** — [빌드 및 ADB 설치 안내](docs/DEVELOPMENT.md#android). 앱은 4년판에서 시작하며 Android 8.0 이상에서 오프라인으로 실행됩니다.
- **웹** — Node.js 20 이상에서 저장소 루트의 `npm start`를 실행합니다. [4년판](http://127.0.0.1:4173/hub.html)과 [기존 압축 생애](http://127.0.0.1:4173/)를 열 수 있습니다. 기존 시연은 출생 신탁에서 두 60세 엔딩까지 이어집니다.
- **테스트** — 저장소 루트에서 `npm test`를 실행합니다.

### 저장소 구성

| 위치 | 내용 |
| --- | --- |
| [android/](android/) | Android Studio 프로젝트와 Gradle Wrapper |
| [web/](web/) | 두 게임 화면, 규칙, 이미지, 공용 라이선스 파일 |
| [tests/](tests/) | 카드 규칙과 압축 생애 자동 테스트 |
| [docs/](docs/) | 개발 안내, 기획, 플레이테스트 |
| [server.mjs](server.mjs) | 로컬 웹 실행 서버 |

### 문서

- [개발 및 검증 안내](docs/DEVELOPMENT.md)
- [전체 기획과 마일스톤](docs/PLAN.md)
- [4년판과 장비 설계](docs/HUB.md)
- [M1 진행 스크립트, 기록표, 통과 기준](docs/PLAYTEST.md)
- [1차·결선 심사 기준과 시연 순서](docs/JUDGING.md)
- [화면 개편과 나이별 초상](docs/DESIGN-REVIEW.md)
- [게임 템플릿 비교](docs/TEMPLATE-REVIEW.md)

Android 기술 검증과 별도로 실제 참가자의 M1 검증은 대기 중입니다.

﻿# 타로 인생기 · 푸른 문의 생애

Godot 4.5.1에서 실행하는 독립 시연입니다. 월세가 빠듯한 단칸방에서 0세에 시작해 매년 한 살씩 올라갑니다. 1·2·3·4세에는 각기 다른 초상이 나오고, 1·11·21·31세에 신탁이 열립니다. 24장의 카드에는 각각 다른 삽화가 있으며, 카드와 단서는 **일기장**에서 다시 읽을 수 있습니다. [Godot 시연 설계](docs/GODOT-DEMO.md)

### 17~21세 두 경로 비교

1. 17세에 운동장에서 체력 단련을 하고 지윤의 편지를 받습니다. 내 방에서 올해의 기록을 남기면 18세 행동력이 4점이 됩니다.
2. 18세에 **수리 수습 시작**과 **지윤과 첫 의뢰 받기**를 모두 선택한 뒤 올해의 기록을 남깁니다. 각 행동에 2점이 듭니다.
3. 19세에 집주인에게 열쇠를 맡기고, 20세에 수리 일당을 모아 보증금 60만 원을 마련합니다. 21세 신탁을 읽고 **마지막 상자 들기**를 선택합니다.
4. **19세 열쇠 선택 다시 하기**를 눌러 같은 준비 기록으로 돌아갑니다. 이번에는 지윤에게 열쇠를 건네고 20세에 공동 의뢰를 마무리합니다. 21세에 같은 질문을 읽고 마지막 상자를 들면 그날의 거처와 동행을 비교할 수 있습니다.

### 실행

Godot에서 [project.godot](godot/project.godot)을 가져와 F5로 실행합니다. 터미널에서는 저장소 루트에서 `godot --path godot`로 실행할 수 있습니다. 진행은 Godot 사용자 데이터 폴더에 저장되며 기존 웹·Android판과 공유하지 않습니다.

상단 **설정**을 누르면 게임 버전을 확인하고 배경 음악을 켜거나 끌 수 있습니다.

진행 중인 생애가 있으면 실행할 때 **0세부터 시작**과 **이어하기**가 표시됩니다. 0세부터 시작하면 직전 저장을 같은 폴더의 `tarot_letter_day.json.previous`에 보관합니다.

학교의 **픽셀 학교 둘러보기**는 선택 기능입니다. 방향키, WASD 또는 화면 버튼으로 교실 입구에 다가가고, 지윤 가까이에서 E 또는 **대화**를 눌러 일상 화면의 대화로 돌아옵니다.

### 업적과 유품

**유품함**에서 업적과 보상 유품을 각각 100개 볼 수 있습니다. 쉬움 50개, 보통 30개, 어려움 20개이며 조건을 채우면 보상 유품을 얻습니다. 획득한 유품은 신탁 화면에 전시할 수 있습니다. [에셋 안내](assets/README.md)

### 본인 초상

1. 저장소 루트의 로컬 `.env`에 `OPENAI_API_KEY`를 설정합니다. 모델 이름은 [예시 파일](.env.example)에서 확인할 수 있습니다.
2. 저장소 루트에서 `npm run godot:api`를 실행합니다. Godot 시연은 로컬 서버 `127.0.0.1:4190`에 연결합니다.
3. 0세의 **본인 사진 사용하기** 또는 **내 초상**에서 **사진 고르기**를 누릅니다. Windows에서는 **사진 찍기**로 카메라 앱을 연 뒤, 촬영하고 돌아와 **사진 고르기**에서 찍은 파일을 선택할 수 있습니다.
4. 미리 보기를 확인하고 **본인 사진으로 진행**을 누릅니다. 사진 한 장으로 0·1·2·3·4·5·10·15·20·25·30·35세 초상 시트를 생성합니다.

본인이 사용을 허락한 사진을 사용합니다. 생성 버튼을 누를 때만 크기를 조정해 다시 인코딩한 사진을 전송합니다. 게임은 생성된 결과를 로컬에 저장합니다. **기본 인물로 돌아가기**로 로컬 초상을 지울 수 있습니다.

신탁에는 시나리오에 정해 둔 단서를 사용합니다. 같은 질문에 앞서 나왔던 카드와 다른 카드를 뽑아도 단서는 이어집니다. 사진 생성과 별개로, 신탁과 생애 시연은 오프라인에서 진행됩니다.

API 키는 서버에서만 사용합니다. 이 서버는 로컬 시연용입니다. 인터넷에 배포하려면 별도 서버 주소와 인증·사용량 관리가 필요합니다. 이번 Godot 버전의 Android APK는 아직 준비하지 않았습니다. [Image API](https://developers.openai.com/api/docs/guides/image-generation)

### 테스트

~~~powershell
npm test
$env:TAROT_TEST = '1'
godot --headless --path godot --script res://tests/smoke.gd
godot --headless --fixed-fps 60 --path godot --script res://tests/pixel_smoke.gd
Remove-Item Env:TAROT_TEST
~~~

나이 진행, 서로 다른 유년기 초상, 네 번의 신탁, 19세 비교 저장점, 두 경로의 공통 사건과 서로 다른 거처·동행, 픽셀 맵 이동을 확인합니다. 유료 API 요청은 모의 응답으로 검사합니다.

### 화면과 출처

- 주인공 장면 아래에서 사건과 선택이 이어지게 하고, 장소 이동은 하단에 두었습니다. [Unslop](https://github.com/heydamir/unslop) · [Apple Design Skill](https://github.com/BDEfvox/apple-design-skill) · [나 혼자만 상한가 공식 소개](https://up.seizemode.com/)
- 이동·출입구·대화·인벤토리 스크립트는 [Pixel Borough Starter](https://github.com/jameswilliamhoward3-wq/godot4-cozy-rpg-starter-template)의 `74070fe`를 사용합니다. 출입구 전환은 물리 계산 뒤에 실행되도록 수정했습니다. [MIT 원문](godot/vendor/pixel-borough/LICENSE)
- 픽셀 맵 타일은 Kenney RPG Urban Pack과 Roguelike RPG Pack을 사용합니다. [공개 미러의 출처](https://github.com/blopa/top-down-react-phaser-game-template#assets-by-kenneynl)
- 기본 1~4세 초상은 기존 가상 주인공을 참조해 내장 ImageGen으로 만든 투명 2×2 시트를 WebP 4장으로 나눴습니다. 네 나이의 윤곽과 의상은 구분하고, 창가 조명과 머리색은 유지했습니다. 나머지 초상과 방·동네 지도는 기존 타로 인생기 그림입니다.
- 지윤의 초상은 [DiceBear Pixel Art](https://www.dicebear.com/styles/pixel-art/)를 사용했습니다. 배경음은 Teknopazzo가 연주한 사티의 〈짐노페디 1번〉 CC0 녹음입니다. [녹음 원본](https://commons.wikimedia.org/wiki/File:Gymnopedie_No._1..ogg)
