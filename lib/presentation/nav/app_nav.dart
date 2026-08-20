import 'package:flutter/material.dart';

/// Lets any screen switch the bottom-nav tab (e.g. Home's shortcut chips
/// jumping straight to LED or Triggers) without threading a callback
/// through every constructor. [AppShell] owns the actual index; this just
/// exposes a way to change it from anywhere below it in the tree.
class AppNav extends InheritedWidget {
  final ValueChanged<int> goTo;

  const AppNav({super.key, required this.goTo, required super.child});

  static AppNav of(BuildContext context) {
    final nav = context.dependOnInheritedWidgetOfExactType<AppNav>();
    assert(nav != null, 'AppNav.of() called with no AppNav ancestor');
    return nav!;
  }

  @override
  bool updateShouldNotify(AppNav oldWidget) => goTo != oldWidget.goTo;
}
