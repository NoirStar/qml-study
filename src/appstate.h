#pragma once

#include <QObject>

// Q_OBJECT는 Qt의 메타오브젝트 시스템을 활성화합니다.
// 신호/슬롯, Q_PROPERTY, Q_INVOKABLE 같은 기능을 쓰려면 반드시 붙어야 합니다.

class AppState : public QObject {
    Q_OBJECT // moc(메타 오브젝트 컴파일러)가 이 클래스를 분석하여 런타임 반영 기능을 생성
    Q_PROPERTY(QString userName READ userName WRITE setUserName NOTIFY userNameChanged FINAL)
    // Q_PROPERTY: QML에서 접근 가능한 속성 선언 (읽기/쓰기 메서드 + 변경 신호 연결)
    Q_PROPERTY(double volume READ volume WRITE setVolume NOTIFY volumeChanged FINAL)
public:
    explicit AppState(QObject *parent = nullptr);

    QString userName() const;
    void setUserName(const QString &name);

    double volume() const;
    void setVolume(double newVolume);

    Q_INVOKABLE void reset(); // QML에서 직접 호출 가능한 함수 노출

signals:
    void userNameChanged();
    void volumeChanged();

private:
    QString m_userName;
    double m_volume {0.5};
};
