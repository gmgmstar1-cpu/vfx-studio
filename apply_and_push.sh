#!/data/data/com.termux/files/usr/bin/bash
set -e

echo "🔧 1. إضافة زر المشاركة إلى index.html..."
python3 -c "
p='index.html'; s=open(p).read()
if 'btnShare' not in s:
    s=s.replace(
        '<button id=\"btnPro\" class=\"btn-gold\">👑 Pro</button>',
        '<button id=\"btnShare\" class=\"btn-gold\">📤 مشاركة</button>\n      <button id=\"btnPro\" class=\"btn-gold\">👑 Pro</button>'
    )
open(p,'w').write(s)
print('✅ index.html محدث')
"

echo "🔧 2. إضافة دالة المشاركة إلى app.js..."
python3 -c "
p='app.js'; s=open(p).read()
if 'shareApp' not in s:
    s += '''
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
'''
open(p,'w').write(s)
print('✅ app.js محدث')
"

echo "🔧 3. تحديث Git والدفع إلى GitHub..."
git init 2>/dev/null || true
git add .
git commit -m "AI: add share button" || echo "لا يوجد تغييرات جديدة"
git branch -M main
git push -u origin main

echo "🚀 تم الدفع إلى GitHub — Vercel سينشر التحديث تلقائياً خلال دقيقة"
