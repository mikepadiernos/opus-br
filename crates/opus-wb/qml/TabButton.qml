import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import io.github.mikepadiernos.opuswb
import "plaintext.js" as PlainText
import "rowink.js" as RowInk

// One tab in the tab strip (horizontal or vertical, see TabStrip.qml). Supports drag-to-reorder, middle-click close,
// pinning, audio indicator and a context menu (Falkon's TabContextMenu).
Item {
    id: root
    required property int index
    required property int tabId
    required property string title
    required property string icon
    required property bool loading
    required property bool pinned
    required property bool audible
    required property bool muted
    // The camera or the microphone is open for its page (WebTab.capturing).
    required property string capturing
    required property bool unloaded
    // Container tab id ("privacy.containers"), and its name and colour.
    required property string container
    readonly property var containerInfo: container ? browser.app.containerInfo(container) : null
    property var browser
    property var tabList
    // Where the strip is: "top" / "bottom" (horizontal, the current tab
    // merges into the toolbar or page on that side) or "vertical".
    property string placement: "top"
    readonly property bool vertical: placement === "vertical" || placement === "verticalRight"
    // In a list shrunk to its tabs' icons ("tabs.autoCollapse").
    readonly property bool iconOnly: tabList.iconsOnly
    // A tile of the pinned tabs' grid (PinnedGrid.qml), or a pinned tab that the grid
    // shows instead of this list ("tabs.pinnedLayout"). A tile is only for a pinned tab.
    readonly property bool tile: !!tabList.tiles
    readonly property bool inGrid: pinned && !tile && !!tabList.pinnedInGrid
    // How big tabs are ("tabs.padding", …: tablook.js).
    readonly property var look: browser.tabLook
    // Split view: the pane the tab is in; a strip of one pane doesn't show
    // the other's tabs (they take no space).
    required property int pane
    readonly property bool inStrip: tabList.pane < 0 || tabList.pane === pane
    // The tab its pane shows (the active pane's is the window's current tab).
    readonly property bool current: browser.paneTab[pane] === tabId
    readonly property bool activePane: !browser.split || browser.activePane === pane
    // Selected with Ctrl/Shift+click (BrowserWindow.selectedTabs).
    readonly property bool selected: browser.selectedTabs.includes(tabId)
    readonly property bool hovered: hover.hovered
    function asColor(c) { return Qt.rgba(c.r, c.g, c.b, 1) }

    // Tab groups: the group, whether this is its first tab (showing the
    // group's chip, its tree header, or the group itself when collapsed).
    required property string group
    readonly property var groupInfo: group && browser.tabGroups[group] ? browser.tabGroups[group] : null
    readonly property bool groupFirst: !!groupInfo && browser.isGroupFirst(tabId)
    readonly property bool groupCollapsed: !!groupInfo && groupInfo.collapsed
    readonly property bool hiddenInGroup: groupCollapsed && !groupFirst
    readonly property bool collapsedTab: groupFirst && groupCollapsed
    readonly property int groupSize: { browser.groupsVersion; return groupInfo ? browser.groupTabs(group).length : 0 }
    // Horizontal: the group's own tab in front of its tabs (all that is left
    // of it when collapsed); vertical: the tree header above it, and the
    // group's tabs indented under it.
    readonly property real groupTabWidth: groupFirst && !vertical ? Kirigami.Units.gridUnit * 8 : 0
    readonly property real headerHeight: groupFirst && vertical ? Kirigami.Units.gridUnit * 1.8 : 0
    // A row in a vertical list ("tabs.padding"; by default flat ones are as high as the
    // horizontal bar).
    readonly property real rowHeight: look.rowHeight
    readonly property real indent: groupInfo && vertical && !iconOnly ? Kirigami.Units.gridUnit * 1.4 : 0

    // The camera or microphone in use, or else its sound.
    readonly property string stateIcon: capturing !== "" ? (capturing === "microphone" ? "audio-input-microphone" : "camera-web")
                                        : muted ? "audio-volume-muted" : audible ? "audio-volume-high" : ""

    // Tree-style tabs (BrowserWindow): how deep the tab is, how many tabs are
    // under it, and whether they are hidden or it is. (Deep trees stop
    // indenting so the tabs stay readable.)
    required property int treeDepth
    required property int treeCount
    required property bool treeCollapsed
    required property bool treeHidden
    readonly property real treeStep: Kirigami.Units.gridUnit * 0.9
    readonly property int shownDepth: Math.min(treeDepth, 6)
    readonly property bool hiddenTab: hiddenInGroup || treeHidden || inGrid || (tile && !pinned)
    visible: inStrip && !hiddenTab

    width: !inStrip || hiddenTab ? 0 : tile ? tabList.normalWidth : vertical ? tabList.itemWidth : collapsedTab ? groupTabWidth : pinned ? look.pinnedWidth : tabList.normalWidth + groupTabWidth
    height: !inStrip || hiddenTab ? 0 : tile ? tabList.tileHeight : vertical ? (collapsedTab ? headerHeight : rowHeight + headerHeight) : tabList.height
    // Tiles make room for one dragged among them.
    Behavior on x { enabled: root.tile && !!root.tabList.placed && !dragHandler.active; NumberAnimation { duration: Kirigami.Units.shortDuration; easing.type: Easing.OutCubic } }
    Behavior on y { enabled: root.tile && !!root.tabList.placed && !dragHandler.active; NumberAnimation { duration: Kirigami.Units.shortDuration; easing.type: Easing.OutCubic } }
    z: dragHandler.active ? 10 : 0

    // The tab's face: its slot, after the group's chip or header.
    readonly property real treeIndent: iconOnly ? 0 : shownDepth * treeStep
    readonly property rect face: tile ? Qt.rect(0, 0, width, height) : vertical ? Qt.rect(indent + treeIndent, headerHeight, width - indent - treeIndent, rowHeight) : Qt.rect(groupTabWidth, 0, width - groupTabWidth, height)

    function toggleGroup() { browser.setGroupCollapsed(group, !groupCollapsed) }

    // ---- the group's tab (horizontal): folder, name, arrow (down: collapsed,
    // right: expanded) and count; clicking it collapses or expands the group.
    Rectangle {
        visible: root.groupTabWidth > 0
        x: 1; y: 1
        width: root.groupTabWidth - 2
        height: parent.height - 2
        radius: Kirigami.Units.cornerRadius * WindowLook.cornerScale
        color: groupTabHover.hovered ? Qt.lighter(Kirigami.Theme.backgroundColor, 1.04) : "transparent"
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Kirigami.Units.smallSpacing * 2
            anchors.rightMargin: Kirigami.Units.smallSpacing * 2
            spacing: Kirigami.Units.smallSpacing
            Kirigami.Icon { source: "folder"; isMask: true; color: root.groupInfo ? root.groupInfo.color : Kirigami.Theme.textColor; Layout.preferredWidth: Kirigami.Units.iconSizes.small; Layout.preferredHeight: Layout.preferredWidth }
            QQC2.Label { text: root.groupInfo ? root.groupInfo.name : ""; Layout.fillWidth: true; elide: Text.ElideRight }
            Kirigami.Icon { source: root.groupCollapsed ? "arrow-down" : "arrow-right"; opacity: 0.7; Layout.preferredWidth: Kirigami.Units.iconSizes.small; Layout.preferredHeight: Layout.preferredWidth }
            QQC2.Label { text: root.groupSize; opacity: 0.6; font: Kirigami.Theme.smallFont }
        }
        Rectangle {
            anchors { left: parent.left; right: parent.right }
            y: root.placement === "bottom" ? 0 : parent.height - height
            height: 2
            color: root.groupInfo ? root.groupInfo.color : "transparent"
        }
        // Exclusive, so the group's first tab isn't selected too.
        TapHandler { gesturePolicy: TapHandler.ReleaseWithinBounds; onTapped: root.toggleGroup() }
        TapHandler { acceptedButtons: Qt.RightButton; gesturePolicy: TapHandler.ReleaseWithinBounds; onTapped: root.browser.openGroupMenu(root.group, parent) }
        HoverHandler { id: groupTabHover }
        QQC2.ToolTip.text: (root.groupInfo ? root.groupInfo.name : "") + (root.groupCollapsed ? ": click to expand" : ": click to collapse")
        QQC2.ToolTip.visible: groupTabHover.hovered
        QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay
    }

    // ---- tree header and guide line (vertical) ----------------------------
    Item {
        visible: root.groupFirst && root.vertical
        width: parent.width
        height: root.headerHeight
        Rectangle { anchors.fill: parent; anchors.margins: 1; radius: Kirigami.Units.cornerRadius * WindowLook.cornerScale; visible: headerHover.hovered; color: Qt.lighter(Kirigami.Theme.backgroundColor, 1.06) }
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Kirigami.Units.smallSpacing * (root.iconOnly ? 2 : 1)
            anchors.rightMargin: Kirigami.Units.smallSpacing * 2
            spacing: Kirigami.Units.smallSpacing
            Kirigami.Icon { visible: !root.iconOnly; source: root.groupCollapsed ? "arrow-right" : "arrow-down"; opacity: 0.7; Layout.preferredWidth: Kirigami.Units.iconSizes.small; Layout.preferredHeight: Layout.preferredWidth }
            Kirigami.Icon { source: root.groupCollapsed ? "folder" : "folder-open"; isMask: true; color: root.groupInfo ? root.groupInfo.color : Kirigami.Theme.textColor; Layout.preferredWidth: Kirigami.Units.iconSizes.small; Layout.preferredHeight: Layout.preferredWidth }
            QQC2.Label { visible: !root.iconOnly; text: root.groupInfo ? root.groupInfo.name : ""; font.bold: true; Layout.fillWidth: true; elide: Text.ElideRight }
            QQC2.Label { visible: !root.iconOnly; text: root.groupSize; opacity: 0.6; font: Kirigami.Theme.smallFont }
        }
        HoverHandler { id: headerHover }
        TapHandler { gesturePolicy: TapHandler.ReleaseWithinBounds; onTapped: root.toggleGroup() }
        TapHandler { acceptedButtons: Qt.RightButton; gesturePolicy: TapHandler.ReleaseWithinBounds; onTapped: root.browser.openGroupMenu(root.group, parent) }
    }
    Rectangle {
        visible: !!root.groupInfo && root.vertical && !root.groupCollapsed
        // (Beside the icons, on the page's side, when there is no room before them.)
        x: root.iconOnly ? (root.placement === "verticalRight" ? 0 : parent.width - 1)
           : root.placement === "verticalRight" ? parent.width - Kirigami.Units.gridUnit * 0.7 : Kirigami.Units.gridUnit * 0.7
        y: root.headerHeight
        width: 1
        height: parent.height - root.headerHeight
        color: root.groupInfo ? root.groupInfo.color : "transparent"
    }

    // Tree-style tabs: a guide line for each level above the tab.
    Repeater {
        model: root.vertical && !root.hiddenTab && !root.iconOnly ? root.shownDepth : 0
        delegate: Rectangle {
            required property int index
            x: root.indent + (index + 0.5) * root.treeStep
            y: root.headerHeight
            width: 1
            height: root.height - root.headerHeight
            color: Kirigami.Theme.textColor
            opacity: WindowLook.linesHidden ? 0 : 0.2
        }
    }

    // Drop slot: while a tab is dragged, its place in the strip (which moves
    // as the other tabs slide aside) shows where it will land.
    // (In a tree, at the depth it would get.)
    Rectangle {
        readonly property real slotX: root.browser.treeEnabled ? root.indent + Math.min(dragHandler.dropDepth, 6) * root.treeStep : root.face.x
        x: slotX + 1; y: root.face.y + 1
        width: root.face.x + root.face.width - slotX - 2; height: root.face.height - 2
        visible: dragHandler.active
        radius: Kirigami.Units.cornerRadius * WindowLook.cornerScale
        color: Qt.alpha(Kirigami.Theme.highlightColor, 0.12)
        border.color: Qt.alpha(Kirigami.Theme.highlightColor, 0.5)
    }

    Kirigami.ShadowedRectangle {
        id: bg
        visible: !root.collapsedTab
        // While dragging, the tab is lifted and follows the pointer even as
        // the strip moves it to a new index underneath; on release it
        // settles into its slot.
        readonly property bool lifted: dragHandler.active
        readonly property real dragOffset: lifted ? dragHandler.pos - (root.vertical ? root.y : root.x) : 0
        x: root.tile ? root.face.x + (lifted ? dragHandler.startX + dragHandler.activeTranslation.x - root.x : 0)
           : root.face.x + (root.vertical ? 0 : dragOffset)
        // (Lifted, it stays under the pointer as a group's header comes or goes.)
        y: root.tile ? root.face.y + (lifted ? dragHandler.startY + dragHandler.activeTranslation.y - root.y : 0)
           : lifted ? dragHandler.startFaceY + (root.vertical ? dragOffset : 0) : root.face.y
        width: root.face.width
        height: root.face.height
        Behavior on x { enabled: !bg.lifted; NumberAnimation { duration: Kirigami.Units.shortDuration; easing.type: Easing.OutCubic } }
        Behavior on y { enabled: !bg.lifted; NumberAnimation { duration: Kirigami.Units.shortDuration; easing.type: Easing.OutCubic } }
        scale: lifted ? 1.04 : 1
        Behavior on scale { NumberAnimation { duration: Kirigami.Units.shortDuration } }
        // (Fainter over the other pane, where it would go.)
        opacity: lifted ? (root.browser.paneDrop || root.browser.tabTear ? 0.45 : 0.9) : 1
        shadow.size: lifted ? Kirigami.Units.gridUnit * 0.6 : 0
        shadow.yOffset: lifted ? 2 : 0
        shadow.color: Qt.rgba(0, 0, 0, 0.35)
        Behavior on shadow.size { NumberAnimation { duration: Kirigami.Units.shortDuration } }
        radius: flat ? 0 : Kirigami.Units.cornerRadius * WindowLook.cornerScale
        // The current tab merges into the toolbar/page next to the strip:
        // square corners on that side, so its side borders reach the edge.
        readonly property bool merged: root.current && !root.vertical && !lifted && !styled && !flat
        // The application style draws its shape instead ("tabs.style",
        // horizontal strips; lifted for a drag, it's opus-wb's own again).
        readonly property bool styled: !lifted && styleLoader.status === Loader.Ready
        // Flat: a fill from edge to edge, with no corners, outline or marker.
        readonly property bool flat: root.browser.flatTabs
        readonly property color flatFill: root.asColor(RowInk.flatTab(Kirigami.Theme.backgroundColor, Kirigami.Theme.highlightColor, lifted || root.current, hover.hovered))
        // Whether that fill is shown: the other tabs selected with it show their selection.
        readonly property bool flatFilled: flat && (lifted || root.current || !root.selected)
        // The colour of the title and icons.
        readonly property color ink: flatFilled && (root.current || hover.hovered || !root.browser.privateMode) ? root.asColor(RowInk.flatInk(flatFill)) : Kirigami.Theme.textColor
        // Without lines, a tint marks the current tab in place of its marker.
        readonly property bool tinted: root.current && !styled && !flat && WindowLook.linesHidden
        corners.topLeftRadius: merged && root.placement === "bottom" ? 0 : -1
        corners.topRightRadius: merged && root.placement === "bottom" ? 0 : -1
        corners.bottomLeftRadius: merged && root.placement !== "bottom" ? 0 : -1
        corners.bottomRightRadius: merged && root.placement !== "bottom" ? 0 : -1
        color: styled && !root.selected ? "transparent"
             : flatFilled ? (lifted || root.current || hover.hovered ? flatFill : root.tile ? Qt.alpha(ink, 0.08) : "transparent")
             : lifted || root.current ? (tinted ? Kirigami.ColorUtils.linearInterpolation(Kirigami.Theme.backgroundColor, Kirigami.Theme.highlightColor, root.activePane ? 0.25 : 0.12) : Kirigami.Theme.backgroundColor)
             : root.selected ? Qt.alpha(Kirigami.Theme.highlightColor, hover.hovered ? 0.36 : 0.28)
             : hover.hovered ? Qt.lighter(Kirigami.Theme.backgroundColor, 1.04)
             // (A tile is a tile at rest too, as Arc's favourites are.)
             : root.tile ? Qt.alpha(Kirigami.Theme.textColor, 0.07) : "transparent"
        border.width: styled || flat || WindowLook.linesHidden ? 0 : 1
        border.color: root.selected ? Qt.alpha(Kirigami.Theme.highlightColor, 0.7)
                    : lifted || root.current ? Kirigami.ColorUtils.linearInterpolation(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor, 0.15) : "transparent"
        // ...and has no border line on that edge (only between its side
        // borders); it is marked on the opposite edge.
        Rectangle {
            visible: bg.merged && !WindowLook.linesHidden
            anchors { left: parent.left; right: parent.right; leftMargin: parent.border.width; rightMargin: parent.border.width }
            anchors.top: root.placement === "bottom" ? parent.top : undefined
            anchors.bottom: root.placement === "bottom" ? undefined : parent.bottom
            height: parent.border.width
            color: parent.color
        }
        Loader {
            id: styleLoader
            anchors.fill: parent
            z: -1
            visible: !bg.lifted
            active: !root.vertical && !!root.browser.styledTabs
            // (Kept while inactive, for when it becomes active.)
            Component.onCompleted: setSource(Qt.resolvedUrl("StyledTab.qml"), {tab: root})
        }
        // The current tab's marker; container tabs always show theirs, in
        // the container's colour. (A style marks the current tab its own way.)
        Rectangle {
            visible: (root.current && !bg.styled && !bg.flat && !bg.tinted) || !!root.containerInfo
            // (Softer for the current tab of the pane that isn't active.)
            opacity: root.current && root.activePane ? 1 : 0.5
            // (A list on the right marks the side facing the page; a tile its lower edge.)
            readonly property bool side: root.vertical && !root.tile
            x: side && root.placement === "verticalRight" ? parent.width - width : 0
            y: side ? 0 : root.tile || root.placement === "bottom" ? parent.height - 2 : 0
            width: side ? 3 : parent.width
            height: side ? parent.height : 2
            radius: 1 * WindowLook.cornerScale
            color: root.containerInfo ? root.containerInfo.color : Kirigami.Theme.highlightColor
        }

        // A grouped tab's bar in the group's colour, on the side facing the page.
        Rectangle {
            visible: !!root.groupInfo && !root.vertical
            anchors { left: parent.left; right: parent.right }
            y: root.placement === "bottom" ? 0 : parent.height - height
            height: 2
            color: root.groupInfo ? root.groupInfo.color : "transparent"
        }

        RowLayout {
            anchors.fill: parent
            // (Shrunk to icons, every row has the list's; a pinned tab otherwise its own.)
            anchors.leftMargin: root.pinned && !root.iconOnly ? root.look.pinnedLeftPad : root.look.leftPad
            anchors.rightMargin: root.iconOnly ? root.look.roomyRightPad : root.pinned ? root.look.pinnedRightPad : root.look.rightPad
            spacing: Kirigami.Units.smallSpacing * (bg.flat ? 2 : 1)
            // Flat tabs across the window have their icon and title in the middle.
            readonly property bool centred: bg.flat && !root.vertical && !root.pinned
            Item { visible: parent.centred; Layout.fillWidth: true }
            // Tree-style tabs: collapse or expand what is under the tab.
            Kirigami.Icon {
                visible: root.treeCount > 0 && !root.iconOnly
                source: root.treeCollapsed ? "arrow-right" : "arrow-down"
                color: bg.ink
                opacity: twistyHover.hovered ? 1 : bg.flat ? 0.8 : 0.7
                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                Layout.preferredHeight: Layout.preferredWidth
                Accessible.role: Accessible.Button
                Accessible.name: root.treeCollapsed ? "Expand Tree" : "Collapse Tree"
                Accessible.onPressAction: root.browser.setTreeCollapsed(root.tabId, !root.treeCollapsed)
                HoverHandler { id: twistyHover }
                // Exclusive, so this doesn't also select the tab.
                TapHandler { gesturePolicy: TapHandler.ReleaseWithinBounds; onTapped: root.browser.setTreeCollapsed(root.tabId, !root.treeCollapsed) }
            }
            Item {
                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                Layout.preferredHeight: Kirigami.Units.iconSizes.small
                Layout.alignment: root.pinned ? Qt.AlignHCenter : Qt.AlignLeft
                Layout.fillWidth: root.pinned
                QQC2.BusyIndicator { anchors.fill: parent; running: root.loading; visible: root.loading; padding: 0 }
                TabIcon {
                    anchors.fill: parent
                    visible: !root.loading
                    // Unloaded tabs are drawn faded.
                    opacity: root.unloaded && !root.current ? 0.5 : 1
                    source: root.icon
                    ink: bg.ink
                }
            }
            QQC2.Label {
                visible: !root.pinned && !root.iconOnly
                Layout.fillWidth: true
                // (No wider than its text, for the room beside it to be shared.)
                Layout.maximumWidth: parent.centred ? Math.ceil(implicitWidth) : Number.POSITIVE_INFINITY
                Layout.preferredWidth: parent.centred ? Math.ceil(implicitWidth) : -1
                text: root.title
                color: bg.ink
                // A page's title is its own text: never markup.
                textFormat: Text.PlainText
                elide: Text.ElideRight
                opacity: root.current ? 1 : root.unloaded ? 0.55 : 0.8
                font.italic: root.unloaded && !root.current
            }
            Item { visible: parent.centred; Layout.fillWidth: true }
            // How many tabs a collapsed tree holds.
            QQC2.Label { visible: root.treeCollapsed && root.treeCount > 0 && !root.iconOnly; text: root.treeCount; color: bg.ink; opacity: bg.flat ? 0.8 : 0.6; font: Kirigami.Theme.smallFont }
            Kirigami.Icon {
                visible: root.capturing !== "" && !root.iconOnly
                source: root.stateIcon
                isMask: true
                color: Kirigami.Theme.negativeTextColor
                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                Layout.preferredHeight: Layout.preferredWidth
                Accessible.name: root.capturing === "microphone" ? "Uses the microphone" : root.capturing === "camera" ? "Uses the camera" : "Uses the camera and the microphone"
            }
            OpusWbToolButton {
                visible: (root.audible || root.muted) && !root.iconOnly
                icon.name: root.muted ? "audio-volume-muted" : "audio-volume-high"
                iconTint: bg.ink
                Layout.preferredWidth: Kirigami.Units.iconSizes.small + Kirigami.Units.smallSpacing * 2
                Layout.preferredHeight: Layout.preferredWidth
                padding: 0
                onClicked: { const t = root.browser.tabById(root.tabId); t.view.audioMuted = !t.view.audioMuted }
            }
            CloseButton {
                visible: !root.pinned && !root.iconOnly && (hover.hovered || root.current || bg.flat)
                text: "Close Tab"
                ink: bg.ink
                Layout.preferredWidth: Kirigami.Units.iconSizes.small
                Layout.preferredHeight: Kirigami.Units.iconSizes.small
                Layout.rightMargin: bg.flat ? 0 : Kirigami.Units.smallSpacing / 2
                onClicked: root.browser.closeTab(root.index)
            }
        }
        // With only the icon shown: that the tab listens, watches or plays, in its corner.
        Kirigami.Icon {
            visible: root.iconOnly && root.stateIcon !== ""
            anchors { right: parent.right; top: parent.top; margins: 1 }
            width: Math.round(Kirigami.Units.iconSizes.small * 0.75)
            height: width
            source: root.stateIcon
            isMask: true
            color: root.capturing !== "" ? Kirigami.Theme.negativeTextColor : bg.ink
        }
    }

    HoverHandler { id: hover }
    QQC2.ToolTip.text: PlainText.plain(root.containerInfo ? root.title + "\n" + root.containerInfo.name + " container" : root.title)
    QQC2.ToolTip.visible: hover.hovered && !dragHandler.active
    QQC2.ToolTip.delay: Kirigami.Units.toolTipDelay * 2

    // A click selects the tab; with Ctrl or Shift it selects several.
    TapHandler {
        acceptedButtons: Qt.LeftButton
        acceptedModifiers: Qt.NoModifier
        onTapped: root.collapsedTab ? root.toggleGroup() : root.browser.clickTab(root.index, Qt.NoModifier)
        onDoubleTapped: {}
    }
    TapHandler { acceptedButtons: Qt.LeftButton; acceptedModifiers: Qt.ControlModifier; onTapped: if (!root.collapsedTab) root.browser.clickTab(root.index, Qt.ControlModifier) }
    TapHandler { acceptedButtons: Qt.LeftButton; acceptedModifiers: Qt.ShiftModifier; onTapped: if (!root.collapsedTab) root.browser.clickTab(root.index, Qt.ShiftModifier) }
    TapHandler { acceptedButtons: Qt.MiddleButton; onTapped: if (!root.collapsedTab) root.browser.closeTab(root.index) }
    // Exclusive, so the tab bar's own menu doesn't open as well.
    TapHandler { acceptedButtons: Qt.RightButton; gesturePolicy: TapHandler.ReleaseWithinBounds; onTapped: root.collapsedTab ? root.browser.openGroupMenu(root.group, root) : root.openMenu() }

    Connections {
        target: root.tabList
        enabled: dragHandler.active
        function onScrollPosChanged() { Qt.callLater(dragHandler.update) }
    }

    // Drag to reorder: the tab swaps places with its neighbours as its
    // centre passes over them (pinned and unpinned tabs stay in their own
    // sections). In split view, a tab dragged over the other pane, its tab
    // strip or its page, goes there when let go (BrowserWindow.paneDropAt).
    // Dragged away from the tab bar, or out of the window, it gets a window of
    // its own (BrowserWindow.tabTearAt).
    DragHandler {
        id: dragHandler
        target: null
        // (Any way: along the strip, sideways in a tree for the tab's depth, and
        // out of the strip.)
        xAxis.enabled: true
        yAxis.enabled: true
        // Where the pointer is in the window (it is gone from the handler once let go).
        property point scenePos
        onCentroidChanged: if (active && centroid.pressedButtons !== Qt.NoButton) { scenePos = centroid.scenePosition; Qt.callLater(update) }
        // The tabs that go with it: its group, or its descendants.
        function moving() { return wholeGroup ? root.browser.groupTabs(root.group) : root.browser.treeTabs(root.tabId) }
        function tearing() { return root.browser.tabTearAt(root.tabList, root.vertical, scenePos, moving().length) }
        cursorShape: active ? Qt.ClosedHandCursor : Qt.ArrowCursor
        // Position along the strip at drag start, distance dragged, and how
        // far the strip has scrolled meanwhile give the dragged tab's
        // position in the strip's content (`pos`). It is updated once per
        // event-loop pass, as reacting to it moves tabs and scrolls the
        // strip, which would otherwise feed back into it.
        property real startPos: 0
        property real startScroll: 0
        property real pos: 0
        // Dragging the whole group: a collapsed group, or an open one by its
        // chip or tree header.
        property bool wholeGroup: false
        // Tree-style tabs: the depth at drag start, the one asked for by
        // dragging sideways, and the one the tab would get here.
        // Where its face was in it at drag start.
        property real startFaceY: 0
        // A tile: where it was in the grid at drag start.
        property real startX: 0
        property real startY: 0
        property int startDepth: 0
        property int wantedDepth: 0
        property int dropDepth: 0
        readonly property real along: root.vertical ? activeTranslation.y : activeTranslation.x
        readonly property real size: root.vertical ? root.height : root.width
        onActiveChanged: {
            root.tabList.draggedTab = active ? root : null
            if (active) {
                startFaceY = root.face.y
                startX = root.x
                startY = root.y
                startDepth = wantedDepth = dropDepth = root.treeDepth
                root.browser.treeDragging = true
                scenePos = centroid.scenePosition
                startPos = root.vertical ? root.y : root.x
                startScroll = root.tabList.scrollPos
                pos = startPos
                const p = centroid.pressPosition
                wholeGroup = root.collapsedTab || (root.groupFirst && (root.vertical ? p.y < root.headerHeight : p.x < root.groupTabWidth))
                if (!wholeGroup) root.browser.setCurrentIndex(root.index)
            } else {
                root.tabList.autoScroll = 0
                // (This tab's place in its strip is gone once it changes pane.)
                const browser = root.browser, id = root.tabId, gid = wholeGroup ? root.group : "", depth = wantedDepth
                const drop = browser.paneDropAt(id, scenePos)
                const away = !drop && tearing() ? moving() : null, at = scenePos
                browser.paneDrop = null
                browser.tabTear = null
                if (drop) browser.dragToPane(id, gid, drop.pane, drop.index)
                browser.finishTabDrag(gid ? -1 : id, drop ? 0 : depth)
                // (Once the drag is over: this tab is gone with it.)
                if (away) Qt.callLater(() => browser.moveTabsToNewWindow(away, at))
            }
        }
        onAlongChanged: if (active) Qt.callLater(update)
        // (Sideways too: for a tree's depth, and for a tile, which moves across its row.)
        onActiveTranslationChanged: if (active && (root.browser.treeEnabled || root.tile)) Qt.callLater(update)
        function update() {
            if (!active) return
            pos = startPos + along + root.tabList.scrollPos - startScroll
            // Over the other pane it stays where it is here.
            const drop = root.browser.paneDropAt(root.tabId, scenePos)
            root.browser.paneDrop = drop
            // Away from the tab bar too, where letting go gives it a window.
            const away = !drop && tearing()
            root.browser.tabTear = away ? {x: scenePos.x, y: scenePos.y, text: wholeGroup ? root.groupInfo.name + " (" + root.groupSize + ")" : root.treeCount > 0 ? root.title + " and " + root.treeCount + " more" : root.title} : null
            if (drop || away) { root.tabList.autoScroll = 0; return }
            // A tile goes to the place under its middle, across rows too (pinned tabs stay
            // among themselves, and have no tree or group).
            if (root.tile) {
                const at = root.tabList.indexAt(startX + activeTranslation.x + root.width / 2, startY + activeTranslation.y + root.height / 2)
                if (at < 0) return
                const to = root.browser.clampToSection(root.index, at)
                if (to !== root.index) root.browser.moveRangeTo(root.index, root.index, to)
                return
            }
            const centre = pos + size / 2
            let to = root.vertical ? root.tabList.indexAt(root.width / 2, centre) : root.tabList.indexAt(centre, root.height / 2)
            if (to < 0) to = centre < 0 ? 0 : root.browser.count - 1
            to = root.browser.clampToSection(root.index, to)
            if (wholeGroup) {
                const members = root.browser.groupTabs(root.group)
                const first = root.browser.indexOfTab(members[0]), last = root.browser.indexOfTab(members[members.length - 1])
                to = root.browser.dragTarget(first, last, to)
                if (to >= 0) root.browser.moveGroupTo(root.group, to)
            } else {
                // (Its descendants come along. Group membership and the place
                // in the tree follow when the drag ends.)
                const last = root.index + root.treeCount
                to = root.browser.dragTarget(root.index, last, to)
                if (to >= 0) {
                    const down = to > root.index
                    root.browser.moveRangeTo(root.index, last, to)
                    root.browser.dragGroupPreview(root.tabId, down)
                }
                wantedDepth = startDepth + Math.round(activeTranslation.x / root.treeStep)
                dropDepth = root.browser.treeDropDepth(root.index, root.index + root.treeCount, wantedDepth)
            }
            // Near an end of a crowded strip, scroll it (faster the further
            // the tab is pulled past the edge).
            const view = pos - root.tabList.scrollPos
            const length = root.vertical ? root.tabList.height : root.tabList.width
            const edge = size / 3
            let speed = 0
            if (view < edge) speed = -Math.min(20, 2 + (edge - view) / 4)
            else if (view + size > length - edge) speed = Math.min(20, 2 + (view + size - length + edge) / 4)
            root.tabList.autoScroll = speed
        }
    }

    // The tab's menu, made when it is first asked for: a menu of this size
    // for every tab was a quarter of what an open tab cost in memory.
    property var _menu: null
    function openMenu() {
        if (!_menu) _menu = menuComponent.createObject(root)
        tabList.openedMenu = _menu
        _menu.popup()
    }
    Component {
        id: menuComponent
        QQC2.Menu {
            id: menu
            // The tabs it acts on: the selection, if this tab is in it.
            property var targets: [root.tabId]
            readonly property int n: targets.length
            readonly property string tabsWord: n > 1 ? n + " Tabs" : "Tab"
            // The targets that can be unloaded now (not playing sound, with typed text,
            // …), whether any of them is loaded at all (for those that aren't there is
            // nothing to offer), and for one tab that can't be, why not.
            property var unloadable: []
            property bool anyLoaded: false
            property string whyNot: ""
            onAboutToShow: {
                targets = root.browser.actionTabs(root.tabId)
                unloadable = targets.filter(id => root.browser.whyNotUnloadTab(id, targets) === "")
                anyLoaded = targets.some(id => { const t = root.browser.tabById(id); return t && !t.unloaded })
                whyNot = targets.length === 1 && unloadable.length === 0 ? root.browser.whyNotUnloadTab(targets[0], targets) : ""
            }
            function inGroup() { return targets.some(id => root.browser.groupOf(id) !== "") }
            QQC2.MenuItem { text: "New Tab"; icon.name: "list-add"; onTriggered: root.browser.openTab(root.browser.app.newTabUrl(), {index: root.index + 1}) }
            MenuDivider {}
            QQC2.MenuItem { text: "Reload Tab"; icon.name: "view-refresh"; onTriggered: root.browser.tabById(root.tabId).view.reload() }
            QQC2.MenuItem { id: duplicateItem; text: "Duplicate Tab"; icon.name: "tab-duplicate"; onTriggered: { const t = root.browser.tabById(root.tabId); root.browser.openTab(t.url, {container: t.container, index: root.index + 1}) } }
            // Split view: the tab to the other pane (starting split view).
            QQC2.MenuItem {
                text: root.browser.split ? (menu.n > 1 ? "Move " + menu.n + " Tabs to Other Side" : "Move to Other Side") : (menu.n > 1 ? "Open " + menu.n + " Tabs in Split View" : "Open in Split View")
                icon.name: "view-split-left-right"
                enabled: root.browser.split || root.browser.count > menu.n
                onTriggered: root.browser.moveTabsToOtherPane(menu.targets)
            }
            // Tab groups.
            MenuDivider {}
            QQC2.MenuItem {
                id: newGroupItem
                visible: !root.pinned && (menu.n > 1 || !root.group)
                height: visible ? implicitHeight : 0
                text: "Add " + menu.tabsWord + " to New Group"
                icon.name: "folder-new"
                onTriggered: { const gid = root.browser.newGroupFor(menu.targets); if (gid) root.browser.renameGroup(gid) }
            }
            Instantiator {
                // The other groups of the tab's pane.
                // (The groups not holding all of the tabs already.)
                model: { root.browser.groupsVersion; menu.targets; return root.pinned ? [] : Object.keys(root.browser.tabGroups).filter(g => root.browser.paneOf(root.browser.groupTabs(g)[0]) === root.pane && menu.targets.some(id => root.browser.groupOf(id) !== g)) }
                delegate: QQC2.MenuItem {
                    required property string modelData
                    text: (menu.n > 1 ? "Add " + menu.n + " Tabs to “" : "Add to “") + (root.browser.tabGroups[modelData] || {}).name + "”"
                    icon.name: "tag"
                    icon.color: (root.browser.tabGroups[modelData] || {}).color
                    // (Once the menu is closed: this changes the groups it lists, which
                    // would remove this very item while it is being triggered.)
                    onTriggered: {
                        const targets = menu.targets, group = modelData, browser = root.browser
                        menu.close()
                        Qt.callLater(() => browser.addTabsToGroup(targets, group))
                    }
                }
                onObjectAdded: (i, o) => { let at = 0; for (let j = 0; j < menu.count; ++j) if (menu.itemAt(j) === newGroupItem) at = j + 1; menu.insertItem(at + i, o) }
                onObjectRemoved: (i, o) => menu.removeItem(o)
            }
            QQC2.MenuItem {
                visible: { root.browser.groupsVersion; return menu.inGroup() }
                height: visible ? implicitHeight : 0
                text: menu.n > 1 ? "Remove " + menu.n + " Tabs from Group" : "Remove from Group"
                icon.name: "edit-delete-remove"
                onTriggered: root.browser.removeTabsFromGroup(menu.targets)
            }
            // (A property: a Menu declared inside a Menu is always added to it.)
            property ContainerMenu _containerMenu: ContainerMenu {
                title: "Reopen in Container"
                app: root.browser.privateMode ? null : root.browser.app
                parentMenu: menu
                after: duplicateItem
                onChosen: c => { const t = root.browser.tabById(root.tabId); root.browser.openTab(t.url, {container: c, index: root.index + 1, background: false}) }
            }
            // To a saved session (not from a private window).
            property SendToSessionMenu _sendMenu: SendToSessionMenu {
                title: "Send " + menu.tabsWord + " to Session"
                win: root.browser
                parentMenu: menu
                after: newWindowItem
                tabs: () => menu.targets
            }
            // Tree-style tabs.
            QQC2.MenuItem {
                visible: root.treeCount > 0
                height: visible ? implicitHeight : 0
                text: root.treeCollapsed ? "Expand Tree" : "Collapse Tree"
                icon.name: root.treeCollapsed ? "arrow-down" : "arrow-right"
                onTriggered: root.browser.setTreeCollapsed(root.tabId, !root.treeCollapsed)
            }
            QQC2.MenuItem {
                visible: root.treeCount > 0
                height: visible ? implicitHeight : 0
                text: "Close Tree (" + (root.treeCount + 1) + " Tabs)"
                icon.name: "tab-close"
                onTriggered: root.browser.closeTabs(root.browser.treeTabs(root.tabId))
            }
            QQC2.MenuItem { text: root.pinned ? "Unpin Tab" : "Pin Tab"; icon.name: "window-pin"; onTriggered: root.browser.tabById(root.tabId).setPinned(!root.pinned) }
            QQC2.MenuItem {
                // Unloading frees a tab's memory; it reloads when shown again.
                // (Not there for tabs that are unloaded already. Where it can't be done
                // for the one tab, it says why.)
                visible: menu.anyLoaded
                height: visible ? implicitHeight : 0
                text: menu.unloadable.length > 1 ? "Unload " + menu.unloadable.length + " Tabs"
                      : menu.whyNot !== "" ? "Unload Tab (" + (({"browser page": "a page of opus-wb's", "pinned": "pinned tabs are kept"})[menu.whyNot] || menu.whyNot) + ")"
                      : "Unload Tab"
                icon.name: "media-playback-pause"
                enabled: menu.unloadable.length > 0
                onTriggered: root.browser.unloadTabs(menu.unloadable)
            }
            QQC2.MenuItem { text: root.muted ? "Unmute Tab" : "Mute Tab"; icon.name: root.muted ? "audio-volume-high" : "audio-volume-muted"; onTriggered: { const t = root.browser.tabById(root.tabId); t.view.audioMuted = !t.view.audioMuted } }
            QQC2.MenuItem {
                id: newWindowItem
                text: menu.n > 1 ? "Move " + menu.n + " Tabs to New Window" : "Move to New Window"
                icon.name: "window-new"
                // (Not a window's only tabs.)
                enabled: root.browser.count > menu.n
                onTriggered: { const browser = root.browser, ids = menu.targets; Qt.callLater(() => browser.moveTabsToNewWindow(ids)) }
            }
            QQC2.MenuItem { text: "Bookmark Tab…"; icon.name: "bookmark-new"; onTriggered: { const t = root.browser.tabById(root.tabId); Browser.addBookmark(t.url, t.title, ""); root.browser.toast("Bookmarked " + t.title, "bookmarks") } }
            QQC2.MenuItem { text: "Bookmark All Tabs"; icon.name: "bookmarks"; onTriggered: root.browser.bookmarkAllTabs() }
            MenuDivider {}
            QQC2.MenuItem { text: "Close Other Tabs"; onTriggered: root.browser.closeOtherTabs(root.index) }
            QQC2.MenuItem { text: "Close Tabs to the Right"; onTriggered: root.browser.closeTabsToRight(root.index) }
            QQC2.MenuItem { text: "Reopen Closed Tab"; icon.name: "edit-undo"; onTriggered: root.browser.reopenClosedTab(0) }
            MenuDivider {}
            QQC2.MenuItem { text: "Close " + menu.tabsWord; icon.name: "tab-close"; onTriggered: root.browser.closeTabs(menu.targets) }
            MenuDivider {}
            TabBarMenu { browser: root.browser }
        }
    }
}
