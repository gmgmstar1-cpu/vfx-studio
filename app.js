const state = {
  videoLoaded: false,
  duration: 0,
  trimStart: 0,
  trimEnd: 0,
  filter: 'none',
  text: '',
  textColor: '#ffffff',
  audioUrl: null,
  exportsUsed: 0,
  isPlaying: false,
  plan: 'free',
  supabase: null,
  aiApiKey: '' // اختياري: ضع مفتاح Gemini هنا لتشغيل AI حقيقي
};

const $ = id => document.getElementById(id);
const video = $('videoPreview');
const videoWrapper = $('videoWrapper');
const textOverlay = $('textOverlay');
const emptyState = $('emptyState');
const fileInput = $('fileInput');
const audioInput = $('audioInput');
const btnPlay = $('btnPlay');
const seekBar = $('seekBar');
const timeDisplay = $('timeDisplay');
const aiInput = $('aiInput');
const aiChat = $('aiChat');
const aiStatus = $('aiStatus');
const toolSheet = $('toolSheet');
const sheetContent = $('sheetContent');
const toast = $('toast');

// أدوات مساعدة
function showToast(msg) {
  toast.textContent = msg;
  toast.classList.add('show');
  clearTimeout(window._toastTimer);
  window._toastTimer = setTimeout(() => toast.classList.remove('show'), 2200);
}
function fmt(sec) {
  sec = Math.max(0, Math.floor(sec || 0));
  const m = String(Math.floor(sec / 60)).padStart(2, '0');
  const s = String(sec % 60).padStart(2, '0');
  return `${m}:${s}`;
}
function updateTimeUI() {
  timeDisplay.textContent = `${fmt(video.currentTime)} / ${fmt(state.duration)}`;
  if (state.duration > 0) {
    seekBar.value = (video.currentTime / state.duration) * 100;
  }
}

// 1. استيراد الفيديو
videoWrapper.addEventListener('click', () => {
  if (!state.videoLoaded) fileInput.click();
});
$('btnProjects').addEventListener('click', () => {
  if (!state.videoLoaded) fileInput.click();
  else showToast('المشاريع المحفوظة قريباً');
});

fileInput.addEventListener('change', e => {
  const file = e.target.files[0];
  if (!file) return;
  const url = URL.createObjectURL(file);
  video.src = url;
  video.load();
  video.onloadedmetadata = () => {
    state.videoLoaded = true;
    state.duration = video.duration;
    state.trimStart = 0;
    state.trimEnd = video.duration;
    emptyState.style.display = 'none';
    updateTimeUI();
    addAiMsg('bot', `تم تحميل الفيديو (${fmt(state.duration)}). جاهز لأوامرك!`);
    showToast('تم استيراد الفيديو بنجاح');
  };
});

// 2. التحكم بالتشغيل
btnPlay.addEventListener('click', () => {
  if (!state.videoLoaded) return showToast('استورد فيديو أولاً');
  if (video.paused) {
    video.currentTime = state.trimStart;
    video.play();
    btnPlay.textContent = '⏸';
  } else {
    video.pause();
    btnPlay.textContent = '▶';
  }
});
video.addEventListener('timeupdate', () => {
  updateTimeUI();
  if (state.videoLoaded && video.currentTime >= state.trimEnd) {
    video.pause();
    btnPlay.textContent = '▶';
    video.currentTime = state.trimStart;
  }
});
video.addEventListener('ended', () => {
  btnPlay.textContent = '▶';
  state.isPlaying = false;
});
seekBar.addEventListener('input', () => {
  if (!state.videoLoaded) return;
  video.currentTime = (seekBar.value / 100) * state.duration;
});

// 3. فتح لوحة الأدوات السفلية
document.querySelectorAll('.nav-item').forEach(btn => {
  btn.addEventListener('click', () => {
    document.querySelectorAll('.nav-item').forEach(b => b.classList.remove('active'));
    btn.classList.add('active');
    const tab = btn.dataset.tab;
    if (tab === 'media') fileInput.click();
    else if (tab === 'text') openTextSheet();
    else if (tab === 'filter') openFilterSheet();
    else if (tab === 'audio') audioInput.click();
    else if (tab === 'export') openExportSheet();
  });
});

function openSheet(html) {
  sheetContent.innerHTML = html;
  toolSheet.classList.add('open');
}
function closeSheet() { toolSheet.classList.remove('open'); }

// لوحة النص
function openTextSheet() {
  openSheet(`
    <label>نص العنوان (يظهر أسفل الفيديو):</label>
    <input type="text" id="sheetText" value="${state.text}" placeholder="اكتب العنوان هنا...">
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
    state.text = $('sheetText').value;
    state.textColor = $('sheetColor').value;
    textOverlay.textContent = state.text;
    textOverlay.style.color = state.textColor;
    closeSheet();
    showToast('تم تحديث النص');
  };
}

// لوحة الفلاتر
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
    <label>اختر فلتر الفيديو:</label>
    <div class="filter-grid">
      ${FILTERS.map(f => `<div class="filter-card ${state.filter === f.css ? 'active' : ''}" data-css="${f.css}">${f.name}</div>`).join('')}
    </div>
  `);
  document.querySelectorAll('.filter-card').forEach(card => {
    card.onclick = () => {
      state.filter = card.dataset.css;
      video.style.filter = state.filter;
      openFilterSheet();
      showToast('تم تطبيق الفلتر');
    };
  });
}

// 4. وكيل الذكاء الاصطناعي (AI Agent)
function addAiMsg(role, text) {
  const div = document.createElement('div');
  div.className = `ai-msg ${role}`;
  div.textContent = text;
  aiChat.appendChild(div);
  aiChat.scrollTop = aiChat.scrollHeight;
}

async function askAI(userText) {
  // إذا لا يوجد مفتاح API، نستخدم محرك قواعد محلي ذكي
  if (!state.aiApiKey) {
    return localAgent(userText);
  }
  try {
    aiStatus.textContent = 'يفكر...';
    const res = await fetch(`https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent?key=${state.aiApiKey}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        contents: [{ parts: [{ text: `أنت وكيل مونتاج فيديو. أعد JSON فقط بالحقول: filter (نص CSS للفلتر), text (نص العنوان), trimStart (ثواني), trimEnd (ثواني). أمر المستخدم: ${userText}` }] }]
      })
    });
    const data = await res.json();
    const raw = data.candidates?.[0]?.content?.parts?.[0]?.text || '{}';
    const jsonMatch = raw.match(/\{[\s\S]*\}/);
    const action = JSON.parse(jsonMatch ? jsonMatch[0] : '{}');
    applyAgentAction(action);
    aiStatus.textContent = 'جاهز';
    return 'تم تنفيذ الأمر عبر الذكاء الاصطناعي';
  } catch (err) {
    aiStatus.textContent = 'خطأ';
    return localAgent(userText);
  }
}

function localAgent(cmd) {
  cmd = cmd.toLowerCase();
  let msg = 'تم تنفيذ الأمر: ';
  if (cmd.includes('أبيض') || cmd.includes('اسود') || cmd.includes('أسود')) {
    state.filter = 'grayscale(100%) contrast(1.2)';
    video.style.filter = state.filter;
    msg += 'تحويل لأبيض وأسود';
  } else if (cmd.includes('نيون') || cmd.includes('ملون')) {
    state.filter = 'hue-rotate(90deg) saturate(1.6)';
    video.style.filter = state.filter;
    msg += 'تطبيق فلتر نيون';
  } else if (cmd.includes('سينمائي')) {
    state.filter = 'contrast(1.2) saturate(1.1) sepia(10%)';
    video.style.filter = state.filter;
    msg += 'تطبيق فلتر سينمائي';
  } else if (cmd.includes('عنوان') || cmd.includes('نص')) {
    const match = cmd.match(/[:：]\s*(.+)/);
    state.text = match ? match[1].trim() : 'عنوان جديد';
    textOverlay.textContent = state.text;
    msg += `إضافة نص "${state.text}"`;
  } else if (cmd.includes('قص') || cmd.includes('احذف')) {
    const secMatch = cmd.match(/(\d+)\s*(ثانية|ثواني|ث)/);
    const sec = secMatch ? parseInt(secMatch[1]) : 3;
    if (state.videoLoaded) {
      state.trimStart = Math.min(sec, state.duration - 1);
      msg += `قص أول ${sec} ثواني`;
    }
  } else if (cmd.includes('شغل') || cmd.includes('تشغيل')) {
    video.play();
    msg += 'تشغيل الفيديو';
  } else if (cmd.includes('ايقاف') || cmd.includes('إيقاف')) {
    video.pause();
    msg += 'إيقاف الفيديو';
  } else {
    msg = 'لم أفهم الأمر تماماً، جرب: "أبيض وأسود"، "أضف عنوان: مرحبا"، "قص 3 ثواني"';
  }
  return msg;
}

function applyAgentAction(action) {
  if (action.filter) {
    state.filter = action.filter;
    video.style.filter = state.filter;
  }
  if (action.text) {
    state.text = action.text;
    textOverlay.textContent = state.text;
  }
  if (typeof action.trimStart === 'number') state.trimStart = action.trimStart;
  if (typeof action.trimEnd === 'number' && action.trimEnd > 0) state.trimEnd = action.trimEnd;
}

async function handleAiSend(promptText) {
  const text = promptText || aiInput.value.trim();
  if (!text) return;
  addAiMsg('user', text);
  aiInput.value = '';
  const reply = await askAI(text);
  addAiMsg('bot', reply);
}
$('aiSend').addEventListener('click', () => handleAiSend());
aiInput.addEventListener('keydown', e => { if (e.key === 'Enter') handleAiSend(); });
document.querySelectorAll('.chip').forEach(chip => {
  chip.addEventListener('click', () => handleAiSend(chip.dataset.prompt));
});

// 5. الصوت (خلفية)
audioInput.addEventListener('change', e => {
  const file = e.target.files[0];
  if (!file) return;
  state.audioUrl = URL.createObjectURL(file);
  showToast('تم اختيار الصوت (سيُدمج عند التصدير)');
});

// 6. لوحة التصدير مع حصة مجانية
function openExportSheet() {
  openSheet(`
    <label>حالة الحساب: ${state.plan === 'free' ? 'مجاني (3 تصديرات)' : 'Pro 👑'}</label>
    <p style="font-size:12px;color:#aaa;">سيتم تصدير المقطع من ${fmt(state.trimStart)} إلى ${fmt(state.trimEnd)} مع الفلتر والنص.</p>
    <button class="btn-gold" id="confirmExport" style="padding:10px;">بدء التصدير (WebM/MP4)</button>
  `);
  $('confirmExport').onclick = startExport;
}

function startExport() {
  if (!state.videoLoaded) return showToast('استورد فيديو أولاً');
  if (state.plan === 'free' && state.exportsUsed >= 3) {
    return showToast('انتهت التصديرات المجانية! رقِّ إلى Pro');
  }
  closeSheet();
  showToast('جاري التصدير... قد يستغرق وقتاً');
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
    a.href = url;
    a.download = `vfx_studio_${Date.now()}.webm`;
    a.click();
    state.exportsUsed++;
    showToast('تم التصدير بنجاح!');
    addAiMsg('bot', 'تم تصدير الفيديو بنجاح.');
  };
  video.currentTime = state.trimStart;
  video.muted = true;
  video.play();
  recorder.start();
  function loop() {
    if (video.currentTime >= state.trimEnd || video.ended) {
      recorder.stop();
      return;
    }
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

// 7. زر Pro
$('btnPro').addEventListener('click', () => {
  showToast('الترقية إلى Pro: 9$ شهرياً (قريباً عبر الدفع)');
});

// إغلاق اللوحة عند السحب لأسفل
toolSheet.addEventListener('click', e => {
  if (e.target === toolSheet) closeSheet();
});

// تهيئة Supabase
if (window.APP_CONFIG && window.APP_CONFIG.supabaseUrl.includes('supabase.co')) {
  state.supabase = supabase.createClient(window.APP_CONFIG.supabaseUrl, window.APP_CONFIG.supabaseKey);
}
