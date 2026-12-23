import Foundation

func jsonString(_ arr: [String]) -> String {
    (try? String(data: JSONSerialization.data(withJSONObject: arr), encoding: .utf8)) ?? "[]"
}

func chatHTML() -> String { return """
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<style>
@import url('https://fonts.googleapis.com/css2?family=JetBrains+Mono:wght@300;400;500&display=swap');
*,*::before,*::after{box-sizing:border-box;margin:0;padding:0}
:root{
  --bg:rgba(28,30,36,0.55);--surface:rgba(41,44,51,0.7);--border:rgba(255,255,255,0.08);
  --text:#d1d1d6;--muted:#6b6b7a;--accent:#4ade80;
  --user:#7dd3fc;--error:#f87171;--rec:#f87171;
  --font:'JetBrains Mono','Menlo',monospace;
}
html,body{height:100%;background:transparent;color:var(--text);
  font-family:var(--font);font-size:12.5px;line-height:1.6;
  overflow:hidden;-webkit-font-smoothing:antialiased}
#app{background:var(--bg);border-radius:12px;display:flex;flex-direction:column;height:100vh;overflow:hidden}
#header{display:flex;align-items:center;justify-content:space-between;
  padding:9px 14px;border-bottom:1px solid var(--border);
  background:var(--surface);-webkit-app-region:drag;
  user-select:none;-webkit-user-select:none;cursor:default;flex-shrink:0}
#header *{user-select:none;-webkit-user-select:none}
#dot{width:6px;height:6px;border-radius:50%;background:var(--accent);
  box-shadow:0 0 5px var(--accent);animation:pulse 2.5s ease-in-out infinite;
  pointer-events:none}
@keyframes pulse{0%,100%{opacity:1}50%{opacity:.35}}
#header-left{display:flex;align-items:center;gap:8px}
#backend-badge{font-size:9px;letter-spacing:.06em;text-transform:uppercase;
  color:var(--muted);padding:1px 5px;border:1px solid var(--border);border-radius:3px;
  pointer-events:none}
#autoscroll-btn{-webkit-appearance:none;appearance:none;background:none;
  border:1px solid var(--border);color:var(--muted);
  font-family:var(--font);font-size:12px;padding:1px 6px;border-radius:3px;
  cursor:pointer;transition:all .15s;line-height:1.4}
#autoscroll-btn.on{border-color:var(--accent);color:var(--accent)}
#autoscroll-btn:hover{border-color:var(--text);color:var(--text)}
.hdr-btn{-webkit-appearance:none;appearance:none;background:none;
  border:1px solid transparent;color:var(--muted);line-height:0;
  padding:3px 4px;border-radius:4px;cursor:pointer;transition:all .15s;-webkit-app-region:no-drag}
.hdr-btn:hover{color:var(--text);border-color:var(--border)}
.hdr-btn.on{color:var(--accent);border-color:rgba(74,222,128,.35)}
#opacity-wrap{position:relative;display:flex;align-items:center}
#opacity-popover{display:none;position:fixed;top:40px;right:68px;
  background:rgba(32,35,42,0.96);border:1px solid var(--border);border-radius:8px;
  padding:8px 10px;z-index:1000;box-shadow:0 8px 24px rgba(0,0,0,.35);
  min-width:170px;flex-direction:column;gap:5px}
#opacity-popover.open{display:flex}
#opacity-row{display:flex;align-items:center;justify-content:space-between;font-size:10px;color:var(--muted);letter-spacing:.04em;text-transform:uppercase}
#opacity-val{color:var(--accent);font-weight:500}
#opacity-slider{width:100%;accent-color:var(--accent);cursor:pointer;height:4px}
#slash-menu{display:none;margin:0 12px 6px;background:rgba(30,33,40,0.96);
  border:1px solid var(--border);border-radius:8px;overflow:hidden;
  max-height:190px;overflow-y:auto;box-shadow:0 8px 24px rgba(0,0,0,.3);flex-shrink:0}
#slash-menu.open{display:block}
.slash-opt{display:flex;align-items:baseline;justify-content:space-between;gap:10px;
  padding:6px 10px;cursor:pointer;border-bottom:1px solid rgba(255,255,255,0.04);transition:background .1s}
.slash-opt:last-child{border-bottom:none}
.slash-opt:hover,.slash-opt.active{background:rgba(74,222,128,.12)}
.slash-cmd{color:var(--accent);font-size:11.5px;font-weight:500;white-space:nowrap}
.slash-desc{color:var(--muted);font-size:10.5px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;text-align:right}
.msg.info{background:rgba(74,222,128,.06);border-color:rgba(74,222,128,.22)}
.msg.info .lbl{color:var(--accent)}
#toast{position:fixed;top:46px;right:14px;background:rgba(30,33,40,0.95);
  border:1px solid rgba(74,222,128,.4);color:var(--accent);font-size:10.5px;
  padding:4px 9px;border-radius:5px;opacity:0;pointer-events:none;
  transform:translateY(-4px);transition:opacity .18s,transform .18s;z-index:1100}
#toast.visible{opacity:1;transform:translateY(0)}
#model-wrap{position:relative;display:flex;align-items:center;gap:6px}
#model-btn{background:transparent;border:none;color:var(--muted);
  font-family:var(--font);font-size:11.5px;cursor:pointer;outline:none;
  -webkit-app-region:no-drag;padding:2px 6px;border-radius:3px;
  display:flex;align-items:center;gap:5px;transition:color .15s}
#model-btn:hover{color:var(--text)}
#model-name{color:var(--text)}
#model-dropdown{display:none;position:fixed;top:44px;left:14px;
  background:var(--surface);border:1px solid var(--border);border-radius:6px;
  min-width:220px;z-index:999;overflow-y:auto;max-height:calc(100vh - 60px);
  box-shadow:0 8px 24px rgba(0,0,0,.15)}
#model-dropdown.open{display:block}
.model-opt{padding:8px 14px;font-size:11.5px;cursor:pointer;color:var(--text);
  font-family:var(--font);transition:background .1s;white-space:nowrap}
.model-opt:hover{background:var(--border)}
.model-opt.active{color:var(--accent)}
#msgs{flex:1;overflow-y:auto;padding:14px;scroll-behavior:smooth}
#msgs::-webkit-scrollbar{width:3px}
#msgs::-webkit-scrollbar-thumb{background:var(--border);border-radius:2px}
.msg{position:relative;margin-bottom:16px;animation:fadein .15s ease;background:var(--surface);padding:12px;border-radius:8px;border:1px solid var(--border);transition:all 0.3s;}
.msg.user{background:transparent;border-color:transparent;padding:4px 0px;}
@keyframes fadein{from{opacity:0;transform:translateY(3px)}to{opacity:1;transform:none}}
.lbl{font-size:10px;letter-spacing:.07em;text-transform:uppercase;margin-bottom:3px;color:var(--muted)}
.msg.user .lbl{color:var(--user)}
.msg.ai .lbl{color:var(--accent)}
.msg.err .lbl{color:var(--error)}
.body{white-space:pre-wrap;word-break:break-word}
.body.rendered{white-space:normal}
.body.rendered h1{font-size:1.15em;font-weight:600;margin:10px 0 4px;color:#e5e5ea}
.body.rendered h2{font-size:1.05em;font-weight:600;margin:8px 0 3px;color:#e5e5ea}
.body.rendered h3{font-size:1em;font-weight:600;margin:6px 0 3px;color:#e5e5ea}
.body.rendered pre{background:rgba(0,0,0,.35);border-radius:6px;padding:10px 12px;
  overflow-x:auto;margin:8px 0;white-space:pre;border:1px solid var(--border);position:relative}
.code-copy-btn{position:absolute;top:6px;right:6px;background:rgba(0,0,0,.5);
  border:1px solid var(--border);color:var(--muted);
  padding:3px 5px;border-radius:3px;line-height:0;
  cursor:pointer;opacity:0;transition:opacity .15s,color .1s,border-color .1s}
.body.rendered pre:hover .code-copy-btn{opacity:1}
.code-copy-btn:hover{color:var(--accent);border-color:var(--accent)}
.body.rendered code{background:rgba(0,0,0,.3);border-radius:3px;padding:1px 5px;font-size:.92em}
.body.rendered pre code{background:none;padding:0;font-size:.9em}
.body.rendered ul,.body.rendered ol{padding-left:18px;margin:4px 0}
.body.rendered li{margin:2px 0}
.body.rendered strong{color:#e5e5ea;font-weight:600}
.body.rendered em{font-style:italic;color:#c8c8d0}
.body.rendered hr{border:none;border-top:1px solid var(--border);margin:10px 0}
.body.rendered del{text-decoration:line-through;color:var(--muted)}
.body.rendered a{color:var(--accent);text-decoration:none}
.body.rendered a:hover{text-decoration:underline}
.msg.user .body{color:var(--user)}
.msg.err .body{color:var(--error)}
.cursor::after{content:'▋';color:var(--accent);animation:blink .65s step-end infinite;margin-left:1px}
@keyframes blink{0%,100%{opacity:1}50%{opacity:0}}
.copy-btn{position:absolute;top:8px;right:8px;background:none;
  border:1px solid var(--border);color:var(--muted);
  padding:3px 5px;border-radius:3px;line-height:0;
  cursor:pointer;opacity:0;transition:opacity .15s, color .1s, border-color .1s}
.msg:hover .copy-btn{opacity:1}
.copy-btn:hover{color:var(--accent);border-color:var(--accent)}
.retry-btn{display:inline-block;margin-top:8px;background:none;
  border:1px solid var(--error);color:var(--error);
  font-family:var(--font);font-size:11px;padding:3px 10px;border-radius:3px;
  cursor:pointer;transition:all .15s}
.retry-btn:hover{background:var(--error);color:#1a1a1a}
#bottom{border-top:1px solid var(--border);background:var(--surface);
  padding:9px 14px;display:flex;align-items:flex-end;gap:6px;flex-shrink:0}
#inp{flex:1;background:transparent;border:none;color:var(--text);
  font-family:var(--font);font-size:12.5px;outline:none;resize:none;
  line-height:1.5;max-height:72px;overflow-y:auto;caret-color:var(--accent)}
#inp::placeholder{color:var(--muted)}
.action-btn{background:none;border:1px solid var(--border);color:var(--muted);
  font-family:var(--font);font-size:13px;padding:3px 8px;border-radius:4px;
  cursor:pointer;transition:all .15s;flex-shrink:0;margin-bottom:1px;line-height:1}
.action-btn:hover{border-color:var(--accent);color:var(--accent)}
#mic-btn{font-size:14px;padding:3px 7px}
#mic-btn.recording{border-color:var(--rec);color:var(--rec);animation:recpulse 1s ease-in-out infinite}
#mic-btn.transcribing{border-color:var(--muted);color:var(--muted);cursor:default}
@keyframes recpulse{0%,100%{box-shadow:0 0 0 0 rgba(248,113,113,.4)}50%{box-shadow:0 0 0 4px rgba(248,113,113,0)}}
#btn.stopping{border-color:var(--error);color:var(--error)}
#screenshot-btn{padding:5px 8px;line-height:0;font-size:13px}
#screenshot-btn.captured{border-color:var(--accent);color:var(--accent)}
#screenshot-indicator{display:none;font-size:10px;color:var(--accent);padding:3px 14px 0;
  letter-spacing:.03em;cursor:pointer}
#screenshot-indicator:hover{color:var(--error)}
#hint{font-size:10px;color:var(--muted);padding:4px 14px 0;display:none;letter-spacing:.03em}
#hint.visible{display:block}
#close-btn{-webkit-appearance:none;appearance:none;background:none;border:none;
  color:var(--muted);font-size:16px;line-height:1;
  cursor:pointer;padding:0 4px;transition:color .15s;-webkit-app-region:no-drag}
#close-btn:hover{color:var(--error)}
#settings-btn{-webkit-appearance:none;appearance:none;background:none;border:none;
  color:var(--muted);line-height:0;padding:0 4px;cursor:pointer;
  transition:color .15s,transform .3s;-webkit-app-region:no-drag}
#settings-btn:hover{color:var(--text);transform:rotate(45deg)}
</style>
</head>
<body>
<div id="app">
  <div id="header">
    <div id="header-left">
      <div id="dot"></div>
      <div id="model-wrap">
        <button id="model-btn">
          <span id="model-name">loading…</span>
          <span style="color:var(--muted);font-size:9px">▾</span>
        </button>
        <div id="model-dropdown"></div>
      </div>
      <span id="backend-badge">ollama</span>
    </div>
    <div style="display:flex;align-items:center;gap:4px;-webkit-app-region:no-drag">
      <button id="clear-btn" class="hdr-btn" title="New chat (⌘K)"><svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><line x1="12" y1="5" x2="12" y2="19"/><line x1="5" y1="12" x2="19" y2="12"/></svg></button>
      <button id="pin-btn" class="hdr-btn on" title="Always on top: on (/pin)"><svg width="12.5" height="12.5" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 17v5"/><path d="M9 10.76a2 2 0 0 1-1.11 1.79l-1.78.9A2 2 0 0 0 5 15.24V16a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1v-.76a2 2 0 0 0-1.11-1.79l-1.78-.9A2 2 0 0 1 15 10.76V7a1 1 0 0 1 1-1 1 1 0 0 0 1-1V4a1 1 0 0 0-1-1H8a1 1 0 0 0-1 1v1a1 1 0 0 0 1 1 1 1 0 0 1 1 1z"/></svg></button>
      <div id="opacity-wrap">
        <button id="opacity-btn" class="hdr-btn" title="Window opacity (/opacity)"><svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="9"/><path d="M12 3a9 9 0 0 1 0 18z" fill="currentColor"/></svg></button>
        <div id="opacity-popover">
          <div id="opacity-row"><span>Opacity</span><span id="opacity-val">100%</span></div>
          <input id="opacity-slider" type="range" min="20" max="100" step="5" value="100" />
        </div>
      </div>
      <button id="export-btn" class="hdr-btn" title="Export Markdown (/export)"><svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/><polyline points="7 10 12 15 17 10"/><line x1="12" y1="15" x2="12" y2="3"/></svg></button>
      <button id="autoscroll-btn" title="Auto-scroll">↓</button>
      <button id="settings-btn" title="Settings"><svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83-2.83l.06-.06A1.65 1.65 0 0 0 4.68 15a1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 2.83-2.83l.06.06A1.65 1.65 0 0 0 9 4.68a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 2.83l-.06.06A1.65 1.65 0 0 0 19.4 9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z"/></svg></button>
      <button id="close-btn" title="Close">×</button>
    </div>
  </div>
  <div id="toast"></div>
  <div id="msgs"></div>
  <div id="hint"></div>
  <div id="screenshot-indicator" title="Screenshot attached — click to remove">📎 screenshot attached</div>
  <div id="slash-menu"></div>
  <div id="bottom">
    <textarea id="inp" placeholder="Message or / for commands…" rows="1"></textarea>
    <button id="screenshot-btn" class="action-btn" title="Capture screen"><svg width="16" height="14" viewBox="0 0 16 14" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="square"><path d="M1 4V1h4M11 1h4v3M15 10v3h-4M5 13H1v-3"/></svg></button>
    <button id="mic-btn" class="action-btn" title="Record">🎙</button>
    <button id="btn" class="action-btn">↵</button>
  </div>
</div>
<script>
let model = '', busy = false, currentBody = null;
let screenshotPrompt = null;
function setScreenshotPrompt(p) { screenshotPrompt = p; }
let micState = 'idle', streaming = false;
let autoScroll = true;
let hasScreenshot = false;
let messages = [];
const CTX_WINDOW = 20;
let lastUserText = '';
let lastScreenshot = null;
let _messagesLenBeforeLastUser = 0;
let streamStartTime = 0, tokenCount = 0;

function setSavedModel(m) { window.savedModel = m; }

window.webkit.messageHandlers.loadModels.postMessage({});
window.webkit.messageHandlers.checkWhisper.postMessage({});
window.webkit.messageHandlers.initModel.postMessage({});

// ── Markdown ──────────────────────────────────────────────────────────────────
function inlineMd(text) {
  let s = text.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');
  s = s.replace(/`([^`]+)`/g, '<code>$1</code>');
  s = s.replace(/\\*\\*\\*(.+?)\\*\\*\\*/g, '<strong><em>$1</em></strong>');
  s = s.replace(/\\*\\*(.+?)\\*\\*/g, '<strong>$1</strong>');
  s = s.replace(/\\*([^\\s*][^*]*)\\*/g, '<em>$1</em>');
  s = s.replace(/~~(.+?)~~/g, '<del>$1</del>');
  return s;
}

function renderMarkdown(src) {
  const parts = src.split(/(```[\\s\\S]*?```)/);
  let out = '';
  for (let pi = 0; pi < parts.length; pi++) {
    const part = parts[pi];
    if (part.startsWith('```')) {
      const m = part.match(/```(\\w*)\\n?([\\s\\S]*?)```/);
      if (m) {
        const code = m[2].replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');
        out += '<pre><code>' + code + '</code></pre>';
      } else {
        out += part.replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');
      }
      continue;
    }
    const lines = part.split('\\n');
    let i = 0;
    while (i < lines.length) {
      const line = lines[i];
      const hm = line.match(/^(#{1,3})\\s+(.+)$/);
      if (hm) { out += '<h' + hm[1].length + '>' + inlineMd(hm[2]) + '</h' + hm[1].length + '>'; i++; continue; }
      if (/^[-*]{3,}$/.test(line.trim())) { out += '<hr>'; i++; continue; }
      if (/^[\\s]*[-*+]\\s/.test(line)) {
        out += '<ul>';
        while (i < lines.length && /^[\\s]*[-*+]\\s/.test(lines[i])) {
          out += '<li>' + inlineMd(lines[i].replace(/^[\\s]*[-*+]\\s+/, '')) + '</li>';
          i++;
        }
        out += '</ul>';
        continue;
      }
      if (/^[\\s]*\\d+\\.\\s/.test(line)) {
        out += '<ol>';
        while (i < lines.length && /^[\\s]*\\d+\\.\\s/.test(lines[i])) {
          out += '<li>' + inlineMd(lines[i].replace(/^[\\s]*\\d+\\.\\s+/, '')) + '</li>';
          i++;
        }
        out += '</ol>';
        continue;
      }
      if (!line.trim()) { out += '<br>'; i++; continue; }
      out += inlineMd(line) + '<br>';
      i++;
    }
  }
  return out;
}

// ── Copy icon SVGs ────────────────────────────────────────────────────────────
const COPY_ICON = '<svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="9" y="9" width="13" height="13" rx="2"/><path d="M5 15H4a2 2 0 0 1-2-2V4a2 2 0 0 1 2-2h9a2 2 0 0 1 2 2v1"/></svg>';
const CHECK_ICON = '<svg width="13" height="13" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="20 6 9 17 4 12"/></svg>';

// ── Code copy buttons ─────────────────────────────────────────────────────────
function addCodeCopyButtons(container) {
  container.querySelectorAll('pre').forEach(pre => {
    if (pre.querySelector('.code-copy-btn')) return;
    const cb = document.createElement('button');
    cb.className = 'code-copy-btn';
    cb.innerHTML = COPY_ICON;
    cb.addEventListener('click', e => {
      e.stopPropagation();
      const code = pre.querySelector('code');
      const text = (code ? code.textContent : pre.textContent);
      navigator.clipboard.writeText(text).then(() => {
        cb.innerHTML = CHECK_ICON;
        cb.style.color = 'var(--accent)';
        setTimeout(() => { cb.innerHTML = COPY_ICON; cb.style.color = ''; }, 1500);
      });
    });
    pre.appendChild(cb);
  });
}

// ── Model dropdown ────────────────────────────────────────────────────────────
const modelBtn      = document.getElementById('model-btn');
const modelName     = document.getElementById('model-name');
const modelDropdown = document.getElementById('model-dropdown');
const backendBadge  = document.getElementById('backend-badge');

modelBtn.addEventListener('click', e => { e.stopPropagation(); opacityPopover.classList.remove('open'); modelDropdown.classList.toggle('open'); });
document.addEventListener('click', () => { modelDropdown.classList.remove('open'); opacityPopover.classList.remove('open'); });

document.getElementById('close-btn').addEventListener('click', () => {
  window.webkit.messageHandlers.closeWindow.postMessage({});
});
document.getElementById('settings-btn').addEventListener('click', () => {
  window.webkit.messageHandlers.openSettings.postMessage({});
});

// ── Header quick actions: Clear, Pin, Opacity, Export ────────────────────────
const clearBtn       = document.getElementById('clear-btn');
const pinBtn         = document.getElementById('pin-btn');
const opacityBtn     = document.getElementById('opacity-btn');
const opacityPopover = document.getElementById('opacity-popover');
const opacitySlider  = document.getElementById('opacity-slider');
const opacityVal     = document.getElementById('opacity-val');
const exportBtn      = document.getElementById('export-btn');
const toastEl        = document.getElementById('toast');
let _toastTimer = null;

function showToast(text) {
  toastEl.textContent = text;
  toastEl.classList.add('visible');
  clearTimeout(_toastTimer);
  _toastTimer = setTimeout(() => toastEl.classList.remove('visible'), 2000);
}

function setOpacityUI(pct) {
  opacitySlider.value = pct;
  opacityVal.textContent = pct + '%';
}

function setPinUI(pinned) {
  pinBtn.classList.toggle('on', !!pinned);
  pinBtn.title = pinned ? 'Always on top: on (/pin)' : 'Always on top: off (/pin)';
}

function onClearChat() {
  if (streaming) {
    window.webkit.messageHandlers.stopStream.postMessage({});
    streaming = false; busy = false; currentBody = null;
    btn.textContent = '↵'; btn.classList.remove('stopping');
  }
  messages = [];
  lastUserText = '';
  lastScreenshot = null;
  _messagesLenBeforeLastUser = 0;
  document.getElementById('msgs').innerHTML = '';
  if (hasScreenshot) {
    clearScreenshotUI();
    window.webkit.messageHandlers.clearScreenshot.postMessage({});
  }
  closeSlashMenu();
  showToast('New chat started');
  document.getElementById('inp').focus();
}

function triggerExport() {
  window.webkit.messageHandlers.exportChat.postMessage({messages: messages, model: model});
}

function onInfoMarkdown(md, label) {
  const b = addMsg('info');
  const lbl = b.closest('.msg') && b.closest('.msg').querySelector('.lbl');
  if (lbl && label) lbl.textContent = label;
  b.setAttribute('data-raw', md);
  b.innerHTML = renderMarkdown(md);
  b.classList.add('rendered');
  const msgs = document.getElementById('msgs');
  msgs.scrollTop = msgs.scrollHeight;
}

function onCommandError(msg) {
  addMsg('err').textContent = msg;
}

clearBtn.addEventListener('click', e => { e.stopPropagation(); onClearChat(); });
pinBtn.addEventListener('click', e => { e.stopPropagation(); window.webkit.messageHandlers.togglePin.postMessage({}); });
exportBtn.addEventListener('click', e => { e.stopPropagation(); triggerExport(); });
opacityBtn.addEventListener('click', e => {
  e.stopPropagation();
  modelDropdown.classList.remove('open');
  opacityPopover.classList.toggle('open');
});
opacityPopover.addEventListener('click', e => e.stopPropagation());
opacitySlider.addEventListener('input', () => {
  const pct = Number(opacitySlider.value);
  opacityVal.textContent = pct + '%';
  window.webkit.messageHandlers.setOpacity.postMessage({opacity: pct / 100});
});

// ── Auto-scroll toggle ────────────────────────────────────────────────────────
const autoscrollBtn = document.getElementById('autoscroll-btn');
autoscrollBtn.classList.toggle('on', autoScroll);

autoscrollBtn.addEventListener('click', e => {
  e.stopPropagation();
  autoScroll = !autoScroll;
  autoscrollBtn.classList.toggle('on', autoScroll);
  autoscrollBtn.title = autoScroll ? 'Auto-scroll: on' : 'Auto-scroll: off';
  if (autoScroll) {
    const msgs = document.getElementById('msgs');
    msgs.scrollTop = msgs.scrollHeight;
  }
});

document.getElementById('msgs').addEventListener('scroll', () => {
  const msgs = document.getElementById('msgs');
  const atBottom = msgs.scrollHeight - msgs.scrollTop - msgs.clientHeight < 40;
  if (!atBottom && streaming) {
    autoScroll = false;
    autoscrollBtn.classList.remove('on');
  }
});

function receiveModels(models, backend) {
  backendBadge.textContent = backend;
  if (!models.length) { modelName.textContent = 'no models'; return; }
  const saved = window.savedModel; window.savedModel = null;
  if (saved) {
    const match = models.find(m => m === saved || m.startsWith(saved.split(':')[0]));
    if (match) model = match;
  }
  if (!model) model = models[0];
  const match = models.find(m => m === model || m.startsWith(model.split(':')[0]));
  model = match || models[0];
  modelName.textContent = model.split(':')[0];
  modelDropdown.innerHTML = '';
  models.forEach(m => {
    const div = document.createElement('div');
    div.className = 'model-opt' + (m === model ? ' active' : '');
    div.textContent = m;
    div.addEventListener('click', e => {
      e.stopPropagation(); model = m;
      modelName.textContent = m.split(':')[0];
      modelDropdown.querySelectorAll('.model-opt').forEach(el => el.classList.toggle('active', el.textContent === m));
      modelDropdown.classList.remove('open');
      window.webkit.messageHandlers.saveModel.postMessage({model: m});
    });
    modelDropdown.appendChild(div);
  });
}

// ── Whisper ───────────────────────────────────────────────────────────────────
function onWhisperStatus(hasBin, hasModel) {
  const hint = document.getElementById('hint');
  if (!hasBin) { hint.textContent = '⚠ whisper-cli not found. Install: brew install whisper-cpp'; hint.classList.add('visible'); }
  else if (!hasModel) { hint.textContent = '⚠ Whisper model not found. Download ggml-base.bin to /opt/homebrew/share/whisper-cpp/'; hint.classList.add('visible'); }
}

// ── Mic ───────────────────────────────────────────────────────────────────────
const micBtn = document.getElementById('mic-btn');
const btn    = document.getElementById('btn');

function shortcutLabel() {
  let s = '';
  if (shortcut.ctrl)  s += '⌃';
  if (shortcut.opt)   s += '⌥';
  if (shortcut.shift) s += '⇧';
  if (shortcut.cmd)   s += '⌘';
  s += shortcut.key.toUpperCase();
  return s || '—';
}

function toggleMic() {
  if (micState === 'idle') {
    micState = 'recording';
    micBtn.classList.add('recording');
    micBtn.title = 'Stop (' + shortcutLabel() + ')';
    window.webkit.messageHandlers.startRecording.postMessage({});
  } else if (micState === 'recording') {
    micBtn.classList.remove('recording');
    micBtn.title = 'Record (' + shortcutLabel() + ')';
    window.webkit.messageHandlers.stopRecording.postMessage({});
  }
}

micBtn.addEventListener('click', e => { e.preventDefault(); toggleMic(); });

let shortcut = {cmd:true, opt:true, ctrl:false, shift:false, key:''};
function setShortcut(s) { shortcut = s; }
let captureShortcut = {cmd:true, opt:true, ctrl:false, shift:false, key:'c'};
function setCaptureShortcut(s) { captureShortcut = s; }

const MOD_KEYS = new Set(['Meta','Alt','Control','Shift']);
let _scArmed = false, _scCapArmed = false;

function triggerCapture() {
  if (!hasScreenshot && !screenshotBtn.disabled) {
    screenshotBtn.innerHTML = '⏳';
    screenshotBtn.disabled = true;
    window.webkit.messageHandlers.captureScreen.postMessage({});
  }
}

document.addEventListener('keydown', e => {
  if (e.metaKey && !e.shiftKey && !e.altKey && !e.ctrlKey && e.key.toLowerCase() === 'k') {
    e.preventDefault();
    onClearChat();
    return;
  }
  if (captureShortcut.key &&
      e.metaKey===captureShortcut.cmd && e.altKey===captureShortcut.opt &&
      e.ctrlKey===captureShortcut.ctrl && e.shiftKey===captureShortcut.shift &&
      (e.key.toLowerCase()===captureShortcut.key ||
       e.code.toLowerCase()==='key'+captureShortcut.key)) {
    e.preventDefault(); _scArmed = false; _scCapArmed = false;
    triggerCapture(); return;
  }
  if (shortcut.key) {
    if (e.metaKey===shortcut.cmd && e.altKey===shortcut.opt &&
        e.ctrlKey===shortcut.ctrl && e.shiftKey===shortcut.shift &&
        (e.key.toLowerCase()===shortcut.key ||
         e.code.toLowerCase()==='key'+shortcut.key)) {
      e.preventDefault(); toggleMic();
    }
    return;
  }
  const micMatch = e.metaKey===shortcut.cmd && e.altKey===shortcut.opt &&
                   e.ctrlKey===shortcut.ctrl && e.shiftKey===shortcut.shift;
  const capMatch = e.metaKey===captureShortcut.cmd && e.altKey===captureShortcut.opt &&
                   e.ctrlKey===captureShortcut.ctrl && e.shiftKey===captureShortcut.shift;
  if (MOD_KEYS.has(e.key)) {
    if (!shortcut.key)        _scArmed    = micMatch;
    if (!captureShortcut.key) _scCapArmed = capMatch;
  } else {
    _scArmed = false; _scCapArmed = false;
  }
});

document.addEventListener('keyup', e => {
  if (!MOD_KEYS.has(e.key)) return;
  if (_scArmed)    { _scArmed = false;    toggleMic(); }
  if (_scCapArmed) { _scCapArmed = false; triggerCapture(); }
});

btn.addEventListener('click', e => {
  e.preventDefault();
  if (streaming) {
    window.webkit.messageHandlers.stopStream.postMessage({});
    streaming = false; busy = false;
    if (currentBody) {
      const raw = currentBody.textContent;
      currentBody.classList.remove('cursor');
      if (raw) {
        currentBody.setAttribute('data-raw', raw);
        currentBody.innerHTML = renderMarkdown(raw);
        currentBody.classList.add('rendered');
        addCodeCopyButtons(currentBody);
        messages.push({role: 'assistant', content: raw});
      } else {
        messages.length = _messagesLenBeforeLastUser;
      }
      showStreamStats();
    }
    currentBody = null;
    btn.textContent = '↵'; btn.classList.remove('stopping');
    return;
  }
  send();
});

function onRecordingStarted() { micState = 'recording'; }

function onTranscribing() {
  micState = 'transcribing';
  micBtn.classList.remove('recording');
  micBtn.classList.add('transcribing');
  micBtn.textContent = '⏳';
}

function onTranscription(text) {
  micState = 'idle';
  micBtn.classList.remove('recording','transcribing');
  micBtn.textContent = '🎙';
  micBtn.title = 'Record (' + shortcutLabel() + ')';
  if (text && text.trim()) {
    const inp = document.getElementById('inp');
    inp.value = text.trim();
    inp.style.height = 'auto';
    inp.style.height = Math.min(inp.scrollHeight, 72) + 'px';
    inp.focus();
  }
}

function onMicError(msg) {
  micState = 'idle';
  micBtn.classList.remove('recording','transcribing');
  micBtn.textContent = '🎙';
  micBtn.title = 'Record (' + shortcutLabel() + ')';
  addMsg('err').textContent = msg;
}

// ── Chat ──────────────────────────────────────────────────────────────────────
function addMsg(role) {
  const c = document.getElementById('msgs'), d = document.createElement('div');
  d.className = 'msg ' + role;
  const L = {user:'you', ai:model.split(':')[0], err:'error', info:'info'};
  d.innerHTML = '<div class="lbl">' + (L[role]||role) + '</div><div class="body"></div>';
  if (role === 'ai') {
    const copyBtn = document.createElement('button');
    copyBtn.className = 'copy-btn';
    copyBtn.title = 'Copy';
    copyBtn.innerHTML = COPY_ICON;
    copyBtn.addEventListener('click', () => {
      const body = d.querySelector('.body');
      const text = body.getAttribute('data-raw') || body.textContent;
      navigator.clipboard.writeText(text).then(() => {
        copyBtn.innerHTML = CHECK_ICON;
        copyBtn.style.color = 'var(--accent)';
        setTimeout(() => { copyBtn.innerHTML = COPY_ICON; copyBtn.style.color = ''; }, 1500);
      });
    });
    d.appendChild(copyBtn);
  }
  c.appendChild(d); c.scrollTop = c.scrollHeight;
  return d.querySelector('.body');
}

function appendToken(t) {
  if (!currentBody) return;
  tokenCount++;
  currentBody.textContent += t;
  if (autoScroll) {
    const msgs = document.getElementById('msgs');
    msgs.scrollTop = msgs.scrollHeight;
  }
}

function showStreamStats() {
  if (!currentBody || !streamStartTime) return;
  const elapsed = (Date.now() - streamStartTime) / 1000;
  if (elapsed < 0.1 || tokenCount < 2) return;
  const tps = (tokenCount / elapsed).toFixed(1);
  const lbl = currentBody.closest('.msg') && currentBody.closest('.msg').querySelector('.lbl');
  if (lbl) lbl.textContent = lbl.textContent.split('·')[0].trim() + ' · ' + tps + ' t/s';
}

function endStream(isError) {
  streaming = false; busy = false;
  btn.textContent = '↵'; btn.classList.remove('stopping');
  if (!currentBody) return;
  const raw = currentBody.textContent;
  currentBody.classList.remove('cursor');
  if (raw) {
    currentBody.setAttribute('data-raw', raw);
    currentBody.innerHTML = renderMarkdown(raw);
    currentBody.classList.add('rendered');
    addCodeCopyButtons(currentBody);
    messages.push({role: 'assistant', content: raw});
  } else {
    messages.length = _messagesLenBeforeLastUser;
  }
  showStreamStats();
  if (isError || !raw) {
    const msgDiv = currentBody.closest('.msg');
    const retryBtn = document.createElement('button');
    retryBtn.className = 'retry-btn';
    retryBtn.textContent = '↺ retry';
    retryBtn.addEventListener('click', () => {
      messages.length = _messagesLenBeforeLastUser;
      if (msgDiv) msgDiv.remove();
      sendText(lastUserText, lastScreenshot);
    });
    if (msgDiv) msgDiv.appendChild(retryBtn);
  }
  currentBody = null;
}

// ── Screenshot ────────────────────────────────────────────────────────────────
const screenshotBtn = document.getElementById('screenshot-btn');
const screenshotIndicator = document.getElementById('screenshot-indicator');
const SCREENSHOT_ICON = screenshotBtn.innerHTML;

screenshotBtn.addEventListener('click', e => {
  e.preventDefault();
  if (hasScreenshot) {
    clearScreenshotUI();
    window.webkit.messageHandlers.clearScreenshot.postMessage({});
  } else {
    screenshotBtn.innerHTML = '⏳';
    screenshotBtn.disabled = true;
    window.webkit.messageHandlers.captureScreen.postMessage({});
  }
});

screenshotIndicator.addEventListener('click', () => {
  clearScreenshotUI();
  window.webkit.messageHandlers.clearScreenshot.postMessage({});
});

function clearScreenshotUI() {
  hasScreenshot = false;
  screenshotBtn.innerHTML = SCREENSHOT_ICON;
  screenshotBtn.classList.remove('captured');
  screenshotBtn.title = 'Capture screen';
  screenshotBtn.disabled = false;
  screenshotIndicator.style.display = 'none';
}

function onScreenshotCaptured() {
  hasScreenshot = true;
  lastScreenshot = true;
  screenshotBtn.innerHTML = SCREENSHOT_ICON;
  screenshotBtn.classList.add('captured');
  screenshotBtn.title = 'Screenshot attached — click to remove';
  screenshotBtn.disabled = false;
  screenshotIndicator.style.display = 'block';
  document.getElementById('inp').focus();
}

function onScreenshotError() {
  screenshotBtn.innerHTML = SCREENSHOT_ICON;
  screenshotBtn.disabled = false;
  screenshotBtn.title = 'Screen capture failed — check System Settings > Privacy > Screen Recording';
}

function sendText(text, withScreenshot) {
  if (busy || !text) return;
  modelDropdown.classList.remove('open');
  const hasImg = !!(withScreenshot || hasScreenshot);
  addMsg('user').textContent = text + (hasImg ? ' 📎' : '');
  currentBody = addMsg('ai');
  currentBody.classList.add('cursor');
  busy = true; streaming = true;
  streamStartTime = Date.now(); tokenCount = 0;
  btn.textContent = '⏹'; btn.classList.add('stopping');
  lastUserText = text;
  lastScreenshot = hasImg;
  _messagesLenBeforeLastUser = messages.length;
  messages.push({role: 'user', content: text});
  if (hasScreenshot) clearScreenshotUI();
  const ctx = hasImg
    ? [messages[messages.length - 1]]
    : (messages.length > CTX_WINDOW ? messages.slice(-CTX_WINDOW) : messages);
  window.webkit.messageHandlers.sendMessage.postMessage({messages: ctx, model: model, screenshot: hasImg || null});
}

// ── Slash commands autocomplete ───────────────────────────────────────────────
let slashCommands = [];
let slashMatches = [];
let slashIndex = 0;
let slashSelectedByKey = false;
const slashMenu = document.getElementById('slash-menu');

function setSlashCommands(list) { slashCommands = Array.isArray(list) ? list : []; }

function closeSlashMenu() {
  slashMenu.classList.remove('open');
  slashMenu.innerHTML = '';
  slashMatches = [];
  slashIndex = 0;
  slashSelectedByKey = false;
}

function updateSlashMenu() {
  const inp = document.getElementById('inp');
  const val = inp.value;
  if (!val.startsWith('/') || /\\s/.test(val)) { closeSlashMenu(); return; }
  const q = val.toLowerCase();
  slashMatches = q === '/' ? slashCommands.slice() : slashCommands.filter(c => c.name.startsWith(q));
  if (!slashMatches.length) { closeSlashMenu(); return; }
  if (slashIndex >= slashMatches.length) slashIndex = 0;
  slashMenu.innerHTML = '';
  slashMatches.forEach((cmd, idx) => {
    const row = document.createElement('div');
    row.className = 'slash-opt' + (idx === slashIndex ? ' active' : '');
    const left = document.createElement('span');
    left.className = 'slash-cmd';
    left.textContent = cmd.usage;
    const right = document.createElement('span');
    right.className = 'slash-desc';
    right.textContent = cmd.summary;
    row.appendChild(left);
    row.appendChild(right);
    row.addEventListener('mousedown', e => {
      e.preventDefault();
      applySlashSelection(cmd, true);
    });
    slashMenu.appendChild(row);
  });
  slashMenu.classList.add('open');
}

function applySlashSelection(cmd, executeImmediate) {
  const inp = document.getElementById('inp');
  const needsArg = cmd.usage.includes('<') || cmd.usage.includes('[');
  if (needsArg && cmd.category === 'action') {
    inp.value = cmd.name + ' ';
    closeSlashMenu();
    inp.focus();
  } else if (needsArg && !executeImmediate) {
    inp.value = cmd.name + ' ';
    closeSlashMenu();
    inp.focus();
  } else if (needsArg && cmd.category === 'prompt' && !hasScreenshot) {
    inp.value = cmd.name + ' ';
    closeSlashMenu();
    inp.focus();
  } else {
    inp.value = '';
    inp.style.height = 'auto';
    closeSlashMenu();
    window.webkit.messageHandlers.runSlashCommand.postMessage({input: cmd.name});
  }
}

function send() {
  const inp = document.getElementById('inp');
  let text = inp.value.trim();
  if (!text && hasScreenshot) text = screenshotPrompt || 'Look at this screenshot. Find any programming problem, error, or bug and explain how to fix it.';
  if (!text) return;
  inp.value = ''; inp.style.height = 'auto';
  closeSlashMenu();
  if (text.startsWith('/')) {
    window.webkit.messageHandlers.runSlashCommand.postMessage({input: text});
    return;
  }
  sendText(text);
}

const inpEl = document.getElementById('inp');
inpEl.addEventListener('input', updateSlashMenu);
inpEl.addEventListener('keydown', e => {
  if (e.metaKey && !e.shiftKey && !e.altKey && !e.ctrlKey && e.key.toLowerCase() === 'k') {
    e.preventDefault();
    onClearChat();
    return;
  }
  if (slashMenu.classList.contains('open') && slashMatches.length) {
    if (e.key === 'ArrowDown') {
      e.preventDefault();
      slashIndex = (slashIndex + 1) % slashMatches.length;
      slashSelectedByKey = true;
      updateSlashMenu();
      return;
    }
    if (e.key === 'ArrowUp') {
      e.preventDefault();
      slashIndex = (slashIndex - 1 + slashMatches.length) % slashMatches.length;
      slashSelectedByKey = true;
      updateSlashMenu();
      return;
    }
    if (e.key === 'Tab') {
      e.preventDefault();
      applySlashSelection(slashMatches[slashIndex], false);
      return;
    }
    if (e.key === 'Enter' && !e.shiftKey && (slashSelectedByKey || inpEl.value.trim() === '/')) {
      e.preventDefault();
      applySlashSelection(slashMatches[slashIndex], true);
      return;
    }
    if (e.key === 'Escape') {
      e.preventDefault();
      closeSlashMenu();
      return;
    }
  }
  if (e.key === 'Enter' && !e.shiftKey) { e.preventDefault(); send(); }
  setTimeout(() => { e.target.style.height = 'auto'; e.target.style.height = Math.min(e.target.scrollHeight, 72) + 'px'; }, 0);
});

</script>
</body>
</html>
""" }
