# دليل نشر تطبيق ميقات على متاجر الأندرويد (مجاناً 100% + Google Play)

## الخطوة 1: استخراج ملفات الأندرويد الموقّعة مجاناً بدون Android Studio
المشروع يحتوي جاهزاً على مسار بناء سحابي مجاني عبر **GitHub Actions** (`.github/workflows/build-android.yml`):

1. أنشئ مستودعاً جديداً على [github.com](https://github.com) وارفع ملفات المشروع إليه.
2. افتح تبويب **Actions** داخل المستودع على GitHub.
3. ستجد مهمة **`Build Miqat Android (APK & AAB)`** — اضغط **Run workflow** وانتظر ~3 دقائق.
4. بعد انتهاء البناء، ستجد ملفاً للتحميل في الأسفل باسم **`miqat-android-release`** يحتوي على:
   - **`app-release.apk`**: للرفع في المتاجر المجانية (Samsung Galaxy Store / Huawei AppGallery / APKPure / Uptodown) أو للمشاركة المباشرة بالواتساب!
   - **`app-release.aab`**: للرفع في متجر Google Play الرسمي.

> **نصيحة مهمة للتحديثات المستقبلية:** قبل نشر التطبيق في متجر رسمي، يُفضل إنشاء مفتاح توقيع دائم (`upload-keystore.jks`) والاحتفاظ بنسخة آمنة منه في GitHub Secrets (`ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD`) حتى تقبل المتاجر تحديثاتك المستقبلية للتطبيق بنفس التوقيع!

---

## الخطوة 2: النشر في متاجر أندرويد مجانية 100% (الناس تبحث عنه وتحمله مجاناً)

### 1. متجر سامسونج الرسمي (Samsung Galaxy Store) — مجاني 100%
- الرابط: [seller.samsungapps.com](https://seller.samsungapps.com)
- سجّل حساب مطوّر مجاني ← اضغط **Add New Application** ← ارفع ملف `app-release.apk` + الأيقونة (`assets/app_icon_1024.png`) + لقطات شاشة التطبيق.
- بعد موافقة سامسونج (عادة 1–3 أيام)، يظهر تطبيق **ميقات** في بحث **Galaxy Store** على جميع أجهزة سامسونج!

### 2. متجر هواوي الرسمي (Huawei AppGallery) — مجاني 100%
- الرابط: [developer.huawei.com](https://developer.huawei.com)
- سجّل حساب مطوّر مجاني ← أنشئ تطبيقاً جديداً ← ارفع ملف `app-release.apk` + رابط سياسة الخصوصية (`docs/privacy-policy.html`).

### 3. متاجر مجانية أخرى تظهر في بحث جوجل
- **Amazon Appstore**: [developer.amazon.com](https://developer.amazon.com) (مجاني 100%)
- **Uptodown Developers**: [developers.uptodown.com](https://developers.uptodown.com) (مجاني 100%)
- **APKPure**: يتيح رفع التطبيقات الموقّعة مجاناً لتظهر في نتائج البحث.

---

## الخطوة 3 (اختياري): النشر في Google Play الرسمي (\$25 مرة واحدة مدى الحياة)
- الرابط: [play.google.com/console](https://play.google.com/console)
- التسجيل يدفع مرة واحدة فقط **\$25** (~94 ريال مدى الحياة).
- ارفع ملف **`app-release.aab`** واستخدم نفس نصوص المتجر الجاهزة في ملف `APP_STORE_GUIDE.md` ورابط سياسة الخصوصية.
