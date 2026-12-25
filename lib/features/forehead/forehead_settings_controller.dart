/// Connects the Forehead Guess settings to storage.
/// Does not own the allowed values (ForeheadSettings).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/game_settings_controller.dart';
import 'forehead_settings.dart';

final foreheadSettingsProvider =
    AsyncNotifierProvider<ForeheadSettingsController, ForeheadSettings>(
      ForeheadSettingsController.new,
    );

class ForeheadSettingsController
    extends GameSettingsController<ForeheadSettings> {
  @override
  String get game => 'forehead';

  @override
  ForeheadSettings parse(Map<String, dynamic>? json) =>
      ForeheadSettings.fromJson(json);
}
