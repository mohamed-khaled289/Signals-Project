import 'package:flutter_test/flutter_test.dart';

import 'package:chiperpix/main.dart';

void main() {
  testWidgets('التطبيق بيبدأ بشاشة البداية', (tester) async {
    await tester.pumpWidget(const ChiperPixApp());
    await tester.pump();

    expect(find.text('ChiperPix'), findsOneWidget);
    expect(find.text('Encrypt . Protect . Share Safely'), findsOneWidget);

    // بنسيب مؤقت شاشة البداية يخلص عشان التيست ما يسيبش
    // timer شغال بعد ما يقفل.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  });
}
