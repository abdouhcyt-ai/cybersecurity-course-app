// تعلم الأمن السيبراني — تطبيق الدورة مع تسجيل دخول إلزامي وحقيقي.
// - لا يمكن الوصول إلى الدورة دون تسجيل دخول، ولا يوجد دخول كضيف.
// - إنشاء حساب: الاسم، البريد الإلكتروني، كلمة سر (6 أحرف على الأقل) وتأكيدها،
//   مع الموافقة على الشروط والأحكام.
// - كل البيانات محفوظة محلياً على الجهاز فقط (shared_preferences)،
//   بدون خادم وبدون إنترنت.
import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'social_auth.dart';

/// معرّف وحدة إعلان البانر في AdMob (حساب عبدو الحقيقي).
const String _adMobBannerAdUnitId =
    'ca-app-pub-5448567149636800/3243506668';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // لا توجد أي تهيئة لـ AdMob هنا: أي استدعاء لـ AdMob قبل ظهور
  // التطبيق كان يقتله فور فتحه، لذلك تُهيَّأ الإعلانات بشكل كسول
  // بعد تسجيل الدخول فقط (في CourseScreen)، وأي فشل فيها يعني
  // ببساطة "لا إعلانات" دون أن يخرج التطبيق أبداً.
  final prefs = await SharedPreferences.getInstance();
  final loggedIn = prefs.getBool('logged_in') ?? false;
  runApp(CourseApp(loggedIn: loggedIn));
}

class CourseApp extends StatelessWidget {
  final bool loggedIn;

  const CourseApp({super.key, this.loggedIn = false});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تعلم الأمن السيبراني',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
        // كل الأشرطة العلوية داكنة بلون التطبيق (لا شريط أبيض في أي شاشة).
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF05070A),
          foregroundColor: Color(0xFFF3F4F6),
          systemOverlayStyle: SystemUiOverlayStyle.light,
        ),
      ),
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: loggedIn ? const CourseScreen() : const LoginScreen(),
      ),
    );
  }
}

bool isValidEmail(String email) {
  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
}

const String termsText = '''
الشروط والأحكام

1. التعلّم الشخصي: هذا التطبيق للتعلّم الشخصي فقط، بهدف تطوير مهاراتك في الأمن السيبراني.

2. الاستخدام على شبكتك وأجهزتك فقط: كل ما تتعلمه وتطبقه يجب أن يكون على شبكتك وأجهزتك وحساباتك الخاصة فقط، وبإذن أصحابها إن كانت لأشخاص آخرين.

3. عدم الإضرار بالآخرين: يُمنع استخدام المعرفة المكتسبة هنا للإضرار بالآخرين أو اختراق أجهزتهم أو حساباتهم أو سرقة بياناتهم، فذلك مخالف للقانون والأخلاق.

4. حماية بياناتك: حافظ على سرية كلمات سرك وحساباتك، ولا تشاركها مع أحد، واستخدم كلمات سر قوية ومختلفة لكل حساب.

بإنشائك حساباً فأنت توافق على هذه الشروط.
''';

/// ألوان شاشتي الدخول وإنشاء الحساب (داكنة واحترافية).
const Color _authSurface = Color(0xFF111827);
const Color _authBorder = Color(0xFF2A3342);
const Color _authText = Color(0xFFF3F4F6);
const Color _authMuted = Color(0xFF9CA3AF);
const Color _authCyan = Color(0xFF22D3EE);
const Color _authTeal = Color(0xFF14B8A6);

/// تدرج خلفية شاشات الدخول: أسود مع لمسة زرقاء داكنة خفيفة في الأعلى.
const LinearGradient _authBackgroundGradient = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0xFF0A1622), Color(0xFF05070A), Color(0xFF05070A)],
);

/// تدرج زر الدخول الرئيسي: تركوازي إلى سماوي، مع ظل خفيف.
const LinearGradient _authButtonGradient = LinearGradient(
  colors: [Color(0xFF0D9488), Color(0xFF06B6D4)],
);

/// زر رئيسي بتدرج وظل خفيف لشاشتي الدخول وإنشاء الحساب.
/// مبني على FilledButton حتى تبقى اختبارات الواجهة تعمل.
class _GradientButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String label;

  const _GradientButton({required this.onPressed, required this.label});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: _authButtonGradient,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: _authTeal.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16),
          textStyle: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        child: Text(label),
      ),
    );
  }
}

/// تنسيق حقول الإدخال في شاشتي الدخول وإنشاء الحساب:
/// داكنة بحدود ناعمة وتأثير تركيز سماوي.
InputDecoration authInputDecoration({
  required String label,
  required IconData icon,
}) {
  return InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: _authMuted),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: _authBorder),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: _authCyan, width: 2),
    ),
    prefixIcon: Icon(icon, color: _authTeal),
    filled: true,
    fillColor: _authSurface,
  );
}

/// شاشة تسجيل الدخول: البريد الإلكتروني وكلمة السر المحفوظان.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _error;
  String? _socialBusy; // 'google' أو 'github' أثناء انتظار الدخول الاجتماعي.

  Future<void> _openCourseAfterSocial(
    String name,
    String email,
    String provider,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', name);
    await prefs.setString('user_email', email);
    await prefs.setString('login_provider', provider);
    await prefs.setBool('logged_in', true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const CourseScreen()),
    );
  }

  Future<void> _signInWithGoogle() async {
    if (_socialBusy != null) return;
    setState(() {
      _socialBusy = 'google';
      _error = null;
    });
    try {
      final result = await signInWithGoogle();
      if (result == null) {
        // ألغى المستخدم نافذة Google.
        if (mounted) setState(() => _socialBusy = null);
        return;
      }
      await _openCourseAfterSocial(result.name, result.email, 'google');
    } on StateError catch (e) {
      if (mounted) {
        setState(() {
          _socialBusy = null;
          _error = e.message == 'missing_google_config'
              ? googleConfigMissingMessage
              : 'تعذّر الدخول بحساب Google، حاول لاحقاً';
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _socialBusy = null;
          _error = 'تعذّر الدخول بحساب Google، حاول لاحقاً';
        });
      }
    }
  }

  Future<void> _signInWithGitHub() async {
    if (_socialBusy != null) return;
    if (githubOAuthClientId.isEmpty) {
      setState(() {
        _error =
            'الدخول بحساب GitHub غير مفعّل بعد: سجّل OAuth App في GitHub '
            'وأضف الـ Client ID في التطبيق. راجع ملف GITHUB_SETUP_AR.md.';
      });
      return;
    }
    setState(() {
      _socialBusy = 'github';
      _error = null;
    });
    final flow = GitHubDeviceFlow();
    final result = await showDialog<SocialSignInResult>(
      context: context,
      barrierDismissible: false,
      builder: (context) => GitHubDeviceDialog(flow: flow),
    );
    flow.close();
    if (!mounted) return;
    setState(() => _socialBusy = null);
    if (result != null) {
      await _openCourseAfterSocial(result.name, result.email, 'github');
    }
  }

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      setState(() => _error = 'اكتب البريد الإلكتروني وكلمة السر أولاً');
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString('user_email');
    final savedPassword = prefs.getString('user_password');
    if (savedEmail == null || savedPassword == null) {
      setState(() => _error = 'لا يوجد حساب بعد، أنشئ حساباً أولاً');
      return;
    }
    if (email != savedEmail || password != savedPassword) {
      setState(() => _error = 'البريد الإلكتروني أو كلمة السر غير صحيحة');
      return;
    }
    await prefs.setBool('logged_in', true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const CourseScreen()),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: _authBackgroundGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          foregroundColor: _authText,
          systemOverlayStyle: SystemUiOverlayStyle.light,
          title: const Text('تعلم الأمن السيبراني'),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              // شعار الدرع بحجم بارز مع توهج سماوي خافت حوله.
              Center(
                child: Container(
                  width: 128,
                  height: 128,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        _authCyan.withValues(alpha: 0.28),
                        _authCyan.withValues(alpha: 0.05),
                        Colors.transparent,
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _authCyan.withValues(alpha: 0.25),
                        blurRadius: 48,
                        spreadRadius: 8,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.shield_outlined,
                    size: 88,
                    color: _authCyan,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'تسجيل الدخول',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: _authText,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'سجّل دخولك للوصول إلى الدورة',
                textAlign: TextAlign.center,
                style: TextStyle(color: _authMuted, fontSize: 15),
              ),
              const SizedBox(height: 32),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(color: _authText),
                decoration: authInputDecoration(
                  label: 'البريد الإلكتروني',
                  icon: Icons.email,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                style: const TextStyle(color: _authText),
                decoration: authInputDecoration(
                  label: 'كلمة السر',
                  icon: Icons.lock,
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ],
              const SizedBox(height: 28),
              _GradientButton(onPressed: _login, label: 'تسجيل الدخول'),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const CreateAccountScreen(),
                    ),
                  );
                },
                child: const Text(
                  'ليس لديك حساب؟ إنشاء حساب',
                  style: TextStyle(color: _authCyan),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: Divider(color: Colors.grey.shade800)),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'أو تابع باستخدام',
                      style: TextStyle(color: _authMuted),
                    ),
                  ),
                  Expanded(child: Divider(color: Colors.grey.shade800)),
                ],
              ),
              const SizedBox(height: 20),
              // زر Google بلونه الرسمي: خلفية بيضاء ونص داكن وشعار G.
              OutlinedButton.icon(
                onPressed: _socialBusy == null ? _signInWithGoogle : null,
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF1F1F1F),
                  side: BorderSide.none,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: _socialBusy == 'google'
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Image.asset(
                        'assets/google_g.png',
                        width: 24,
                        height: 24,
                      ),
                label: const Text(
                  'المتابعة بحساب Google',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 12),
              // زر GitHub بلونه الرسمي: بطاقة داكنة ونص أبيض وشعار أبيض.
              OutlinedButton.icon(
                onPressed: _socialBusy == null ? _signInWithGitHub : null,
                style: OutlinedButton.styleFrom(
                  backgroundColor: const Color(0xFF24292F),
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFF3A444E)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: _socialBusy == 'github'
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Image.asset(
                        'assets/github_mark_white.png',
                        width: 24,
                        height: 24,
                      ),
                label: const Text(
                  'المتابعة بحساب GitHub',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'حسابك محفوظ على جهازك فقط، ولا يُرسل إلى أي مكان.',
                textAlign: TextAlign.center,
                style: TextStyle(color: _authMuted, fontSize: 12),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

/// شاشة إنشاء حساب منفصلة: الاسم، البريد، كلمة سر وتأكيدها،
/// مع الموافقة على الشروط والأحكام.
class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _agreedToTerms = false;
  String? _error;

  Future<void> _showTerms() async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _authSurface,
        title: const Text(
          'الشروط والأحكام',
          style: TextStyle(color: _authText),
        ),
        content: const SingleChildScrollView(
          child: Text(termsText, style: TextStyle(color: _authText)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  Future<void> _createAccount() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmController.text;

    if (name.isEmpty || email.isEmpty || password.isEmpty || confirm.isEmpty) {
      setState(() => _error = 'املأ كل الحقول أولاً');
      return;
    }
    if (!isValidEmail(email)) {
      setState(() => _error = 'البريد الإلكتروني بصيغة غير صحيحة');
      return;
    }
    if (password.length < 6) {
      setState(() => _error = 'كلمة السر يجب أن تكون 6 أحرف على الأقل');
      return;
    }
    if (password != confirm) {
      setState(() => _error = 'تأكيد كلمة السر لا يطابق كلمة السر');
      return;
    }
    if (!_agreedToTerms) {
      setState(() => _error = 'يجب الموافقة على الشروط والأحكام أولاً');
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', name);
    await prefs.setString('user_email', email);
    await prefs.setString('user_password', password);
    await prefs.setBool('logged_in', true);
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const CourseScreen()),
      (_) => false,
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: _authBackgroundGradient),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          foregroundColor: _authText,
          systemOverlayStyle: SystemUiOverlayStyle.light,
          title: const Text('إنشاء حساب'),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              TextField(
                controller: _nameController,
                style: const TextStyle(color: _authText),
                decoration: authInputDecoration(
                  label: 'الاسم',
                  icon: Icons.person,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(color: _authText),
                decoration: authInputDecoration(
                  label: 'البريد الإلكتروني',
                  icon: Icons.email,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                style: const TextStyle(color: _authText),
                decoration: authInputDecoration(
                  label: 'كلمة السر',
                  icon: Icons.lock,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _confirmController,
                obscureText: true,
                style: const TextStyle(color: _authText),
                decoration: authInputDecoration(
                  label: 'تأكيد كلمة السر',
                  icon: Icons.lock_outline,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Checkbox(
                    value: _agreedToTerms,
                    activeColor: _authTeal,
                    checkColor: Colors.white,
                    side: const BorderSide(color: _authBorder, width: 2),
                    onChanged: (value) {
                      setState(() => _agreedToTerms = value ?? false);
                    },
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: _showTerms,
                      child: const Text(
                        'أوافق على الشروط والأحكام',
                        style: TextStyle(
                          color: _authCyan,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: _showTerms,
                child: const Text(
                  'اقرأ الشروط والأحكام',
                  style: TextStyle(color: _authCyan),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ],
              const SizedBox(height: 28),
              _GradientButton(
                onPressed: _createAccount,
                label: 'إنشاء الحساب',
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class CourseScreen extends StatefulWidget {
  const CourseScreen({super.key});

  @override
  State<CourseScreen> createState() => _CourseScreenState();
}

class _CourseScreenState extends State<CourseScreen> {
  late final WebViewController _controller;
  BannerAd? _bannerAd;
  bool _bannerLoaded = false;
  bool _adsInitTried = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadFlutterAsset('assets/course.html');
    // تهيئة الإعلانات بشكل كسول بعد الإطار الأول فقط (بعد تسجيل
    // الدخول وظهور شاشة الدورة) — لا شيء من AdMob يعمل عند الإقلاع.
    WidgetsBinding.instance.addPostFrameCallback((_) => _initAdsAndLoadBanner());
  }

  /// تهيئة AdMob وتحميل إعلان البانر أسفل شاشة الدورة، دفاعي بالكامل:
  /// التهيئة تتم هنا فقط (بعد تسجيل الدخول)، وأي خطأ في التهيئة أو
  /// الإنشاء أو التحميل يُتجاهل بهدوء وتبقى المساحة فارغة والتطبيق
  /// يعمل طبيعياً بدون إعلانات ولا يخرج أبداً.
  Future<void> _initAdsAndLoadBanner() async {
    if (_adsInitTried || !mounted) return;
    _adsInitTried = true;
    try {
      await MobileAds.instance.initialize();
    } catch (_) {
      // فشل التهيئة: التطبيق يكمل بدون إعلانات.
      return;
    }
    if (!mounted) return;
    try {
      final ad = BannerAd(
        adUnitId: _adMobBannerAdUnitId,
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            if (!mounted) return;
            setState(() {
              _bannerAd = ad as BannerAd;
              _bannerLoaded = true;
            });
          },
          onAdFailedToLoad: (ad, error) {
            try {
              ad.dispose();
            } catch (_) {}
            if (identical(ad, _bannerAd)) {
              _bannerAd = null;
              _bannerLoaded = false;
            }
          },
        ),
      );
      _bannerAd = ad;
      // تجاهل أخطاء التحميل غير المتزامنة (مثلاً في اختبارات الواجهة
      // حيث لا توجد قناة منصة حقيقية).
      unawaited(ad.load().catchError((_) {}));
    } catch (_) {
      // أي فشل في إنشاء الإعلان: التطبيق يكمل بدون إعلانات.
    }
  }

  @override
  void dispose() {
    try {
      _bannerAd?.dispose();
    } catch (_) {
      // تجاهل أخطاء التخلص (مثلاً إعلان مُتخلَّص منه مسبقاً).
    } finally {
      _bannerAd = null;
    }
    super.dispose();
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('logged_in', false);
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  /// إعادة تحميل صفحة الكورس: تقدّم الدروس محفوظ في ذاكرة الصفحة فقط،
  /// فإعادة التحميل تمسح كل الدروس المعلّمة كمكتملة.
  Future<void> _reloadCourse() async {
    await _controller.loadFlutterAsset('assets/course.html');
  }

  void _openMenu() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MenuPage(
          onLogout: _logout,
          onResetProgress: _reloadCourse,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF05070A),
      appBar: AppBar(
        title: const Text('تعلم الأمن السيبراني'),
        centerTitle: true,
        backgroundColor: const Color(0xFF05070A),
        foregroundColor: _authText,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        actions: [
          IconButton(
            icon: const Icon(Icons.menu),
            tooltip: 'القائمة',
            onPressed: _openMenu,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(child: WebViewWidget(controller: _controller)),
          // إعلان بانر AdMob أسفل شاشة الدورة، بمساحة محجوزة ثابتة
          // (ارتفاع البانر) حتى لو لم يتحمّل الإعلان.
          SizedBox(
            width: double.infinity,
            height: AdSize.banner.height.toDouble(),
            child: _bannerLoaded && _bannerAd != null
                ? AdWidget(ad: _bannerAd!)
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

/// رقم إصدار التطبيق كما في pubspec.yaml (version: 1.0.0+1).
const String _appVersion = '1.0.0';

/// البريد الإلكتروني للدعم (بريد الدعم المسجّل في مشروع Firebase).
const String _supportEmail = 'abdouhchc@gmail.com';

/// صفحة القائمة الكاملة: تُفتح بزر القائمة (☰) من شاشة الدورة،
/// وتجمع البروفايل والإعدادات والملاحظات والدعم والإصدار وتسجيل الخروج.
class MenuPage extends StatefulWidget {
  final VoidCallback onLogout;
  final Future<void> Function() onResetProgress;

  const MenuPage({
    super.key,
    required this.onLogout,
    required this.onResetProgress,
  });

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  String _name = '';
  String _email = '';

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      _name = prefs.getString('user_name') ?? '';
      _email = prefs.getString('user_email') ?? '';
    });
  }

  Future<void> _openEditProfile() async {
    final changed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(currentName: _name),
      ),
    );
    if (changed == true) _loadUser();
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            SettingsScreen(onResetProgress: widget.onResetProgress),
      ),
    );
  }

  void _openNotes() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const NotesScreen()),
    );
  }

  void _openSupport() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SupportScreen()),
    );
  }

  Widget _menuTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      color: _authSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: _authBorder),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _authTeal.withValues(alpha: 0.2),
          child: Icon(icon, color: _authCyan),
        ),
        title: Text(title, style: const TextStyle(color: _authText)),
        subtitle: Text(subtitle, style: const TextStyle(color: _authMuted)),
        trailing: const Icon(Icons.chevron_left, color: _authMuted),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF05070A),
      appBar: AppBar(
        title: const Text('القائمة'),
        centerTitle: true,
        backgroundColor: const Color(0xFF0A1622),
        foregroundColor: _authText,
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: _authBackgroundGradient),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // رأس القائمة: الدرع واسم المستخدم وبريده.
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: _authSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _authBorder),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: Color(0xFF0A1622),
                    child: Icon(Icons.shield, size: 34, color: _authCyan),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _name.isEmpty ? 'مستخدم' : _name,
                          style: const TextStyle(
                            color: _authText,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _email,
                          style: const TextStyle(color: _authMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _menuTile(
              icon: Icons.person,
              title: 'تعديل البروفايل',
              subtitle: 'غيّر اسمك المعروض في التطبيق',
              onTap: _openEditProfile,
            ),
            _menuTile(
              icon: Icons.settings,
              title: 'الإعدادات',
              subtitle: 'إعادة تعيين التقدّم وحول التطبيق',
              onTap: _openSettings,
            ),
            _menuTile(
              icon: Icons.note_alt,
              title: 'ملاحظات',
              subtitle: 'ملاحظاتك الشخصية محفوظة على جهازك',
              onTap: _openNotes,
            ),
            _menuTile(
              icon: Icons.support_agent,
              title: 'الدعم',
              subtitle: 'كيف تحصل على المساعدة',
              onTap: _openSupport,
            ),
            const SizedBox(height: 24),
            // تسجيل الخروج.
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: widget.onLogout,
                icon: const Icon(Icons.logout),
                label: const Text(
                  'تسجيل الخروج',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            // رقم إصدار التطبيق.
            const Center(
              child: Text(
                'الإصدار $_appVersion',
                style: TextStyle(color: _authMuted),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

/// شاشة تعديل البروفايل: تعديل الاسم فقط، ويُحفظ في shared_preferences.
class EditProfileScreen extends StatefulWidget {
  final String currentName;

  const EditProfileScreen({super.key, required this.currentName});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اكتب اسماً أولاً')),
      );
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', name);
    if (!mounted) return;
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF05070A),
      appBar: AppBar(
        title: const Text('تعديل البروفايل'),
        centerTitle: true,
        backgroundColor: const Color(0xFF0A1622),
        foregroundColor: _authText,
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: _authBackgroundGradient),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextField(
              controller: _nameController,
              style: const TextStyle(color: _authText),
              decoration: authInputDecoration(
                label: 'الاسم',
                icon: Icons.person,
              ),
            ),
            const SizedBox(height: 20),
            _GradientButton(onPressed: _save, label: 'حفظ'),
          ],
        ),
      ),
    );
  }
}

/// شاشة الإعدادات: إعادة تعيين تقدّم الدروس وحول التطبيق.
class SettingsScreen extends StatelessWidget {
  final Future<void> Function() onResetProgress;

  const SettingsScreen({super.key, required this.onResetProgress});

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _authSurface,
        title: const Text(
          'إعادة تعيين التقدّم',
          style: TextStyle(color: _authText),
        ),
        content: const Text(
          'سيتم مسح كل الدروس التي علّمتها كمكتملة، وستعود كما لو أنك لم تبدأ بعد. هل أنت متأكد؟',
          style: TextStyle(color: _authText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('إلغاء', style: TextStyle(color: _authCyan)),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'إعادة تعيين',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await onResetProgress();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تمت إعادة تعيين تقدّم الدروس')),
    );
  }

  void _showAbout(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _authSurface,
        title: const Text('حول التطبيق', style: TextStyle(color: _authText)),
        content: const Text(
          'Cyber-security\nتعلّم الأمن السيبراني من الصفر إلى الاحتراف\nالإصدار $_appVersion',
          style: TextStyle(color: _authText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('حسناً', style: TextStyle(color: _authCyan)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF05070A),
      appBar: AppBar(
        title: const Text('الإعدادات'),
        centerTitle: true,
        backgroundColor: const Color(0xFF0A1622),
        foregroundColor: _authText,
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: _authBackgroundGradient),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: _authSurface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: _authBorder),
              ),
              child: ListTile(
                leading: const Icon(Icons.restart_alt, color: _authCyan),
                title: const Text(
                  'إعادة تعيين تقدّم الدروس',
                  style: TextStyle(color: _authText),
                ),
                subtitle: const Text(
                  'يمسح كل الدروس المعلّمة كمكتملة',
                  style: TextStyle(color: _authMuted),
                ),
                onTap: () => _confirmReset(context),
              ),
            ),
            Card(
              color: _authSurface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: _authBorder),
              ),
              child: ListTile(
                leading: const Icon(Icons.info, color: _authCyan),
                title: const Text(
                  'حول التطبيق',
                  style: TextStyle(color: _authText),
                ),
                subtitle: Text(
                  'Cyber-security — الإصدار $_appVersion',
                  style: const TextStyle(color: _authMuted),
                ),
                onTap: () => _showAbout(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// شاشة ملاحظات شخصية: تُحفظ محلياً على الجهاز (shared_preferences)
/// وتبقى عند إعادة فتح التطبيق.
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key});

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _loadNotes();
  }

  Future<void> _loadNotes() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    _controller.text = prefs.getString('user_notes') ?? '';
  }

  Future<void> _saveNotes(String text) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_notes', text);
    if (!mounted) return;
    setState(() => _saved = true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF05070A),
      appBar: AppBar(
        title: const Text('ملاحظات'),
        centerTitle: true,
        backgroundColor: const Color(0xFF0A1622),
        foregroundColor: _authText,
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: _authBackgroundGradient),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'اكتب ملاحظاتك هنا، تُحفظ تلقائياً على جهازك.',
                style: TextStyle(color: _authMuted),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: TextField(
                  controller: _controller,
                  onChanged: _saveNotes,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  style: const TextStyle(color: _authText),
                  decoration: InputDecoration(
                    hintText: 'ملاحظاتي...',
                    hintStyle: const TextStyle(color: _authMuted),
                    filled: true,
                    fillColor: _authSurface,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: _authBorder),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: _authBorder),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide:
                          const BorderSide(color: _authCyan, width: 2),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (_saved)
                const Row(
                  children: [
                    Icon(Icons.check_circle, color: _authTeal, size: 18),
                    SizedBox(width: 6),
                    Text('تم الحفظ', style: TextStyle(color: _authMuted)),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// شاشة الدعم: كيف تحصل على المساعدة وبريد الدعم.
class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF05070A),
      appBar: AppBar(
        title: const Text('الدعم'),
        centerTitle: true,
        backgroundColor: const Color(0xFF0A1622),
        foregroundColor: _authText,
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: _authBackgroundGradient),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: const [
            Text(
              'كيف تحصل على المساعدة؟',
              style: TextStyle(
                color: _authText,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12),
            Text(
              '1. إذا لم يعمل زر الدخول بحساب Google أو GitHub، تأكد من اتصالك بالإنترنت ثم أعد فتح التطبيق.\n\n'
              '2. إذا نسيت كلمة السر، أنشئ حساباً جديداً من شاشة الدخول.\n\n'
              '3. إذا اختفى تقدّم دروسك، افتح الإعدادات ثم أعد تعيين التقدّم وابدأ من جديد.\n\n'
              '4. لأي مشكلة أخرى، راسلنا على بريد الدعم واذكر ما الذي حدث معك بالضبط.',
              style: TextStyle(color: _authText, height: 1.7),
            ),
            SizedBox(height: 20),
            Text(
              'بريد الدعم',
              style: TextStyle(
                color: _authText,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            SelectableText(
              _supportEmail,
              style: TextStyle(color: _authCyan, fontSize: 17),
            ),
          ],
        ),
      ),
    );
  }
}

/// نافذة الدخول بحساب GitHub عبر OAuth device flow:
/// تعرض الرمز للمستخدم ليدخله في github.com/login/device،
/// ثم تنتظر تصريحه في الخلفية وتجلب اسمه وبريده.
class GitHubDeviceDialog extends StatefulWidget {
  final GitHubDeviceFlow flow;

  const GitHubDeviceDialog({super.key, required this.flow});

  @override
  State<GitHubDeviceDialog> createState() => _GitHubDeviceDialogState();
}

class _GitHubDeviceDialogState extends State<GitHubDeviceDialog> {
  GitHubDeviceCode? _code;
  String? _error;
  bool _waiting = false;

  @override
  void initState() {
    super.initState();
    _startFlow();
  }

  Future<void> _startFlow() async {
    try {
      final code = await widget.flow.requestDeviceCode();
      if (!mounted) return;
      setState(() {
        _code = code;
        _waiting = true;
      });
      final token = await widget.flow.pollForAccessToken(code);
      if (!mounted) return;
      if (token == null) {
        setState(() {
          _waiting = false;
          _error = 'انتهت صلاحية الرمز، أغلق النافذة وحاول من جديد';
        });
        return;
      }
      final user = await widget.flow.fetchUser(token);
      if (!mounted) return;
      Navigator.of(context).pop(
        SocialSignInResult(
          name: user.name,
          email: user.email ?? '',
          provider: 'github',
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _waiting = false;
        _error = 'تعذّر الاتصال بـ GitHub، تحقق من الإنترنت وحاول من جديد';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: _authSurface,
      title: const Text(
        'الدخول بحساب GitHub',
        style: TextStyle(color: _authText),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_code == null && _error == null) ...[
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              const Text(
                'جارٍ تجهيز رمز الدخول...',
                style: TextStyle(color: _authText),
              ),
            ] else if (_code != null) ...[
              const Text(
                'افتح في متصفحك:',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _authText,
                ),
              ),
              const SizedBox(height: 4),
              const SelectableText(
                'github.com/login/device',
                style: TextStyle(fontSize: 16, color: _authCyan),
              ),
              const SizedBox(height: 16),
              const Text(
                'وأدخل هذا الرمز:',
                style: TextStyle(color: _authText),
              ),
              const SizedBox(height: 8),
              SelectableText(
                _code!.userCode,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                  color: _authText,
                ),
              ),
              const SizedBox(height: 16),
              if (_waiting) ...[
                const CircularProgressIndicator(),
                const SizedBox(height: 12),
                const Text(
                  'بانتظار تصريحك في GitHub...',
                  style: TextStyle(color: _authMuted),
                ),
              ],
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.redAccent),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إلغاء', style: TextStyle(color: _authCyan)),
        ),
      ],
    );
  }
}

