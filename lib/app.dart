import 'package:flutter/material.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/animated_background.dart';

class NextGenApp extends StatelessWidget {
  const NextGenApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'NextGen AR/VR',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      routerConfig: AppRouter.router,
      // Renders once behind every screen, so the interactive background
      // is global without needing to touch each individual page.
      builder: (context, child) => Stack(
        children: [
          const Positioned.fill(child: AnimatedBackground()),
          if (child != null) child,
        ],
      ),
    );
  }
}
