import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moneytrack/app/app.dart';

void main() {
  testWidgets('MoneyTrackApp renders initial auth flow', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MoneyTrackApp(),
      ),
    );
    await tester.pump();

    expect(find.text('MoneyTrack'), findsWidgets);
  });
}