import 'package:flutter/material.dart';

import 'app_background.dart';

/// Arka planı hazır, şeffaf Scaffold. Ana sekmeler (kendi arka planı olan
/// MainShell içinde) `withBackground: false` kullanır.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    this.title,
    this.actions,
    required this.body,
    this.withBackground = true,
    this.resizeToAvoidBottomInset = true,
    this.bottom,
  });

  final String? title;
  final List<Widget>? actions;
  final Widget body;
  final bool withBackground;
  final bool resizeToAvoidBottomInset;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final scaffold = Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      appBar: title == null
          ? null
          : AppBar(title: Text(title!), actions: actions),
      body: SafeArea(top: title == null, bottom: false, child: body),
      bottomNavigationBar: bottom,
    );
    return withBackground ? AppBackground(child: scaffold) : scaffold;
  }
}
