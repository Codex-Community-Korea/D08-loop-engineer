# 게임 템플릿 비교

현재 Android 버전은 신탁, 성장, 저장, 도감과 미니게임을 한 번의 생애에서 확인하는 프로토타입이다. 동네는 장소를 선택하는 지도이고, 장소마다 개별 플레이 공간과 상호작용 연출을 만들 단계가 남아 있다.

| 후보 | 바로 가져올 수 있는 부분 | 별도로 필요한 부분 |
| --- | --- | --- |
| [Pixel Borough Godot 4 Cozy RPG Starter](https://github.com/jameswilliamhoward3-wq/godot4-cozy-rpg-starter-template) | MIT 코드와 씬. 캐릭터 이동, NPC 대화, 실내외 이동, 아이템과 JSON 저장. Godot 4.5.1에서 가져오기와 헤드리스 실행을 확인했다. | 일관된 장소·인물 그래픽과 모바일 조작. [브라우저 쇼케이스](https://jameswilliamhoward3-wq.github.io/pixel-borough-showcase/demo/)에는 유료 팩도 포함된다. |
| [Phaser RPG](https://github.com/remarkablegames/phaser-rpg) | MIT 코드. 타일맵 충돌, 카메라, 걷기 애니메이션, 표지판 상호작용. Windows 로컬에서 빌드와 브라우저 렌더링 확인 | 모바일 조작, NPC 관계, 저장과 UI 연결. 원본 그래픽을 사용하려면 에셋별 조건 확인이 필요하다. |
| [Phaser + React Top-Down](https://github.com/blopa/top-down-react-phaser-game-template) | MIT 코드. 모바일 가상 패드, 대화, 맵 이동, Kenney 도시 에셋을 사용한 구조. Windows에서 빌드가 완료됐다. | 기존 React 빌드 방식과 의존성 검토, 타로 상태 연결, 장면 톤에 맞는 에셋 조합. 원본 빌드에서 린트 경고가 나왔다. |
| [Unity 2D Game Kit](https://assetstore.unity.com/packages/templates/packs/2d-game-kit-2d-sample-project-107098) | 이동, 충돌, 상호작용, 이펙트가 들어간 플레이 가능한 예제 | 횡스크롤 모험에 맞춰져 있어 동네 생활에는 장소 씬과 대화 구조를 새로 잡아야 한다. 이 환경에는 Unity Editor가 설치되어 있지 않다. |

## 추천 기준

동네를 걷고 실내로 들어가 대화하는 경험이 우선이면 Godot Cozy Starter의 씬과 저장 구조가 가장 가깝다. 기존 Android·웹 실행 경로를 빠르게 유지하는 게 우선이면 Phaser가 더 적게 바뀐다.

첫 적용 범위는 교실 하나와 학교 밖 골목이다. 입구에서 교실로 들어가 친구에게 말을 걸고, 일상 한 번이 귀가 후 신탁에 영향을 준다는 것을 한 번의 시연에서 보여 줄 수 있어야 한다. 이동과 대화가 통과하면 같은 방식으로 다른 장소를 늘린다. 장비와 인연의 기존 데이터는 이 흐름에서 역할이 확인된 항목부터 연결한다.

이후 사용자가 캐릭터 이동 없이 장소를 눌러 행동하는 UI를 선택했다. [Godot 시연](../godot/README.md)은 이 방향으로 역할을 바꿔, 스타터의 대화·인벤토리만 재사용한다.
