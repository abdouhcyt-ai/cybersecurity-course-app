// الدخول الاجتماعي لتطبيق الدورة: المتابعة بحساب Google وحساب GitHub.
// - Google: يحتاج ملف google-services.json من Google Cloud Console،
//   وبدونه يظهر للمستخدم رسالة عربية واضحة بدلاً من تعطّل التطبيق.
// - GitHub: يستخدم OAuth device flow (رمز يُدخله المستخدم في
//   github.com/login/device)، ويحتاج Client ID من OAuth App يسجله
//   عبدو بنفسه في إعدادات GitHub.
// - كل البيانات تُحفظ محلياً على الجهاز فقط (shared_preferences)،
//   بنفس مفاتيح الحساب المحلي: user_name و user_email و logged_in.
import 'dart:async';
import 'dart:convert';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

/// Client ID لتطبيق GitHub OAuth الخاص بعبدو.
///
/// عبدو يسجله بنفسه من:
/// GitHub → Settings → Developer settings → OAuth Apps → New OAuth App
/// ثم يلصق الـ Client ID هنا مكان القيمة الفارغة.
/// راجع ملف GITHUB_SETUP_AR.md لخطوات التسجيل الكاملة.
/// إذا بقي فارغاً، زر "المتابعة بحساب GitHub" يخبر المستخدم بذلك
/// بدلاً من إرسال طلب فاشل.
const String githubOAuthClientId = 'Ov23li1UxSMcgwgI0m5R';

/// نتيجة طلب رمز الجهاز من GitHub.
class GitHubDeviceCode {
  final String deviceCode;
  final String userCode;
  final String verificationUri;
  final int expiresInSeconds;
  final int intervalSeconds;

  const GitHubDeviceCode({
    required this.deviceCode,
    required this.userCode,
    required this.verificationUri,
    required this.expiresInSeconds,
    required this.intervalSeconds,
  });
}

/// تحليل رد GitHub على طلب رمز الجهاز.
/// مثال الرد:
/// {"device_code":"...","user_code":"WDJB-MJHT",
///  "verification_uri":"https://github.com/login/device",
///  "expires_in":900,"interval":5}
GitHubDeviceCode parseGitHubDeviceCode(String body) {
  final Map<String, dynamic> json =
      jsonDecode(body) as Map<String, dynamic>;
  if (json['error'] != null) {
    throw FormatException('GitHub: ${json['error_description'] ?? json['error']}');
  }
  return GitHubDeviceCode(
    deviceCode: json['device_code'] as String,
    userCode: json['user_code'] as String,
    verificationUri:
        json['verification_uri'] as String? ?? 'https://github.com/login/device',
    expiresInSeconds: (json['expires_in'] as num?)?.toInt() ?? 900,
    intervalSeconds: (json['interval'] as num?)?.toInt() ?? 5,
  );
}

/// تحليل رد GitHub على طلب الـ access token.
/// عند النجاح: {"access_token":"gho_...","token_type":"bearer","scope":"..."}
/// قبل أن يصرّح المستخدم: {"error":"authorization_pending"}
/// عند انتهاء صلاحية الرمز: {"error":"expired_token"}
String? parseGitHubAccessToken(String body) {
  final Map<String, dynamic> json =
      jsonDecode(body) as Map<String, dynamic>;
  final String? error = json['error'] as String?;
  if (error != null) {
    if (error == 'authorization_pending' || error == 'slow_down') {
      return null; // المستخدم لم يصرّح بعد، نعيد المحاولة لاحقاً.
    }
    throw FormatException('GitHub: ${json['error_description'] ?? error}');
  }
  return json['access_token'] as String?;
}

/// تحليل رد GitHub على طلب بيانات المستخدم (GET https://api.github.com/user).
/// يعيد (الاسم المعروض، البريد الإلكتروني)؛ البريد قد يكون null
/// إذا أخفاه المستخدم في إعدادات GitHub.
({String name, String? email}) parseGitHubUser(String body) {
  final Map<String, dynamic> json =
      jsonDecode(body) as Map<String, dynamic>;
  final String login = json['login'] as String? ?? '';
  final String name = (json['name'] as String?)?.trim().isNotEmpty == true
      ? (json['name'] as String).trim()
      : login;
  final String? email = json['email'] as String?;
  return (name: name, email: email);
}

/// نتيجة الدخول الاجتماعي.
class SocialSignInResult {
  final String name;
  final String email;
  final String provider; // 'google' أو 'github'

  const SocialSignInResult({
    required this.name,
    required this.email,
    required this.provider,
  });
}

/// تدفق الدخول بحساب GitHub عبر OAuth device flow.
/// يقبل http.Client قابلاً للحقن لتسهيل الاختبار بدون شبكة.
class GitHubDeviceFlow {
  final http.Client _client;

  GitHubDeviceFlow({http.Client? client}) : _client = client ?? http.Client();

  /// الخطوة 1: طلب رمز جهاز جديد.
  Future<GitHubDeviceCode> requestDeviceCode() async {
    if (githubOAuthClientId.isEmpty) {
      throw StateError('no_client_id');
    }
    final response = await _client.post(
      Uri.parse('https://github.com/login/device/code'),
      headers: {'Accept': 'application/json'},
      body: {
        'client_id': githubOAuthClientId,
        'scope': 'read:user user:email',
      },
    );
    if (response.statusCode != 200) {
      throw http.ClientException(
        'GitHub device code failed: ${response.statusCode}',
      );
    }
    return parseGitHubDeviceCode(response.body);
  }

  /// الخطوة 2: الاستعلام عن الـ access token حتى يصرّح المستخدم
  /// (أو تنتهي صلاحية الرمز). يعيد null إذا انتهى الوقت.
  Future<String?> pollForAccessToken(
    GitHubDeviceCode code, {
    Duration timeout = const Duration(minutes: 14),
  }) async {
    final deadline = DateTime.now().add(timeout);
    var interval = Duration(seconds: code.intervalSeconds);
    while (DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(interval);
      final response = await _client.post(
        Uri.parse('https://github.com/login/oauth/access_token'),
        headers: {'Accept': 'application/json'},
        body: {
          'client_id': githubOAuthClientId,
          'device_code': code.deviceCode,
          'grant_type': 'urn:ietf:params:oauth:grant-type:device_code',
        },
      );
      if (response.statusCode != 200) {
        throw http.ClientException(
          'GitHub token failed: ${response.statusCode}',
        );
      }
      final Map<String, dynamic> json =
          jsonDecode(response.body) as Map<String, dynamic>;
      final String? error = json['error'] as String?;
      if (error == 'slow_down') {
        interval += const Duration(seconds: 5);
        continue;
      }
      final String? token = parseGitHubAccessToken(response.body);
      if (token != null) return token;
      // authorization_pending: نعيد المحاولة بعد الفاصل.
    }
    return null;
  }

  /// الخطوة 3: جلب بيانات المستخدم بالـ access token.
  Future<({String name, String? email})> fetchUser(String token) async {
    final response = await _client.get(
      Uri.parse('https://api.github.com/user'),
      headers: {
        'Accept': 'application/vnd.github+json',
        'Authorization': 'Bearer $token',
      },
    );
    if (response.statusCode != 200) {
      throw http.ClientException(
        'GitHub user failed: ${response.statusCode}',
      );
    }
    return parseGitHubUser(response.body);
  }

  void close() => _client.close();
}

/// الدخول بحساب Google.
/// يعيد null إذا ألغى المستخدم النافذة، ويرمي StateError برسالة
/// 'missing_google_config' إذا لم يوجد إعداد Google في التطبيق
/// (ملف google-services.json)، فيعرض التطبيق رسالة عربية واضحة.
Future<SocialSignInResult?> signInWithGoogle() async {
  try {
    final GoogleSignIn signIn = GoogleSignIn.instance;
    await signIn.initialize();
    final GoogleSignInAccount account = await signIn.authenticate();
    return SocialSignInResult(
      name: account.displayName?.trim().isNotEmpty == true
          ? account.displayName!.trim()
          : account.email,
      email: account.email,
      provider: 'google',
    );
  } on GoogleSignInException catch (e) {
    // إلغاء المستخدم للنافذة ليس خطأً، نعيد null بهدوء.
    if (e.code == GoogleSignInExceptionCode.canceled) {
      return null;
    }
    throw StateError('missing_google_config');
  } catch (_) {
    // أي خطأ آخر في التهيئة (غالباً غياب google-services.json
    // أو عميل OAuth غير مسجّل) يُعامل كغياب للإعداد.
    throw StateError('missing_google_config');
  }
}

/// رسالة عربية جاهزة للعرض عند غياب إعداد Google.
const String googleConfigMissingMessage =
    'الدخول بحساب Google غير مفعّل بعد: أضف ملف google-services.json '
    'من Google Cloud Console أولاً. راجع ملف GOOGLE_SETUP_AR.md '
    'لخطوات الإعداد.';
