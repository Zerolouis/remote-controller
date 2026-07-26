// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Remote Controller contributors

import 'package:flutter/services.dart';

final class WindowChromeService {
  const WindowChromeService();

  static const _channel = MethodChannel('remote_controller/window');

  Future<void> minimize() => _channel.invokeMethod<void>('minimize');

  Future<void> toggleMaximize() => _channel.invokeMethod<void>('toggleMaximize');

  Future<void> close() => _channel.invokeMethod<void>('close');

  Future<void> startDrag() => _channel.invokeMethod<void>('startDrag');
}
