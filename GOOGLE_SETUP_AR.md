# تفعيل الدخول بحساب Google في التطبيق

زر "المتابعة بحساب Google" موجود في التطبيق، لكنه لن يعمل حتى تُكمل أنت هذا الإعداد بنفسك، لأنه يحتاج حساب Google Cloud خاص بك.

## لماذا لا أستطيع تجهيزه بدلاً عنك؟

إعداد Google يتطلب حساب Google Cloud باسمك أنت، وإنشاء مشروع وعميل OAuth فيه. هذا حسابك الشخصي، فلا أستطيع إنشاءه أو الدخول إليه بدلاً عنك.

## الخطوات

### 1. أنشئ مشروعاً في Google Cloud Console
1. افتح [console.cloud.google.com](https://console.cloud.google.com) وسجّل دخولك بحساب Google الخاص بك.
2. اضغط **Select a project** ثم **New Project**، وسمّه مثلاً `cybersecurity-course`، ثم اضغط **Create**.

### 2. فعّل Google Sign-In
1. من القائمة الجانبية: **APIs & Services → OAuth consent screen**.
2. اختر **External** ثم **Create**.
3. املأ اسم التطبيق (تعلم الأمن السيبراني) وبريدك الإلكتروني، ثم **Save and Continue** حتى النهاية (لا حاجة لنطاقات إضافية).
4. أضف بريدك الإلكتروني في قائمة **Test users** (لأن التطبيق في وضع الاختبار).

### 3. أنشئ عميل OAuth لنظام Android
1. من **APIs & Services → Credentials** اضغط **Create Credentials → OAuth client ID**.
2. اختر نوع التطبيق **Android**.
3. **Package name**: اكتب `com.abdou.cybersecuritycourse` (نفس اسم حزمة التطبيق).
4. **SHA-1 certificate fingerprint**: بصمة مفتاح التوقيع الخاص بك.
   - للتجربة على جهازك: شغّل هذا الأمر في Termux أو على حاسوبك بعد تثبيت Java:
     ```
     keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
     ```
     وانسخ قيمة **SHA1**.
   - للإصدار النهائي (APK المنشور): استخدم بصمة مفتاح التوقيع الذي وقّعت به التطبيق.
5. اضغط **Create**.

### 4. حمّل ملف `google-services.json`
1. بعد إنشاء العميل، ارجع إلى **APIs & Services → Credentials**، أو افتح [Firebase Console](https://console.firebase.google.com) وأنشئ مشروعاً بنفس الاسم وأضف تطبيق Android بنفس اسم الحزمة، ثم حمّل ملف **`google-services.json`**.
   - أسهل طريقة للحصول على الملف: Firebase Console → إعدادات المشروع → تطبيقاتك → تطبيق Android → **google-services.json**.
2. ضع الملف في مجلد التطبيق هنا:
   ```
   ~/dev/course_app/android/app/google-services.json
   ```
3. أضف في `~/dev/course_app/android/app/build.gradle.kts` (إن لم يكن موجوداً) سطر إضافة Google Services — راجع ملف الإعدادات الحالي للمشروع قبل التعديل.

### 5. أعد بناء التطبيق
ادفع التغيير إلى GitHub، وسيُبنى APK جديد تلقائياً في GitHub Actions، وسيعمل زر Google بعدها.

## ماذا يحدث إذا لم تفعل الإعداد؟

التطبيق لا يتعطّل: عند الضغط على زر Google يظهر للمستخدم رسالة عربية واضحة:
"الدخول بحساب Google غير مفعّل بعد: أضف ملف google-services.json من Google Cloud Console أولاً".

## ملاحظة عن الخصوصية

بيانات حساب Google (الاسم والبريد) تُحفظ على جهاز المستخدم فقط، ولا تُرسل إلى أي خادم.
