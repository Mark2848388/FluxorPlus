import 'package:flutter_test/flutter_test.dart';
import 'package:fluxor_plus/core/app.dart';

void main() {
  testWidgets('Fluxor Plus opens the dashboard', (tester) async {
    await tester.pumpWidget(const FluxorApp());
    expect(find.text('FLUXOR PLUS'), findsOneWidget);
    expect(find.text('Чему хочешь научиться сегодня?'), findsOneWidget);
  });
}
