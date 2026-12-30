// Opus BR bridge world (QWebEngineScript::ApplicationWorld). Owns the
// QWebChannel connection for a tab and relays calls from extension
// content-script worlds.
(function (tokens) {
  'use strict';
  if (window !== top || globalThis.__opusBrBridge) return;
  Object.defineProperty(globalThis, '__opusBrBridge', { value: true });
  const ctxToken = new Map();
  const queue = [];
  let opus_br = null;
  const forward = (args) => (opus_br ? opus_br.call(...args) : queue.push(args));
  for (const token of tokens) {
    document.addEventListener('opus-br-up-' + token, (e) => {
      let m; try { m = JSON.parse(e.detail); } catch (x) { return; }
      ctxToken.set(m.ctx, token);
      forward([token, m.ctx, m.method, JSON.stringify(m.args), m.id]);
    });
  }
  const down = (token, json) => document.dispatchEvent(new CustomEvent('opus-br-down-' + token, { detail: json }));
  function onDeliver(json) {
    let d; try { d = JSON.parse(json); } catch (x) { return; }
    if (d.kind === 'reply') { const t = ctxToken.get(d.ctx); if (t) down(t, json); }
    else if (d.kind === 'deliver') {
      const seen = new Set();
      for (const c of d.ctxs) { const t = ctxToken.get(c); if (t && !seen.has(t)) { seen.add(t); down(t, json); } }
    }
  }
  // Screen Wake Lock: relay the page's requests (crates/opus-br/src/js/wakelock.js)
  // to the browser and its answers back.
  const wakeQueue = [];
  const toOpusBr = (fn) => (opus_br ? fn(opus_br) : wakeQueue.push(fn));
  document.addEventListener('opus-br-wakelock-request', (e) => { const id = +e.detail; if (id > 0) toOpusBr((k) => k.requestWakeLock(id)); });
  document.addEventListener('opus-br-wakelock-release', () => toOpusBr((k) => k.releaseWakeLock()));
  // Web MIDI (crates/opus-br/src/js/webmidi.js). Only ever strings: the page writes them.
  for (const [name, method] of [['opus-br-midi-request', 'requestMidi'], ['opus-br-midi-query', 'queryMidi'], ['opus-br-midi-op', 'midiOp']]) {
    document.addEventListener(name, (e) => { if (typeof e.detail === 'string') { const detail = e.detail; toOpusBr((k) => k[method] && k[method](detail)); } });
  }
  function init() {
    new QWebChannel(qt.webChannelTransport, (ch) => {
      opus_br = ch.objects.opus_br;
      opus_br.deliver.connect(onDeliver);
      if (opus_br.wakeLockAnswer) opus_br.wakeLockAnswer.connect((id, granted) => document.dispatchEvent(new CustomEvent('opus-br-wakelock-answer', { detail: JSON.stringify({ id, granted }) })));
      if (opus_br.midiToPage) opus_br.midiToPage.connect((name, detail) => document.dispatchEvent(new CustomEvent(name, { detail })));
      for (const fn of wakeQueue.splice(0)) fn(opus_br);
      for (const a of queue.splice(0)) opus_br.call(...a);
      if (globalThis.__opusBrFormsReady) globalThis.__opusBrFormsReady(opus_br);
      if (globalThis.__opusBrFillReady) globalThis.__opusBrFillReady(opus_br);
    });
  }
  (function wait(n) {
    if (globalThis.qt && qt.webChannelTransport) init();
    else if (n < 400) setTimeout(() => wait(n + 1), 5);
  })(0);
})(__OPUS_BR_TOKENS__);

// __OPUS_BR_FORMS__
