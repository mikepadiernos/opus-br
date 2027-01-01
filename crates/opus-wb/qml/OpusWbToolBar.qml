import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import io.github.mikepadiernos.opuswb

// A toolbar as the application style draws it. The style draws the line along its edge
// itself, so with "appearance.hideLines" it gets a plain background instead.
QQC2.ToolBar {
    id: toolBar
    Component {
        id: plainBackground
        Rectangle {
            implicitHeight: 40
            color: Kirigami.Theme.backgroundColor
        }
    }
    property Item _plainBackground: WindowLook.linesHidden ? plainBackground.createObject(toolBar) : null
    Binding { target: toolBar; property: "background"; when: !!toolBar._plainBackground; value: toolBar._plainBackground }
    // (Qt Quick hides a background it replaces, and leaves it hidden when it comes back.)
    onBackgroundChanged: if (background) background.visible = true
}
