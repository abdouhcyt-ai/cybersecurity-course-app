// Widget tests for the cybersecurity course app with mandatory login:
// - the login screen appears first when not logged in (email + password)
// - creating an account validates input and requires accepting the terms
// - a wrong password shows an error when an account exists
// - a logged-in user goes straight to the course
//
// WebView needs a platform implementation, which does not exist in the
// test environment, so a minimal fake platform is registered first.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

import 'package:cybersecuritycourse/main.dart';
import 'package:cybersecuritycourse/social_auth.dart';

class FakeWebViewPlatform extends WebViewPlatform
    with MockPlatformInterfaceMixin {
  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) {
    return FakeWebViewController(params);
  }

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) {
    return FakeWebViewWidget(params);
  }
}

class FakeWebViewController extends PlatformWebViewController {
  FakeWebViewController(super.params) : super.implementation();

  @override
  Future<void> loadFlutterAsset(String key) async {}

  @override
  Future<void> setJavaScriptMode(JavaScriptMode javaScriptMode) async {}
}

class FakeWebViewWidget extends PlatformWebViewWidget {
  FakeWebViewWidget(super.params) : super.implementation();

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

Future<void> openCreateAccount(WidgetTester tester) async {
  await tester.tap(find.text('ليس لديك حساب؟ إنشاء حساب'));
  await tester.pumpAndSettle();
  expect(find.text('إنشاء حساب'), findsWidgets);
}

Future<void> fillCreateAccount(
  WidgetTester tester, {
  String name = 'عبدو',
  String email = 'abdou@example.com',
  String password = '123456',
  String confirm = '123456',
}) async {
  final fields = find.byType(TextField);
  await tester.enterText(fields.at(0), name);
  await tester.enterText(fields.at(1), email);
  await tester.enterText(fields.at(2), password);
  await tester.enterText(fields.at(3), confirm);
}

void main() {
  setUp(() {
    WebViewPlatform.instance = FakeWebViewPlatform();
  });

  testWidgets('Login screen appears first when not logged in', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const CourseApp());
    await tester.pumpAndSettle();

    expect(find.text('تسجيل الدخول'), findsWidgets);
    expect(find.text('البريد الإلكتروني'), findsOneWidget);
    expect(find.text('كلمة السر'), findsOneWidget);
    expect(find.text('ليس لديك حساب؟ إنشاء حساب'), findsOneWidget);
  });

  testWidgets('Creating an account opens the course', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const CourseApp());
    await tester.pumpAndSettle();
    await openCreateAccount(tester);
    await fillCreateAccount(tester);
    await tester.tap(find.byType(Checkbox));
    await tester.tap(find.widgetWithText(FilledButton, 'إنشاء الحساب'));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.menu), findsOneWidget);
  });

  testWidgets('Account creation requires accepting the terms', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const CourseApp());
    await tester.pumpAndSettle();
    await openCreateAccount(tester);
    await fillCreateAccount(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'إنشاء الحساب'));
    await tester.pumpAndSettle();

    expect(
      find.text('يجب الموافقة على الشروط والأحكام أولاً'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.menu), findsNothing);
  });

  testWidgets('Account creation validates email and password', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const CourseApp());
    await tester.pumpAndSettle();
    await openCreateAccount(tester);

    // Invalid email.
    await fillCreateAccount(tester, email: 'not-an-email');
    await tester.tap(find.byType(Checkbox));
    await tester.tap(find.widgetWithText(FilledButton, 'إنشاء الحساب'));
    await tester.pumpAndSettle();
    expect(find.text('البريد الإلكتروني بصيغة غير صحيحة'), findsOneWidget);

    // Short password.
    await fillCreateAccount(tester, password: '123', confirm: '123');
    await tester.tap(find.widgetWithText(FilledButton, 'إنشاء الحساب'));
    await tester.pumpAndSettle();
    expect(
      find.text('كلمة السر يجب أن تكون 6 أحرف على الأقل'),
      findsOneWidget,
    );

    // Mismatched confirmation.
    await fillCreateAccount(tester, confirm: '654321');
    await tester.tap(find.widgetWithText(FilledButton, 'إنشاء الحساب'));
    await tester.pumpAndSettle();
    expect(
      find.text('تأكيد كلمة السر لا يطابق كلمة السر'),
      findsOneWidget,
    );
  });

  testWidgets('Wrong password shows an error when an account exists', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'user_name': 'عبدو',
      'user_email': 'abdou@example.com',
      'user_password': '123456',
    });
    await tester.pumpWidget(const CourseApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'abdou@example.com');
    await tester.enterText(find.byType(TextField).last, 'خطأ');
    await tester.tap(find.widgetWithText(FilledButton, 'تسجيل الدخول'));
    await tester.pumpAndSettle();

    expect(
      find.text('البريد الإلكتروني أو كلمة السر غير صحيحة'),
      findsOneWidget,
    );
  });

  testWidgets('Logged-in user goes straight to the course', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'user_name': 'عبدو',
      'user_email': 'abdou@example.com',
      'user_password': '123456',
      'logged_in': true,
    });
    await tester.pumpWidget(const CourseApp(loggedIn: true));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.menu), findsOneWidget);
  });

  testWidgets('Menu button opens the full menu page', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'user_name': 'عبدو',
      'user_email': 'abdou@example.com',
      'user_password': '123456',
      'logged_in': true,
    });
    await tester.pumpWidget(const CourseApp(loggedIn: true));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();

    expect(find.text('القائمة'), findsOneWidget);
    expect(find.text('عبدو'), findsOneWidget);
    expect(find.text('abdou@example.com'), findsOneWidget);
    expect(find.text('تعديل البروفايل'), findsOneWidget);
    expect(find.text('الإعدادات'), findsOneWidget);
    expect(find.text('ملاحظات'), findsOneWidget);
    expect(find.text('الدعم'), findsOneWidget);
    expect(find.text('تسجيل الخروج'), findsOneWidget);
    // نص الإصدار في أسفل القائمة، نمرّر إليه أولاً.
    await tester.scrollUntilVisible(find.text('الإصدار 1.0.2'), 200);
    expect(find.text('الإصدار 1.0.2'), findsOneWidget);
    expect(find.byIcon(Icons.logout), findsOneWidget);
  });

  testWidgets('Login screen shows Google and GitHub buttons', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const CourseApp());
    await tester.pumpAndSettle();

    expect(find.text('المتابعة بحساب Google'), findsOneWidget);
    expect(find.text('المتابعة بحساب GitHub'), findsOneWidget);
    expect(find.text('أو تابع باستخدام'), findsOneWidget);
  });

  testWidgets('GitHub button opens the device-code dialog', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const CourseApp());
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('المتابعة بحساب GitHub'));
    await tester.tap(find.text('المتابعة بحساب GitHub'));
    // لا نستخدم pumpAndSettle هنا لأن نافذة GitHub تعرض مؤشر
    // تحميل متحركاً أثناء انتظار الشبكة.
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('الدخول بحساب GitHub'), findsOneWidget);

    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();
    expect(find.text('المتابعة بحساب GitHub'), findsOneWidget);
  });
  group('GitHub device flow parsing (no network)', () {
    test('parseGitHubDeviceCode reads user_code and intervals', () {
      final code = parseGitHubDeviceCode(
        '{"device_code":"dc123","user_code":"WDJB-MJHT",'
        '"verification_uri":"https://github.com/login/device",'
        '"expires_in":900,"interval":5}',
      );
      expect(code.deviceCode, 'dc123');
      expect(code.userCode, 'WDJB-MJHT');
      expect(code.verificationUri, 'https://github.com/login/device');
      expect(code.expiresInSeconds, 900);
      expect(code.intervalSeconds, 5);
    });

    test('parseGitHubDeviceCode throws on error response', () {
      expect(
        () => parseGitHubDeviceCode(
          '{"error":"incorrect_client_credentials",'
          '"error_description":"The client_id is wrong"}',
        ),
        throwsFormatException,
      );
    });

    test('parseGitHubAccessToken returns token on success', () {
      expect(
        parseGitHubAccessToken(
          '{"access_token":"gho_abc123","token_type":"bearer",'
          '"scope":"read:user"}',
        ),
        'gho_abc123',
      );
    });

    test('parseGitHubAccessToken returns null while pending', () {
      expect(
        parseGitHubAccessToken('{"error":"authorization_pending"}'),
        isNull,
      );
    });

    test('parseGitHubAccessToken throws on expired token', () {
      expect(
        () => parseGitHubAccessToken('{"error":"expired_token"}'),
        throwsFormatException,
      );
    });

    test('parseGitHubUser reads name and email', () {
      final user = parseGitHubUser(
        '{"login":"abdouhcyt-ai","name":"Abdou Hc",'
        '"email":"abdou@example.com"}',
      );
      expect(user.name, 'Abdou Hc');
      expect(user.email, 'abdou@example.com');
    });

    test('parseGitHubUser falls back to login when name is empty', () {
      final user = parseGitHubUser(
        '{"login":"abdouhcyt-ai","name":null,"email":null}',
      );
      expect(user.name, 'abdouhcyt-ai');
      expect(user.email, isNull);
    });
  });
}

