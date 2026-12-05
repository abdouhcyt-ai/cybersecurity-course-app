// Widget tests for the cybersecurity course app:
// - the login screen appears first when not logged in
// - creating an account logs in and opens the course
// - a wrong password shows an error when an account exists
// - a logged-in user goes straight to the course screen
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

    expect(find.text('تعلم الأمن السيبراني'), findsWidgets);
    expect(find.text('إنشاء حساب جديد'), findsOneWidget);
    expect(find.text('الاسم'), findsOneWidget);
    expect(find.text('كلمة السر'), findsOneWidget);
  });

  testWidgets('Creating an account opens the course', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const CourseApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'عبدو');
    await tester.enterText(find.byType(TextField).last, '1234');
    await tester.tap(find.text('إنشاء حساب'));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.logout), findsOneWidget);
  });

  testWidgets('Wrong password shows an error when an account exists', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'user_name': 'عبدو',
      'user_password': '1234',
    });
    await tester.pumpWidget(const CourseApp());
    await tester.pumpAndSettle();

    expect(find.text('تسجيل الدخول'), findsWidgets);
    await tester.enterText(find.byType(TextField).first, 'عبدو');
    await tester.enterText(find.byType(TextField).last, 'خطأ');
    await tester.tap(find.widgetWithText(FilledButton, 'تسجيل الدخول'));
    await tester.pumpAndSettle();

    expect(find.text('كلمة السر غير صحيحة، حاول مرة أخرى'), findsOneWidget);
  });

  testWidgets('Logged-in user goes straight to the course', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'user_name': 'عبدو',
      'user_password': '1234',
      'logged_in': true,
    });
    await tester.pumpWidget(const CourseApp(loggedIn: true));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.logout), findsOneWidget);
  });
}
