import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:studio_os/core/presentation/feedback/state_view.dart';

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shad = ShadTheme.of(context);

    return Scaffold(
      backgroundColor: shad.colorScheme.background,
      body: SafeArea(
        child: StateView(
          icon: LucideIcons.compass,
          title: 'Page not found',
          message:
              "The page you're looking for doesn't exist or has been moved.",
          ctaLabel: 'Back to Home',
          onCta: () => context.goNamed('dashboard'),
        ),
      ),
    );
  }
}
