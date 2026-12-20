# 개발 및 검증

## V1 Android APK

V1은 Android에서 세로 화면으로 실행됩니다. 배포받은 APK를 휴대전화에서 열어 설치하고, 앱 목록에서 **타로 인생기 V1**을 실행합니다. 신탁의 주제와 카드 세 장을 터치해 생애를 시작합니다.

소스에서 APK를 만들려면 Godot 4.5.1, 같은 버전의 Android 내보내기 템플릿, OpenJDK 17, Android SDK를 설정합니다. Godot의 **프로젝트 → 내보내기 → Android APK**에서 개발용 서명 APK를 만들거나 저장소 루트에서 아래 명령을 실행합니다. [Godot Android 내보내기 문서](https://docs.godotengine.org/en/4.5/tutorials/export/exporting_for_android.html)

~~~powershell
godot --headless --path godot --export-debug "Android APK" "$((Get-Location).Path)/release/D08_Tarot_Life_V1.apk"
~~~

V1의 패키지 이름은 `com.tarotlife.v1`입니다. 기존 Android판과 함께 설치할 수 있습니다.

## Android

Android Studio에서 `android/`를 프로젝트로 열거나 JDK 17 및 Android SDK 36을 준비해 터미널에서 빌드합니다. 터미널에서 빌드할 때는 `JAVA_HOME`과 `ANDROID_HOME`이 각각 설치 위치를 가리켜야 합니다.

저장소 루트에서 다음을 실행합니다. Windows PowerShell 예시입니다.

~~~powershell
.\android\gradlew.bat -p android assembleDebug lintDebug
adb devices -l
adb install -r android/app/build/outputs/apk/debug/app-debug.apk
adb shell am start -W -n com.tarotlife.app/kr.loopengineer.tarotlife.MainActivity
~~~

ADB는 Android SDK Platform-Tools에 포함되어 있습니다. 장치가 여러 대라면 `adb -s <기기 ID> install ...`처럼 대상을 지정합니다. `-r`은 호환되는 설치본을 덮어쓰면서 앱 저장 데이터를 유지합니다. 결과물은 개발용 서명으로 빌드한 APK입니다.

### Google Play 내부 테스트

릴리스 번들은 저장소 루트에서 `.\android\gradlew.bat -p android bundleRelease`로 빌드합니다. `android/app/build/outputs/bundle/release/app-release.aab`에 생성되는 번들에 앱의 업로드 키로 서명한 후 Play Console의 내부 테스트 트랙에 올립니다. 첫 릴리스에서는 Play 앱 서명 설정을 완료합니다. 재업로드할 때는 이전에 사용하지 않은 더 큰 `versionCode`와 Play Console에 등록된 업로드 키를 사용합니다. [Google Play 릴리스 안내](https://support.google.com/googleplay/android-developer/answer/9859348)

Play Console의 대상 패키지는 `com.tarotlife.app`입니다. 업로드 키 파일이나 비밀번호를 Git에 추가하지 말고 팀의 안전한 키 저장소에 보관합니다.

릴리스 빌드는 R8로 Android 네이티브 코드를 난독화하고, 사용하지 않는 코드와 Android 리소스를 줄입니다. 배포한 버전의 스택 트레이스를 복원할 수 있도록 해당 빌드의 `android/app/build/outputs/mapping/release/mapping.txt`를 보관합니다. WebView에 포함하는 JavaScript와 별도 Godot 프로젝트는 R8 적용 범위 밖입니다.

Android 앱은 Gradle 빌드 때 `web/`의 파일을 APK에 복사하고 WebView의 로컬 HTTPS 주소에서 엽니다. 신규 설치는 4년판부터 시작합니다. 런처 아이콘은 Android 리소스에서 관리합니다. 웹, Android 및 각 게임 시연의 진행 기록은 별도의 저장 공간을 사용합니다.

## 웹

저장소 루트에서 `npm start`를 실행합니다. 서버는 기본 포트 4173에서 기존 압축 생애를 `/`, 4년판을 `/hub.html`로 제공합니다. Android 패키징과 로컬 서버는 같은 `web/` 원본을 사용합니다.

| 파일 | 역할 |
| --- | --- |
| `web/hub.mjs` | 4년판 화면, 일상, 업적, 장착 및 저장 |
| `web/deck.mjs` | 22장 추첨, 카드 교체 및 판정 |
| `web/app.mjs`, `web/story.mjs` | 기존 압축 생애 화면 및 시나리오 |

## 검증

`npm test`는 카드 교체와 보정, 기존 시연의 두 엔딩과 실패 경로, 입력 중복 방지 등을 검사합니다. Android 변경 후에는 설치한 앱에서 다음을 확인합니다.

1. 비행기 모드에서 처음 실행하고 방 배경과 일상 버튼이 나타나는지 확인합니다.
2. 열쇠 수령인을 바꿔 두 번 완주하고 업적에서 별의 나침반을 수령합니다.
3. 새 인생 시작 직후 나침반을 장착하고 지정한 카드가 신탁에 나오는지 확인합니다.
4. 신탁 배열을 바꾼 뒤 홈 화면으로 나갔다 돌아오고, 앱을 다시 실행해 진행 상태를 비교합니다.
5. 인연이나 유품함 탭에서 Android 뒤로가기를 눌러 이전 탭으로 돌아오는지 확인합니다.

처음 보는 사람 10명을 대상으로 하는 M1 시연은 [PLAYTEST.md](PLAYTEST.md)를 사용합니다.

## 출처

4년판은 lifeRestart v2.1.0의 사건·조건·업적 모듈을 사용합니다. 방 배경, 장비 이미지 6종, 런처 아이콘은 이 프로젝트에서 제작했습니다. [lifeRestart 원본](https://github.com/VickScarlet/lifeRestart/tree/v2.1.0) · [MIT 라이선스](../web/vendor/lifeRestart/LICENSE)

4년판 배경음은 에릭 사티의 〈짐노페디 1번〉을 Teknopazzo가 연주한 CC0 녹음입니다. 원본을 Ogg Vorbis로 변환해 `web/assets/room-theme.ogg`에 넣었습니다. 같은 경로의 Ogg 파일을 교체하면 새 곡을 사용할 수 있습니다. [녹음 출처 및 라이선스](https://commons.wikimedia.org/wiki/File:Gymnopedie_No._1..ogg)

추가 유품 아이콘은 RLTiles의 공개 도메인 장비에서 골랐습니다. 아이콘별 원본 파일명은 [출처 목록](../web/assets/relics/optional/ATTRIBUTION.md)에 있습니다. 초기 프로토타입에서 사용한 SpritePilot의 CC0 RPG Items Pack 정지 프레임도 에셋 폴더에 있습니다. [RLTiles](https://rltiles.sourceforge.net/) · [SpritePilot](https://spritepilot.com/free-game-assets/items)

인연 도감의 픽셀 초상은 DiceBear Pixel Art(Florian Körner, CC0)로 만들고 PNG로 앱에 포함했습니다. [스타일과 라이선스](https://www.dicebear.com/styles/pixel-art/)
