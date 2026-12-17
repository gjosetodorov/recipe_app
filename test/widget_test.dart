import 'package:flutter_test/flutter_test.dart';

import 'package:recipe_app/main.dart';

void main() {
  testWidgets('Home screen shows title and search field', (WidgetTester tester) async {
    await tester.pumpWidget(const RecipeApp());

    expect(find.text('Recipe Categories'), findsOneWidget);
    expect(find.text('Search categories...'), findsOneWidget);
  });
}
