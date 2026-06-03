import 'package:flutter_test/flutter_test.dart';

import 'package:rick_and_morty_app/main.dart';

void main() {
  testWidgets('Aplikacja uruchamia się i pokazuje pasek tytułu',
      (WidgetTester tester) async {
    await tester.pumpWidget(const RickAndMortyApp());

    // Po starcie widoczny jest tytuł aplikacji na pasku.
    expect(find.text('Rick and Morty'), findsOneWidget);
  });
}
