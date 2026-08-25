import 'package:flutter/foundation.dart';

/// Bumps when auth session material changes so [GoRouter] can re-run redirects.
class AuthSession {
  AuthSession._();

  static final ValueNotifier<int> changes = ValueNotifier(0);

  static void notifyChanged() => changes.value++;
}
