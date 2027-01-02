// Run with: node --test crates/opus-wb/qml/tablook.test.js
const test = require("node:test");
const assert = require("node:assert");
const fs = require("node:fs");
const src = fs
  .readFileSync(__dirname + "/tablook.js", "utf8")
  .replace(".pragma library", "");
const T = new Function(
  src + "\nreturn {metrics, grid, tileAt, tileIndexAt, MAX_COLUMNS};",
)();

// Breeze's units at the usual font: a line 18 pixels high, spacing of 4, icons of 16.
const u = { gridUnit: 18, smallSpacing: 4, icon: 16 };

test("by default, tabs are as big as they have always been", () => {
  for (const flat of [false, true]) {
    const m = T.metrics({}, u, flat);
    assert.strictEqual(m.barHeight, 18 * 2.2);
    assert.strictEqual(m.rowHeight, 18 * (flat ? 2.2 : 2));
    assert.strictEqual(m.leftPad, 8);
    assert.strictEqual(m.rightPad, flat ? 8 : 4);
    assert.strictEqual(m.roomyRightPad, 8);
    // (BrowserWindow's shrunk list: an icon and four spacings.)
    assert.strictEqual(m.iconsWidth, 16 + 4 * 4);
    // A pinned tab in a row.
    assert.ok(Math.abs(m.pinnedWidth - 18 * 2.4) < 1e-9);
    assert.deepStrictEqual(
      [m.pinnedLeftPad, m.pinnedRightPad],
      [8, flat ? 8 : 4],
      "its icon where it was",
    );
    assert.strictEqual(m.grid, false);
  }
});

test("Arc-like and custom padding size the tabs", () => {
  const arc = T.metrics({ "tabs.padding": "arc" }, u, false);
  assert.deepStrictEqual(
    [arc.tabX, arc.tabY, arc.rowHeight, arc.barHeight],
    [12, 9, 36, 36],
  );
  assert.strictEqual(arc.iconsWidth, 16 + 24);
  const mine = T.metrics(
    { "tabs.padding": "custom", "tabs.paddingX": 2, "tabs.paddingY": 0 },
    u,
    true,
  );
  assert.deepStrictEqual(
    [mine.leftPad, mine.rightPad, mine.rowHeight, mine.barHeight],
    [2, 2, 18, 18],
  );
  // Out of range or not a number: kept within bounds, or Arc's.
  const wild = T.metrics(
    { "tabs.padding": "custom", "tabs.paddingX": -5, "tabs.paddingY": "big" },
    u,
    false,
  );
  assert.deepStrictEqual([wild.tabX, wild.tabY], [0, 9]);
  assert.strictEqual(
    T.metrics({ "tabs.padding": "custom", "tabs.paddingX": 999 }, u, false)
      .tabX,
    40,
  );
  // Anything else is the default.
  assert.strictEqual(
    T.metrics({ "tabs.padding": "roomy" }, u, false).rowHeight,
    36,
  );
});

test("pinned tabs are like the tabs, Arc-like, or as chosen", () => {
  const like = T.metrics(
    { "tabs.padding": "custom", "tabs.paddingX": 6, "tabs.paddingY": 5 },
    u,
    false,
  );
  assert.strictEqual(like.pinnedWidth, 16 + 12);
  assert.strictEqual(
    like.tileHeight,
    like.rowHeight,
    "a tile is as high as a row",
  );
  const arc = T.metrics({ "tabs.pinnedPadding": "arc" }, u, false);
  assert.deepStrictEqual(
    [arc.pinnedWidth, arc.tileHeight, arc.tileGap],
    [56, 46, 8],
  );
  const mine = T.metrics(
    {
      "tabs.pinnedPadding": "custom",
      "tabs.pinnedPaddingX": 10,
      "tabs.pinnedPaddingY": 4,
    },
    u,
    false,
  );
  assert.deepStrictEqual([mine.pinnedWidth, mine.tileHeight], [36, 24]);
  assert.deepStrictEqual(
    [mine.pinnedLeftPad, mine.pinnedRightPad],
    [10, 10],
    "the icon in the middle",
  );
});

test("the grid fits as many tiles as it can, or keeps its columns", () => {
  const m = T.metrics(
    { "tabs.pinnedLayout": "grid", "tabs.pinnedPadding": "arc" },
    u,
    false,
  );
  assert.strictEqual(m.grid, true);
  // 252 px: 4 tiles of 56 and 3 gaps of 8 are 248.
  let g = T.grid(252, 9, m, false);
  assert.deepStrictEqual([g.columns, g.rows], [4, 3]);
  assert.strictEqual(g.tileWidth, (252 - 3 * 8) / 4, "they share the row");
  assert.strictEqual(g.height, 3 * 46 + 2 * 8);
  // Fewer tiles than fit: they share the whole row.
  g = T.grid(252, 2, m, false);
  assert.deepStrictEqual([g.columns, g.tileWidth], [2, (252 - 8) / 2]);
  // Too narrow for one: still one.
  assert.strictEqual(T.grid(20, 3, m, false).columns, 1);
  // A list of icons: one column.
  assert.strictEqual(T.grid(252, 9, m, true).columns, 1);
  // Chosen: three, however few.
  const three = T.metrics(
    { "tabs.pinnedLayout": "grid", "tabs.pinnedColumns": 3 },
    u,
    false,
  );
  g = T.grid(252, 2, three, false);
  assert.deepStrictEqual([g.columns, g.rows], [3, 1]);
  assert.strictEqual(
    T.metrics({ "tabs.pinnedColumns": 99 }, u, false).columns,
    T.MAX_COLUMNS,
  );
  // No tiles, no room.
  assert.strictEqual(T.grid(252, 0, m, false).height, 0);
});

test("tiles are found where they are drawn", () => {
  const m = T.metrics(
    { "tabs.pinnedLayout": "grid", "tabs.pinnedPadding": "arc" },
    u,
    false,
  );
  const g = T.grid(252, 6, m, false);
  for (let k = 0; k < 6; ++k) {
    const p = T.tileAt(k, g);
    assert.strictEqual(T.tileIndexAt(p.x + 1, p.y + 1, g, 6), k);
    assert.strictEqual(
      T.tileIndexAt(p.x + g.tileWidth - 1, p.y + g.tileHeight - 1, g, 6),
      k,
    );
  }
  // The second row's third place has no tile; below and before the grid, none.
  const empty = T.tileAt(6, g);
  assert.strictEqual(T.tileIndexAt(empty.x + 1, empty.y + 1, g, 6), -1);
  assert.strictEqual(T.tileIndexAt(5, g.height + 50, g, 6), -1);
  assert.strictEqual(T.tileIndexAt(-1, 5, g, 6), -1);
  // Past the last column's right edge: still the last column.
  assert.strictEqual(T.tileIndexAt(1000, 1, g, 6), 3);
});
