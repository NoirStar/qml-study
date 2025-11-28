import QtQuick                  // 기본 QML 타입 (Rectangle, Item, MouseArea 등)
import QtQuick.Controls         // UI 컨트롤 (Button, TextField, Slider 등)
import QtQuick.Layouts          // 레이아웃 시스템 (ColumnLayout, RowLayout 등)

Window {
    id: root                    // 이 컴포넌트의 고유 ID, 다른 곳에서 root.width 처럼 참조 가능
    width: 1080                 // 창의 너비 (픽셀)
    height: 780                 // 창의 높이 (픽셀) - Tips까지 보이도록 충분히 확보
    visible: true               // true여야 창이 화면에 표시됨
    title: "Layout Playground"  // 창 제목 표시줄에 나타나는 텍스트
    color: "#10141a"          // 창의 배경색 (16진수 RGB)

    // property: 커스텀 속성 정의. 바인딩으로 자동 업데이트됨
    property string userGreeting: appState.userName.length > 0
                                    ? `안녕하세요, ${appState.userName}!`
                                    : "이름을 입력해 보세요."

    ColumnLayout {              // 자식들을 세로(위→아래)로 배치하는 레이아웃
        anchors.fill: parent    // 부모(Window)를 꽉 채움
        anchors.margins: 16     // 부모와의 간격 16px (상하좌우 모두)
        spacing: 16             // 자식 요소들 사이의 간격

        ToolBar {               // 앱 상단 도구모음 컨트롤
            Layout.fillWidth: true   // 부모 레이아웃의 가로 공간을 모두 차지
            padding: 12              // 내부 콘텐츠와 테두리 사이 여백
            background: Rectangle { color: "#18202c" }  // 배경을 Rectangle로 커스터마이징

            RowLayout {              // 자식들을 가로(왼쪽→오른쪽)로 배치
                anchors.fill: parent // ToolBar 내부를 꽉 채움
                spacing: 12          // 자식들 사이 가로 간격

                Label {              // 텍스트 표시용 컨트롤
                    text: "QML Layout 플레이그라운드"
                    color: "white"        // 글자색
                    font.bold: true       // 굵은 글씨
                    font.pixelSize: 20    // 글자 크기 (픽셀 단위)
                }

                Item { Layout.fillWidth: true }  // 빈 공간을 차지해서 양쪽 Label을 밀어냄 (스페이서)

                Label {
                    text: "실시간 바인딩 + 레이아웃"
                    color: "#99b7ff"
                }
            }
        }

        Frame {                      // 테두리가 있는 컨테이너 (그룹핑 용도)
            Layout.fillWidth: true   // 가로로 꽉 채움
            background: Rectangle { color: "#18202c"; radius: 8 }  // radius: 모서리 둥글기

            ColumnLayout {
                anchors.fill: parent // Frame 내부를 꽉 채움
                spacing: 12

                Label {
                    text: root.userGreeting  // root의 userGreeting 속성 참조 (바인딩)
                    color: "white"
                    font.pixelSize: 18
                }

                TextField {              // 텍스트 입력 필드
                    id: nameField
                    Layout.fillWidth: true
                    placeholderText: "이름 입력"  // 비어있을 때 보이는 힌트 텍스트
                    Component.onCompleted: text = appState.userName
                    
                    // IME 한글 입력 실시간 반영을 위한 폴링
                    // displayText는 조합 중인 글자도 포함 (읽기 전용)
                    Timer {
                        interval: 50  // 50ms마다 체크
                        running: nameField.activeFocus  // 포커스 있을 때만 동작
                        repeat: true
                        onTriggered: appState.userName = nameField.displayText
                    }
                    // 포커스 잃을 때 최종 text로 확정
                    onEditingFinished: appState.userName = text
                }

                Slider {                 // 슬라이더 컨트롤
                    Layout.fillWidth: true
                    from: 0              // 최솟값
                    to: 1                // 최댓값
                    stepSize: 0.05       // 한 단계 이동량
                    value: appState.volume
                    onValueChanged: appState.volume = value  // 값 변경 시 C++ 속성 업데이트
                }

                RowLayout {
                    Layout.fillWidth: true

                    Label {
                        // 템플릿 리터럴: ${} 안에 JS 표현식 사용 가능
                        text: `볼륨: ${(appState.volume * 100).toFixed(0)}%`
                        color: "#c3dafe"
                        Layout.fillWidth: true  // 남은 가로 공간 차지 (버튼을 오른쪽으로 밀어냄)
                    }

                    Button {
                        text: "초기화"
                        onClicked: appState.reset()  // 클릭 시 C++ 메서드 호출
                    }
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true   // 가로 꽉 채움
            Layout.fillHeight: true  // 세로 남은 공간 모두 차지
            spacing: 0               // 자식 간 간격 없음

            TabBar {                 // 탭 버튼들을 담는 컨테이너
                id: layoutTabs
                Layout.fillWidth: true
                position: TabBar.Header      // 탭바 위치 (Header: 위쪽)
                currentIndex: demoStack.currentIndex  // StackLayout과 인덱스 동기화

                TabButton { text: "ColumnLayout" }  // 각 탭 버튼
                TabButton { text: "RowLayout" }
                TabButton { text: "GridLayout" }
            }

            StackLayout {            // 한 번에 하나의 자식만 표시하는 레이아웃
                id: demoStack
                Layout.fillWidth: true
                Layout.fillHeight: true
                currentIndex: layoutTabs.currentIndex  // 현재 보여줄 자식의 인덱스 (0부터 시작)

                ColumnLayout {       // 첫 번째 탭 (인덱스 0)
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.margins: 24
                    spacing: 12

                    Label {
                        text: "수직 스택"
                        font.bold: true
                        font.pixelSize: 18
                        color: "white"
                    }

                    Repeater {       // 모델 데이터를 반복해서 delegate 생성
                        model: ["Header", "Body", "Footer"]  // 배열 모델
                        delegate: Frame {    // 각 항목마다 생성될 컴포넌트
                            Layout.fillWidth: true
                            background: Rectangle { color: "#243044"; radius: 6 }
                            Label {
                                anchors.centerIn: parent  // 부모 중앙에 배치
                                text: `${modelData} 영역`  // modelData: 현재 배열 항목 값
                                color: "#c3dafe"
                            }
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        Layout.minimumHeight: implicitHeight  // 텍스트가 잘리지 않도록 최소 높이 보장
                        wrapMode: Text.Wrap  // 긴 텍스트 자동 줄바꿈
                        color: "#a0aec0"
                        text: "ColumnLayout은 자식의 높이를 자동으로 계산하고, 여백과 정렬을 간단하게 제어할 수 있습니다."
                    }
                }

                RowLayout {          // 두 번째 탭 (인덱스 1)
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.margins: 24
                    spacing: 16

                    Repeater {
                        model: ["메뉴", "콘텐츠", "사이드바"]
                        delegate: Frame {
                            Layout.fillWidth: true   // 가로 균등 분배
                            Layout.fillHeight: true  // 세로도 꽉 채움
                            Layout.preferredWidth: 1 // 동일한 기준 너비 → 균등 분배!
                            background: Rectangle { color: "#2f3c54"; radius: 6 }
                            Label {
                                anchors.centerIn: parent
                                text: modelData
                                color: "#f7fafc"
                            }
                        }
                    }
                }

                Item {               // 세 번째 탭 (인덱스 2) - Item으로 감싸서 GridLayout 사용
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    GridLayout {     // 격자(그리드) 형태로 자식 배치
                        anchors.fill: parent
                        anchors.margins: 24
                        columns: 3           // 열(가로) 개수
                        rowSpacing: 12       // 행(세로) 간격
                        columnSpacing: 12    // 열(가로) 간격

                        Repeater {
                            model: 9         // 숫자 모델: 0~8까지 9개 생성
                            delegate: Frame {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                background: Rectangle { color: "#36445e"; radius: 6 }
                                Label {
                                    anchors.centerIn: parent
                                    text: `셀 ${index + 1}`  // index: Repeater에서 현재 항목의 인덱스
                                    color: "white"
                                }
                            }
                        }
                    }
                }
            }
        }

        Frame {
            Layout.fillWidth: true
            background: Rectangle { color: "#18202c"; radius: 8 }
            padding: 12              // 내부 여백

            ColumnLayout {
                anchors.fill: parent
                spacing: 6

                Label {
                    text: "Tips"
                    color: "white"
                    font.bold: true
                }

                Label {
                    text: "• Layout 요소는 anchors와 함께 사용할 수 있고, responsive UI 구성에 핵심입니다."
                    color: "#cbd5f5"
                    wrapMode: Text.Wrap
                }

                Label {
                    text: "• Controls는 Qt Quick Controls 모듈에서 제공됩니다. Button, TextField, Slider 등을 조합해 보세요."
                    color: "#cbd5f5"
                    wrapMode: Text.Wrap
                }
            }
        }
    }
}
