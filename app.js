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

document.getElementById('btnShare')?.addEventListener('click', () => {
  if (navigator.share) navigator.share({ title: 'VFX Studio', url: location.href });
  else { navigator.clipboard.writeText(location.href); showToast('تم نسخ الرابط'); }
});

// === زر المشاركة ===
function shareApp() {
  const url = location.href;
  if (navigator.share) {
    navigator.share({ title: 'VFX Studio AI', text: 'جرّب محرر الفيديو الذكي', url });
  } else {
    navigator.clipboard.writeText(url);
    showToast('تم نسخ الرابط للمشاركة');
  }
}
document.getElementById('btnShare')?.addEventListener('click', shareApp);
