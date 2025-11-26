#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QGuiApplication>
#include <QQuickStyle>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QTextStream>

#include "appstate.h"

namespace {
QFile g_logFile;
QtMessageHandler g_previousHandler = nullptr;

QString levelToString(QtMsgType type) {
    switch (type) {
    case QtDebugMsg:
        return QStringLiteral("DEBUG");
    case QtInfoMsg:
        return QStringLiteral("INFO");
    case QtWarningMsg:
        return QStringLiteral("WARN");
    case QtCriticalMsg:
        return QStringLiteral("CRITICAL");
    case QtFatalMsg:
        return QStringLiteral("FATAL");
    }
    return QStringLiteral("LOG");
}

void messageHandler(QtMsgType type, const QMessageLogContext &context, const QString &msg) {
    if (g_logFile.isOpen()) {
        QTextStream stream(&g_logFile);
        stream << QDateTime::currentDateTime().toString(Qt::ISODateWithMs) << ' '
               << levelToString(type) << " | " << msg << '\n';
        stream.flush();
    }

    if (g_previousHandler)
        g_previousHandler(type, context, msg);
}

void setupLogging() {
    if (g_logFile.isOpen())
        return;

    const QString logPath = QCoreApplication::applicationDirPath() + "/qml-study.log";
    const QFileInfo info(logPath);
    QDir().mkpath(info.absolutePath());
    g_logFile.setFileName(logPath);

    if (g_logFile.open(QIODevice::Append | QIODevice::Text)) {
        g_previousHandler = qInstallMessageHandler(messageHandler);
    }
}
} // namespace

int main(int argc, char *argv[]) {
    // QGuiApplication이 이벤트 루프를 소유한다. 이 객체가 없으면 어떤 Qt 코드도 동작하지 않는다.
    QGuiApplication app(argc, argv);

    // 첫 QML이 로드되기 전에 Quick Controls 스타일을 강제로 지정한다.
    // 사용 가능: "Basic", "Fusion", "Material", "Universal", "Imagine", "FluentWinUI3" (Qt 6.8+)
    QQuickStyle::setStyle(QStringLiteral("FluentWinUI3"));

    // Qt 로그를 qml-study.log 파일로 보낸다. 런타임 이슈를 추적하기 위함.
    setupLogging();
    qInfo() << "Starting qml-study" << QCoreApplication::applicationVersion();

    QQmlApplicationEngine engine;
    AppState appState;

    // AppState 인스턴스를 QML 최상위 컨텍스트 속성으로 노출해 어디서든 바인딩하도록 한다.
    engine.rootContext()->setContextProperty("appState", &appState);

    static const auto kModuleUri = QStringLiteral("LayoutPlayground");
    static const auto kModuleType = QStringLiteral("Main");

    // QML 엔진이 루트 객체 생성을 실패하면 즉시 종료한다.
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed, &app,
                     []() {
                         qCritical() << "Failed to load root object from QML module.";
                         qCritical() << "Check qml-study.log for details.";
                         QCoreApplication::exit(-1);
                     },
                     Qt::QueuedConnection);

    // UI 트리를 정의하는 LayoutPlayground/Main QML 모듈을 로드한다.
    engine.loadFromModule(kModuleUri, kModuleType);

    if (engine.rootObjects().isEmpty()) {
        qCritical() << "Engine did not create any root objects."
                    << "Check qml-study.log for Qt warnings.";
        return -1;
    }

    return app.exec();
}
