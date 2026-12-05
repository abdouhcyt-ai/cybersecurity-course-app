// Widget test for the cybersecurity course app:
// the app bar title must appear.
//
// WebView needs a platform implementation, which does not exist in the
// test environment, so a minimal fake platform is registered first.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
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
  testWidgets('Course app shows its Arabic title', (
    WidgetTester tester,
  ) async {
    WebViewPlatform.instance = FakeWebViewPlatform();
    await tester.pumpWidget(const CourseApp());

    expect(find.text('تعلم الأمن السيبراني'), findsOneWidget);
  });
}
