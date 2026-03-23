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

  testWidgets('lazy init: returns immediately, loads in background',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold()));

    final clarity = ClarityWeb.instance;
    expect(clarity.isInitialized, isFalse);

    // Lazy init — should return without waiting for script load
    await clarity.initClarityWeb('test-project', lazy: true);

    // Script tag should be injected immediately
    final tag = web.document.querySelector('script[src="$_scriptPath"]');
    expect(tag, isNotNull, reason: 'script tag should be injected immediately');

    // Wait for the background load to complete (local asset, should be fast)
    await tester.runAsync(() async {
      final stopwatch = Stopwatch()..start();
      while (!clarity.isLoaded &&
          stopwatch.elapsed < const Duration(seconds: 5)) {
        await Future.delayed(const Duration(milliseconds: 50));
      }
    });

    // After background load
    expect(_clarityLib, isNotNull, reason: 'window.clarityLib should exist');
    expect(_clarityFunction, isNotNull, reason: 'window.clarity should exist');
    expect(clarity.isLoaded, isTrue);
    expect(clarity.isInitialized, isTrue);

    // API calls should work after background init
    expect(() => clarity.sendCustomEvent('lazy_test'), returnsNormally);
    expect(() => clarity.setCustomTag('mode', 'lazy'), returnsNormally);
  });
}
