# 타로 인생기

루프엔지니어 · Campus War: AI Game Build · D조 D08 · 2026년 12월 20일 · 서울대학교 39동

17세부터 20세까지 매년 일상을 하나 골라 기질을 키우고, 아르카나 24장 중 세 장으로 신탁을 풉니다. 19세에 열쇠를 건넨 상대에 따라 후일담이 달라집니다. 두 후일담을 보면 업적 탭에서 별의 나침반을 수령하고, 새 인생의 첫 일상 전에 유품함에서 장착할 수 있습니다.

## 실행

- **Godot 시연** — [푸른 문의 생애](godot/README.md). 0세부터 매년 진행하고, 1·11·21·31세에 신탁을 봅니다. 픽셀 학교와 개인 사진 기반 초상은 각각 선택 기능입니다.

- **Android** — [빌드 및 ADB 설치 안내](docs/DEVELOPMENT.md#android). 앱은 4년판에서 시작하며 Android 8.0 이상에서 오프라인으로 실행됩니다.
- **웹** — Node.js 20 이상에서 저장소 루트의 `npm start`를 실행합니다. [4년판](http://127.0.0.1:4173/hub.html)과 [기존 압축 생애](http://127.0.0.1:4173/)를 열 수 있습니다. 기존 시연은 출생 신탁에서 두 60세 엔딩까지 이어집니다.
- **테스트** — 저장소 루트에서 `npm test`를 실행합니다.

## 저장소 구성

| 위치 | 내용 |
| --- | --- |
| [android/](android/) | Android Studio 프로젝트와 Gradle Wrapper |
| [web/](web/) | 두 게임 화면, 규칙, 이미지, 공용 라이선스 파일 |
| [tests/](tests/) | 카드 규칙과 압축 생애 자동 테스트 |
| [docs/](docs/) | 개발 안내, 기획, 플레이테스트 |
| [server.mjs](server.mjs) | 로컬 웹 실행 서버 |

## 문서

- [개발 및 검증 안내](docs/DEVELOPMENT.md)
- [전체 기획과 마일스톤](docs/PLAN.md)
- [4년판과 장비 설계](docs/HUB.md)
- [M1 진행 스크립트, 기록표, 통과 기준](docs/PLAYTEST.md)
- [1차·결선 심사 기준과 시연 순서](docs/JUDGING.md)
- [화면 개편과 나이별 초상](docs/DESIGN-REVIEW.md)
- [게임 템플릿 비교](docs/TEMPLATE-REVIEW.md)

Android 기술 검증과 별도로 실제 참가자의 M1 검증은 대기 중입니다.
