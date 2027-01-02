// How opus-wb's windows look, for the QML components that have no window or
// application at hand (Divider.qml, MenuDivider.qml, OpusWbToolBar.qml, and every
// corner opus-wb rounds). Main.qml keeps it as the settings say.
#pragma once

#include <QObject>
#include <QtQml/qqmlregistration.h>

class WindowLook : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    // "appearance.hideLines": no lines, outlines, borders or dividers.
    Q_PROPERTY(bool linesHidden MEMBER m_linesHidden NOTIFY linesHiddenChanged)
    // "appearance.cornerRoundness" / 100: what the radius of a corner is multiplied by (0
    // square, 1 as designed). Round shapes, as a dot's width / 2, aren't corners.
    Q_PROPERTY(qreal cornerScale MEMBER m_cornerScale NOTIFY cornerScaleChanged)

public:
    using QObject::QObject;

Q_SIGNALS:
    void linesHiddenChanged();
    void cornerScaleChanged();

private:
    bool m_linesHidden = false;
    qreal m_cornerScale = 1.0;
};
