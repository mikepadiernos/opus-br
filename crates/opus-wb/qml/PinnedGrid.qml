import QtQuick
import io.github.mikepadiernos.opuswb
import "tablook.js" as TabLook

// Pinned tabs as a grid of tiles above a vertical tab list ("tabs.pinnedLayout": "grid"),
// as Arc has its favourites: as many columns as fit, or as many as chosen
// ("tabs.pinnedColumns"), the tiles sharing the row (tablook.js). Each tile is a
// TabButton, which takes this for its list: it has what TabButton asks TabStrip's
// ListView. Dragged, a tile goes to the place under it, across rows too.
Item {
    id: grid
    property var browser
    // The strip's pane (-1: all), where it is, and whether it is shrunk to its icons.
    property int pane: -1
    property string placement: "vertical"
    property bool iconsOnly: false

    // ---- what TabButton asks of its list ----
    readonly property bool tiles: true
    property Item draggedTab: null
    property QtObject openedMenu: null
    // (It doesn't scroll: it is as high as its tiles.)
    property real autoScroll: 0
    readonly property real scrollPos: 0
    readonly property real itemWidth: width
    readonly property real normalWidth: layout.tileWidth
    readonly property real tileHeight: layout.tileHeight
    // The tab at a point of the grid, as a model index; -1 where there is none.
    function indexAt(x, y) {
        const k = TabLook.tileIndexAt(x, y, layout, order.length)
        return k < 0 ? -1 : order[k]
    }

    // The model indexes of the pinned tabs shown here, in their order.
    property var order: []
    // Once they are first in place, with the width the list gives the grid: from then on,
    // tiles slide to where they go (not from the corner they are made in).
    property bool placed: false
    onWidthChanged: if (!placed && width > 0) Qt.callLater(() => grid.placed = true)
    function refresh() {
        const m = browser.tabs, list = []
        for (let i = 0; i < m.count; ++i) {
            const r = m.get(i)
            if (r.pinned && (pane < 0 || r.pane === pane)) list.push(i)
        }
        if (JSON.stringify(list) !== JSON.stringify(order)) order = list
    }
    Component.onCompleted: refresh()
    onPaneChanged: refresh()
    Connections {
        target: grid.browser.tabs
        function onCountChanged() { Qt.callLater(grid.refresh) }
        function onRowsMoved() { Qt.callLater(grid.refresh) }
        function onDataChanged() { Qt.callLater(grid.refresh) }
    }

    readonly property var layout: TabLook.grid(width, order.length, browser.tabLook, iconsOnly)
    function tilePos(index) { return TabLook.tileAt(order.indexOf(index), layout) }
    implicitHeight: layout.height

    Repeater {
        model: grid.browser.tabs
        delegate: TabButton {
            browser: grid.browser
            tabList: grid
            placement: grid.placement
            x: grid.tilePos(index).x
            y: grid.tilePos(index).y
        }
    }
}
