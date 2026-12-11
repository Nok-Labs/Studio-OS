import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:studio_os/core/providers/theme_provider.dart';
import 'package:studio_os/core/routing/router.dart';
import 'package:studio_os/core/theme/app_theme.dart';
import 'package:shadcn_ui/shadcn_ui.dart';

//===================================
// APP ENTRY POINT
//===================================
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  usePathUrlStrategy();

  final container = ProviderContainer();
  runApp(
    UncontrolledProviderScope(container: container, child: const MainApp()),
  );
}

//===================================
// ROOT WIDGET
//===================================
class MainApp extends ConsumerWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return ShadApp.router(
      title: 'Studio OS',
      //debugShowCheckedModeBanner: true,

      //===================================
      // THEME INJECTION
      //===================================
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ref.watch(themeModeProvider),

      //===================================
      // ROUTING
      //===================================
      routerConfig: router,

      //===================================
      // SYSTEM UI CONFIG
      //===================================
      builder: (context, child) {
        final brightness = Theme.of(context).brightness;
        SystemChrome.setSystemUIOverlayStyle(
          brightness == Brightness.light
              ? SystemUiOverlayStyle.dark
              : SystemUiOverlayStyle.light,
        );
        return child ??
            const Scaffold(body: Center(child: Text("Router not configured")));
      },
    );
  }
}
