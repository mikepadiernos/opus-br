// Whether Opus BR draws with the application style the desktop asks for.
//
// KDE's platform theme hands Qt the style named in kdeglobals ([KDE] widgetStyle);
// Qt takes the first style it can load, and quietly falls back to Breeze (or
// Fusion) when that one isn't there. Settings says so (Tabs page),
// since tabs drawn by the application style then look like Breeze's.
//
// It also says how the style fills a pressed flat tool button, so that Opus BR's
// buttons can keep their icons readable on it (OpusBrToolButton.qml).
#pragma once

#include <QColor>
#include <QObject>
#include <QVariantMap>
#include <QtQml/qqmlregistration.h>

class DesktopStyle : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    // The colour the application style fills a pressed flat tool button with,
    // over the window colour: the style paints one with the application's
    // palette, as Qt Quick's desktop style has it paint Opus BR's, and this is the
    // colour in its middle. Hello fills it with the selection colour, Breeze
    // with a tint of it. It changes with the colour scheme and the style.
    Q_PROPERTY(QColor pressedToolButton READ pressedToolButton NOTIFY lookChanged)

public:
    explicit DesktopStyle(QObject *parent = nullptr);

    // {wanted, used} when the desktop names a style Opus BR can't load:
    // the desktop's style as kdeglobals names it, and the style Opus BR draws with.
    // {} when it draws with the desktop's style,
    // or when no style is named (outside Plasma, say).
    Q_INVOKABLE QVariantMap missing() const;

    QColor pressedToolButton() const;

Q_SIGNALS:
    void lookChanged();

protected:
    bool eventFilter(QObject *watched, QEvent *event) override;

private:
    mutable QColor m_pressedToolButton;
};
