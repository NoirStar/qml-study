#include "appstate.h"

#include <QtMath>

AppState::AppState(QObject *parent)
    : QObject(parent), m_userName(QStringLiteral("Paddle Student")), m_volume(0.5) {}

QString AppState::userName() const { return m_userName; }

void AppState::setUserName(const QString &name) {
    if (name == m_userName)
        return;
    m_userName = name;
    emit userNameChanged();
}

double AppState::volume() const { return m_volume; }

void AppState::setVolume(double newVolume) {
    if (qFuzzyCompare(newVolume, m_volume))
        return;
    m_volume = newVolume;
    emit volumeChanged();
}

void AppState::reset() {
    setUserName(QStringLiteral("Paddle Student"));
    setVolume(0.5);
}
