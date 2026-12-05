# تفعيل الدخول بحساب GitHub في التطبيق

زر "المتابعة بحساب GitHub" موجود في التطبيق، لكنه لن يعمل حتى تسجّل أنت OAuth App خاصاً بك في GitHub، لأنه يحتاج Client ID من حسابك أنت.

## لماذا لا أستطيع تجهيزه بدلاً عنك؟

تسجيل OAuth App يتم في حساب GitHub الخاص بك (abdouhcyt-ai)، ويتطلب الدخول إلى إعدادات حسابك. هذا حسابك الشخصي، فلا أستطيع التسجيل بدلاً عنك.

## الخطوات

### 1. سجّل OAuth App جديد
1. افتح [github.com/settings/developers](https://github.com/settings/developers) وسجّل دخولك بحساب GitHub الخاص بك (abdouhcyt-ai).
2. اضغط **OAuth Apps** ثم **New OAuth App**.
3. املأ الحقول:
   - **Application name**: `تعلم الأمن السيبراني` (أو أي اسم تريده)
   - **Homepage URL**: `https://github.com/abdouhcyt-ai/cybersecurity-course-app`
   - **Authorization callback URL**: `https://github.com/login/device`
     (تدفق الجهاز لا يستخدم رابط رد فعلي، لكن GitHub يطلب تعبئة الحقل)
4. اضغط **Register application**.

### 2. انسخ الـ Client ID
1. بعد التسجيل ستظهر صفحة التطبيق وفيها **Client ID** (يبدأ عادة بأحرف وأرقام، مثل `Ov23li...`).
2. انسخه — هذا كل ما تحتاجه. **لا تحتاج Client Secret** لأن تدفق الجهاز لا يستخدمه في هذا التطبيق.

### 3. ضع الـ Client ID في التطبيق
1. افتح الملف:
   ```
   ~/dev/course_app/lib/social_auth.dart
   ```
2. في أعلى الملف ستجد هذا السطر:
   ```dart
   const String githubOAuthClientId = '';
   ```
3. الصق الـ Client ID بين علامتي التنصيص:
   ```dart
   const String githubOAuthClientId = 'Ov23liXXXXXXXXXXXX';
   ```
4. احفظ الملف.

### 4. أعد بناء التطبيق
ادفع التغيير إلى GitHub، وسيُبنى APK جديد تلقائياً في GitHub Actions، وسيعمل زر GitHub بعدها.

## كيف يعمل الدخول بعد التفعيل؟

1. المستخدم يضغط "المتابعة بحساب GitHub" في التطبيق.
2. تظهر نافذة فيها رمز (مثل `WDJB-MJHT`) ورابط `github.com/login/device`.
3. المستخدم يفتح الرابط في متصفحه ويدخل الرمز ويضغط Authorize.
4. التطبيق يجلب اسمه وبريده من GitHub ويدخله إلى الدورة مباشرة.

## ماذا يحدث إذا لم تفعل الإعداد؟

التطبيق لا يتعطّل: عند الضغط على زر GitHub يظهر للمستخدم رسالة عربية واضحة تشرح أن الدخول بحساب GitHub غير مفعّل بعد، وأن عليه تسجيل OAuth App أولاً.

## ملاحظة عن الخصوصية

- الـ Client ID ليس سراً، ويمكن نشره بأمان داخل التطبيق.
- الـ access token الخاص بالمستخدم لا يُحفظ إطلاقاً؛ التطبيق يجلب الاسم والبريد فقط ثم ينسى الرمز.
- بيانات حساب GitHub (الاسم والبريد) تُحفظ على جهاز المستخدم فقط، ولا تُرسل إلى أي خادم.
