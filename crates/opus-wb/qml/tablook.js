.pragma library
// How big tabs are and where pinned tabs go: the room around a tab's icon and title
// ("tabs.padding": "default" | "arc" | "custom", with "tabs.paddingX" / "tabs.paddingY"),
// the pinned tabs' own ("tabs.pinnedPadding": "tabs" | "arc" | "custom"), and pinned tabs in
// a row with the others or as a grid of tiles above a vertical list, as Arc has its
// favourites ("tabs.pinnedLayout": "row" | "grid", "tabs.pinnedColumns": 0 for as many as
// fit). Sizes are in pixels. BrowserWindow.tabLook, TabStrip.qml, TabButton.qml and
// PinnedGrid.qml; tested with node: tablook.test.js.

// Arc's sidebar, near enough: its rows, and its favourites' tiles (a larger icon's room).
const ARC_TAB = {x: 12, y: 9}
const ARC_TILE = {x: 20, y: 15}
const ARC_GAP = 8
// As far as Settings goes.
const MAX_PADDING = 40
const MAX_COLUMNS = 8

// A whole number from `v`, within lo..hi; `dflt` for what isn't one.
function whole(v, lo, hi, dflt) {
    return Number.isInteger(v) ? Math.max(lo, Math.min(hi, v)) : dflt
}

// s: the settings (by key), u: {gridUnit, smallSpacing, icon}, flat: Starkly's tabs.
function metrics(s, u, flat) {
    const kind = ["arc", "custom"].includes(s["tabs.padding"]) ? s["tabs.padding"] : "default"
    const pinnedKind = ["arc", "custom"].includes(s["tabs.pinnedPadding"]) ? s["tabs.pinnedPadding"] : "tabs"
    const custom = (key, dflt) => whole(s[key], 0, MAX_PADDING, dflt)
    // The tabs'. A line of text is a grid unit high; by default a horizontal tab bar is
    // 2.2 of them and a row of a vertical list 2 (2.2 flat).
    let tab
    if (kind === "default") {
        tab = {
            x: u.smallSpacing * 2,
            barHeight: u.gridUnit * 2.2,
            rowHeight: u.gridUnit * (flat ? 2.2 : 2),
            leftPad: u.smallSpacing * 2,
            rightPad: u.smallSpacing * (flat ? 2 : 1),
            roomyRightPad: u.smallSpacing * 2,
        }
        tab.y = (tab.rowHeight - u.gridUnit) / 2
    } else {
        const p = kind === "arc" ? ARC_TAB : {x: custom("tabs.paddingX", ARC_TAB.x), y: custom("tabs.paddingY", ARC_TAB.y)}
        tab = {x: p.x, y: p.y, barHeight: u.gridUnit + 2 * p.y, rowHeight: u.gridUnit + 2 * p.y, leftPad: p.x, rightPad: p.x, roomyRightPad: p.x}
    }
    // The pinned tabs': their icon alone, with room around it. Like the tabs' by default,
    // where a pinned tab is 2.4 grid units wide, as it has always been.
    let pin
    if (pinnedKind === "tabs") pin = {x: kind === "default" ? (u.gridUnit * 2.4 - u.icon) / 2 : tab.x, y: tab.y}
    else if (pinnedKind === "arc") pin = ARC_TILE
    else pin = {x: custom("tabs.pinnedPaddingX", ARC_TILE.x), y: custom("tabs.pinnedPaddingY", ARC_TILE.y)}
    const pinnedWidth = u.icon + 2 * pin.x
    return {
        tabX: tab.x,
        tabY: tab.y,
        barHeight: tab.barHeight,
        rowHeight: tab.rowHeight,
        leftPad: tab.leftPad,
        rightPad: tab.rightPad,
        roomyRightPad: tab.roomyRightPad,
        // A vertical list shrunk to its icons: an icon with the room it has in the open list.
        iconsWidth: u.icon + 2 * tab.leftPad,
        // In a row, a pinned tab's icon is in its middle: no other room than its width.
        pinnedWidth: pinnedWidth,
        pinnedPadX: pin.x,
        pinnedPadY: pin.y,
        // The room beside a pinned tab's icon: the tabs' by default (as it has always been),
        // else the same on both sides.
        pinnedLeftPad: pinnedKind === "tabs" && kind === "default" ? tab.leftPad : pin.x,
        pinnedRightPad: pinnedKind === "tabs" && kind === "default" ? tab.rightPad : pin.x,
        // The grid.
        grid: s["tabs.pinnedLayout"] === "grid",
        columns: whole(s["tabs.pinnedColumns"], 0, MAX_COLUMNS, 0),
        tileMinWidth: pinnedWidth,
        // (Like the tabs: as high as a row of the list.)
        tileHeight: pinnedKind === "tabs" ? tab.rowHeight : u.icon + 2 * pin.y,
        tileGap: pinnedKind === "arc" ? ARC_GAP : u.smallSpacing,
    }
}

// The grid for `count` tiles in `width`: how many columns, and the tiles' size. "Fit":
// as many as fit at their least width, no more than there are tiles, sharing the row
// (CSS's auto-fit); a chosen number keeps its columns however few tiles there are. A
// list shrunk to its icons has one.
function grid(width, count, m, iconsOnly) {
    const gap = m.tileGap
    const fit = Math.max(1, Math.floor((width + gap) / (m.tileMinWidth + gap)))
    const columns = iconsOnly ? 1 : m.columns > 0 ? m.columns : Math.max(1, Math.min(fit, count))
    const rows = Math.ceil(count / columns)
    return {
        columns: columns,
        rows: rows,
        gap: gap,
        tileWidth: Math.max(0, (width - (columns - 1) * gap) / columns),
        tileHeight: m.tileHeight,
        height: rows > 0 ? rows * m.tileHeight + (rows - 1) * gap : 0,
    }
}

// Where the k-th tile is.
function tileAt(k, g) {
    if (k < 0) return {x: 0, y: 0}
    return {x: (k % g.columns) * (g.tileWidth + g.gap), y: Math.floor(k / g.columns) * (g.tileHeight + g.gap)}
}

// Which tile a point is on (a gap counts for the tile before it), -1 outside.
function tileIndexAt(x, y, g, count) {
    if (count === 0 || x < 0 || y < 0) return -1
    const col = Math.min(g.columns - 1, Math.floor(x / (g.tileWidth + g.gap)))
    const row = Math.floor(y / (g.tileHeight + g.gap))
    if (row >= g.rows) return -1
    const k = row * g.columns + col
    return k < count ? k : -1
}
