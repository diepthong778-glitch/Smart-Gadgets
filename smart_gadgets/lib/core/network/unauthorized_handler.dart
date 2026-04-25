import 'dart:async';

import 'package:flutter/foundation.dart';

class UnauthorizedHandler {
  UnauthorizedHandler._();

  static final UnauthorizedHandler instance = UnauthorizedHandler._();

  VoidCallback? _callback;
  bool _notifying = false;

  void setCallback(VoidCallback? callback) {
    _callback = callback;
  }

  void notify() {
    if (_callback == null || _notifying) {
      return;
    }

    _notifying = true;
    scheduleMicrotask(() {
      _callback?.call();
      _notifying = false;
    });
  }
}
