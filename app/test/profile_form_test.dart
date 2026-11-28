import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/features/auth/data/models/profile.dart';
import 'package:studio_os/features/auth/ui/profile/widgets/profile_form.dart';

void main() {
  const profile = ProfileData(
    id: 'u_1',
    email: 'ada@example.com',
    firstName: 'Ada',
    lastName: 'Lovelace',
    displayName: 'Ada',
    isVerified: true,
  );

  Future<void> pumpForm(WidgetTester tester) async {
    tester.view.physicalSize = const Size(900, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        child: ShadApp(
          home: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ProfileForm(profile: profile),
            ),
          ),
        ),
      ),
    );
  }

  bool canSave(WidgetTester tester) => tester
      .widget<ShadButton>(find.widgetWithText(ShadButton, 'Save changes'))
      .enabled;

  testWidgets('seeds the fields and only enables save after an edit', (
    tester,
  ) async {
    await pumpForm(tester);

    expect(find.text('Ada'), findsWidgets);
    expect(find.text('Lovelace'), findsOneWidget);
    expect(find.text('ada@example.com'), findsOneWidget);
    expect(canSave(tester), isFalse);

    await tester.enterText(find.byType(EditableText).first, 'Grace');
    await tester.pump();

    expect(canSave(tester), isTrue);
  });

  testWidgets('restoring the original value clears the dirty gate', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.enterText(find.byType(EditableText).first, 'Grace');
    await tester.pump();
    expect(canSave(tester), isTrue);

    // Same value plus incidental whitespace: still not a change.
    await tester.enterText(find.byType(EditableText).first, '  Ada  ');
    await tester.pump();
    expect(canSave(tester), isFalse);
  });
}
