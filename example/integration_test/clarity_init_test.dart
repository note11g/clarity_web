@JS()
library;

import 'dart:js_interop';

import 'package:clarity_web/clarity_web.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:web/web.dart' as web;

@JS('window.clarityLib')
external JSObject? get _clarityLib;

@JS('window.clarity')
external JSFunction? get _clarityFunction;

const _scriptPath = 'assets/packages/clarity_web/web/js/clarity_web.js';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('default init: blocks until script is loaded', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));

    final clarity = ClarityWeb.instance;

    // Before init
    expect(clarity.isInitialized, isFalse);

    // Default (blocking) init
    await clarity.initClarityWeb('test-project');

    // Script tag injected
    final tag = web.document.querySelector('script[src="$_scriptPath"]');
    expect(tag, isNotNull, reason: 'script tag should exist in DOM');

    // JS globals available
    expect(_clarityLib, isNotNull, reason: 'window.clarityLib should exist');
    expect(_clarityFunction, isNotNull, reason: 'window.clarity should exist');

    // Dart state
    expect(clarity.isLoaded, isTrue);
    expect(clarity.isInitialized, isTrue);

    // API calls should not throw
    expect(() => clarity.sendCustomEvent('test_event'), returnsNormally);
    expect(() => clarity.setCustomTag('key', 'value'), returnsNormally);
    expect(() => clarity.setCustomUserId('user123'), returnsNormally);
    expect(() => clarity.setIsCanvasMirrorActive(true), returnsNormally);
    expect(() => clarity.setIsCanvasMirrorActive(false), returnsNormally);

    // Duplicate init is a no-op
    await clarity.initClarityWeb('other-project');
    expect(clarity.isLoaded, isTrue);
  });
}
