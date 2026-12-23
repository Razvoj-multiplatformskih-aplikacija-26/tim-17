import 'package:flutter/foundation.dart';

final class WaitingChanges {
  final count = ValueNotifier<int>(0);

  void dispose() => count.dispose();
}
