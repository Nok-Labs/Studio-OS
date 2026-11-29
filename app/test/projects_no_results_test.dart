import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/presentation/feedback/state_illustration.dart';
import 'package:studio_os/core/presentation/layout/responsive.dart';
import 'package:studio_os/core/presentation/layout/window_size.dart';
import 'package:studio_os/features/dashboard/ui/widgets/projects_no_results.dart';

void main() {
  testWidgets('renders the no-results state with its illustration', (
    tester,
  ) async {
    await tester.pumpWidget(
      ShadApp(
        home: Scaffold(
          body: ProjectsNoResults(
            insets: Insets.of(WindowSize.medium),
            title: 'No projects found',
            message: 'Nothing matches “riverside”.',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No projects found'), findsOneWidget);
    expect(find.byType(StateIllustration), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
