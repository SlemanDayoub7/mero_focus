import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class AppScaffold extends StatelessWidget {
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final Widget? floatingActionButton;
  final Widget? drawer;
  final bool applySafeArea;

  /// Optional full-bleed layer painted behind [body] (for example the timer
  /// artwork). It fills the whole scaffold body; [body] keeps its safe area.
  final Widget? background;

  const AppScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.bottomNavigationBar,
    this.floatingActionButton,
    this.drawer,
    this.applySafeArea = true,
    this.background,
  });

  @override
  Widget build(BuildContext context) {
    final content = applySafeArea ? SafeArea(child: body) : body;
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: appBar,
      bottomNavigationBar: bottomNavigationBar,
      floatingActionButton: floatingActionButton,
      drawer: drawer,
      body: background == null
          ? content
          : Stack(fit: StackFit.expand, children: [background!, content]),
    );
  }
}
