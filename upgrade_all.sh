#!/data/data/com.termux/files/usr/bin/bash
echo "🚀 بدء التحديث الشامل لـ VFX Studio..."

# 1. إنشاء صفحة لوحة التحكم والمشاريع والدفع
cat << 'HTML' > dashboard.html
<!DOCTYPE html>
<html lang="ar" dir="rtl">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>VFX Studio - لوحة التحكم</title>
  <link rel="stylesheet" href="style.css">
</head>
<body>
  <header class="top-bar">
    <div class="brand">
      <span class="brand-icon">⚡</span>
      <div class="brand-text">VFX <span>STUDIO</span> <small>AI</small></div>
    </div>
    <div class="top-actions">
      <a href="index.html" class="icon-btn" style="text-decoration:none;">🎬 المحرر</a>
    </div>
  </header>

  <main class="dashboard-container">
    <!-- حالة الحساب -->
    <section class="card account-card">
      <h2>👤 حالة الحساب</h2>
      <p id="dashEmail">جاري التحميل...</p>
      <div class="plan-badge" id="dashPlan">الخطة: مجاني</div>
      <p id="dashUsage" class="small-text">المتبقي: 3 تصديرات</p>
      <button id="btnGoPro" class="btn-gold full">👑 ترقية إلى Pro (9$)</button>
    </section>

    <!-- قائمة المشاريع المحفوظة -->
    <section class="card">
      <h2>📁 مشاريعي المحفوظة</h2>
      <div id="projectsList" class="projects-list">
        <p class="small-text">لا توجد مشاريع محفوظة بعد</p>
      </div>
    </section>

    <!-- نموذج الدفع اليدوي (زين كاش) -->
    <section class="card" id="paymentSection" style="display:none;">
      <h2>💳 الدفع عبر زين كاش</h2>
      <p class="small-text">حوّل مبلغ 9$ (ما يعادل 12,000 د.ع) إلى الرقم: <strong>07700000000</strong></p>
      <input type="text" id="txIdInput" placeholder="أدخل رقم عملية التحويل هنا...">
      <button id="submitPaymentBtn" class="btn-gold full">إرسال إثبات الدفع</button>
      <p id="paymentMsg" class="small-text"></p>
    </section>
  </main>

  <div id="toast" class="toast"></div>

  <script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2"></script>
  <script src="config.js"></script>
  <script>
    const supabaseClient = supabase.createClient(APP_CONFIG.supabaseUrl, APP_CONFIG.supabaseKey);
    let currentUser = null;

    function showToast(msg) {
      const t = document.getElementById('toast');
      t.textContent = msg; t.classList.add('show');
      setTimeout(() => t.classList.remove('show'), 2500);
    }

    async function initDashboard() {
      const { data: { session } } = await supabaseClient.auth.getSession();
      if (!session) {
        window.location.href = 'index.html';
        return;
      }
      currentUser = session.user;
      document.getElementById('dashEmail').textContent = '📧 ' + currentUser.email;

      // جلب البروفايل
      const { data: profile } = await supabaseClient
        .from('profiles').select('*').eq('id', currentUser.id).single();

      if (profile) {
        const planName = profile.plan === 'free' ? 'مجاني' : 'Pro 👑';
        document.getElementById('dashPlan').textContent = 'الخطة: ' + planName;
        const remaining = profile.plan === 'free'
          ? Math.max(0, (profile.exports_limit || 3) - (profile.exports_used || 0))
          : 'غير محدود';
        document.getElementById('dashUsage').textContent = `المتبقي: ${remaining} تصدير`;
        if (profile.plan === 'free') {
          document.getElementById('btnGoPro').onclick = () => {
            document.getElementById('paymentSection').style.display = 'block';
          };
        } else {
          document.getElementById('btnGoPro').textContent = '👑 أنت مشترك في Pro';
          document.getElementById('btnGoPro').disabled = true;
        }
      }

      // جلب المشاريع
      const { data: projects } = await supabaseClient
        .from('projects').select('*').eq('user_id', currentUser.id)
        .order('updated_at', { ascending: false });

      const list = document.getElementById('projectsList');
      if (projects && projects.length > 0) {
        list.innerHTML = projects.map(p => `
          <div class="project-item">
            <div><strong>${p.name || 'مشروع'}</strong><br><small>${new Date(p.updated_at).toLocaleString('ar')}</small></div>
          </div>
        `).join('');
      }
    }

    // إرسال إثبات الدفع
    document.getElementById('submitPaymentBtn').onclick = async () => {
      const txId = document.getElementById('txIdInput').value.trim();
      if (!txId) return showToast('أدخل رقم العملية');
      const { error } = await supabaseClient.from('payments').insert({
        user_id: currentUser.id,
        tx_id: txId,
        amount: 9,
        status: 'pending'
      });
      if (error) {
        showToast('خطأ: ' + error.message);
      } else {
        document.getElementById('paymentMsg').textContent = '✅ تم استلام الإثبات، سيتم تفعيل Pro خلال دقائق.';
        showToast('تم إرسال الإثبات بنجاح');
      }
    };

    initDashboard();
  </script>
</body>
</html>
HTML

# 2. تحديث app.js لإضافة الحفظ التلقائي والربط بلوحة التحكم
cat << 'JS' >> app.js

// === الحفظ التلقائي للمشروع ===
async function autoSaveProject() {
  if (!state.user || !state.videoLoaded) return;
  const projectData = {
    trimStart: state.trimStart,
    trimEnd: state.trimEnd,
    filter: state.filter,
    text: state.text,
    textColor: state.textColor,
    updatedAt: new Date().toISOString()
  };
  const { data: existing } = await supabaseClient
    .from('projects').select('id').eq('user_id', state.user.id).limit(1);
  if (existing && existing.length > 0) {
    await supabaseClient.from('projects')
      .update({ data: projectData, updated_at: new Date() })
      .eq('id', existing[0].id);
  } else {
    await supabaseClient.from('projects').insert({
      user_id: state.user.id,
      name: 'مشروع ' + new Date().toLocaleDateString('ar'),
      data: projectData
    });
  }
}

// استدعاء الحفظ عند التغييرات
const origSetFilter = openFilterSheet;
openFilterSheet = function() {
  origSetFilter();
  document.querySelectorAll('.filter-card').forEach(card => {
    card.addEventListener('click', () => setTimeout(autoSaveProject, 300));
  });
};
JS

# 3. إضافة CSS للوحة التحكم
cat << 'CSS' >> style.css

/* لوحة التحكم */
.dashboard-container {
  padding: 14px; display: flex; flex-direction: column; gap: 14px;
  max-width: 600px; margin: 0 auto; width: 100%;
}
.card {
  background: #141414; border: 1px solid #2a2a2a; border-radius: 14px;
  padding: 16px; display: flex; flex-direction: column; gap: 10px;
}
.card h2 { color: #f5b700; font-size: 16px; }
.plan-badge {
  background: rgba(245,183,0,0.15); border: 1px solid #f5b700;
  color: #f5b700; padding: 6px 12px; border-radius: 20px;
  font-weight: 700; font-size: 13px; align-self: flex-start;
}
.project-item {
  background: #1c1c1c; border: 1px solid #333; border-radius: 10px;
  padding: 10px; font-size: 13px;
}
.card input {
  background: #222; border: 1px solid #333; color: #fff;
  padding: 10px; border-radius: 8px; font-size: 14px;
}
CSS

echo "✅ تم تحديث الملفات: dashboard.html, app.js, style.css"
