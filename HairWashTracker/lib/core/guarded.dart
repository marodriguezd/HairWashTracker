import 'package:flutter/foundation.dart';

/// Runs a best-effort side effect — a preference write, a platform
/// sync, a permission request — logging a failure instead of
/// propagating it: the in-memory state has already moved on, and a
/// storage or platform error must not break the interaction that
/// triggered the effect. [errorLabel] is the log line's prefix, kept
/// specific per call site (audit finding C4).
///
/// Shared by the view models, which each used to carry a verbatim
/// private copy of this helper; it lives in `core/` because that is
/// the layer every one of them may import (audit finding D1).
Future<void> guarded(Future<void> Function() action, String errorLabel) async {
  try {
    await action();
  } catch (e) {
    debugPrint('$errorLabel: $e');
  }
}
