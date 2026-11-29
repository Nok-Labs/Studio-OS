import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/features/dashboard/ui/widgets/profile_prompt_card.dart';

void main() {
  testWidgets('renders the prompt copy and reports taps', (tester) async {
    var taps = 0;

    tester.view.physicalSize = const Size(600, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ShadApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 440,
              child: ProfilePromptCard(onTap: () => taps++),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Complete your profile'), findsOneWidget);
    expect(
      find.text('Your name shows up on tasks you create.'),
      findsOneWidget,
    );
    expect(find.byIcon(LucideIcons.arrowRight), findsOneWidget);

    await tester.tap(find.byType(ProfilePromptCard));
    expect(taps, 1);
  });
}
