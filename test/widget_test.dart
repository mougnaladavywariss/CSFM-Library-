import 'package:flutter_test/flutter_test.dart';
import 'package:csfm_library/main.dart' as app;

void main() {
  testWidgets('Point d entree CSFM Library+ chargeable', (
    WidgetTester tester,
  ) async {
    app.main();
    await tester.pump();
    expect(find.byType(app.main.runtimeType), findsNothing);
  });
}
