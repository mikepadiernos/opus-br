// How opus-wb's windows look, for the QML components that have no window or
// application at hand (Divider.qml, MenuDivider.qml, OpusWbToolBar.qml). Main.qml
// keeps it as the settings say.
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

public:
    using QObject::QObject;

Q_SIGNALS:
    void linesHiddenChanged();

private:
    bool m_linesHidden = false;
};
