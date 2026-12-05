# موعد (Mawid) – عدّاد الأيام لـ iPhone

تطبيق SwiftUI صغير يعمل بدون إنترنت: تضيف مناسبة (عنوان + تاريخ + أيقونة + لون) فيعرض لك كم يوماً بقي عليها أو مضى منها، مع عدّ تنازلي مباشر، ومناسبات سنوية، وتذكير محلي اختياري، ومشاركة. عربي وإنجليزي، فاتح وداكن. بلا حساب ولا خادم ولا اشتراك ولا جمع بيانات.

## محتويات المشروع
| المجلد | ماذا فيه |
|---|---|
| `Mawid/` | كود التطبيق، الأيقونة، الترجمة، `PrivacyInfo.xcprivacy` |
| `MawidTests/` | اختبارات الحساب والتخزين |
| `MawidUITests/` | اختبار كل الأزرار والشاشات + التقاط لقطات المتجر |
| `.github/workflows/ios.yml` | يبني ويختبر على Mac سحابي مجاني، ويرفع إلى App Store Connect عند طلبك |
| `docs/` | صفحة الدعم وسياسة الخصوصية (تُنشر على GitHub Pages) |
| `AppStore/LISTING.md` | كل نصوص المتجر جاهزة للنسخ |

جهازك ويندوز، وبناء تطبيقات iOS يحتاج Mac. لذلك يُبنى التطبيق على Mac سحابي من GitHub Actions، ولا تحتاج Mac.

## الخطوات (مرة واحدة)

### 1) ارفع المشروع إلى GitHub
1. أنشئ مستودعاً **عاماً** باسم `mawid` على github.com (العام مجاني بلا حد لدقائق Mac).
2. اضغط **uploading an existing file** واسحب كل محتويات هذا المجلد (بما فيها مجلد `.github`).
   - إن لم يظهر مجلد `.github` في ويندوز: فعّل «إظهار العناصر المخفية» من مستكشف الملفات.
3. بعد الرفع افتح تبويب **Actions**: سيعمل الاختبار تلقائياً. عند نجاحه ✅ حمّل ملف **app-store-screenshots** من أسفل صفحة التشغيل.

### 2) فعّل صفحة الخصوصية
Settings ← Pages ← Source: `Deploy from a branch` ← Branch: `main` ومجلد `/docs` ← Save.
الروابط تصبح:
- الخصوصية: `https://اسمك.github.io/mawid/privacy.html`
- الدعم: `https://اسمك.github.io/mawid/`

### 3) جهّز مفتاح App Store Connect API (أنت فقط من يراه)
1. App Store Connect ← Users and Access ← Integrations ← App Store Connect API ← **+**
2. الاسم: `GitHub Upload`، الصلاحية: **Admin** (لازمة للتوقيع التلقائي).
3. حمّل ملف `AuthKey_XXXX.p8` (يُحمّل مرة واحدة فقط) واحفظ **Key ID** و **Issuer ID**.
4. رقم الفريق (Team ID) الخاص بك هو `JDT2S456ZY` وهو مضبوط مسبقاً، فلا حاجة لإضافته.
5. حوّل ملف المفتاح إلى نص base64 في PowerShell:
   ```powershell
   [Convert]::ToBase64String([IO.File]::ReadAllBytes("C:\Users\اسمك\Downloads\AuthKey_XXXX.p8")) | Set-Clipboard
   ```
6. في GitHub: Settings ← Secrets and variables ← Actions ← **New repository secret** وأضف ثلاثة:
   | Name | القيمة |
   |---|---|
   | `ASC_KEY_ID` | Key ID |
   | `ASC_ISSUER_ID` | Issuer ID |
   | `ASC_KEY_P8_BASE64` | النص المنسوخ من الخطوة 5 |

### 4) أنشئ سجل التطبيق في App Store Connect
1. developer.apple.com ← Identifiers ← **+** ← App IDs ← App ← Bundle ID (Explicit): `com.mgodyy.mawid` ← فعّل لا شيء إضافي ← Register.
2. App Store Connect ← Apps ← **+ New App**: iOS، الاسم `Mawid: Days Countdown`، اللغة English (U.S.)، Bundle ID أعلاه، SKU `MAWID001`.
   - إن كان الاسم محجوزاً جرّب `Mawid – Day Counter` وعدّله في LISTING.md.

### 5) ارفع النسخة النهائية
GitHub ← Actions ← **iOS build, test & upload** ← **Run workflow** ← فعّل ✅ `upload` ← Run.
بعد نجاح الوظيفة الثانية بـ 10–30 دقيقة تظهر النسخة في App Store Connect ← TestFlight (Processing ثم Ready).

### 6) أكمل صفحة النسخة ثم أرسل للمراجعة
انسخ كل الحقول من `AppStore/LISTING.md`: الوصف، الكلمات المفتاحية، اللقطات (6.9″)، روابط الخصوصية والدعم، App Privacy = Data Not Collected، التصنيف العمري 4+، معلومات المراجعة، ثم اختر النسخة (Build) واضغط **Add for Review** ← **Submit**.

## تحديث لاحق
غيّر `MARKETING_VERSION` في `project.yml` (مثلاً 1.0.1)، ارفع التعديل، ثم شغّل الخطوة 5 من جديد. رقم البناء يزيد تلقائياً.

## لو فشل شيء
- افتح التشغيل الفاشل في Actions وانسخ آخر 30 سطراً من الخطوة الحمراء وأرسلها لي.
- كل رفع يُنشئ شهادة تطوير باسم «Created via API» في حسابك، وهذا طبيعي. لو ظهر خطأ عن حدّ الشهادات، احذف الشهادات القديمة التي بهذا الاسم من developer.apple.com ← Certificates ثم أعد التشغيل.
