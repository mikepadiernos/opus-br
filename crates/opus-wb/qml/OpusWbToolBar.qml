import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami

// A toolbar whose line along its edge follows "appearance.hideLines" (the desktop
// style's own toolbar always draws it).
QQC2.ToolBar {
    id: toolBar
    background: Rectangle {
        implicitHeight: 40
        color: Kirigami.Theme.backgroundColor
        Divider {
            width: parent.width
            y: toolBar.position === QQC2.ToolBar.Footer ? 0 : parent.height - height
        }
    }
}
