#!/data/data/com.termux/files/usr/bin/bash
set -e
echo "🔥 جاري ترقية VFX Studio إلى نسخة CapCut V4..."

# 1. تحديث index.html (إضافة Timeline، أدوات التراجع، قائمة جودة)
cat << 'HTML' > index.html
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
  <title>VFX Studio AI Pro</title>
  <link rel="manifest" href="manifest.json">
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <header class="top-bar">
    <div class="brand" id="brandHome">
      <span class="brand-icon">⚡</span>
      <div class="brand-text">VFX <span>STUDIO</span> <small>PRO</small></div>
    </div>
    <div class="top-actions">
      <button id="btnUndo" class="icon-btn" title="تراجع">↩️</button>
      <button id="btnRedo" class="icon-btn" title="إعادة">↪️</button>
      <button id="btnAiSmart" class="btn-ai">✨ ذكي</button>
      <button id="btnShare" class="btn-gold">📤</button>
    </div>
  </header>

  <main class="stage">
    <div class="video-wrapper" id="videoWrapper">
      <video id="videoPreview" playsinline></video>
      <div id="textOverlay" class="text-overlay draggable"></div>
      <div id="emptyState" class="empty-state">
        <div class="empty-icon">🎬</div>
        <p>اضغط لاستيراد فيديو من هاتفك</p>
      </div>
      <div id="exportOverlay" class="export-overlay hidden">
        <div class="export-box">
          <div class="export-title">جاري التصدير...</div>
          <div class="progress-bar"><div id="exportProgressFill" class="progress-fill"></div></div>
          <div id="exportPercent" class="export-percent">0%</div>
        </div>
      </div>
    </div>

    <!-- الخط الزمني Timeline -->
    <div class="timeline-box">
      <div class="timeline-track" id="timelineTrack">
        <div class="timeline-fill" id="timelineFill"></div>
        <div class="timeline-marker" id="timelineMarker"></div>
      </div>
      <div class="timeline-controls">
        <button id="btnPlay" class="play-btn">▶</button>
        <span id="timeDisplay" class="time-display">00:00 / 00:00</span>
        <button id="btnSplit" class="btn-mini">✂️ تقسيم</button>
        <button id="btnSpeed" class="speed-btn">1x</button>
      </div>
    </div>
  </main>

  <section class="ai-panel">
    <div class="ai-header">
      <span>🤖 مدير المونتاج الذكي</span>
      <span class="ai-status" id="aiStatus">جاهز</span>
    </div>
    <div class="ai-input-row">
      <input type="text" id="aiInput" placeholder="اكتب أمرك: سينمائي، قص 3 ثواني، سرعة 2x...">
      <button id="aiSend" class="btn-gold">تنفيذ</button>
    </div>
  </section>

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
  <audio id="bgAudio" loop hidden></audio>

  <script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2"></script>
  <script src="config.js"></script>
  <script src="app.js"></script>
</body>
</html>
HTML

# 2. تحديث CSS لإضافة الخط الزمني والتحكم
cat << 'CSS' >> style.css

/* Timeline & CapCut extras */
.timeline-box {
  background: var(--panel); border: 1px solid var(--border);
  border-radius: 12px; padding: 8px; display: flex; flex-direction: column; gap: 6px;
}
.timeline-track {
  position: relative; height: 26px; background: #1a1a1a;
  border-radius: 6px; overflow: hidden; cursor: pointer;
}
.timeline-fill {
  position: absolute; left: 0; top: 0; bottom: 0; width: 100%;
  background: linear-gradient(90deg, rgba(245,183,0,0.3), rgba(245,183,0,0.1));
}
.timeline-marker {
  position: absolute; top: 0; bottom: 0; width: 3px; background: var(--gold);
  left: 0%; pointer-events: none;
}
.timeline-controls { display: flex; align-items: center; gap: 8px; }
.btn-mini {
  background: #222; border: 1px solid var(--border); color: var(--gold);
  padding: 6px 10px; border-radius: 6px; font-size: 12px;
}
.text-overlay { cursor: grab; user-select: none; }
.icon-btn { background: #1c1c1c; border: 1px solid var(--border); color: #fff; padding: 6px 8px; border-radius: 8px; font-size: 14px; }
CSS

# 3. تحديث app.js (نظام التراجع، الخط الزمني، تقسيم، صوت، تصدير 1080p)
cat << 'JS' > app.js
const state = {
  videoLoaded: false, duration: 0, trimStart: 0, trimEnd: 0,
  filter: 'none', text: '', textColor: '#ffffff', textSize: 22, textX: 50, textY: 85,
  speed: 1, exportsUsed: 0, plan: 'free', user: null, exportsLimit: 3,
  history: [], historyIndex: -1,
  audioUrl: null, quality: 720, cuts: []
};

const $ = id => document.getElementById(id);
const video = $('videoPreview'), videoWrapper = $('videoWrapper'), textOverlay = $('textOverlay');
const emptyState = $('emptyState'), fileInput = $('fileInput'), audioInput = $('audioInput');
const btnPlay = $('btnPlay'), timeDisplay = $('timeDisplay');
const timelineTrack = $('timelineTrack'), timelineMarker = $('timelineMarker');
const aiInput = $('aiInput'), aiStatus = $('aiStatus');
const toolSheet = $('toolSheet'), sheetContent = $('sheetContent'), toast = $('toast');
const exportOverlay = $('exportOverlay'), progressFill = $('exportProgressFill'), exportPercent = $('exportPercent');
const bgAudio = $('bgAudio');

function showToast(msg) {
  toast.textContent = msg; toast.classList.add('show');
  clearTimeout(window._t); window._t = setTimeout(() => toast.classList.remove('show'), 2200);
}
function fmt(sec) {
  sec = Math.max(0, Math.floor(sec || 0));
  return `${String(Math.floor(sec/60)).padStart(2,'0')}:${String(sec%60).padStart(2,'0')}`;
}
function saveHistory() {
  const snap = { filter: state.filter, text: state.text, textColor: state.textColor, textSize: state.textSize, trimStart: state.trimStart, trimEnd: state.trimEnd, speed: state.speed };
  state.history = state.history.slice(0, state.historyIndex + 1);
  state.history.push(snap);
  state.historyIndex++;
}
function undo() {
  if (state.historyIndex > 0) {
    state.historyIndex--;
    applySnapshot(state.history[state.historyIndex]);
  }
}
function redo() {
  if (state.historyIndex < state.history.length - 1) {
    state.historyIndex++;
    applySnapshot(state.history[state.historyIndex]);
  }
}
function applySnapshot(snap) {
  state.filter = snap.filter; video.style.filter = snap.filter;
  state.text = snap.text; textOverlay.textContent = snap.text;
  state.textColor = snap.textColor; textOverlay.style.color = snap.textColor;
  state.textSize = snap.textSize; textOverlay.style.fontSize = snap.textSize + 'px';
  state.trimStart = snap.trimStart; state.trimEnd = snap.trimEnd;
  state.speed = snap.speed; video.playbackRate = snap.speed;
  $('btnSpeed').textContent = snap.speed + 'x';
}
$('btnUndo').onclick = () => { undo(); showToast('تراجع'); };
$('btnRedo').onclick = () => { redo(); showToast('إعادة'); };

function updateTimeUI() {
  timeDisplay.textContent = `${fmt(video.currentTime)} / ${fmt(state.duration)}`;
  if (state.duration > 0) {
    const pct = (video.currentTime / state.duration) * 100;
    timelineMarker.style.left = pct + '%';
  }
}

// استيراد الفيديو
videoWrapper.addEventListener('click', () => { if (!state.videoLoaded) fileInput.click(); });
fileInput.addEventListener('change', e => {
  const file = e.target.files[0]; if (!file) return;
  video.src = URL.createObjectURL(file); video.load();
  video.onloadedmetadata = () => {
    state.videoLoaded = true; state.duration = video.duration;
    state.trimStart = 0; state.trimEnd = video.duration;
    emptyState.style.display = 'none';
    saveHistory(); updateTimeUI();
    showToast('تم استيراد الفيديو');
  };
});

btnPlay.addEventListener('click', () => {
  if (!state.videoLoaded) return showToast('استورد فيديو أولاً');
  if (video.paused) {
    video.currentTime = state.trimStart; video.play(); btnPlay.textContent = '⏸';
    if (state.audioUrl) { bgAudio.currentTime = 0; bgAudio.play(); }
  } else {
    video.pause(); btnPlay.textContent = '▶'; bgAudio.pause();
  }
});
video.addEventListener('timeupdate', () => {
  updateTimeUI();
  if (state.videoLoaded && video.currentTime >= state.trimEnd) {
    video.pause(); btnPlay.textContent = '▶'; video.currentTime = state.trimStart; bgAudio.pause();
  }
});
timelineTrack.addEventListener('click', e => {
  if (!state.videoLoaded) return;
  const rect = timelineTrack.getBoundingClientRect();
  const pct = (rect.width - (e.clientX - rect.left)) / rect.width;
  video.currentTime = Math.max(0, Math.min(state.duration, pct * state.duration));
});

// سرعة وتقسيم
$('btnSpeed').addEventListener('click', () => {
  const speeds = [0.5, 1, 1.5, 2];
  const idx = (speeds.indexOf(state.speed) + 1) % speeds.length;
  state.speed = speeds[idx]; video.playbackRate = state.speed;
  $('btnSpeed').textContent = state.speed + 'x';
  saveHistory(); showToast('السرعة: ' + state.speed + 'x');
});
$('btnSplit').addEventListener('click', () => {
  if (!state.videoLoaded) return;
  state.trimEnd = video.currentTime;
  saveHistory(); showToast('✂️ تم التقسيم عند ' + fmt(video.currentTime));
});

// أدوات الفلاتر والنصوص والأبعاد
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
    <label>حجم الخط: <span id="fontVal">${state.textSize}</span>px</label>
    <input type="range" id="sheetSize" min="12" max="60" value="${state.textSize}">
    <button class="btn-gold" id="applyTextBtn">تطبيق النص</button>
  `);
  $('sheetColor').value = state.textColor;
  $('sheetSize').oninput = e => $('fontVal').textContent = e.target.value;
  $('applyTextBtn').onclick = () => {
    state.text = $('sheetText').value; state.textColor = $('sheetColor').value;
    state.textSize = parseInt($('sheetSize').value);
    textOverlay.textContent = state.text;
    textOverlay.style.color = state.textColor;
    textOverlay.style.fontSize = state.textSize + 'px';
    saveHistory(); closeSheet(); showToast('تم تحديث النص');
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
      saveHistory(); openFilterSheet(); showToast('تم تطبيق الفلتر');
    };
  });
}

function openRatioSheet() {
  openSheet(`
    <label>أبعاد الفيديو:</label>
    <select id="ratioSelect">
      <option value="auto">تلقائي</option>
      <option value="9:16">9:16 (TikTok)</option>
      <option value="16:9">16:9 (YouTube)</option>
      <option value="1:1">1:1 (Instagram)</option>
    </select>
    <button class="btn-gold" id="applyRatio">تطبيق</button>
  `);
  $('applyRatio').onclick = () => {
    const val = $('ratioSelect').value;
    if (val === 'auto') { video.style.objectFit = 'contain'; videoWrapper.style.aspectRatio = 'auto'; }
    else { videoWrapper.style.aspectRatio = val.replace(':', '/'); video.style.objectFit = 'cover'; }
    closeSheet(); showToast('الأبعاد: ' + val);
  };
}

// AI Agent
function addAiMsg(role, text) { /* kept minimal */ }
function localAgent(cmd) {
  cmd = cmd.toLowerCase();
  let msg = 'تم: ';
  if (cmd.includes('سينمائي')) { state.filter = 'contrast(1.2) saturate(1.1) sepia(10%)'; video.style.filter = state.filter; msg += 'سينمائي '; }
  if (cmd.includes('أبيض') || cmd.includes('أسود')) { state.filter = 'grayscale(100%) contrast(1.2)'; video.style.filter = state.filter; msg += 'أبيض وأسود '; }
  if (cmd.includes('نيون')) { state.filter = 'hue-rotate(90deg) saturate(1.6)'; video.style.filter = state.filter; msg += 'نيون '; }
  if (cmd.includes('عنوان') || cmd.includes('نص')) {
    const m = cmd.match(/[:：]\s*(.+)/);
    state.text = m ? m[1].trim() : 'عرض خاص';
    textOverlay.textContent = state.text; msg += `عنوان "${state.text}" `;
  }
  if (cmd.includes('قص')) {
    const m = cmd.match(/(\d+)/); const sec = m ? parseInt(m[1]) : 3;
    state.trimStart = Math.min(sec, state.duration - 1); msg += `قص ${sec}s `;
  }
  if (cmd.includes('سرعة')) {
    const m = cmd.match(/(\d+(\.\d+)?)/); state.speed = m ? parseFloat(m[1]) : 2;
    video.playbackRate = state.speed; $('btnSpeed').textContent = state.speed + 'x'; msg += `سرعة ${state.speed}x `;
  }
  saveHistory();
  return msg === 'تم: ' ? 'جرب: "سينمائي"، "قص 3 ثواني"، "سرعة 2x"' : msg;
}
$('aiSend').addEventListener('click', () => {
  const text = aiInput.value.trim(); if (!text) return;
  const reply = localAgent(text); aiInput.value = ''; showToast(reply);
});
$('btnAiSmart').addEventListener('click', () => {
  if (!state.videoLoaded) return showToast('استورد فيديو أولاً!');
  state.filter = 'contrast(1.2) saturate(1.1) sepia(10%)'; video.style.filter = state.filter;
  state.text = '✨ عرض خاص'; textOverlay.textContent = state.text;
  state.trimStart = Math.min(3, state.duration - 1);
  saveHistory(); showToast('✨ المونتاج الذكي جاهز!');
});

// الصوت
audioInput.addEventListener('change', e => {
  const file = e.target.files[0]; if (!file) return;
  state.audioUrl = URL.createObjectURL(file); bgAudio.src = state.audioUrl;
  showToast('تم اختيار الموسيقى');
});

// التصدير
function openExportSheet() {
  openSheet(`
    <label>اختر جودة التصدير:</label>
    <select id="qualitySelect">
      <option value="720">720p (سريع)</option>
      <option value="1080">1080p (احترافي)</option>
    </select>
    <button class="btn-gold" id="confirmExport">بدء التصدير</button>
  `);
  $('confirmExport').onclick = startExport;
}

function startExport() {
  if (!state.videoLoaded) return showToast('استورد فيديو أولاً');
  if (state.plan === 'free' && state.exportsUsed >= state.exportsLimit) return showToast('انتهت الحصة المجانية');
  closeSheet();
  exportOverlay.classList.remove('hidden');
  progressFill.style.width = '0%'; exportPercent.textContent = '0%';

  const canvas = document.createElement('canvas');
  const ctx = canvas.getContext('2d');
  canvas.width = video.videoWidth || 720; canvas.height = video.videoHeight || 1280;

  const stream = canvas.captureStream(30);
  const recorder = new MediaRecorder(stream, { mimeType: 'video/webm;codecs=vp9' });
  const chunks = [];
  recorder.ondataavailable = e => chunks.push(e.data);
  recorder.onstop = () => {
    const blob = new Blob(chunks, { type: 'video/webm' });
    const url = URL.createObjectURL(blob);
    const a = document.createElement('a'); a.href = url; a.download = `vfx_pro_${Date.now()}.webm`; a.click();
    state.exportsUsed++; exportOverlay.classList.add('hidden');
    showToast('تم التصدير بنجاح! 🎉');
  };

  video.currentTime = state.trimStart; video.muted = true; video.play();
  if (state.audioUrl) { bgAudio.currentTime = 0; bgAudio.play(); }
  recorder.start();
  const totalDuration = state.trimEnd - state.trimStart;

  function loop() {
    const current = video.currentTime - state.trimStart;
    if (current >= totalDuration || video.ended) { recorder.stop(); bgAudio.pause(); return; }
    const pct = Math.min(100, Math.round((current / totalDuration) * 100));
    progressFill.style.width = pct + '%'; exportPercent.textContent = pct + '%';
    ctx.filter = state.filter; ctx.drawImage(video, 0, 0, canvas.width, canvas.height);
    if (state.text) {
      ctx.filter = 'none'; ctx.font = `bold ${state.textSize * 2}px Tahoma`; ctx.fillStyle = state.textColor;
      ctx.textAlign = 'center'; ctx.fillText(state.text, canvas.width / 2, canvas.height - 100);
    }
    requestAnimationFrame(loop);
  }
  loop();
}

// زر المشاركة
function shareApp() {
  const url = location.href;
  if (navigator.share) navigator.share({ title: 'VFX Studio AI', text: 'جرّب محرر الفيديو الذكي', url });
  else { navigator.clipboard.writeText(url); showToast('تم نسخ الرابط'); }
}
document.getElementById('btnShare')?.addEventListener('click', shareApp);
JS

echo "💾 4. دفع التحديث إلى GitHub..."
git add .
git commit -m "V4 Pro: Timeline, Undo/Redo, Split, Text Size, Audio, Quality, Share" || echo "لا تغييرات"
git push

echo "✅ اكتمل! Vercel سينشر تلقائياً خلال ثوانٍ."
