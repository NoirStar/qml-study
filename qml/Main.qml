import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Window {
    id: root
    width: 1080
    height: 680
    visible: true
    title: "Layout Playground"
    color: "#10141a"

    property string userGreeting: appState.userName.length > 0
                                    ? `안녕하세요, ${appState.userName}!`
                                    : "이름을 입력해 보세요."

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 16

        ToolBar {
            Layout.fillWidth: true
            contentHeight: implicitHeight
            background: Rectangle { color: "#18202c" }

            RowLayout {
                anchors.fill: parent
                spacing: 12

                Label {
                    text: "QML Layout 플레이그라운드"
                    color: "white"
                    font.bold: true
                    font.pixelSize: 20
                }

                Item { Layout.fillWidth: true }

                Label {
                    text: "실시간 바인딩 + 레이아웃"
                    color: "#99b7ff"
                }
            }
        }

        Frame {
            Layout.fillWidth: true
            background: Rectangle { color: "#18202c"; radius: 8 }

            ColumnLayout {
                anchors.fill: parent
                spacing: 12

                Label {
                    text: root.userGreeting
                    color: "white"
                    font.pixelSize: 18
                }

                TextField {
                    Layout.fillWidth: true
                    placeholderText: "이름 입력"
                    text: appState.userName
                    onTextChanged: appState.userName = text
                }

                Slider {
                    Layout.fillWidth: true
                    from: 0
                    to: 1
                    stepSize: 0.05
                    value: appState.volume
                    onValueChanged: appState.volume = value
                }

                RowLayout {
                    Layout.fillWidth: true

                    Label {
                        text: `볼륨: ${(appState.volume * 100).toFixed(0)}%`
                        color: "#c3dafe"
                        Layout.fillWidth: true
                    }

                    Button {
                        text: "초기화"
                        onClicked: appState.reset()
                    }
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 0

            TabBar {
                id: layoutTabs
                Layout.fillWidth: true
                position: TabBar.Header
                currentIndex: demoStack.currentIndex

                TabButton { text: "ColumnLayout" }
                TabButton { text: "RowLayout" }
                TabButton { text: "GridLayout" }
            }

            StackLayout {
                id: demoStack
                Layout.fillWidth: true
                Layout.fillHeight: true
                currentIndex: layoutTabs.currentIndex

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 24
                    spacing: 12

                    Label {
                        text: "수직 스택"
                        font.bold: true
                        font.pixelSize: 18
                        color: "white"
                    }

                    Repeater {
                        model: ["Header", "Body", "Footer"]
                        delegate: Frame {
                            Layout.fillWidth: true
                            background: Rectangle { color: "#243044"; radius: 6 }
                            Label {
                                anchors.centerIn: parent
                                text: `${modelData} 영역`
                                color: "#c3dafe"
                            }
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        wrapMode: Text.Wrap
                        color: "#a0aec0"
                        text: "ColumnLayout은 자식의 높이를 자동으로 계산하고, 여백과 정렬을 간단하게 제어할 수 있습니다."
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 24
                    spacing: 16

                    Repeater {
                        model: ["메뉴", "콘텐츠", "사이드바"]
                        delegate: Frame {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            background: Rectangle { color: "#2f3c54"; radius: 6 }
                            Label {
                                anchors.centerIn: parent
                                text: modelData
                                color: "#f7fafc"
                            }
                        }
                    }
                }

                Item {
                    GridLayout {
                        anchors.fill: parent
                        anchors.margins: 24
                        columns: 3
                        rowSpacing: 12
                        columnSpacing: 12

                        Repeater {
                            model: 9
                            delegate: Frame {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                background: Rectangle { color: "#36445e"; radius: 6 }
                                Label {
                                    anchors.centerIn: parent
                                    text: `셀 ${index + 1}`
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
            padding: 12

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
