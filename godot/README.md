# 타로 인생기 · 지윤의 편지

Godot 4.5.1에서 실행하는 독립 시연입니다. **학교 → 자료관 → 내 방**을 눌러 장소를 바꿉니다. 학교에서 지윤과 대화한 뒤 행동을 고르고, 자료관에서 단서를 선택적으로 조사한 다음 내 방에서 신탁을 엽니다. 행동과 조사에 행동력을 쓰며, 신탁을 펼치기 전에는 징조를 확인할 수 있습니다.

Godot에서 [project.godot](project.godot)을 가져와 **F6 대신 F5**로 프로젝트를 실행합니다. 터미널에서는 프로젝트 폴더에서 `godot --path .`로 실행할 수 있습니다. 진행 기록은 Godot 사용자 데이터 폴더의 `tarot_letter_day.json`에 저장합니다. 기존 웹·Android판과는 별도의 저장 파일입니다.

## 시연 범위

- 17세 하루, 장소 3개, 지윤과의 대화, 일상 선택 2가지, 선택 조사 1가지, 신탁 결과까지 구현했습니다.
- Godot Cozy RPG Starter의 타입라이터 대화창과 JSON 인벤토리를 사용합니다.
- 화면 순서는 ‘나 혼자만 상한가’ 공식 소개에서 확인한 상태 → 인물 → 행동의 흐름을 참고했습니다. [공식 소개](https://up.seizemode.com/)
- Windows Godot 프로젝트입니다. 이 시연의 Android APK와 Play Console 배포는 아직 준비하지 않았습니다.

## 화면 개편

Unslop 검토에서 중앙 삽화와 여러 상자가 같은 비중을 차지하고, 본문 밖에 놓인 장소 버튼이 다음 행동의 시선을 끊는 것을 확인했습니다. 그림 위에 현재 사건의 제목을 놓고, 서술과 선택을 별도의 패널 없이 바로 이어 읽게 구성했습니다. 강조색은 남은 행동력, 현재 장소, 주 행동에 사용합니다. 오늘의 기록에는 대화, 선택 조사, 신탁의 진행 상태가 실제 플레이에 따라 표시됩니다.

Apple HIG의 계층과 탐색 원칙을 참고해 장소 이동은 화면 아래에 두고, 사건 본문만 스크롤하도록 구성했습니다. 버튼은 기본 높이 48로 두고, 작은 창에서는 화면에 표시되는 높이가 최소 44픽셀에 가깝게 유지되도록 보정합니다. 선택된 탭은 글자와 바탕을 함께 바꿉니다. [Unslop](https://github.com/heydamir/unslop) · [Apple Design Skill](https://github.com/BDEfvox/apple-design-skill)

## 테스트

```powershell
$env:TAROT_TEST = '1'
godot --headless --path . --script res://tests/smoke.gd --quit-after 120
Remove-Item Env:TAROT_TEST
```

테스트는 실제 화면 버튼으로 장소 이동, 대화, 두 선택, 편지 인벤토리, 신탁 결과, 다시 시작을 확인합니다. 테스트 모드에서는 디스크 저장을 사용하지 않습니다.

## 출처

- 대화와 인벤토리 스크립트는 [Pixel Borough Starter](https://github.com/jameswilliamhoward3-wq/godot4-cozy-rpg-starter-template)의 `74070fe`에서 가져왔습니다. [MIT 원문](vendor/pixel-borough/LICENSE)
- 주인공, 방, 동네 지도는 기존 타로 인생기 에셋입니다. 지윤의 픽셀 초상은 [DiceBear Pixel Art](https://www.dicebear.com/styles/pixel-art/)를 사용했습니다.
- 배경음은 Teknopazzo가 연주한 사티의 〈짐노페디 1번〉 CC0 녹음입니다. [원본 및 라이선스](https://commons.wikimedia.org/wiki/File:Gymnopedie_No._1..ogg)
