import QtQuick
import QtQuick.Controls as QQC2
import io.github.mikepadiernos.opuswb

// A menu's separator, not drawn with "appearance.hideLines": the gap it leaves still
// keeps the menu's groups apart.
QQC2.MenuSeparator {
    id: divider
    Binding { target: divider.contentItem; property: "opacity"; value: WindowLook.linesHidden ? 0 : 1 }
}
