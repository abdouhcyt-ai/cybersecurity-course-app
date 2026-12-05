// تعلم الأمن السيبراني — تطبيق الدورة مع تسجيل دخول إلزامي وحقيقي.
// - لا يمكن الوصول إلى الدورة دون تسجيل دخول، ولا يوجد دخول كضيف.
// - إنشاء حساب: الاسم، البريد الإلكتروني، كلمة سر (6 أحرف على الأقل) وتأكيدها،
//   مع الموافقة على الشروط والأحكام.
// - كل البيانات محفوظة محلياً على الجهاز فقط (shared_preferences)،
//   بدون خادم وبدون إنترنت.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'social_auth.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('تعلم الأمن السيبراني'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 32),
            const Icon(Icons.shield_outlined, size: 72, color: Colors.teal),
            const SizedBox(height: 16),
            const Text(
              'تسجيل الدخول',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'سجّل دخولك للوصول إلى الدورة',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 32),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'البريد الإلكتروني',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'كلمة السر',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _login,
              child: const Text(
                'تسجيل الدخول',
                style: TextStyle(fontSize: 18),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const CreateAccountScreen(),
                  ),
                );
              },
              child: const Text('ليس لديك حساب؟ إنشاء حساب'),
            ),
            const SizedBox(height: 8),
            const Row(
              children: [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'أو تابع باستخدام',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed:
                  _socialBusy == null ? _signInWithGoogle : null,
              icon: _socialBusy == 'google'
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.account_circle),
              label: const Text(
                'المتابعة بحساب Google',
                style: TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _socialBusy == null ? _signInWithGitHub : null,
              icon: _socialBusy == 'github'
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.code),
              label: const Text(
                'المتابعة بحساب GitHub',
                style: TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'حسابك محفوظ على جهازك فقط، ولا يُرسل إلى أي مكان.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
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
        title: const Text('الشروط والأحكام'),
        content: const SingleChildScrollView(child: Text(termsText)),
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
    return Scaffold(
      appBar: AppBar(
        title: const Text('إنشاء حساب'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'الاسم',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'البريد الإلكتروني',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.email),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'كلمة السر',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _confirmController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'تأكيد كلمة السر',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock_outline),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Checkbox(
                  value: _agreedToTerms,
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
                        color: Colors.teal,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            TextButton(
              onPressed: _showTerms,
              child: const Text('اقرأ الشروط والأحكام'),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _createAccount,
              child: const Text(
                'إنشاء الحساب',
                style: TextStyle(fontSize: 18),
              ),
            ),
          ],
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

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadFlutterAsset('assets/course.html');
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('logged_in', false);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تعلم الأمن السيبراني'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'تسجيل الخروج',
            onPressed: _logout,
          ),
        ],
      ),
      body: WebViewWidget(controller: _controller),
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
      title: const Text('الدخول بحساب GitHub'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_code == null && _error == null) ...[
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              const Text('جارٍ تجهيز رمز الدخول...'),
            ] else if (_code != null) ...[
              const Text(
                'افتح في متصفحك:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              const SelectableText(
                'github.com/login/device',
                style: TextStyle(fontSize: 16, color: Colors.teal),
              ),
              const SizedBox(height: 16),
              const Text('وأدخل هذا الرمز:'),
              const SizedBox(height: 8),
              SelectableText(
                _code!.userCode,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 16),
              if (_waiting) ...[
                const CircularProgressIndicator(),
                const SizedBox(height: 12),
                const Text(
                  'بانتظار تصريحك في GitHub...',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
      ],
    );
  }
}

