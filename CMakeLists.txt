cmake_minimum_required(VERSION 3.21)

project(qml-study VERSION 0.1 LANGUAGES CXX)

set(CMAKE_AUTOMOC ON)
set(CMAKE_AUTORCC ON)
set(CMAKE_AUTOUIC ON)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(QT_QML_GENERATE_QMLLS_INI ON)

find_package(Qt6 6.5 REQUIRED COMPONENTS Quick QuickControls2)

qt_standard_project_setup(REQUIRES 6.5)

qt_add_executable(qml-study
    src/main.cpp
    src/appstate.cpp
)

target_include_directories(qml-study PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/src)

target_link_libraries(qml-study PRIVATE Qt6::Quick Qt6::QuickControls2)

qt_add_qml_module(qml-study
    URI LayoutPlayground
    VERSION 1.0
    QML_FILES
        qml/Main.qml
)

set_target_properties(qml-study PROPERTIES
    WIN32_EXECUTABLE TRUE
    MACOSX_BUNDLE TRUE
)

install(TARGETS qml-study)
