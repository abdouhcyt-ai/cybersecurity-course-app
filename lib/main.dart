// تعلم الأمن السيبراني — تطبيق الدورة مع واجهة تسجيل دخول.
// بيانات الحساب محفوظة محلياً على الجهاز فقط (shared_preferences)،
// بدون خادم وبدون إنترنت.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter/webview_flutter.dart';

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

/// شاشة تسجيل الدخول / إنشاء الحساب.
/// إذا لم يوجد حساب محفوظ، الزر ينشئ الحساب ويدخل.
/// إذا وجد حساب، الزر يتحقق من كلمة السر.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _hasAccount = false;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _checkAccount();
  }

  Future<void> _checkAccount() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _hasAccount =
          prefs.containsKey('user_name') &&
          prefs.containsKey('user_password');
      _loading = false;
    });
  }

  Future<void> _submit() async {
    final name = _nameController.text.trim();
    final password = _passwordController.text;
    if (name.isEmpty || password.isEmpty) {
      setState(() => _error = 'اكتب الاسم وكلمة السر أولاً');
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    if (_hasAccount) {
      final savedPassword = prefs.getString('user_password');
      if (password != savedPassword) {
        setState(() => _error = 'كلمة السر غير صحيحة، حاول مرة أخرى');
        return;
      }
    } else {
      await prefs.setString('user_name', name);
      await prefs.setString('user_password', password);
    }
    await prefs.setBool('logged_in', true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const CourseScreen()),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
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
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 32),
                  const Icon(Icons.shield_outlined, size: 72, color: Colors.teal),
                  const SizedBox(height: 16),
                  Text(
                    _hasAccount ? 'تسجيل الدخول' : 'إنشاء حساب جديد',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _hasAccount
                        ? 'اكتب اسمك وكلمة سرك للدخول إلى الدورة'
                        : 'أنشئ حسابك على جهازك للدخول إلى الدورة',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 32),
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
                    onPressed: _submit,
                    child: Text(
                      _hasAccount ? 'تسجيل الدخول' : 'إنشاء حساب',
                      style: const TextStyle(fontSize: 18),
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
