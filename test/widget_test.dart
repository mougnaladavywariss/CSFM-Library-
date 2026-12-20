import 'package:flutter_test/flutter_test.dart';
import 'package:csfm_library/main.dart';

void main() {
  testWidgets('CSFM Library+ affiche l’écran de connexion', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CSWMLibraryApp());
    expect(find.text('CSFM Library+'), findsOneWidget);
  });
}
