# 타로 인생기 · 푸른 문의 생애

Godot 4.5.1에서 실행하는 독립 시연입니다. 0세에 시작해 매년 한 살씩 올라갑니다. 1·11·21·31세에는 성장운·인연운·재물운·전환운 중 하나를 고릅니다. 17~20세에는 학교에서 지윤을 만나고 내 방에서 편지 이야기, 열쇠 선택, 후일담을 이어 갑니다. 운동장에서 체력 단련을 하면 다음 해 최대 행동력이 늘어납니다.

다음 시연의 질문 문구, 숨겨진 고정 운명, 19세 두 경로 비교는 [Godot 시연 설계](../docs/GODOT-DEMO.md)에 정리했습니다.

## 실행

Godot에서 [project.godot](project.godot)을 가져와 F5로 실행합니다. 터미널에서는 저장소 루트에서 `godot --path godot`로 실행할 수 있습니다. 진행은 Godot 사용자 데이터 폴더에 저장되며 기존 웹·Android판과 공유하지 않습니다.

진행 중인 생애가 있으면 실행할 때 **0세부터 시작**과 **이어하기**가 표시됩니다. 0세부터 시작하면 직전 저장을 같은 폴더의 `tarot_letter_day.json.previous`에 보관합니다.

학교의 **픽셀 학교 둘러보기**는 선택 기능입니다. 방향키, WASD 또는 화면 버튼으로 교실 입구에 다가가고, 지윤 가까이에서 E 또는 **대화**를 눌러 일상 화면의 대화로 돌아옵니다.

## 본인 초상과 신탁 해설

1. 저장소 루트의 로컬 `.env`에 `OPENAI_API_KEY`를 설정합니다. 모델 이름은 [예시 파일](../.env.example)에서 확인할 수 있습니다.
2. 저장소 루트에서 `npm run godot:api`를 실행합니다. Godot 시연은 로컬 서버 `127.0.0.1:4190`에 연결합니다.
3. **내 초상 → 사진 고르기 → 본인 사진으로 진행**을 누르면 사진 한 장을 한 번 전송해 0·1·2·3·4·5·10·15·20·25·30·35세 초상 시트를 생성합니다. 이후 나이가 달라져도 저장된 시트에서 현재 나이의 초상을 꺼내 씁니다.

본인이 사용을 허락한 사진을 사용합니다. 수락 버튼을 누를 때 앱에서 크기를 조정해 다시 인코딩한 이미지를 전송합니다. 게임은 생성된 결과만 로컬에 저장합니다. **기본 인물로 돌아가기**로 로컬 초상을 지울 수 있습니다.

신탁을 펼치면 먼저 카드와 판정을 확정합니다. 서버가 연결되어 있으면 같은 운의 직전 나이·카드·해설과 현재 카드·사건 결과, 기본 게임 삽화를 Responses API에 보냅니다. 신탁 해설에는 사용자 사진을 보내지 않습니다. 같은 운을 다시 보면 직전 카드와 겹치지 않으며, 서버가 없거나 요청이 실패했을 때도 직전 주제를 잇는 기본 해설을 기록합니다.

API 키는 서버에서만 사용합니다. 이 서버는 로컬 시연용입니다. 인터넷에 배포하려면 별도 서버 주소와 인증·사용량 관리가 필요합니다. 이번 Godot 버전의 Android APK는 아직 준비하지 않았습니다. [Responses API](https://developers.openai.com/api/reference/resources/responses/methods/create) · [Image API](https://developers.openai.com/api/docs/guides/image-generation)

## 테스트

~~~powershell
npm test
$env:TAROT_TEST = '1'
godot --headless --path godot --script res://tests/smoke.gd
godot --headless --fixed-fps 60 --path godot --script res://tests/pixel_smoke.gd
Remove-Item Env:TAROT_TEST
~~~

나이 진행, 네 번의 신탁, 같은 운의 이전 기록, 두 인생 분기, 픽셀 맵의 걷기와 출입구 연결을 확인합니다. 유료 API 요청은 모의 응답으로 검사합니다.

## 화면과 출처

- 주인공 장면 아래에서 사건과 선택이 이어지게 하고, 장소 이동은 하단에 두었습니다. [Unslop](https://github.com/heydamir/unslop) · [Apple Design Skill](https://github.com/BDEfvox/apple-design-skill) · [나 혼자만 상한가 공식 소개](https://up.seizemode.com/)
- 이동·출입구·대화·인벤토리 스크립트는 [Pixel Borough Starter](https://github.com/jameswilliamhoward3-wq/godot4-cozy-rpg-starter-template)의 `74070fe`를 사용합니다. 출입구 전환은 물리 계산 뒤에 실행되도록 수정했습니다. [MIT 원문](vendor/pixel-borough/LICENSE)
- 픽셀 맵 타일은 Kenney RPG Urban Pack과 Roguelike RPG Pack을 사용합니다. [공개 미러의 출처](https://github.com/blopa/top-down-react-phaser-game-template#assets-by-kenneynl)
- 기본 1~4세 초상은 기존 가상 주인공을 참조해 내장 ImageGen으로 만든 투명 2×2 시트를 WebP 4장으로 나눴습니다. 네 나이의 윤곽과 의상은 구분하고, 창가 조명과 머리색은 유지했습니다. 나머지 초상과 방·동네 지도는 기존 타로 인생기 그림입니다.
- 지윤의 초상은 [DiceBear Pixel Art](https://www.dicebear.com/styles/pixel-art/)를 사용했습니다. 배경음은 Teknopazzo가 연주한 사티의 〈짐노페디 1번〉 CC0 녹음입니다. [녹음 원본](https://commons.wikimedia.org/wiki/File:Gymnopedie_No._1..ogg)
