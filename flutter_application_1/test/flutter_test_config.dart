import 'dart:async';

import 'package:flutter_application_1/portal/comic.dart';

/// Runs before every test file: the comic sky's endless animation is
/// frozen, so pumpAndSettle can finish.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  comicStill = true;
  await testMain();
}
