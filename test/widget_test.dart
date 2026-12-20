import 'package:ds_ml_lab/app_state.dart';
import 'package:ds_ml_lab/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app opens on Data screen', (tester) async {
    await tester.pumpWidget(DsMlApp(state: AppState()));
    expect(find.text('Data Science ML Lab'), findsOneWidget);
    expect(find.text('Ghar ko mol'), findsWidgets);
  });
}
