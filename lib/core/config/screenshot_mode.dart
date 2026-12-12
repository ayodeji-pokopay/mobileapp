import 'package:flutter/foundation.dart';

/// Debug-only switches for App Store screenshots on the simulator:
/// `--dart-define=SCREENSHOT_MODE=true` hides one-off prompt cards and the
/// simulator's false jailbreak warning; `SCREENSHOT_PERIOD=MONTHLY` (or any
/// sales period key) sets the Sales screen's starting range.
/// Always off in release builds.
const bool kScreenshotMode =
    kDebugMode && bool.fromEnvironment('SCREENSHOT_MODE');

const String _period = String.fromEnvironment('SCREENSHOT_PERIOD');
String? get screenshotSalesPeriod =>
    kScreenshotMode && _period.isNotEmpty ? _period : null;
