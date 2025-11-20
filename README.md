# QML Layout Playground

레이아웃과 주요 컨트롤을 빠르게 익힐 수 있도록 만든 QML + C++ 교육용 예제입니다. `AppState`(C++)를 QML 컨텍스트에 노출하여 양방향 데이터 바인딩을 체험하고, `ColumnLayout`, `RowLayout`, `GridLayout`을 각각 탭에서 시각적으로 비교할 수 있습니다.

## 📁 폴더 구조

```
qml-study/
├─ CMakeLists.txt           # Qt 6 + CMake 빌드 스크립트
├─ README.md                # 이 문서
├─ .gitignore
├─ src/
│  ├─ main.cpp              # QQmlApplicationEngine 부트스트랩
│  └─ appstate.{h,cpp}      # Q_PROPERTY + Q_INVOKABLE 예제
└─ qml/
   └─ Main.qml              # 레이아웃/컨트롤 데모 UI
```

## ✅ 준비물

| 도구 | 버전 권장 | 메모 |
| --- | --- | --- |
| [Qt 6](https://www.qt.io/download) | 6.5 이상 | "Qt Quick" 모듈 포함 설치
| CMake | 3.21 이상 | Qt 설치 시 번들 버전 사용 가능
| Ninja 또는 NMake | 최신 | Qt Creator / VS 개발자 명령 프롬프트에서도 가능
| MSVC 2019/2022 | 최신 | `Desktop development with C++` 워크로드

> ⚙️ QML 언어 서버 지원을 위해 `QT_QML_GENERATE_QMLLS_INI`가 CMake에서 활성화되어 있습니다. IDE에 프로젝트를 한 번 빌드/생성하면 `qmlls.ini`가 자동 생성됩니다.

## 🧱 환경 구성 순서 (Windows)

1. **Qt Online Installer**로 Qt 6.5+ Desktop (MSVC) + `Qt Quick` 선택 설치.
2. 시작 메뉴에서 **Qt 6.x.x (MSVC)용 x64 Native Command Prompt** 실행 또는 VS 개발자 명령 프롬프트 실행.
3. 첫 실행 시 `cmake -S . -B build -G "Ninja" -DCMAKE_BUILD_TYPE=Debug` 등으로 **CMake 설정**을 완료.
4. IDE(예: Qt Creator, VS Code + Qt Tools 확장, CLion 등)에서 `qml-study` 루트를 열어 바로 개발 가능.

## ▶️ 빌드 & 실행

PowerShell 기준 (Qt가 PATH에 잡혀 있지 않다면 Qt 명령 프롬프트 사용):

```powershell
cmake -S . -B build -G "Ninja" -DCMAKE_BUILD_TYPE=Debug -DCMAKE_PREFIX_PATH="C:/Qt/6.6.0/msvc2019_64"
cmake --build build
cmake --install build --prefix dist  # 선택
./build/qml-study.exe
```

- `CMAKE_PREFIX_PATH`는 설치한 Qt 경로로 교체하세요.
- Ninja 대신 NMake를 쓰고 싶다면 `-G "NMake Makefiles"`를 사용하면 됩니다.

## ⚙️ PowerShell 스크립트로 원클릭 배포

`qt dll` 관련 오류가 난다면 실행 파일 옆에 Qt 런타임이 없다는 뜻입니다. 루트에 추가된 `build_and_run.ps1`는 다음을 자동으로 처리합니다.

1. (필요 시) CMake 재설정
2. Visual Studio 2022 + MSVC 64비트로 빌드
3. `windeployqt`로 필요한 Qt DLL/QML 플러그인을 `dist/<Config>`에 복사
4. 배포 폴더에서 앱 실행

사용 예시는 아래와 같습니다.

```powershell
# 기본 경로 (C:/Qt/6.10.0/msvc2022_64)와 Debug 구성 사용
.uild_and_run.ps1

# Qt 경로/빌드 구성을 바꾸고 싶을 때
.\build_and_run.ps1 -QtDir "C:/Qt/6.10.0/msvc2022_64" -Config Release

# CMake 설정을 강제로 다시 하고 싶을 때
.uild_and_run.ps1 -Reconfigure

# 배포까지만 하고 실행은 건너뛰고 싶을 때
.\build_and_run.ps1 -SkipRun

# Qt 플러그인 로딩 문제를 디버깅하고 싶을 때
.\build_and_run.ps1 -VerboseQt
```

`dist/<Config>` 폴더 안에는 `qml-study.exe`와 필요한 DLL이 함께 배치되므로, Qt 개발자 프롬프트가 아닌 일반 PowerShell에서도 바로 실행할 수 있습니다.

## 🛠 VS Code에서 인텔리센스 오류가 날 때

`#include <QObject>` 등 Qt 헤더에 빨간줄이 뜬다면 `.vscode/c_cpp_properties.json`의 `includePath`에 설치된 Qt 경로가 등록되어 있는지 확인하세요. 기본값은 `C:/Qt/6.10.0/msvc2022_64`로 맞춰 두었으니, 다른 버전을 쓰면 경로만 바꿔 주면 됩니다.

## 🧩 학습 포인트

| 영역 | 설명 |
| --- | --- |
| ColumnLayout | 수직 스택 구성, `Repeater`로 Header/Body/Footer 영역 시각화 |
| RowLayout | 반응형 가로 레이아웃, 동일한 공간 분배 예제 |
| GridLayout | 3×3 그리드, `Layout.fillWidth/Height`로 균일 셀 구현 |
| 컨트롤 | `TextField`, `Slider`, `Button`, `Label`, `TabView`, `ToolBar`, `Frame` |
| C++ ↔︎ QML | `AppState`의 `Q_PROPERTY`(`userName`, `volume`)를 Context Property로 노출, QML에서 양방향 업데이트 후 `reset()` 호출 |

### 코드 포인트

- `src/appstate.h`: 간단한 상태 객체, `Q_INVOKABLE void reset()`으로 초기화.
- `src/main.cpp`: `QQmlApplicationEngine` + `engine.rootContext()->setContextProperty("appState", &appState);`
- `qml/Main.qml`: TabView와 Frame을 사용해 각 레이아웃과 컨트롤을 한 화면에서 비교.

## 🧪 확장 미션

1. **Responsive**: `Layout.minimumWidth/Height`를 조정해 창 크기에 따른 동작을 비교해 보세요.
2. **컨트롤 추가**: `ComboBox`, `Switch`, `ProgressBar` 등 다른 컨트롤을 추가하고 `AppState`와 바인딩하세요.
3. **C++ 타입 등록**: `qmlRegisterType<AppState>("Playground", 1, 0, "AppState");` 형태로 타입을 등록해보세요.
4. **테마 바꾸기**: Qt Quick Controls의 Material / Universal 테마를 적용해 스타일 변화를 확인하세요.

## 💡 트러블슈팅

| 증상 | 해결 힌트 |
| --- | --- |
| `Failed to import QtQuick` | Qt 설치 경로가 `CMAKE_PREFIX_PATH`에 포함됐는지 확인 |
| `module "LayoutPlayground" is not installed` | `cmake --build build`를 다시 실행해 QML 모듈이 생성됐는지 확인 |
| 실행 시 빈 화면 | `engine.load()` 로그 확인, `QQmlApplicationEngine::objectCreationFailed` 시 -1 종료 구현되어 있음 |

즐겁게 QML 레이아웃을 탐구해 보세요! 🎨
