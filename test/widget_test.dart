import 'package:sawicare/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('App boots to splash shell', (tester) async {
    await tester.pumpWidget(const SawiCareApp());
    expect(find.text('SawiCare'), findsOneWidget);
  });
}
