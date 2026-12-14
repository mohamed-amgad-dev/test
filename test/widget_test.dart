import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:name_picker_app/main.dart';

void main() {
  testWidgets('Name Picker full user flow works correctly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NamePickerApp());
    await tester.pumpAndSettle();

    // 1. Adding an empty name shows a SnackBar and leaves list empty.
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a name first.'), findsOneWidget);
    expect(find.text('Names (0)'), findsOneWidget);

    // Wait for the SnackBar to dismiss before tapping the bottom button.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // 2. Picking from an empty list shows a SnackBar.
    await tester.tap(find.text('Pick a Random Name'));
    await tester.pumpAndSettle();
    expect(find.text('Please add at least one name first.'), findsOneWidget);

    // 3. Add three names: Ali, Sara, Omar.
    for (final String name in ['Ali', 'Sara', 'Omar']) {
      await tester.enterText(find.byType(TextField), name);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
    }

    expect(find.text('Names (3)'), findsOneWidget);
    expect(find.text('Ali'), findsOneWidget);
    expect(find.text('Sara'), findsOneWidget);
    expect(find.text('Omar'), findsOneWidget);

    // 4. Delete Sara using the second remove button.
    final Finder removeButtons = find.byTooltip('Remove name');
    expect(removeButtons, findsNWidgets(3));
    await tester.tap(removeButtons.at(1));
    await tester.pumpAndSettle();

    expect(find.text('Names (2)'), findsOneWidget);
    expect(find.text('Sara'), findsNothing);

    // 5. Pick a random name and verify Selected Name card shows Ali or Omar.
    await tester.tap(find.text('Pick a Random Name'));
    await tester.pumpAndSettle();

    expect(find.text('Selected Name'), findsOneWidget);
    final bool pickedAli = find.text('Ali').evaluate().length == 2;
    final bool pickedOmar = find.text('Omar').evaluate().length == 2;
    expect(pickedAli || pickedOmar, isTrue);

    // 6. Clear All empties the list and resets the picked name card.
    await tester.tap(find.text('Clear All'));
    await tester.pumpAndSettle();

    expect(find.text('Names (0)'), findsOneWidget);
    expect(find.text('Ready to Pick'), findsOneWidget);
    expect(find.text('All names cleared.'), findsOneWidget);
  });
}
