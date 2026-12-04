import 'package:degash/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('Degash displays local sign in and registration entry point', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: DegashApp()));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to Degash'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('New to Degash? Create an account'), findsOneWidget);
  });
}
