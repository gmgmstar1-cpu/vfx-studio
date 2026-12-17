#!/data/data/com.termux/files/usr/bin/bash
echo "🚀 جاري ترقية VFX Studio إلى نسخة CapCut الاحترافية V3..."

cat << 'HTML' > index.html
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
  <title>VFX Studio AI - محرر الفيديو الاحترافي</title>
  <link rel="manifest" href="manifest.json">
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <header class="top-bar">
    <div class="brand" id="brandHome">
      <span class="brand-icon">⚡</span>
      <div class="brand-text">VFX <span>STUDIO</span> <small>AI</small></div>
    </div>
    <div class="top-actions">
      <button id="btnAiSmart" class="btn-ai">✨ مونتاج ذكي</button>
      <button id="btnPro" class="btn-gold">👑 Pro</button>
    </div>
  </header>

  <main class="stage">
    <div class="video-wrapper" id="videoWrapper">
      <video id="videoPreview" playsinline></video>
      <div id="textOverlay" class="text-overlay"></div>
      <div id="aiBadge" class="ai-badge">✨ AI Ready</div>
      <div id="emptyState" class="empty-state">
        <div class="empty-icon">🎬</div>
        <p>اضغط لاستيراد فيديو من هاتفك</p>
      </div>
      <!-- شريط تقدم التصدير -->
      <div id="exportOverlay" class="export-overlay hidden">
        <div class="export-box">
          <div class="export-title">جاري تصدير الفيديو...</div>
          <div class="progress-bar"><div id="exportProgressFill" class="progress-fill"></div></div>
          <div id="exportPercent" class="export-percent">0%</div>
        </div>
      </div>
    </div>

    <div class="playback-bar">
      <button id="btnPlay" class="play-btn">▶</button>
      <span id="timeDisplay" class="time-display">00:00 / 00:00</span>
      <input type="range" id="seekBar" class="seek-bar" min="0" max="100" value="0">
      <button id="btnSpeed" class="speed-btn">1x</button>
    </div>
  </main>

  <!-- لوحة AI -->
  <section class="ai-panel">
    <div class="ai-header">
      <span>🤖 مدير المونتاج الذكي (AI Agent)</span>
      <span class="ai-status" id="aiStatus">جاهز</span>
    </div>
    <div class="ai-chat" id="aiChat">
      <div class="ai-msg bot">مرحباً! اضغط "✨ مونتاج ذكي" أو اكتب أمرك مثل: "سينمائي + عنوان: عرض خاص"</div>
    </div>
    <div class="ai-input-row">
      <input type="text" id="aiInput" placeholder="اكتب أمر المونتاج بالعربية...">
      <button id="aiSend" class="btn-gold">إرسال</button>
    </div>
    <div class="quick-prompts">
      <button class="chip" data-prompt="سينمائي">🎞️ سينمائي</button>
      <button class="chip" data-prompt="أبيض وأسود">⚫ أبيض وأسود</button>
      <button class="chip" data-prompt="نيون">🌈 نيون</button>
      <button class="chip" data-prompt="قص 3 ثواني">✂️ قص 3 ثواني</button>
      <button class="chip" data-prompt="سرعة 2x">⏩ سرعة 2x</button>
    </div>
  </section>

  <!-- أدوات CapCut السفلية -->
  <nav class="bottom-nav">
    <button class="nav-item active" data-tab="media">🎬<span>وسائط</span></button>
    <button class="nav-item" data-tab="text">🔤<span>نص</span></button>
    <button class="nav-item" data-tab="filter">✨<span>فلاتر</span></button>
    <button class="nav-item" data-tab="audio">🎵<span>صوت</span></button>
    <button class="nav-item" data-tab="ratio">📐<span>أبعاد</span></button>
    <button class="nav-item" data-tab="export">📤<span>تصدير</span></button>
  </nav>

  <div class="tool-sheet" id="toolSheet">
    <div class="sheet-handle"></div>
    <div id="sheetContent" class="sheet-content"></div>
  </div>

  <div id="toast" class="toast"></div>
  <input type="file" id="fileInput" accept="video/*" hidden>
  <input type="file" id="audioInput" accept="audio/*" hidden>

  <script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2"></script>
  <script src="config.js"></script>
  <script src="app.js"></script>
</body>
</html>
HTML

cat << 'CSS' > style.css
* { box-sizing: border-box; margin: 0; padding: 0; -webkit-tap-highlight-color: transparent; }
:root {
  --gold: #f5b700; --gold-dark: #c99600; --bg: #0a0a0a;
  --panel: #141414; --border: #262626; --text: #f2f2f2; --muted: #888;
}
body {
  background: var(--bg); color: var(--text);
  font-family: 'Segoe UI', Tahoma, sans-serif;
  height: 100dvh; display: flex; flex-direction: column; overflow: hidden;
}
.hidden { display: none !important; }
.top-bar {
  display: flex; justify-content: space-between; align-items: center;
  padding: 10px 14px; background: #0f0f0f; border-bottom: 1px solid var(--border); flex-shrink: 0;
}
.brand { display: flex; align-items: center; gap: 8px; font-weight: 800; font-size: 15px; }
.brand-icon { background: var(--gold); color: #000; border-radius: 6px; padding: 2px 6px; }
.brand-text span { color: var(--gold); }
.brand-text small { font-size: 10px; background: #222; color: var(--gold); padding: 2px 5px; border-radius: 4px; margin-right: 4px; }
.top-actions { display: flex; gap: 6px; align-items: center; }
.btn-gold {
  background: linear-gradient(135deg, var(--gold), var(--gold-dark));
  color: #000; border: none; padding: 7px 11px; border-radius: 8px; font-weight: 700; font-size: 12px;
}
.btn-ai {
  background: linear-gradient(135deg, #a855f7, #ec4899); color: #fff;
  border: none; padding: 7px 11px; border-radius: 8px; font-weight: 700; font-size: 12px;
  box-shadow: 0 0 12px rgba(168,85,247,0.5);
}
.stage { flex: 1; display: flex; flex-direction: column; padding: 8px 10px; gap: 8px; min-height: 0; }
.video-wrapper {
  flex: 1; background: #000; border: 1px solid var(--border); border-radius: 14px;
  position: relative; overflow: hidden; display: flex; align-items: center; justify-content: center;
}
#videoPreview { max-width: 100%; max-height: 100%; object-fit: contain; }
.text-overlay {
  position: absolute; bottom: 12%; left: 0; right: 0; text-align: center;
  font-weight: 800; font-size: 22px; color: #fff; padding: 0 10px;
  text-shadow: 0 2px 10px rgba(0,0,0,0.9); pointer-events: none;
}
.ai-badge {
  position: absolute; top: 10px; right: 10px; background: rgba(245,183,0,0.15);
  border: 1px solid var(--gold); color: var(--gold); font-size: 11px;
  padding: 3px 8px; border-radius: 20px;
}
.empty-state {
  position: absolute; inset: 0; display: flex; flex-direction: column;
  align-items: center; justify-content: center; color: var(--muted); gap: 8px;
  background: radial-gradient(circle at center, #151515, #000);
}
.empty-icon { font-size: 40px; opacity: 0.6; }

/* شريط التصدير */
.export-overlay {
  position: absolute; inset: 0; background: rgba(0,0,0,0.85);
  display: flex; align-items: center; justify-content: center; z-index: 20;
}
.export-box {
  background: #141414; border: 1px solid var(--gold); border-radius: 14px;
  padding: 20px; width: 80%; max-width: 300px; text-align: center;
}
.export-title { color: var(--gold); font-weight: 700; margin-bottom: 12px; font-size: 14px; }
.progress-bar { background: #222; height: 10px; border-radius: 10px; overflow: hidden; }
.progress-fill {
  background: linear-gradient(90deg, var(--gold), #ffd700);
  height: 100%; width: 0%; transition: width 0.2s;
}
.export-percent { color: #fff; font-size: 13px; margin-top: 8px; font-weight: 700; }

.playback-bar {
  display: flex; align-items: center; gap: 8px; background: var(--panel);
  padding: 8px 10px; border-radius: 12px; border: 1px solid var(--border);
}
.play-btn {
  width: 36px; height: 36px; border-radius: 50%; border: none;
  background: var(--gold); color: #000; font-size: 16px; font-weight: bold;
}
.time-display { font-size: 11px; color: var(--muted); min-width: 80px; text-align: center; }
.seek-bar { flex: 1; accent-color: var(--gold); }
.speed-btn {
  background: #222; border: 1px solid var(--border); color: var(--gold);
  padding: 6px 8px; border-radius: 6px; font-size: 12px; font-weight: 700;
}

.ai-panel {
  background: #101010; border-top: 1px solid var(--border);
  padding: 8px 10px; display: flex; flex-direction: column; gap: 6px; flex-shrink: 0;
}
.ai-header { display: flex; justify-content: space-between; font-size: 12px; color: var(--gold); font-weight: 700; }
.ai-status { color: #4ade80; font-size: 11px; }
.ai-chat {
  max-height: 60px; overflow-y: auto; display: flex; flex-direction: column; gap: 4px;
  font-size: 11px; padding: 4px; background: #0a0a0a; border-radius: 8px;
}
.ai-msg { padding: 4px 8px; border-radius: 8px; max-width: 90%; }
.ai-msg.bot { background: #1c1c1c; color: #ddd; align-self: flex-start; }
.ai-msg.user { background: var(--gold); color: #000; align-self: flex-end; font-weight: 600; }
.ai-input-row { display: flex; gap: 6px; }
.ai-input-row input {
  flex: 1; background: #1a1a1a; border: 1px solid #333; color: #fff;
  padding: 8px 10px; border-radius: 8px; font-size: 13px;
}
.quick-prompts { display: flex; gap: 6px; overflow-x: auto; padding-bottom: 2px; }
.chip {
  background: #1c1c1c; border: 1px solid #333; color: #ccc; font-size: 11px;
  padding: 5px 9px; border-radius: 20px; white-space: nowrap;
}

.bottom-nav {
  display: flex; justify-content: space-around; background: #0f0f0f;
  border-top: 1px solid var(--border); padding: 6px 0; flex-shrink: 0;
}
.nav-item {
  background: none; border: none; color: var(--muted); font-size: 18px;
  display: flex; flex-direction: column; align-items: center; gap: 2px;
  padding: 4px 8px; border-radius: 10px;
}
.nav-item span { font-size: 10px; }
.nav-item.active { color: var(--gold); background: rgba(245,183,0,0.1); }

.tool-sheet {
  position: fixed; bottom: 0; left: 0; right: 0; background: #161616;
  border-top: 1px solid var(--gold); border-radius: 18px 18px 0 0;
  transform: translateY(100%); transition: transform 0.25s ease;
  z-index: 50; max-height: 55dvh; overflow-y: auto; padding: 8px 14px 18px;
}
.tool-sheet.open { transform: translateY(0); }
.sheet-handle { width: 40px; height: 4px; background: #444; border-radius: 4px; margin: 4px auto 10px; }
.sheet-content { font-size: 13px; color: #ddd; display: flex; flex-direction: column; gap: 10px; }
.sheet-content label { font-size: 12px; color: var(--gold); }
.sheet-content input[type="text"], .sheet-content select {
  width: 100%; background: #222; border: 1px solid #333; color: #fff;
  padding: 9px; border-radius: 8px; font-size: 13px;
}
.filter-grid { display: grid; grid-template-columns: repeat(3, 1fr); gap: 8px; }
.filter-card {
  background: #1e1e1e; border: 1px solid #333; padding: 10px 5px;
  border-radius: 10px; text-align: center; font-size: 11px; color: #ccc;
}
.filter-card.active { border-color: var(--gold); color: var(--gold); }

.toast {
  position: fixed; top: 60px; left: 50%; transform: translateX(-50%) translateY(-10px);
  background: var(--gold); color: #000; padding: 8px 16px; border-radius: 20px;
  font-weight: 700; font-size: 12px; opacity: 0; transition: all 0.3s; pointer-events: none; z-index: 99;
}
.toast.show { opacity: 1; transform: translateX(-50%) translateY(0); }
CSS

cat << 'JS' > app.js
const state = {
  videoLoaded: false, duration: 0, trimStart: 0, trimEnd: 0,
  filter: 'none', text: '', textColor: '#ffffff', speed: 1,
  exportsUsed: 0, plan: 'free', user: null, exportsLimit: 3
};
const $ = id => document.getElementById(id);
const video = $('videoPreview'), videoWrapper = $('videoWrapper'), textOverlay = $('textOverlay');
const emptyState = $('emptyState'), fileInput = $('fileInput'), audioInput = $('audioInput');
const btnPlay = $('btnPlay'), seekBar = $('seekBar'), timeDisplay = $('timeDisplay');
const aiInput = $('aiInput'), aiChat = $('aiChat'), aiStatus = $('aiStatus');
const toolSheet = $('toolSheet'), sheetContent = $('sheetContent'), toast = $('toast');
const exportOverlay = $('exportOverlay'), progressFill = $('exportProgressFill'), exportPercent = $('exportPercent');

function showToast(msg) {
  toast.textContent = msg; toast.classList.add('show');
  clearTimeout(window._t); window._t = setTimeout(() => toast.classList.remove('show'), 2200);
}
function fmt(sec) {
  sec = Math.max(0, Math.floor(sec || 0));
  return `${String(Math.floor(sec/60)).padStart(2,'0')}:${String(sec%60).padStart(2,'0')}`;
}
function updateTimeUI() {
  timeDisplay.textContent = `${fmt(video.currentTime)} / ${fmt(state.duration)}`;
  if (state.duration > 0) seekBar.value = (video.currentTime / state.duration) * 100;
}

videoWrapper.addEventListener('click', () => { if (!state.videoLoaded) fileInput.click(); });
fileInput.addEventListener('change', e => {
  const file = e.target.files[0]; if (!file) return;
  video.src = URL.createObjectURL(file); video.load();
  video.onloadedmetadata = () => {
    state.videoLoaded = true; state.duration = video.duration;
    state.trimStart = 0; state.trimEnd = video.duration;
    emptyState.style.display = 'none';
    video.playbackRate = state.speed;
    updateTimeUI();
    addAiMsg('bot', `تم تحميل الفيديو (${fmt(state.duration)}). اضغط ✨ مونتاج ذكي!`);
    showToast('تم استيراد الفيديو');
  };
});

btnPlay.addEventListener('click', () => {
  if (!state.videoLoaded) return showToast('استورد فيديو أولاً');
  if (video.paused) { video.currentTime = state.trimStart; video.play(); btnPlay.textContent = '⏸'; }
  else { video.pause(); btnPlay.textContent = '▶'; }
});
video.addEventListener('timeupdate', () => {
  updateTimeUI();
  if (state.videoLoaded && video.currentTime >= state.trimEnd) {
    video.pause(); btnPlay.textContent = '▶'; video.currentTime = state.trimStart;
  }
});
seekBar.addEventListener('input', () => {
  if (state.videoLoaded) video.currentTime = (seekBar.value / 100) * state.duration;
});
$('btnSpeed').addEventListener('click', () => {
  const speeds = [0.5, 1, 1.5, 2];
  const idx = (speeds.indexOf(state.speed) + 1) % speeds.length;
  state.speed = speeds[idx];
  video.playbackRate = state.speed;
  $('btnSpeed').textContent = state.speed + 'x';
  showToast('السرعة: ' + state.speed + 'x');
});

// لوحة الأدوات
document.querySelectorAll('.nav-item').forEach(btn => {
  btn.addEventListener('click', () => {
    document.querySelectorAll('.nav-item').forEach(b => b.classList.remove('active'));
    btn.classList.add('active');
    const tab = btn.dataset.tab;
    if (tab === 'media') fileInput.click();
    else if (tab === 'text') openTextSheet();
    else if (tab === 'filter') openFilterSheet();
    else if (tab === 'audio') audioInput.click();
    else if (tab === 'ratio') openRatioSheet();
    else if (tab === 'export') openExportSheet();
  });
});
function openSheet(html) { sheetContent.innerHTML = html; toolSheet.classList.add('open'); }
function closeSheet() { toolSheet.classList.remove('open'); }
toolSheet.addEventListener('click', e => { if (e.target === toolSheet) closeSheet(); });

function openTextSheet() {
  openSheet(`
    <label>نص العنوان:</label>
    <input type="text" id="sheetText" value="${state.text}" placeholder="اكتب العنوان...">
    <label>اللون:</label>
    <select id="sheetColor">
      <option value="#ffffff">أبيض</option>
      <option value="#f5b700">ذهبي</option>
      <option value="#ff3b30">أحمر</option>
      <option value="#00d4ff">أزرق نيون</option>
    </select>
    <button class="btn-gold" id="applyTextBtn" style="padding:10px;">تطبيق النص</button>
  `);
  $('sheetColor').value = state.textColor;
  $('applyTextBtn').onclick = () => {
    state.text = $('sheetText').value; state.textColor = $('sheetColor').value;
    textOverlay.textContent = state.text; textOverlay.style.color = state.textColor;
    closeSheet(); showToast('تم تحديث النص');
  };
}

const FILTERS = [
  { name: 'بدون', css: 'none' },
  { name: 'سينمائي', css: 'contrast(1.2) saturate(1.1) sepia(10%)' },
  { name: 'أبيض وأسود', css: 'grayscale(100%) contrast(1.2)' },
  { name: 'نيون', css: 'hue-rotate(90deg) saturate(1.6)' },
  { name: 'كلاسيكي', css: 'sepia(80%) contrast(1.1)' },
  { name: 'حالم', css: 'blur(0.5px) brightness(1.1) saturate(1.3)' }
];
function openFilterSheet() {
  openSheet(`
    <label>اختر فلتر:</label>
    <div class="filter-grid">
      ${FILTERS.map(f => `<div class="filter-card ${state.filter === f.css ? 'active' : ''}" data-css="${f.css}">${f.name}</div>`).join('')}
    </div>
  `);
  document.querySelectorAll('.filter-card').forEach(card => {
    card.onclick = () => {
      state.filter = card.dataset.css; video.style.filter = state.filter;
      openFilterSheet(); showToast('تم تطبيق الفلتر');
    };
  });
}

function openRatioSheet() {
  openSheet(`
    <label>أبعاد الفيديو:</label>
    <select id="ratioSelect">
      <option value="auto">تلقائي (كما هو)</option>
      <option value="9:16">9:16 (TikTok/Reels)</option>
      <option value="16:9">16:9 (YouTube)</option>
      <option value="1:1">1:1 (Instagram)</option>
    </select>
    <button class="btn-gold" id="applyRatio" style="padding:10px;">تطبيق</button>
  `);
  $('applyRatio').onclick = () => {
    const val = $('ratioSelect').value;
    if (val === 'auto') { video.style.objectFit = 'contain'; videoWrapper.style.aspectRatio = 'auto'; }
    else { videoWrapper.style.aspectRatio = val.replace(':', '/'); video.style.objectFit = 'cover'; }
    closeSheet(); showToast('تم ضبط الأبعاد: ' + val);
  };
}

// AI Agent + المونتاج الذكي
function addAiMsg(role, text) {
  const div = document.createElement('div');
  div.className = `ai-msg ${role}`; div.textContent = text;
  aiChat.appendChild(div); aiChat.scrollTop = aiChat.scrollHeight;
}
function applyFilter(css) { state.filter = css; video.style.filter = css; }
function applyText(txt, color = '#ffffff') {
  state.text = txt; state.textColor = color;
  textOverlay.textContent = txt; textOverlay.style.color = color;
}

function localAgent(cmd) {
  cmd = cmd.toLowerCase();
  let msg = 'تم: ';
  if (cmd.includes('سينمائي')) { applyFilter('contrast(1.2) saturate(1.1) sepia(10%)'); msg += 'فلتر سينمائي '; }
  if (cmd.includes('أبيض') || cmd.includes('اسود') || cmd.includes('أسود')) { applyFilter('grayscale(100%) contrast(1.2)'); msg += 'أبيض وأسود '; }
  if (cmd.includes('نيون') || cmd.includes('ملون')) { applyFilter('hue-rotate(90deg) saturate(1.6)'); msg += 'نيون '; }
  if (cmd.includes('عنوان') || cmd.includes('نص')) {
    const m = cmd.match(/[:：]\s*(.+)/);
    applyText(m ? m[1].trim() : 'عرض خاص'); msg += `عنوان "${state.text}" `;
  }
  if (cmd.includes('قص') || cmd.includes('احذف')) {
    const m = cmd.match(/(\d+)/);
    const sec = m ? parseInt(m[1]) : 3;
    state.trimStart = Math.min(sec, state.duration - 1);
    msg += `قص ${sec} ثواني `;
  }
  if (cmd.includes('سرعة')) {
    const m = cmd.match(/(\d+(\.\d+)?)/);
    state.speed = m ? parseFloat(m[1]) : 2;
    video.playbackRate = state.speed; $('btnSpeed').textContent = state.speed + 'x';
    msg += `سرعة ${state.speed}x `;
  }
  if (cmd.includes('شغل') || cmd.includes('تشغيل')) { video.play(); msg += 'تشغيل '; }
  if (cmd.includes('ايقاف') || cmd.includes('إيقاف')) { video.pause(); msg += 'إيقاف '; }
  return msg === 'تم: ' ? 'جرب: "سينمائي + عنوان: عرض خاص" أو "قص 3 ثواني" أو "سرعة 2x"' : msg;
}

async function askAI(userText) {
  return localAgent(userText); // يعمل محلياً بدون إنترنت
}
async function handleAiSend(promptText) {
  const text = promptText || aiInput.value.trim(); if (!text) return;
  addAiMsg('user', text); aiInput.value = '';
  const reply = await askAI(text); addAiMsg('bot', reply);
}
$('aiSend').addEventListener('click', () => handleAiSend());
aiInput.addEventListener('keydown', e => { if (e.key === 'Enter') handleAiSend(); });
document.querySelectorAll('.chip').forEach(c => c.addEventListener('click', () => handleAiSend(c.dataset.prompt)));

// زر المونتاج الذكي (One-Click)
$('btnAiSmart').addEventListener('click', () => {
  if (!state.videoLoaded) return showToast('استورد فيديو أولاً!');
  aiStatus.textContent = 'يحلل...';
  setTimeout(() => {
    applyFilter('contrast(1.2) saturate(1.1) sepia(10%)');
    applyText('✨ عرض خاص', '#f5b700');
    state.trimStart = Math.min(3, state.duration - 1);
    state.speed = 1;
    video.playbackRate = 1;
    $('btnSpeed').textContent = '1x';
    aiStatus.textContent = 'جاهز';
    addAiMsg('bot', 'تم المونتاج الذكي: فلتر سينمائي + عنوان تلقائي + قص أول 3 ثواني ✨');
    showToast('✨ المونتاج الذكي جاهز!');
  }, 800);
});

// التصدير مع شريط التقدم
function openExportSheet() {
  openSheet(`
    <label>المدة المحددة: ${fmt(state.trimStart)} إلى ${fmt(state.trimEnd)}</label>
    <p style="font-size:12px;color:#aaa;">سيتم تصدير الفيديو مع الفلتر والنص والسرعة.</p>
    <button class="btn-gold" id="confirmExport" style="padding:10px;">بدء التصدير (MP4/WebM)</button>
  `);
  $('confirmExport').onclick = startExport;
}

function startExport() {
  if (!state.videoLoaded) return showToast('استورد فيديو أولاً');
  if (state.plan === 'free' && state.exportsUsed >= state.exportsLimit) {
    return showToast('انتهت الحصة المجانية! رقِّ إلى Pro');
  }
  closeSheet();
  exportOverlay.classList.remove('hidden');
  progressFill.style.width = '0%';
  exportPercent.textContent = '0%';

  const canvas = document.createElement('canvas');
  const ctx = canvas.getContext('2d');
  canvas.width = video.videoWidth || 720;
  canvas.height = video.videoHeight || 1280;

  const stream = canvas.captureStream(30);
  const recorder = new MediaRecorder(stream, { mimeType: 'video/webm;codecs=vp9' });
  const chunks = [];
  recorder.ondataavailable = e => chunks.push(e.data);
  recorder.onstop = () => {
    const blob = new Blob(chunks, { type: 'video/webm' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a');
    a.href = url; a.download = `vfx_${Date.now()}.webm`; a.click();
    state.exportsUsed++;
    exportOverlay.classList.add('hidden');
    showToast('تم التصدير بنجاح! 🎉');
    addAiMsg('bot', '✅ تم تصدير الفيديو.');
  };

  video.currentTime = state.trimStart;
  video.muted = true;
  video.play();
  recorder.start();

  const totalDuration = state.trimEnd - state.trimStart;

  function loop() {
    const current = video.currentTime - state.trimStart;
    if (current >= totalDuration || video.ended) {
      recorder.stop(); return;
    }
    const pct = Math.min(100, Math.round((current / totalDuration) * 100));
    progressFill.style.width = pct + '%';
    exportPercent.textContent = pct + '%';

    ctx.filter = state.filter;
    ctx.drawImage(video, 0, 0, canvas.width, canvas.height);
    if (state.text) {
      ctx.filter = 'none';
      ctx.font = 'bold 44px Tahoma';
      ctx.fillStyle = state.textColor;
      ctx.textAlign = 'center';
      ctx.fillText(state.text, canvas.width / 2, canvas.height - 100);
    }
    requestAnimationFrame(loop);
  }
  loop();
}
JS

cat << 'JSON' > manifest.json
{
  "name": "VFX Studio AI",
  "short_name": "VFX Studio",
  "start_url": "/index.html",
  "display": "standalone",
  "background_color": "#0a0a0a",
  "theme_color": "#f5b700",
  "dir": "rtl",
  "lang": "ar",
  "icons": []
}
JSON

echo "✅ تم الترقية إلى V3 بنجاح!"
