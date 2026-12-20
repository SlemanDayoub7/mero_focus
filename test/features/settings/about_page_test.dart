import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mero_focus/core/theme/app_theme.dart';
import 'package:mero_focus/features/settings/presentation/pages/about_page.dart';
import 'package:mero_focus/l10n/app_localizations.dart';

const _externalChannel = MethodChannel('mero_focus/external_links');
const _infoChannel = MethodChannel('mero_focus/app_info');
const _issuesUrl = 'https://github.com/SlemanDayoub7/mero_focus/issues';
const _linkedinUrl = 'https://www.linkedin.com/in/sleman-dayoub-6b95a6284/';
const _privacyUrlEn =
    'https://slemandayoub7.github.io/mero_focus_site/en/privacy.html';
const _termsUrlEn =
    'https://slemandayoub7.github.io/mero_focus_site/en/terms.html';
const _privacyUrlAr =
    'https://slemandayoub7.github.io/mero_focus_site/privacy.html';
const _termsUrlAr =
    'https://slemandayoub7.github.io/mero_focus_site/terms.html';
const _developerName = 'Sleman Dayoub · سليمان ديوب';

void main() {
  final calls = <MethodCall>[];
  var openResult = true;

  setUp(() {
    calls.clear();
    openResult = true;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_infoChannel, (call) async {
      if (call.method == 'getAppInfo') {
        return <String, String>{'version': '1.0.0', 'build': '1'};
      }
      return null;
    });
    messenger.setMockMethodCallHandler(_externalChannel, (call) async {
      calls.add(call);
      if (call.method == 'openUrl') return openResult;
      return null;
    });
  });

  tearDown(() {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_infoChannel, null);
    messenger.setMockMethodCallHandler(_externalChannel, null);
  });

  Future<void> pumpAbout(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
          home: const AboutPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('about page shows real icon, name, and opens links', (
    tester,
  ) async {
    await pumpAbout(tester);

    expect(
      find.image(const AssetImage('assets/images/app_icon.png')),
      findsOneWidget,
    );
    expect(find.text(_developerName), findsWidgets);
    expect(find.text('Why I built Mero Focus'), findsOneWidget);
    expect(find.text('Get in touch'), findsOneWidget);
    expect(find.text('Send feedback'), findsOneWidget);
    expect(find.text('On GitHub Issues'), findsOneWidget);
    expect(find.text('Connect on LinkedIn'), findsOneWidget);

    await tester.tap(find.text('Send feedback'));
    await tester.pumpAndSettle();
    expect(calls, hasLength(1));
    expect(calls.single.method, 'openUrl');
    expect(
      (calls.single.arguments as Map<Object?, Object?>)['url'],
      _issuesUrl,
    );

    await tester.tap(find.text('Connect on LinkedIn'));
    await tester.pumpAndSettle();
    expect(calls, hasLength(2));
    expect(
      (calls.last.arguments as Map<Object?, Object?>)['url'],
      _linkedinUrl,
    );
  });

  testWidgets('a failed link open shows a message', (tester) async {
    openResult = false;
    await pumpAbout(tester);

    await tester.tap(find.text('Connect on LinkedIn'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        "Couldn't open the link. Make sure a browser is available and try again.",
      ),
      findsOneWidget,
    );
  });

  testWidgets('legal links open the matching English site pages', (
    tester,
  ) async {
    await pumpAbout(tester);

    expect(find.text('Privacy & terms'), findsOneWidget);

    await tester.tap(find.text('Privacy policy'));
    await tester.pumpAndSettle();
    expect(calls, hasLength(1));
    expect(
      (calls.single.arguments as Map<Object?, Object?>)['url'],
      _privacyUrlEn,
    );

    await tester.tap(find.text('Terms of use'));
    await tester.pumpAndSettle();
    expect(calls, hasLength(2));
    expect((calls.last.arguments as Map<Object?, Object?>)['url'], _termsUrlEn);
  });

  testWidgets('Arabic legal links open the Arabic site pages', (tester) async {
    await pumpAbout(tester, locale: const Locale('ar'));

    await tester.tap(find.text('سياسة الخصوصية'));
    await tester.pumpAndSettle();
    expect(calls, hasLength(1));
    expect(
      (calls.single.arguments as Map<Object?, Object?>)['url'],
      _privacyUrlAr,
    );

    await tester.tap(find.text('شروط الاستخدام'));
    await tester.pumpAndSettle();
    expect(calls, hasLength(2));
    expect((calls.last.arguments as Map<Object?, Object?>)['url'], _termsUrlAr);
  });

  testWidgets('Arabic about page shows the localized contact copy', (
    tester,
  ) async {
    await pumpAbout(tester, locale: const Locale('ar'));

    expect(find.text('لماذا صنعت ميرو فوكس؟'), findsOneWidget);
    expect(find.text('تواصل معي'), findsOneWidget);
    expect(find.text('أرسل ملاحظة'), findsOneWidget);
    expect(find.text('عبر GitHub Issues'), findsOneWidget);
    expect(find.text('تواصل عبر LinkedIn'), findsOneWidget);
    expect(find.text('الخصوصية والشروط'), findsOneWidget);
    expect(find.text('سياسة الخصوصية'), findsOneWidget);
    expect(find.text('شروط الاستخدام'), findsOneWidget);
    expect(find.text(_developerName), findsWidgets);
  });
}
