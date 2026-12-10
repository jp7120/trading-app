import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tradeing_app/main.dart';

void main() {
  testWidgets('opens the live market overview', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const TradingApp());
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Your market, live.'), findsOneWidget);
    expect(find.text('RELIANCE'), findsOneWidget);
    expect(find.text('TCS'), findsOneWidget);
  });
}
