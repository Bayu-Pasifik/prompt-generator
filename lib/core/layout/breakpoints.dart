import 'package:flutter/widgets.dart';

enum ScreenSize { compact, medium, expanded }

class Breakpoints {
  static const double medium = 600;
  static const double expanded = 900;

  static ScreenSize of(double width) {
    if (width >= expanded) return ScreenSize.expanded;
    if (width >= medium) return ScreenSize.medium;
    return ScreenSize.compact;
  }

  static ScreenSize ofContext(BuildContext context) =>
      of(MediaQuery.sizeOf(context).width);
}
