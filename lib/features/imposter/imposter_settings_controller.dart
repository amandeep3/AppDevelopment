/// Connects the Odd One Out settings to storage.
/// Does not own the valid ranges (ImposterSettings).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/game_settings_controller.dart';
import 'imposter_settings.dart';

final imposterSettingsProvider =
    AsyncNotifierProvider<ImposterSettingsController, ImposterSettings>(
      ImposterSettingsController.new,
    );

class ImposterSettingsController
    extends GameSettingsController<ImposterSettings> {
  @override
  String get game => 'imposter';

  @override
  ImposterSettings parse(Map<String, dynamic>? json) =>
      ImposterSettings.fromJson(json);
}
