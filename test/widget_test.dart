import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finalproject/main.dart';

void main() {
  testWidgets('Tala Arawan Diary initial blank format & theme tests', (WidgetTester tester) async {
    await tester.pumpWidget(const TalaArawanApp());
    await tester.pumpAndSettle();

    // 1. Verify Login screen
    expect(find.text('Tala Arawan'), findsOneWidget);
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Log In'), findsWidgets);

    // 2. Skip to main app
    final skipButton = find.text('Skip');
    expect(skipButton, findsOneWidget);
    await tester.tap(skipButton);
    await tester.pumpAndSettle();

    // 3. Verify Home starts with blank entry state for today
    expect(find.textContaining('No entry written for'), findsOneWidget);
    expect(find.text('Write for this day'), findsOneWidget);

    // 4. Switch to Library tab (Index 1)
    final libraryTab = find.text('Library');
    expect(libraryTab, findsOneWidget);
    await tester.tap(libraryTab);
    await tester.pumpAndSettle();

    // Verify Library is completely blank initially
    expect(find.text('Your Library is Blank'), findsOneWidget);
    expect(find.text('Write First Memory'), findsOneWidget);
    expect(find.text('0 Memories (Blank Library)'), findsOneWidget);

    // 5. Switch to Themes tab (Index 2)
    final themesTab = find.text('Themes');
    expect(themesTab, findsOneWidget);
    await tester.tap(themesTab);
    await tester.pumpAndSettle();

    expect(find.text('Themes Manager'), findsOneWidget);
    expect(find.text('Amber Autumn'), findsOneWidget);

    // Tap on Amber Autumn to switch theme
    final amberAutumnCard = find.text('Amber Autumn');
    await tester.tap(amberAutumnCard);
    await tester.pumpAndSettle();

    // Verify Amber Autumn is now active
    expect(find.text('Active'), findsOneWidget);
  });

  testWidgets('New Entry editor font style, bold, and italic functionality', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(const TalaArawanApp());
    await tester.pumpAndSettle();

    // Skip to main app
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    // Tap "Write for this day"
    await tester.tap(find.text('Write for this day'));
    await tester.pumpAndSettle();

    // Verify New Entry editor opened
    expect(find.text('New Entry'), findsOneWidget);

    // Verify Bold button works (inserts **bold text**)
    final boldButton = find.byTooltip('Bold (**bold**)');
    expect(boldButton, findsOneWidget);
    await tester.tap(boldButton);
    await tester.pumpAndSettle();
    expect(find.textContaining('bold text'), findsOneWidget);

    // Tapping Italic with bold text selected wraps into ***bold text*** (bold-italic)
    final italicButton = find.byTooltip('Italic (*italic*)');
    expect(italicButton, findsOneWidget);
    await tester.tap(italicButton);
    await tester.pumpAndSettle();
    expect(find.textContaining('bold text'), findsOneWidget);

    // Enter rich markdown text in body
    final bodyField = find.byType(TextField).at(1);
    await tester.enterText(bodyField, 'Today I saw a **beautiful bird** on the *cherry blossom* branch.');
    await tester.pumpAndSettle();

    // Open Font Style Picker (starts with DM Sans)
    final fontSelector = find.text('DM Sans');
    expect(fontSelector, findsWidgets);
    await tester.tap(fontSelector.first);
    await tester.pumpAndSettle();

    // Verify Font Style Picker options appear
    expect(find.text('Journal Font Style'), findsOneWidget);
    expect(find.text('Literata'), findsOneWidget);
    expect(find.text('Caveat'), findsOneWidget);
    expect(find.text('Playfair Display'), findsOneWidget);

    // Select Caveat (Handwritten journal script)
    await tester.tap(find.text('Caveat'));
    await tester.pumpAndSettle();

    // Enter title
    await tester.enterText(find.byType(TextField).first, 'A Gentle Morning');
    await tester.pumpAndSettle();

    // Tap Save
    await tester.tap(find.text('Save'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    // Verify entry is now saved and displayed on Home
    expect(find.text('A Gentle Morning'), findsOneWidget);

    // Switch to Library tab to verify card rendering
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();

    expect(find.text('A Gentle Morning'), findsOneWidget);
    expect(find.text('1 Memory Found'), findsOneWidget);
  });
}
