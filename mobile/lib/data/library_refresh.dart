import 'package:flutter/foundation.dart';

/// Tiny cross-tab signal so Trips/Plan home reload after favorite/save.
class LibraryRefresh {
  LibraryRefresh._();

  static final signal = ValueNotifier<int>(0);

  static void bump() => signal.value++;
}
