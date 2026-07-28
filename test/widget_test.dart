import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_finder/main.dart';

void main() {
  testWidgets('Splash screen smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const RecipeFinderApp());

    // Verify that splash screen text is present.
    expect(find.text('Recipe Finder'), findsOneWidget);
  });
}
