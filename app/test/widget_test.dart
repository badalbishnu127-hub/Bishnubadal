import 'package:ambulink/core/constants/enums.dart';
import 'package:ambulink/core/widgets/booking_widgets.dart';
import 'package:ambulink/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _wrap(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

void main() {
  testWidgets('ConditionSelector reports the tapped condition', (tester) async {
    PatientCondition? picked;
    await tester.pumpWidget(_wrap(ConditionSelector(value: PatientCondition.normal, onChanged: (c) => picked = c)));
    await tester.tap(find.byKey(const Key('condition-critical')));
    expect(picked, PatientCondition.critical);
    expect(find.byKey(const Key('condition-medium')), findsOneWidget);
  });

  testWidgets('Emergency call card offers 102 in English and Nepali', (tester) async {
    for (final loc in const [Locale('en'), Locale('ne')]) {
      await tester.pumpWidget(_wrap(const EmergencyCallCard(), locale: loc));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('call-102')), findsOneWidget);
    }
  });
}
