// opus-wb bridge world (QWebEngineScript::ApplicationWorld). Owns the
// QWebChannel connection for a tab and relays calls from extension
// content-script worlds.
(function (tokens) {
  'use strict';
  if (window !== top || globalThis.__opusWbBridge) return;
  Object.defineProperty(globalThis, '__opusWbBridge', { value: true });
  const ctxToken = new Map();
  const queue = [];
  let opus_wb = null;
  const forward = (args) => (opus_wb ? opus_wb.call(...args) : queue.push(args));
  for (const token of tokens) {
    document.addEventListener('opus-wb-up-' + token, (e) => {
      let m; try { m = JSON.parse(e.detail); } catch (x) { return; }
      ctxToken.set(m.ctx, token);
      forward([token, m.ctx, m.method, JSON.stringify(m.args), m.id]);
    });
  }
  const down = (token, json) => document.dispatchEvent(new CustomEvent('opus-wb-down-' + token, { detail: json }));
  function onDeliver(json) {
    let d; try { d = JSON.parse(json); } catch (x) { return; }
    if (d.kind === 'reply') { const t = ctxToken.get(d.ctx); if (t) down(t, json); }
    else if (d.kind === 'deliver') {
      const seen = new Set();
      for (const c of d.ctxs) { const t = ctxToken.get(c); if (t && !seen.has(t)) { seen.add(t); down(t, json); } }
    }
  }
  // Screen Wake Lock: relay the page's requests (crates/opus-wb/src/js/wakelock.js)
  // to the browser and its answers back.
  const wakeQueue = [];
  const toOpusWb = (fn) => (opus_wb ? fn(opus_wb) : wakeQueue.push(fn));
  document.addEventListener('opus-wb-wakelock-request', (e) => { const id = +e.detail; if (id > 0) toOpusWb((k) => k.requestWakeLock(id)); });
  document.addEventListener('opus-wb-wakelock-release', () => toOpusWb((k) => k.releaseWakeLock()));
  // Web MIDI (crates/opus-wb/src/js/webmidi.js). Only ever strings: the page writes them.
  for (const [name, method] of [['opus-wb-midi-request', 'requestMidi'], ['opus-wb-midi-query', 'queryMidi'], ['opus-wb-midi-op', 'midiOp']]) {
    document.addEventListener(name, (e) => { if (typeof e.detail === 'string') { const detail = e.detail; toOpusWb((k) => k[method] && k[method](detail)); } });
  }
  function init() {
    new QWebChannel(qt.webChannelTransport, (ch) => {
      opus_wb = ch.objects.opus_wb;
      opus_wb.deliver.connect(onDeliver);
      if (opus_wb.wakeLockAnswer) opus_wb.wakeLockAnswer.connect((id, granted) => document.dispatchEvent(new CustomEvent('opus-wb-wakelock-answer', { detail: JSON.stringify({ id, granted }) })));
      if (opus_wb.midiToPage) opus_wb.midiToPage.connect((name, detail) => document.dispatchEvent(new CustomEvent(name, { detail })));
      for (const fn of wakeQueue.splice(0)) fn(opus_wb);
      for (const a of queue.splice(0)) opus_wb.call(...a);
      if (globalThis.__opusWbFormsReady) globalThis.__opusWbFormsReady(opus_wb);
      if (globalThis.__opusWbFillReady) globalThis.__opusWbFillReady(opus_wb);
    });
  }
  (function wait(n) {
    if (globalThis.qt && qt.webChannelTransport) init();
    else if (n < 400) setTimeout(() => wait(n + 1), 5);
  })(0);
})(__OPUS_WB_TOKENS__);

// __OPUS_WB_FORMS__
