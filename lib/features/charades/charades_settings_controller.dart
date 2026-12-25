/// Connects the Act It Out settings to storage.
/// Does not own the valid ranges (CharadesSettings).
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/game_settings_controller.dart';
import 'charades_settings.dart';

final charadesSettingsProvider =
    AsyncNotifierProvider<CharadesSettingsController, CharadesSettings>(
      CharadesSettingsController.new,
    );

class CharadesSettingsController
    extends GameSettingsController<CharadesSettings> {
  @override
  String get game => 'charades';

  @override
  CharadesSettings parse(Map<String, dynamic>? json) =>
      CharadesSettings.fromJson(json);
}
