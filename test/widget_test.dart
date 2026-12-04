import 'package:degash/app.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('Degash opens the discovery screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: DegashApp()));
    await tester.pumpAndSettle();

    expect(find.text('Discover experiences.'), findsOneWidget);
    expect(find.text('Featured events'), findsOneWidget);
  });
}
